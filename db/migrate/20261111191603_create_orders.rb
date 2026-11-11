class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.references :province, null: false, foreign_key: true
      t.string :status
      t.string :shipping_address
      t.string :shipping_city
      t.string :shipping_postal_code
      t.decimal :subtotal, precision: 10, scale: 2
      t.decimal :gst_rate, precision: 6, scale: 5
      t.decimal :pst_rate, precision: 6, scale: 5
      t.decimal :hst_rate, precision: 6, scale: 5
      t.decimal :gst_amount, precision: 10, scale: 2
      t.decimal :pst_amount, precision: 10, scale: 2
      t.decimal :hst_amount, precision: 10, scale: 2
      t.decimal :total, precision: 10, scale: 2
      t.string :stripe_customer_id
      t.string :stripe_payment_id
      t.datetime :placed_at

      t.timestamps
    end
  end
end
