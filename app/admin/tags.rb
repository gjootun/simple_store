# Admin screen for managing product tags
ActiveAdmin.register Tag do
  # Only the tag's name can be saved from the form.
  permit_params :name

  # The table shown on the Tags list page.
  index do
    selectable_column # checkboxes for choosing several rows at once
    id_column
    column :name
    column("Products") { |tag| tag.products.count } # how many products use this tag
    actions # View / Edit / Delete links
  end

  # The search filter shown in the sidebar of the list page.
  filter :name

  # The form used for New and Edit.
  form do |f|
    f.semantic_errors # shows any validation errors at the top
    f.inputs { f.input :name }
    f.actions # Submit and Cancel buttons
  end
end
