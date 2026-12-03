# Tasks that collect seed data into db/data/*.json. db/seeds.rb then loads those files.
#
#   bin/rails scrape:books                 (feature 1.7: scraped from a 3rd party website)
#   bin/rails import:open_food_facts       (feature 1.8: pulled from an API)
#   bin/rails db:seed                      (loads everything into the database)
require "fileutils"
require "json"

def write_seed_json(filename, entries)
  FileUtils.mkdir_p(Rails.root.join("db", "data"))
  path = Rails.root.join("db", "data", filename)
  File.write(path, JSON.pretty_generate(entries))
  puts "Saved #{entries.size} products to #{path}"
end

namespace :scrape do
  desc "Feature 1.7: scrape books from books.toscrape.com into db/data/scraped_books.json"
  task books: :environment do
    require Rails.root.join("lib", "book_scraper").to_s
    write_seed_json("scraped_books.json", BookScraper.scrape)
  end
end

namespace :import do
  desc "Feature 1.8: import products from the Open Food Facts API into db/data/open_food_facts.json"
  task open_food_facts: :environment do
    require Rails.root.join("lib", "open_food_facts_importer").to_s
    write_seed_json("open_food_facts.json", OpenFoodFactsImporter.import)
  end
end
