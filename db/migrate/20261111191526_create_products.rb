class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :category, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.string :sku
      t.decimal :price, precision: 8, scale: 2
      t.integer :stock_quantity
      t.integer :weight_grams
      t.boolean :on_sale

      t.timestamps
    end
    add_index :products, :sku, unique: true
  end
end
