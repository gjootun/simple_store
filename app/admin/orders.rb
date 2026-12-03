# admin view of orders and change an order's status
ActiveAdmin.register Order do
  # The only field an admin can change is the order's status.
  permit_params :status

  # Admins can look at orders and edit the status, but not create or delete them.
  actions :index, :show, :edit, :update

  # Load the customer, province and products together with each order,
  # so the list page doesn't run a separate query for every row.
  includes :user, :province, order_items: :product

  # The tabs above the list: All, Pending, Paid, Shipped.
  scope :all, default: true
  scope :pending
  scope :paid
  scope :shipped

  # The search filters shown in the sidebar of the list page.
  filter :status, as: :select, collection: -> { Order.statuses.keys }
  filter :user
  filter :placed_at

  # The table shown on the Orders list page.
  index do
    selectable_column # checkboxes for choosing several orders at once
    id_column
    column :placed_at
    column("Customer") { |order| link_to order.user.username, admin_user_path(order.user) }
    # One line per product, for example "2 x Beef Jerky".
    column("Products ordered") do |order|
      safe_join(order.order_items.map { |item| "#{item.quantity} x #{item.product.name}" }, tag.br)
    end
    column("Taxes") { |order| number_to_currency(order.total_tax) }
    column("Grand total") { |order| number_to_currency(order.total) }
    column("Status") { |order| status_tag(order.status) } # coloured label
    actions # View / Edit links
  end

  # The page shown when you click View on one order.
  show do
    attributes_table do
      row :id
      row("Customer") { |order| link_to order.user.username, admin_user_path(order.user) }
      row("Status") { |order| status_tag(order.status) }
      row :placed_at
      row("Delivery address") do |order|
        "#{order.shipping_address}, #{order.shipping_city}, #{order.province.abbreviation} #{order.shipping_postal_code}"
      end
      row :stripe_customer_id # Stripe's ID for the customer
      row :stripe_payment_id  # Stripe's ID for the payment
    end

    # The products in this order, with the price paid at the time of purchase.
    panel "Products ordered" do
      table_for order.order_items do
        column("Product") { |item| item.product.name }
        column("Price paid") { |item| number_to_currency(item.unit_price) }
        column("Quantity") { |item| item.quantity }
        column("Line total") { |item| number_to_currency(item.line_total) }
      end
    end

    # The taxes saved on the order, so old orders keep the rates from the day they were placed.
    panel "Totals (as charged on the day)" do
      attributes_table_for order do
        row("Subtotal") { |o| number_to_currency(o.subtotal) }
        row("GST") { |o| "#{number_to_currency(o.gst_amount)} (#{(o.gst_rate.to_d * 100).to_s('F')}%)" }
        row("PST") { |o| "#{number_to_currency(o.pst_amount)} (#{(o.pst_rate.to_d * 100).to_s('F')}%)" }
        row("HST") { |o| "#{number_to_currency(o.hst_amount)} (#{(o.hst_rate.to_d * 100).to_s('F')}%)" }
        row("Grand total") { |o| number_to_currency(o.total) }
      end
    end
  end

  # The Edit form: just a dropdown for the order's status.
  form do |f|
    f.semantic_errors # shows any validation errors at the top
    f.inputs "Order status" do
      f.input :status, as: :select, collection: Order.statuses.keys, include_blank: false
    end
    f.actions # Submit and Cancel buttons
  end

  # One-click "shipped" button on the order page.
  # Only a paid order can be shipped; anything else shows an error message.
  member_action :ship, method: :put do
    if resource.paid?
      resource.shipped!
      redirect_to resource_path, notice: "Order marked as shipped."
    else
      redirect_to resource_path, alert: "Only paid orders can be shipped."
    end
  end

  # Shows the "Mark as shipped" button, but only on paid orders.
  action_item :ship, only: :show, if: -> { resource.paid? } do
    button_to "Mark as shipped", ship_admin_order_path(resource), method: :put
  end

  # Mark many paid orders as shipped at once from the index page.
  batch_action :mark_shipped do |ids|
    Order.paid.where(id: ids).find_each(&:shipped!)
    redirect_to collection_path, notice: "Paid orders marked as shipped."
  end
end
