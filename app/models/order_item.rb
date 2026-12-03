# One line of an order. unit_price is the price at the moment of purchase.
class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price, numericality: { greater_than: 0 }

  def line_total
    unit_price * quantity
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[id order_id product_id quantity unit_price created_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[order product]
  end
end
