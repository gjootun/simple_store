class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  SENSITIVE_COLUMNS = %w[encrypted_password reset_password_token reset_password_sent_at remember_created_at].freeze

  # ActiveAdmin's search filters (Ransack) only work on fields listed here.
  def self.ransackable_attributes(_auth_object = nil)
    column_names - SENSITIVE_COLUMNS
  end

  def self.ransackable_associations(_auth_object = nil)
    reflect_on_all_associations.map { |association| association.name.to_s }
  end
end
