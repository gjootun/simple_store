# Admin screen for looking at customers and their orders
# Customers are the User model, not the admins.
ActiveAdmin.register User do
  # Shown as "Customers" in the top menu.
  menu label: "Customers"

  # Admins can only look at customers, not create, edit or delete them.
  actions :index, :show

  # Load each customer's province, orders and ordered products together, so the pages don't run a separate query for every row.
  includes :province, orders: { order_items: :product }

  # The tabs above the list: All customers, or only those who have ordered.
  scope :all, default: true
  scope("With orders") { |users| users.joins(:orders).distinct }

  # The search filters shown in the sidebar of the list page.
  filter :username
  filter :email
  filter :province

  # The table shown on the Customers list page.
  index do
    id_column
    column :username
    column :email
    column :province
    column("Orders") { |user| user.orders.size } # number of orders placed
    column("Total spent") { |user| number_to_currency(user.orders.sum(&:total)) }
    actions # View link
  end

  # The page shown when you click View on one customer.
  show do
    attributes_table do
      row :username
      row :email
      # Joins the address parts into one line, skipping any that are empty.
      row("Address") { |user| [ user.street_address, user.city, user.province&.abbreviation, user.postal_code ].compact_blank.join(", ") }
      row :created_at
    end

    # One panel per order, newest first, showing the products, taxes and total.
    user.orders.sort_by(&:placed_at).reverse_each do |order|
      panel "#{link_to(order.display_name, admin_order_path(order))} - #{order.status.capitalize} - #{l(order.placed_at, format: :short)}".html_safe do
        table_for order.order_items do
          column("Product") { |item| item.product.name }
          column("Price paid") { |item| number_to_currency(item.unit_price) }
          column("Quantity") { |item| item.quantity }
          column("Line total") { |item| number_to_currency(item.line_total) }
        end
        para "Subtotal #{number_to_currency(order.subtotal)}, taxes #{number_to_currency(order.total_tax)}, " \
             "grand total #{number_to_currency(order.total)}"
      end
    end
  end
end
