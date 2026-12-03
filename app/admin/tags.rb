ActiveAdmin.register Tag do
  permit_params :name

  index do
    selectable_column
    id_column
    column :name
    column("Products") { |tag| tag.products.count }
    actions
  end

  filter :name

  form do |f|
    f.semantic_errors
    f.inputs { f.input :name }
    f.actions
  end
end
