# Features 3.2.1 (admin view of orders) and 3.2.2 (change an order's status).
ActiveAdmin.register Order do
  permit_params :status
  actions :index, :show, :edit, :update

  includes :user, :province, order_items: :product

  scope :all, default: true
  scope :pending
  scope :paid
  scope :shipped

  filter :status, as: :select, collection: -> { Order.statuses.keys }
  filter :user
  filter :placed_at

  index do
    selectable_column
    id_column
    column :placed_at
    column("Customer") { |order| link_to order.user.username, admin_user_path(order.user) }
    column("Products ordered") do |order|
      safe_join(order.order_items.map { |item| "#{item.quantity} x #{item.product.name}" }, tag.br)
    end
    column("Taxes") { |order| number_to_currency(order.total_tax) }
    column("Grand total") { |order| number_to_currency(order.total) }
    column("Status") { |order| status_tag(order.status) }
    actions
  end

  show do
    attributes_table do
      row :id
      row("Customer") { |order| link_to order.user.username, admin_user_path(order.user) }
      row("Status") { |order| status_tag(order.status) }
      row :placed_at
      row("Delivery address") do |order|
        "#{order.shipping_address}, #{order.shipping_city}, #{order.province.abbreviation} #{order.shipping_postal_code}"
      end
      row :stripe_customer_id
      row :stripe_payment_id
    end

    panel "Products ordered" do
      table_for order.order_items do
        column("Product") { |item| item.product.name }
        column("Price paid") { |item| number_to_currency(item.unit_price) }
        column("Quantity") { |item| item.quantity }
        column("Line total") { |item| number_to_currency(item.line_total) }
      end
    end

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

  form do |f|
    f.semantic_errors
    f.inputs "Order status" do
      f.input :status, as: :select, collection: Order.statuses.keys, include_blank: false
    end
    f.actions
  end

  # One-click "shipped" button on the order page.
  member_action :ship, method: :put do
    if resource.paid?
      resource.shipped!
      redirect_to resource_path, notice: "Order marked as shipped."
    else
      redirect_to resource_path, alert: "Only paid orders can be shipped."
    end
  end

  action_item :ship, only: :show, if: -> { resource.paid? } do
    button_to "Mark as shipped", ship_admin_order_path(resource), method: :put
  end

  # Mark many paid orders as shipped at once from the index page.
  batch_action :mark_shipped do |ids|
    Order.paid.where(id: ids).find_each(&:shipped!)
    redirect_to collection_path, notice: "Paid orders marked as shipped."
  end
end
