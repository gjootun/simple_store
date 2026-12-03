# Feature 3.3.1: card payments with Stripe (sandbox / test mode).
#
# We create a Stripe Checkout Session for an order and send the customer to Stripe's
# hosted payment page. Stripe sends them back to us, and we ask Stripe whether the
# payment really went through before marking the order as paid.
module StripeCheckout
  CURRENCY = "cad".freeze

  def self.create_session(order:, success_url:, cancel_url:)
    Stripe::Checkout::Session.create(
      mode: "payment",
      customer: stripe_customer_id_for(order.user),
      client_reference_id: order.id.to_s,
      line_items: line_items_for(order),
      success_url: success_url,
      cancel_url: cancel_url
    )
  end

  def self.retrieve_session(session_id)
    Stripe::Checkout::Session.retrieve(session_id)
  end

  # Remember the customer's Stripe id so their payments are linked to their account.
  def self.stripe_customer_id_for(user)
    return user.stripe_customer_id if user.stripe_customer_id.present?

    customer = Stripe::Customer.create(email: user.email, name: user.username)
    user.update_column(:stripe_customer_id, customer.id)
    customer.id
  end

  def self.line_items_for(order)
    items = order.order_items.includes(:product).map do |item|
      price_line(item.product.name, item.unit_price, item.quantity)
    end
    items << price_line("Taxes (GST/PST/HST)", order.total_tax, 1) if order.total_tax.positive?
    items
  end

  def self.price_line(name, amount, quantity)
    {
      quantity: quantity,
      price_data: {
        currency: CURRENCY,
        unit_amount: (amount * 100).round.to_i,
        product_data: { name: name }
      }
    }
  end
end
