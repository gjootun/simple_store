class CartsController < ApplicationController
  def show
    @line_items = current_cart.line_items
    @subtotal = @line_items.sum(&:total)
  end
end
