# Feature 3.2.1: a customer's past orders.
# Feature 3.3.1: paying for an order with Stripe.
class OrdersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_order, only: %i[show pay payment_success]

  def index
    @orders = current_user.orders
                          .includes(:province, order_items: :product)
                          .order(placed_at: :desc)
  end

  def show; end

  # Send the customer to Stripe's hosted payment page.
  def pay
    return redirect_to(order_path(@order), alert: "This order has already been paid.") unless @order.pending?

    checkout = StripeCheckout.create_session(
      order: @order,
      success_url: "#{payment_success_order_url(@order)}?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: order_url(@order)
    )
    redirect_to checkout.url, allow_other_host: true, status: :see_other
  rescue Stripe::StripeError => e
    redirect_to order_path(@order), alert: "We could not start the payment: #{e.message}"
  end

  # Stripe sends the customer back here. We ask Stripe directly whether the payment
  # went through instead of trusting the URL.
  def payment_success
    session = StripeCheckout.retrieve_session(params[:session_id].to_s)

    if session.payment_status == "paid" && session.client_reference_id == @order.id.to_s
      @order.mark_paid!(payment_id: session.payment_intent, customer_id: session.customer) if @order.pending?
      redirect_to order_path(@order), notice: "Payment received. Thank you!"
    else
      redirect_to order_path(@order), alert: "Your payment has not been confirmed yet."
    end
  rescue Stripe::StripeError => e
    redirect_to order_path(@order), alert: "We could not confirm the payment: #{e.message}"
  end

  private

  # Customers can only ever open their own orders.
  def set_order
    @order = current_user.orders.includes(order_items: :product).find(params[:id])
  end
end
