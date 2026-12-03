# Seed script for Bison Bites Jerky & Pantry (features 1.1, 1.2, 1.4, 1.5, 1.6, 1.7, 1.8).
#
# Safe to run more than once: everything is looked up before it is created.
#   bin/rails db:seed
#
# Result: 1 admin user, 2 content pages, 5 categories, 110 products
# (3 hand-written products per category, the rest built from name/description
# templates, with Faker supplying prices, stock levels and weights).
# Then, if present, the scraped books (1.7) and Open Food Facts products (1.8)
# collected into db/data/ by `bin/rails scrape:books` and `bin/rails import:open_food_facts`.

require "faker"

# Same Faker output on every run, so SKUs, prices and stock stay stable.
Faker::Config.random = Random.new(2026)

# ---------------------------------------------------------------------------
# Admin login (feature 1.1). Change this password before deploying!
# ---------------------------------------------------------------------------
AdminUser.find_or_create_by!(email: "admin@example.com") do |admin|
  admin.password = ENV.fetch("ADMIN_PASSWORD", "password")
  admin.password_confirmation = admin.password
end

# ---------------------------------------------------------------------------
# About and Contact pages (feature 1.4). Editable later from ActiveAdmin.
# ---------------------------------------------------------------------------
PAGES = {
  "about" => {
    title: "About Bison Bites",
    content: <<~TEXT
      Bison Bites Jerky & Pantry started six years ago with a smoker, a stack of family recipes and a simple idea: Manitoba makes great food, and it should be easy to take it with you.

      Today our team of eleven slow-smokes bison jerky, blends trail mixes and packs pantry goods from prairie farms and producers, all from our Winnipeg kitchen. You'll find us at the market stall every weekend and on the shelves of local grocers and cafés.

      Whether you are packing for a weekend on the Pinawa trails or putting together a gift for someone far from home, we want every bite to taste like the prairies.
    TEXT
  },
  "contact" => {
    title: "Contact Us",
    content: <<~TEXT
      Questions about an order, wholesale pricing or a custom gift basket? We'd love to hear from you.

      Email: hello@bisonbites.example
      Phone: (204) 555-0142
      Address: 100 Example Street, Winnipeg, Manitoba

      Market stall hours: Saturdays and Sundays, 9 a.m. to 3 p.m.
    TEXT
  }
}.freeze

PAGES.each do |slug, attrs|
  Page.find_or_create_by!(slug: slug) do |page|
    page.title = attrs[:title]
    page.content = attrs[:content].strip
  end
end

# ---------------------------------------------------------------------------
# Provinces and territories with their sales tax rates (feature 3.2.3).
# Rates are decimals (0.05 = 5%). GST is federal, PST/RST/QST is provincial and
# HST is the combined tax. Source: TaxTips.ca 2026 rates. Admins can change them
# later in ActiveAdmin, and old orders keep the rates they were charged.
# ---------------------------------------------------------------------------
PROVINCES = [
  # name,                     abbreviation, GST,  PST,     HST
  [ "Alberta",                   "AB", 0.05, 0,       0 ],
  [ "British Columbia",          "BC", 0.05, 0.07,    0 ],
  [ "Manitoba",                  "MB", 0.05, 0.07,    0 ],
  [ "New Brunswick",             "NB", 0,    0,       0.15 ],
  [ "Newfoundland and Labrador", "NL", 0,    0,       0.15 ],
  [ "Northwest Territories",     "NT", 0.05, 0,       0 ],
  [ "Nova Scotia",               "NS", 0,    0,       0.14 ],
  [ "Nunavut",                   "NU", 0.05, 0,       0 ],
  [ "Ontario",                   "ON", 0,    0,       0.13 ],
  [ "Prince Edward Island",      "PE", 0,    0,       0.15 ],
  [ "Quebec",                    "QC", 0.05, 0.09975, 0 ],
  [ "Saskatchewan",              "SK", 0.05, 0.06,    0 ],
  [ "Yukon",                     "YT", 0.05, 0,       0 ]
].freeze

PROVINCES.each do |name, abbreviation, gst, pst, hst|
  Province.find_or_create_by!(abbreviation: abbreviation) do |province|
    province.name = name
    province.gst_rate = gst
    province.pst_rate = pst
    province.hst_rate = hst
  end
end

# ---------------------------------------------------------------------------
# Tags (feature 4.2.5: products and tags are many-to-many)
# ---------------------------------------------------------------------------
TAG_NAMES = [ "High Protein", "Trail Ready", "Savoury", "Sweet", "Locally Sourced", "Gift Idea" ].freeze
TAG_NAMES.each { |name| Tag.find_or_create_by!(name: name) }

# ---------------------------------------------------------------------------
# Categories and products (features 1.2, 1.5, 1.6)
# ---------------------------------------------------------------------------
TARGET_PER_CATEGORY = 22 # 5 categories x 22 = 110 products

CATALOGUE = {
  "Jerky & Meat Sticks" => {
    code: "JRK",
    description: "Slow-smoked Manitoba bison jerky, meat sticks and biltong. High-protein trail fuel.",
    price_range: 7.0..18.0,
    weight_range: 60..250,
    curated: [
      { name: "Classic Peppered Bison Jerky",
        description: "Our signature jerky: lean Manitoba bison cut in strips, marinated overnight with cracked black pepper and slow-smoked over hickory. Chewy, savoury and packed with protein.",
        price: 11.99, weight_grams: 100 },
      { name: "Maple Glazed Bison Meat Sticks",
        description: "Tender bison sticks cured with real Manitoba maple syrup and a touch of smoked paprika. A sweet-and-smoky snack that fits easily in a day pack.",
        price: 9.49, weight_grams: 80 },
      { name: "Wild Sage Bison Biltong",
        description: "Air-dried bison biltong thinly sliced and seasoned with coriander and prairie wild sage. Softer than jerky with a rich, herbal finish.",
        price: 13.99, weight_grams: 90 }
    ],
    flavours: ["Smoked Garlic", "Teriyaki", "Chipotle", "Honey Mustard", "Sweet Chili", "Hickory", "Cracked Pepper", "Saskatoon Berry"],
    bases: ["Bison Jerky", "Bison Meat Sticks", "Bison Biltong"],
    blurbs: [
      "is slow-smoked in small batches in our Winnipeg kitchen using lean, Manitoba-raised bison.",
      "is cut by hand, marinated overnight and dried low and slow for a tender chew.",
      "packs plenty of protein into a lightweight pouch that is easy to carry on the trail.",
      "is made without artificial colours or flavours and sealed fresh for the road."
    ]
  },
  "Trail Mixes" => {
    code: "TRL",
    description: "Energy-packed mixes of Manitoba sunflower seeds, nuts, oats and dried fruit for the trail.",
    price_range: 6.0..14.0,
    weight_range: 150..500,
    curated: [
      { name: "Prairie Harvest Trail Mix",
        description: "A hearty blend of roasted Manitoba sunflower seeds, pumpkin seeds, almonds, dried cranberries and dark chocolate chips. Balanced energy for long hikes.",
        price: 8.99, weight_grams: 250 },
      { name: "Saskatoon Berry Granola Clusters",
        description: "Oat and honey clusters baked with dried saskatoon berries and toasted sunflower seeds. Great on yogurt or straight from the bag at the summit.",
        price: 9.99, weight_grams: 300 },
      { name: "Camp Breakfast Snack Mix",
        description: "Crunchy cereal, maple-roasted pecans, dried apple and cinnamon-dusted oats in one bag. A quick, no-cook breakfast for the campsite.",
        price: 7.99, weight_grams: 200 }
    ],
    flavours: ["Maple Pecan", "Spicy Sunflower", "Honey Roasted", "Cranberry Almond", "Dark Chocolate", "Cinnamon Apple", "Blueberry Oat", "Sea Salt Seed"],
    bases: ["Trail Mix", "Snack Mix", "Granola Clusters"],
    blurbs: [
      "is blended in small batches with Manitoba-grown seeds and roasted to bring out the flavour.",
      "gives hikers steady energy from whole grains, seeds and dried fruit.",
      "is packed in a resealable pouch that stays crunchy from the trailhead to the summit.",
      "pairs sweet and salty flavours with plenty of crunch for a satisfying snack."
    ]
  },
  "Pantry Staples" => {
    code: "PAN",
    description: "Wild rice, honey, preserves and other pantry goods sourced from Manitoba producers.",
    price_range: 5.0..20.0,
    weight_range: 250..1000,
    curated: [
      { name: "Northern Manitoba Wild Rice",
        description: "Hand-harvested wild rice from northern Manitoba lakes, parched over wood fire for a nutty, earthy flavour. Cooks in about 45 minutes and makes a great side or soup base.",
        price: 14.99, weight_grams: 500 },
      { name: "Wildflower Prairie Honey",
        description: "Raw, unfiltered honey from prairie hives, gathered from clover, alfalfa and wildflower blooms. Smooth and floral with a golden colour.",
        price: 12.49, weight_grams: 500 },
      { name: "Saskatoon Berry Preserves",
        description: "Small-batch preserves cooked with Manitoba saskatoon berries and just enough sugar to let the almond-like fruit shine. Perfect on toast or with cheese.",
        price: 10.99, weight_grams: 250 }
    ],
    flavours: ["Small-Batch", "Prairie", "Heritage", "Northern", "Farmhouse", "Organic"],
    bases: ["Wild Rice", "Wildflower Honey", "Buckwheat Pancake Mix", "Sunflower Seed Butter"],
    blurbs: [
      "is sourced from Manitoba farms and producers and packed in our Winnipeg kitchen.",
      "is a pantry staple that tastes just like it came from a prairie farmhouse kitchen.",
      "is made in small batches so every jar and bag tastes fresh.",
      "is a great way to bring local Manitoba flavour into your everyday cooking."
    ]
  },
  "Sweet Treats" => {
    code: "SWT",
    description: "Fudge, cookies and granola bars baked and made with Manitoba berries, maple and honey.",
    price_range: 4.0..12.0,
    weight_range: 80..350,
    curated: [
      { name: "Maple Walnut Fudge",
        description: "Creamy fudge made with Manitoba maple syrup and toasted walnuts, cut into generous squares. Rich, sweet and a favourite at our market stall.",
        price: 7.99, weight_grams: 200 },
      { name: "Saskatoon Berry Oat Cookies",
        description: "Chewy oatmeal cookies baked with dried saskatoon berries and a hint of cinnamon. Baked fresh every week and packed in a half-dozen box.",
        price: 8.49, weight_grams: 240 },
      { name: "Honey Sunflower Energy Bars",
        description: "Chewy granola bars sweetened with prairie honey and loaded with sunflower seeds and oats. A quick snack that holds up in a backpack.",
        price: 5.99, weight_grams: 150 }
    ],
    flavours: ["Maple", "Sea Salt Caramel", "Dark Chocolate", "Honey Oat", "Sour Cherry", "Cinnamon", "Wild Blueberry", "Saskatoon Berry"],
    bases: ["Fudge", "Cookies", "Granola Bars"],
    blurbs: [
      "is made in small batches with real butter, Manitoba honey and locally sourced berries.",
      "is baked fresh each week and packed to arrive soft and delicious.",
      "makes a sweet finish to a day on the trail or a simple treat for sharing.",
      "is wrapped in recyclable packaging and ready to gift or enjoy right away."
    ]
  },
  "Gift Baskets" => {
    code: "GFT",
    description: "Ready-made gift baskets and boxes full of Bison Bites favourites, packed and shipped by our team.",
    price_range: 35.0..95.0,
    weight_range: 600..2000,
    curated: [
      { name: "The Winnipeg Welcome Basket",
        description: "A welcoming box of peppered bison jerky, wildflower honey, saskatoon berry preserves and maple fudge, wrapped for gifting. A great way to say congratulations or thank you.",
        price: 59.99, weight_grams: 1200 },
      { name: "Weekend Warrior Hiker Box",
        description: "Everything for a weekend on the trail: bison jerky, meat sticks, trail mix, granola clusters and honey energy bars. Packed in a sturdy reusable box.",
        price: 49.99, weight_grams: 900 },
      { name: "Prairie Pantry Sampler Crate",
        description: "A wooden crate of wild rice, buckwheat pancake mix, honey, preserves and sunflower seed butter. A thoughtful housewarming gift for anyone who loves to cook.",
        price: 74.99, weight_grams: 1800 }
    ],
    flavours: ["Prairie Picnic", "Trailhead", "Harvest Table", "Cabin Weekend", "Thank-You", "Housewarming", "Northern Lights"],
    bases: ["Gift Basket", "Gift Box", "Sampler Crate"],
    blurbs: [
      "is hand-packed with a selection of our best-loved jerky, pantry goods and treats.",
      "arrives wrapped and ready to give, with a handwritten card on request.",
      "is a friendly way to share a taste of Manitoba with someone far from home.",
      "is perfect for birthdays, holidays and corporate thank-yous."
    ]
  }
}.freeze

def seed_product(category, code, number, attributes)
  sku = "BB-#{code}-#{format('%03d', number)}"

  product = Product.find_or_create_by!(sku: sku) do |p|
    p.category = category
    p.name = attributes[:name]
    p.description = attributes[:description]
    p.price = attributes[:price]
    p.weight_grams = attributes[:weight_grams]
    p.stock_quantity = Faker::Number.between(from: 0, to: 120)
    p.on_sale = Faker::Boolean.boolean(true_ratio: 0.2)
  end

  # Optional: drop one JPG per category into db/seed_images/ (for example
  # jerky-meat-sticks.jpg) and every product in that category gets that picture.
  image_path = Rails.root.join("db", "seed_images", "#{category.name.parameterize}.jpg")
  if File.exist?(image_path) && !product.image.attached?
    product.image.attach(io: File.open(image_path), filename: "#{category.name.parameterize}.jpg", content_type: "image/jpeg")
  end

  product
end

CATALOGUE.each do |category_name, data|
  category = Category.find_or_create_by!(name: category_name) do |c|
    c.description = data[:description]
  end

  number = 0

  # The hand-written products with real names and descriptions.
  data[:curated].each do |attributes|
    number += 1
    seed_product(category, data[:code], number, attributes)
  end

  # The rest: names and descriptions built from templates, numbers from Faker.
  curated_names = data[:curated].map { |attributes| attributes[:name] }
  combinations = data[:flavours].product(data[:bases]).shuffle(random: Faker::Config.random)

  combinations.each do |flavour, base|
    name = "#{flavour} #{base}"
    next if curated_names.include?(name)
    break if number >= TARGET_PER_CATEGORY

    number += 1
    seed_product(
      category, data[:code], number,
      name: name,
      description: "#{name} #{data[:blurbs].sample(random: Faker::Config.random)}",
      price: Faker::Commerce.price(range: data[:price_range]),
      weight_grams: Faker::Number.between(from: data[:weight_range].min, to: data[:weight_range].max)
    )
  end
end

# ---------------------------------------------------------------------------
# Features 1.7 and 1.8: load products collected by the scraper and the API import.
# Run `bin/rails scrape:books` and `bin/rails import:open_food_facts` first; any
# file that doesn't exist yet is skipped.
# ---------------------------------------------------------------------------
require "json"
require "open-uri"

def import_json_products(filename, sku_prefix)
  path = Rails.root.join("db", "data", filename)
  unless File.exist?(path)
    puts "Skipping #{filename} (run its rake task first)"
    return
  end

  imported = 0
  JSON.parse(File.read(path)).each do |entry|
    category = Category.find_or_create_by!(name: entry["category"]) do |c|
      c.description = entry["category_description"] || "Products from #{entry['category']}."
    end

    product = Product.find_or_initialize_by(sku: "#{sku_prefix}-#{entry['ref']}")
    next if product.persisted?

    product.assign_attributes(
      category: category,
      name: entry["name"],
      description: entry["description"],
      price: entry["price"].to_f.positive? ? entry["price"] : Faker::Commerce.price(range: 5.0..15.0),
      weight_grams: entry["weight_grams"] || Faker::Number.between(from: 100, to: 400),
      stock_quantity: entry["stock_quantity"] || Faker::Number.between(from: 0, to: 120),
      on_sale: Faker::Boolean.boolean(true_ratio: 0.2)
    )

    unless product.save
      puts "Skipped #{entry['name']}: #{product.errors.full_messages.to_sentence}"
      next
    end
    imported += 1

    next if entry["image_url"].to_s.empty?

    begin
      product.image.attach(io: URI.open(entry["image_url"]), filename: "#{product.sku}.jpg")
    rescue StandardError => e
      puts "No image for #{entry['name']} (#{e.class})"
    end
  end
  puts "Imported #{imported} products from #{filename}"
end

import_json_products("scraped_books.json", "BK")
import_json_products("open_food_facts.json", "OFF")

# ---------------------------------------------------------------------------
# Give every product its tags (only products that have none yet).
# ---------------------------------------------------------------------------
CATEGORY_TAGS = {
  "Jerky & Meat Sticks" => [ "High Protein", "Trail Ready", "Savoury" ],
  "Trail Mixes" => [ "Trail Ready", "Locally Sourced" ],
  "Pantry Staples" => [ "Locally Sourced" ],
  "Sweet Treats" => [ "Sweet", "Locally Sourced" ],
  "Gift Baskets" => [ "Gift Idea", "Locally Sourced" ],
  "Cookbooks & Reading" => [ "Gift Idea" ]
}.freeze

Product.includes(:category, :tags).find_each do |product|
  next if product.tags.any?

  names = CATEGORY_TAGS.fetch(product.category.name, [])
  product.tags = Tag.where(name: names) if names.any?
end

puts "Seeded #{AdminUser.count} admin user(s), #{Province.count} provinces, #{Tag.count} tags, #{Page.count} pages, " \
     "#{Category.count} categories and #{Product.count} products."
