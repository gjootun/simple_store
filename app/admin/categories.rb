# Admin screen for managing product categories (Jerky, Pantry, etc.).
ActiveAdmin.register Category do
  # Only these fields can be saved from the form.
  permit_params :name, :description

  # The table shown on the Categories list page.
  index do
    selectable_column # checkboxes for choosing several rows at once
    id_column
    column :name
    column("Products") { |category| category.products.count } # how many products are in this category
    column :updated_at
    actions # View / Edit / Delete links
  end

  # The search filters shown in the sidebar of the list page.
  filter :name
  filter :created_at

  # The page shown when you click View on one category.
  show do
    attributes_table do
      row :name
      row :description
      row :created_at
      row :updated_at
    end

    # A list of every product in this category, sorted by name.
    panel "Products in this category" do
      table_for category.products.order(:name) do
        column(:name) { |product| link_to product.name, admin_product_path(product) } # click to open the product
        column :sku
        column :price
        column :stock_quantity
      end
    end
  end

  # The form used for New and Edit.
  form do |f|
    f.semantic_errors # shows any validation errors at the top
    f.inputs do
      f.input :name
      f.input :description
    end
    f.actions # Submit and Cancel buttons
  end
end
