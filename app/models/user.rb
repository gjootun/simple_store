# A customer account (feature 3.1.4). Devise stores the password hashed and salted
# with bcrypt. The address and province are saved on the account (feature 3.1.5).
class User < ApplicationRecord
  CANADIAN_POSTAL_CODE = /\A[A-Za-z]\d[A-Za-z][ -]?\d[A-Za-z]\d\z/

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  belongs_to :province, optional: true
  has_many :orders, dependent: :restrict_with_error

  validates :username, presence: true, length: { in: 3..30 },
                       uniqueness: { case_sensitive: false }
  validates :postal_code, format: { with: CANADIAN_POSTAL_CODE, message: "must look like R3C 0A1" },
                          allow_blank: true
  validates :street_address, :city, length: { maximum: 100 }, allow_blank: true

  def address_saved?
    street_address.present? && city.present? && postal_code.present? && province.present?
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[id email username street_address city postal_code province_id created_at updated_at]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[orders province]
  end
end
