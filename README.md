# Bison Bites Jerky & Pantry

An e-commerce store for **Bison Bites Jerky & Pantry**, a Manitoba-sourced snack and pantry shop. Built with Ruby on Rails for the RRC Polytech Full Stack Web Development course (WEBD-3011).

- **Live site:** _add your deployed URL here_
- **Repository:** _add your GitHub URL here_

## What it does

**For customers**
- Browse all products or by category, with filters (on sale, new, recently updated) and pagination
- Keyword search within a category
- Product pages with images, tags and breadcrumbs
- Shopping cart stored in the session (add, change quantity, remove)
- Sign up and log in, with a saved address and province
- Checkout with GST/PST/HST calculated by province, an invoice, and payment through Stripe Checkout (test mode)
- Order history

**For the store owner (`/admin`)**
- Admin login
- Create, edit and delete products, with image upload, category and tags
- Edit the About and Contact pages from a web form
- Manage categories, provinces and tax rates, customers and orders
- Mark orders as shipped

## Built with

Ruby on Rails 8, PostgreSQL, ActiveAdmin, Devise, Kaminari, Active Storage (libvips image variants, S3 in production), Bootstrap 5, SCSS (dartsass-rails), Stripe, Nokogiri, Cypress, Docker, GitHub Actions, Rubocop.

## Running it locally

You need Ruby 3.3 or newer (on Windows, RubyInstaller **with Devkit**), PostgreSQL, and libvips.

```
bundle install
```

Tell Rails how to reach PostgreSQL (PowerShell shown; use `export` on Mac/Linux):

```
$env:DB_USERNAME = "postgres"
$env:DB_PASSWORD = "your postgres password"
$env:DB_HOST = "127.0.0.1"
```

Create the database, load the data and start the server:

```
ruby bin/rails db:create db:migrate
ruby bin/rails dartsass:build
ruby bin/rails db:seed
ruby bin/rails server
```

- Store: http://localhost:3000
- Admin: http://localhost:3000/admin, signed in with `admin@example.com` and `password` (set `ADMIN_PASSWORD` before seeding to choose another)

To test payments, set `STRIPE_SECRET_KEY` to your Stripe **test** secret key. Test card: `4242 4242 4242 4242`, any future date, any CVC.

On Windows, libvips is also needed for image resizing. Extract the libvips Windows build and point `VIPS_BIN` at its `bin` folder, or edit `config/initializers/vips_windows.rb`.

## Seed data

`db/seeds.rb` creates the admin user, the 13 provinces and territories with their sales-tax rates, the About and Contact pages, tags, and products from three sources:

1. **Hand-written products:** 110 products across 5 categories, with real names and descriptions (Faker adds variety).
2. **Web scraper:** `lib/book_scraper.rb` (Nokogiri) scrapes books from books.toscrape.com into the "Cookbooks & Reading" category.
3. **API:** `lib/open_food_facts_importer.rb` imports real food products from the Open Food Facts API.

```
ruby bin/rails scrape:books
ruby bin/rails import:open_food_facts
ruby bin/rails db:seed
```

The collected data is saved in `db/data/` and loaded by the seed.

## Data model

- `categories` have many `products`
- `products` and `tags` are many-to-many through `product_tags`
- `users` (customers) belong to a `province` and have many `orders`
- `orders` belong to a `user` and a `province`, and have many `order_items`
- `order_items` belong to a `product`
- `pages` hold the editable About and Contact content
- `provinces` hold GST, PST and HST rates

Prices and tax rates are copied onto each order (`order_items.unit_price`, and the rates and amounts on `orders`), so changing a price or a tax rate later never alters past orders.

## Tests and code quality

```
ruby bin/rails test                  # model and tax-calculator tests
npm install && npx cypress run       # browser tests (app running and seeded)
ruby bin/rubocop                     # style check
```

Cypress covers sign-up and login, search, the cart, and checkout through the invoice (happy and unhappy paths). A GitHub Actions workflow in `.github/workflows/ci.yml` runs the checks on each push.

## Docker

```
docker compose up --build
docker compose exec web bin/rails db:seed
```

## Deployment

Production settings are read from environment variables: `RAILS_MASTER_KEY`, `DATABASE_URL`, `STRIPE_SECRET_KEY`, the `AWS_*` variables and `AWS_S3_BUCKET` (image uploads go to S3 in production).

## Notes

- Sign-in uses the **email address** and password for both customers and the admin.
- Tax rates are the 2026 combined rates for each province and territory.
- Product images for the hand-written products are uploaded through the admin; the scraped and API products download their pictures during seeding.