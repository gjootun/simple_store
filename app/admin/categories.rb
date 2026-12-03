ActiveAdmin.register Category do
  permit_params :name, :description

  index do
    selectable_column
    id_column
    column :name
    column("Products") { |category| category.products.count }
    column :updated_at
    actions
  end

  filter :name
  filter :created_at

  show do
    attributes_table do
      row :name
      row :description
      row :created_at
      row :updated_at
    end

    panel "Products in this category" do
      table_for category.products.order(:name) do
        column(:name) { |product| link_to product.name, admin_product_path(product) }
        column :sku
        column :price
        column :stock_quantity
      end
    end
  end

  form do |f|
    f.semantic_errors
    f.inputs do
      f.input :name
      f.input :description
    end
    f.actions
  end
end
