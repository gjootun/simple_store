# Feature 1.7: custom web scraper.
#
# Scrapes the "Food and Drink" books from https://books.toscrape.com, a practice
# site that is built to be scraped. Bison Bites sells them as a "Cookbooks & Reading"
# category. Nokogiri ships with Rails, so no extra gem is needed.
#
# Run it with:  bin/rails scrape:books
require "nokogiri"
require "open-uri"
require "uri"

module BookScraper
  BASE_URL = "https://books.toscrape.com/".freeze
  SOURCE_CATEGORY = "Food and Drink".freeze
  STORE_CATEGORY = "Cookbooks & Reading".freeze
  STORE_CATEGORY_DESCRIPTION = "Cookbooks and food writing for people who love to cook, bake and eat well.".freeze
  USER_AGENT = "BisonBitesSchoolProject/1.0 (course assignment scraper)".freeze

  # Download a page and parse it. Sleeps briefly so we don't hammer the site.
  def self.fetch(url)
    sleep 0.5
    html = URI.open(url, "User-Agent" => USER_AGENT).read.force_encoding("UTF-8")
    Nokogiri::HTML(html)
  end

  # The home page has a sidebar of categories. Find the link for ours by its text,
  # so we don't depend on the numeric id in the URL.
  def self.category_url(home_doc, home_url = BASE_URL)
    link = home_doc.css("div.side_categories ul li ul li a").find { |a| a.text.strip == SOURCE_CATEGORY }
    raise "Could not find the '#{SOURCE_CATEGORY}' category on #{home_url}" unless link

    URI.join(home_url, link["href"]).to_s
  end

  # Returns [list of product page URLs on this listing page, URL of the next page or nil].
  def self.parse_listing(doc, page_url)
    product_urls = doc.css("article.product_pod h3 a").map { |a| URI.join(page_url, a["href"]).to_s }
    next_link = doc.at_css("li.next a")
    next_url = next_link ? URI.join(page_url, next_link["href"]).to_s : nil
    [product_urls, next_url]
  end

  # Returns a hash describing one book, or nil if the page has no usable description.
  def self.parse_product(doc, page_url)
    name = doc.at_css(".product_main h1")&.text&.strip
    description = doc.at_css("#product_description ~ p")&.text&.strip
    return nil if name.to_s.empty? || description.to_s.length < 20

    price_text = doc.at_css(".product_main .price_color")&.text.to_s
    stock_text = doc.at_css(".product_main .availability")&.text.to_s
    image_src = doc.at_css("#product_gallery img")&.[]("src")

    upc_row = doc.css("table.table-striped tr").find { |row| row.at_css("th")&.text&.strip == "UPC" }
    upc = upc_row&.at_css("td")&.text&.strip

    {
      "category" => STORE_CATEGORY,
      "category_description" => STORE_CATEGORY_DESCRIPTION,
      "ref" => upc || name.parameterize,
      "name" => name,
      "description" => description,
      "price" => price_text.gsub(/[^\d.]/, "").to_f, # the site lists GBP; we treat the number as CAD
      "stock_quantity" => stock_text[/\d+/].to_i,
      "image_url" => (image_src ? URI.join(page_url, image_src).to_s : nil)
    }
  end

  # Walks every page of the category and returns an array of product hashes.
  def self.scrape
    home_url = BASE_URL
    page_url = category_url(fetch(home_url), home_url)

    product_urls = []
    while page_url
      urls, page_url = parse_listing(fetch(page_url), page_url)
      product_urls.concat(urls)
    end

    product_urls.filter_map do |url|
      puts "Scraping #{url}"
      parse_product(fetch(url), url)
    end
  end
end
