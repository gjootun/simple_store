# One row per province or territory, holding its current tax rates (feature 3.2.3).
# Orders copy these rates when they are placed, so editing a rate here never
# changes an old order (feature 3.3.2).
class Province < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :orders, dependent: :restrict_with_error

  attribute :gst_rate, :decimal, default: 0
  attribute :pst_rate, :decimal, default: 0
  attribute :hst_rate, :decimal, default: 0

  validates :name, presence: true, uniqueness: true
  validates :abbreviation, presence: true, uniqueness: true, length: { is: 2 }
  validates :gst_rate, :pst_rate, :hst_rate,
            numericality: { greater_than_or_equal_to: 0, less_than: 1 }

  def self.ransackable_attributes(_auth_object = nil)
    %w[id name abbreviation gst_rate pst_rate hst_rate created_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[users orders]
  end
end
