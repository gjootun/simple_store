# Feature 1.8: seed data from an existing API.
#
# Open Food Facts (https://world.openfoodfacts.org) is a free, open database of real
# food products. No API key is needed. We search it for foods that match our
# categories and save the results to db/data/open_food_facts.json.
#
# Run it with:  bin/rails import:open_food_facts
require "json"
require "open-uri"
require "uri"

module OpenFoodFactsImporter
  SEARCH_URL = "https://world.openfoodfacts.org/cgi/search.pl".freeze
  USER_AGENT = "BisonBitesSchoolProject/1.0 (course assignment)".freeze
  PER_SEARCH = 25

  # search term => store category
  SEARCHES = [
    { term: "beef jerky", category: "Jerky & Meat Sticks" },
    { term: "trail mix", category: "Trail Mixes" },
    { term: "wild rice", category: "Pantry Staples" },
    { term: "honey", category: "Pantry Staples" },
    { term: "granola bar", category: "Sweet Treats" }
  ].freeze

  def self.search_url(term)
    query = URI.encode_www_form(
      search_terms: term, search_simple: 1, action: "process", json: 1, page_size: 50,
      fields: "code,product_name,generic_name,quantity,image_front_url,ingredients_text"
    )
    "#{SEARCH_URL}?#{query}"
  end

  def self.fetch_json(url)
    attempts = 0
    begin
      attempts += 1
      sleep 1 # be polite to a free service
      JSON.parse(URI.open(url, "User-Agent" => USER_AGENT, read_timeout: 60).read)
    rescue OpenURI::HTTPError, Net::ReadTimeout, Errno::ECONNRESET => e
      raise if attempts >= 6

      wait = attempts * 8
      puts "  #{e.message} - retrying in #{wait}s (attempt #{attempts} of 6)"
      sleep wait
      retry
    end
  end

  # "250 g" => 250, "1.5 kg" => 1500, anything else => nil
  def self.grams_from(quantity)
    match = quantity.to_s.match(/(\d+(?:[.,]\d+)?)\s*(kg|g)\b/i)
    return nil unless match

    amount = match[1].tr(",", ".").to_f
    grams = match[2].casecmp("kg").zero? ? amount * 1000 : amount
    grams.round.positive? ? grams.round : nil
  end

  def self.clean(text)
    text.to_s.gsub(/_/, "").gsub(/\s+/, " ").strip
  end

  def self.description_from(product)
    generic = clean(product["generic_name"])
    ingredients = clean(product["ingredients_text"])

    parts = []
    parts << generic.sub(/\.\z/, "") + "." unless generic.empty?
    parts << "Ingredients: #{ingredients[0, 250]}" unless ingredients.empty?
    parts.join(" ")
  end

  # Turns one API response into our own hashes. Skips products without a name or
  # a usable description, and products already seen.
  def self.build_entries(response, category, seen = {})
    (response["products"] || []).filter_map do |product|
      code = product["code"].to_s
      name = clean(product["product_name"])
      description = description_from(product)
      next if code.empty? || name.empty? || description.length < 20
      next if seen[code] || seen[name.downcase]

      seen[code] = seen[name.downcase] = true
      {
        "category" => category,
        "ref" => code,
        "name" => name,
        "description" => description,
        "price" => nil, # Open Food Facts has no prices; the seed script fills one in
        "weight_grams" => grams_from(product["quantity"]),
        "image_url" => product["image_front_url"].to_s.empty? ? nil : product["image_front_url"]
      }
    end.first(PER_SEARCH)
  end

  def self.import
    seen = {}
    SEARCHES.flat_map do |search|
      puts "Searching Open Food Facts for '#{search[:term]}'"
      build_entries(fetch_json(search_url(search[:term])), search[:category], seen)
    end
  end
end
