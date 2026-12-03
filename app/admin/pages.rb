# Feature 1.4: edit the About and Contact pages from a web form inside ActiveAdmin.
# This is a hand-written ActiveAdmin resource, not a scaffold. The two pages are
# created by db/seeds.rb, so the admin can only view and edit them (no new/delete).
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
