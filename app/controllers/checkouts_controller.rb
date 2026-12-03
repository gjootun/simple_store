# Feature 3.1.3: checkout.
#   1. The customer confirms their address and province.
#   2. We save the order (and its items) against their account and show an invoice
#      with taxes worked out from the province.
#   3. They pay on the invoice page (see OrdersController#pay).
class CheckoutsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_items

  def new
    @order_form = default_address
    load_summary(@order_form[:province])
  end

  def create
    @order_form = address_params.to_h.symbolize_keys
    province = Province.find_by(id: @order_form[:province_id])

    order = Order.build_from_cart(
      user: current_user,
      cart: current_cart,
      attributes: {
        province: province,
        shipping_address: @order_form[:shipping_address],
        shipping_city: @order_form[:shipping_city],
        shipping_postal_code: @order_form[:shipping_postal_code]
      }
    )

    if order.save
      save_address_on_account(order) if params[:save_address] == "1"
      current_cart.clear
      redirect_to order_path(order), notice: "Your order is saved. Review the invoice below and pay to finish."
    else
      @errors = order.errors.full_messages
      @errors << "Province must be selected" if province.nil?
      @order_form[:province] = province
      load_summary(province)
      render :new, status: :unprocessable_entity
    end
  end

  private

  def require_items
    redirect_to cart_path, alert: "Your cart is empty." if current_cart.empty?
  end

  def address_params
    params.require(:order).permit(:shipping_address, :shipping_city, :shipping_postal_code, :province_id)
  end

  # Start from the address saved on the account, if there is one.
  def default_address
    {
      shipping_address: current_user.street_address,
      shipping_city: current_user.city,
      shipping_postal_code: current_user.postal_code,
      province_id: current_user.province_id,
      province: current_user.province
    }
  end

  def load_summary(province)
    @provinces = Province.order(:name)
    @line_items = current_cart.line_items
    @subtotal = @line_items.sum(&:total)
    @taxes = TaxCalculator.new(@subtotal, province).call if province
  end

  def save_address_on_account(order)
    current_user.update(
      street_address: order.shipping_address,
      city: order.shipping_city,
      postal_code: order.shipping_postal_code,
      province: order.province
    )
  end
end
