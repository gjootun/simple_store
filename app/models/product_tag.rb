# Join model between products and tags. Admins never edit it directly:
# they tick tags on the product form and Rails maintains these rows.
class ProductTag < ApplicationRecord
  belongs_to :product
  belongs_to :tag
end
