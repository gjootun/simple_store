# Editable content pages (About, Contact). Edited through ActiveAdmin,
# shown to visitors by PagesController#show.
class Page < ApplicationRecord
  validates :title, presence: true
  validates :content, presence: true
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9-]+\z/, message: "can only contain lowercase letters, numbers and dashes" }

  def self.ransackable_attributes(_auth_object = nil)
    %w[id title slug content created_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    []
  end
end
