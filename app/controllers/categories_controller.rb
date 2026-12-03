class CategoriesController < ApplicationController
  # Feature 2.2: browse the products that belong to one category.
  def show
    @category = Category.find(params[:id])
    @filter = params[:filter] if Product::FILTERS.include?(params[:filter])
    @products = @category.products
                         .includes(image_attachment: :blob)
                         .filtered_by(@filter)
                         .order(:name)
                         .page(params[:page]).per(ProductsController::PER_PAGE)
  end
end
