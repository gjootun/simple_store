# The shopping cart, saved in the session (feature 3.1.1).
# The session holds { "product_id" => quantity }, nothing else.
class Cart
  SESSION_KEY = "cart".freeze
  MAX_QUANTITY = 99

  LineItem = Struct.new(:product, :quantity) do
    def total
      product.price * quantity
    end
  end

  def initialize(session)
    @session = session
    @session[SESSION_KEY] ||= {}
  end

  def add(product_id, quantity = 1)
    key = product_id.to_s
    items[key] = clamp(items.fetch(key, 0) + quantity.to_i)
  end

  # Feature 3.1.2: change the quantity on its own. This never removes an item.
  def update(product_id, quantity)
    key = product_id.to_s
    items[key] = clamp(quantity.to_i) if items.key?(key)
  end

  # Feature 3.1.2: removing is a separate action from editing the quantity.
  def remove(product_id)
    items.delete(product_id.to_s)
  end

  def clear
    @session[SESSION_KEY] = {}
  end

  def empty?
    items.empty?
  end

  def item_count
    items.values.sum
  end

  def line_items
    products = Product.includes(image_attachment: :blob).where(id: items.keys).index_by { |p| p.id.to_s }
    # Drop anything that was deleted from the store since it was added.
    items.keys.select { |id| products.key?(id) }.map { |id| LineItem.new(products[id], items[id]) }
  end

  def subtotal
    line_items.sum(&:total)
  end

  private

  def items
    @session[SESSION_KEY]
  end

  def clamp(quantity)
    quantity.clamp(1, MAX_QUANTITY)
  end
end
