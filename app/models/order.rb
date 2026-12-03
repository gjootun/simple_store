# One purchase by one customer.
#
# Feature 3.3.2: an order stores its own copy of everything that could change later
# (the tax rates, the tax amounts, the subtotal and the total), and each order item
# stores the price paid. So editing a product price or a province tax rate never
# changes an existing order, and an audit can rebuild any past invoice.
class Order < ApplicationRecord
  belongs_to :user
  belongs_to :province
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  # pending -> paid (when Stripe confirms the payment) -> shipped (set by an admin)
  enum :status, { pending: "pending", paid: "paid", shipped: "shipped" }, default: :pending

  validates :shipping_address, :shipping_city, presence: true
  validates :shipping_postal_code, format: { with: User::CANADIAN_POSTAL_CODE, message: "must look like R3C 0A1" }
  validates :order_items, presence: { message: "can't be empty" }
  validates :subtotal, :total, numericality: { greater_than: 0 }, on: :create

  # Totals are worked out once, when the order is created, and never again.
  before_validation :calculate_totals, on: :create

  def self.build_from_cart(user:, cart:, attributes:)
    order = new(attributes.merge(user: user))
    cart.line_items.each do |line|
      order.order_items.build(product: line.product, quantity: line.quantity,
                              unit_price: line.product.price)
    end
    order
  end

  def total_tax
    gst_amount.to_d + pst_amount.to_d + hst_amount.to_d
  end

  def display_name
    "Order ##{id}"
  end

  def mark_paid!(payment_id:, customer_id:)
    update!(status: :paid, stripe_payment_id: payment_id, stripe_customer_id: customer_id)
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[id user_id province_id status subtotal total placed_at created_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[user province order_items products]
  end

  private

  def calculate_totals
    return if province.nil?

    self.subtotal = order_items.to_a.sum(&:line_total)
    self.gst_rate = province.gst_rate
    self.pst_rate = province.pst_rate
    self.hst_rate = province.hst_rate

    taxes = TaxCalculator.new(subtotal, province).call
    self.gst_amount = taxes.gst
    self.pst_amount = taxes.pst
    self.hst_amount = taxes.hst
    self.total = subtotal + taxes.total_tax
    self.placed_at ||= Time.current
  end
end
