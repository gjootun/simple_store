class ProductsController < ApplicationController
  PER_PAGE = 12

  # Feature 2.1: the front page lists every product.
  # Features 2.4, 2.5, 2.6: filter, paginate and search by keyword and category.
  def index
    @filter = params[:filter] if Product::FILTERS.include?(params[:filter])
    @keyword = params[:keyword].to_s.strip
    @selected_category = Category.find_by(id: params[:category_id])

    products = Product.includes(:category, image_attachment: :blob)
    products = products.where(category: @selected_category) if @selected_category
    products = products.search_by_keyword(@keyword)
    products = products.filtered_by(@filter)

    @products = products.order(:name).page(params[:page]).per(PER_PAGE)
  end

  # Feature 2.3: a page for one product.
  def show
    @product = Product.includes(:category, :tags).find(params[:id])
  end
end
