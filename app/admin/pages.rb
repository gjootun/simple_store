
ActiveAdmin.register Page do
  permit_params :title, :content
  actions :index, :show, :edit, :update

  index do
    id_column
    column :title
    column :slug
    column :updated_at
    actions
  end

  show do
    attributes_table do
      row :title
      row :slug
      row :content
      row :updated_at
    end
  end

  form do |f|
    f.semantic_errors
    f.inputs "Edit page content" do
      f.input :title
      f.input :slug, input_html: { disabled: true }
      f.input :content, as: :text, input_html: { rows: 16 }
    end
    f.actions
  end
end
