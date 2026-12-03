require "test_helper"

# Feature 3.1.1 and 3.1.2: the session-based cart.
class CartTest < ActiveSupport::TestCase
  setup do
    @session = {}
    @cart = Cart.new(@session)
  end

  test "a new cart is empty" do
    assert_predicate @cart, :empty?
    assert_equal 0, @cart.item_count
  end

  test "adding the same product twice adds the quantities" do
    @cart.add(5, 2)
    @cart.add(5, 1)

    assert_equal 3, @cart.item_count
    assert_equal({ "5" => 3 }, @session[Cart::SESSION_KEY])
  end

  test "different products are kept separately" do
    @cart.add(1)
    @cart.add(2, 4)

    assert_equal 5, @cart.item_count
  end

  test "updating the quantity changes it without removing the item" do
    @cart.add(1, 2)
    @cart.update(1, 7)
    @cart.update(1, 0) # zero is not a way to remove: the minimum is 1

    assert_equal 1, @cart.item_count
    refute_predicate @cart, :empty?
  end

  test "quantity is capped" do
    @cart.add(1, 500)

    assert_equal Cart::MAX_QUANTITY, @cart.item_count
  end

  test "updating a product that is not in the cart does nothing" do
    @cart.update(99, 3)

    assert_predicate @cart, :empty?
  end

  test "removing deletes only that product" do
    @cart.add(1)
    @cart.add(2)
    @cart.remove(1)

    assert_equal({ "2" => 1 }, @session[Cart::SESSION_KEY])
  end

  test "clearing empties the cart" do
    @cart.add(1)
    @cart.clear

    assert_predicate @cart, :empty?
  end
end
