class Product < ApplicationRecord
  RECENT_WINDOW = 3.days
  FILTERS = %w[on_sale new recently_updated].freeze

  belongs_to :category
  has_many :product_tags, dependent: :destroy
  has_many :tags, through: :product_tags
  has_many :order_items, dependent: :restrict_with_error # keeps order history intact

  # Feature 4.2.4: Active Storage makes a small and a large version of every upload.
  has_one_attached :image do |attachable|
    attachable.variant :thumb, resize_to_fill: [ 400, 300 ]
    attachable.variant :large, resize_to_limit: [ 1000, 1000 ]
  end

  attribute :stock_quantity, :integer, default: 0
  attribute :on_sale, :boolean, default: false

  validates :name, presence: true
  validates :description, presence: true, length: { minimum: 20 }
  validates :sku, presence: true, uniqueness: true
  validates :price, numericality: { greater_than: 0 }
  validates :stock_quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :weight_grams, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :on_sale, inclusion: { in: [ true, false ] }

  # Feature 2.4: filters
  scope :on_sale_only, -> { where(on_sale: true) }
  scope :newly_added, -> { where(created_at: RECENT_WINDOW.ago..) }
  scope :recently_updated, -> { where(updated_at: RECENT_WINDOW.ago..) }

  def self.filtered_by(filter)
    case filter
    when "on_sale" then on_sale_only
    when "new" then newly_added
    when "recently_updated" then recently_updated
    else all
    end
  end

  # Feature 2.6: the keyword must appear in the title or the description.
  def self.search_by_keyword(keyword)
    return all if keyword.blank?

    pattern = "%#{sanitize_sql_like(keyword.strip.downcase)}%"
    where("LOWER(products.name) LIKE :q OR LOWER(products.description) LIKE :q", q: pattern)
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[id name description sku price stock_quantity weight_grams on_sale
       category_id created_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[category tags image_attachment image_blob]
  end
end
