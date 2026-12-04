class Category < ApplicationRecord
  # A category can't be deleted while products still belong to it.
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true

  validates :description, length: { maximum: 1000 }, allow_blank: true

  # Ransack (used by ActiveAdmin's filters/search) requires an allow-list.
  def self.ransackable_attributes(_auth_object = nil)
    %w[id name description created_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[products]
  end
end
