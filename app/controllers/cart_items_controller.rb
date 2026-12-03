class CartItemsController < ApplicationController
  # Feature 3.1.1: add a product to the cart.
  def create
    product = Product.find(params[:product_id])
    current_cart.add(product.id, params.fetch(:quantity, 1))
    # Feature 4.2.3: a custom flash key, shown by the shared flash partial.
    flash[:cart_message] = "#{product.name} was added to your cart."
    redirect_back fallback_location: cart_path
  end

  # Feature 3.1.2: edit the quantity (the id is the product id).
  def update
    current_cart.update(params[:id], params[:quantity])
    redirect_to cart_path, notice: "Quantity updated."
  end

  # Feature 3.1.2: remove an item, independent of the quantity.
  def destroy
    current_cart.remove(params[:id])
    redirect_to cart_path, notice: "Item removed from your cart."
  end
end
