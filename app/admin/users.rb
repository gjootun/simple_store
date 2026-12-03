# Feature 3.2.1 (admin): every customer who has placed orders, with their orders listed
# right on the page: products, taxes and grand total, no hunting through other pages.
ActiveAdmin.register User do
  menu label: "Customers"
  actions :index, :show

  includes :province, orders: { order_items: :product }

  scope :all, default: true
  scope("With orders") { |users| users.joins(:orders).distinct }

  filter :username
  filter :email
  filter :province

  index do
    id_column
    column :username
    column :email
    column :province
    column("Orders") { |user| user.orders.size }
    column("Total spent") { |user| number_to_currency(user.orders.sum(&:total)) }
    actions
  end

  show do
    attributes_table do
      row :username
      row :email
      row("Address") { |user| [ user.street_address, user.city, user.province&.abbreviation, user.postal_code ].compact_blank.join(", ") }
      row :created_at
    end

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
