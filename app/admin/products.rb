ActiveAdmin.register Product do
  # tag_ids: [] lets the form save the many-to-many tags without touching the join table.
  permit_params :name, :description, :sku, :price, :stock_quantity,
                :weight_grams, :on_sale, :category_id, :image, tag_ids: []

  includes :category, :tags, image_attachment: :blob

  index do
    selectable_column
    id_column
    column("Image") { |product| image_tag(url_for(product.image), height: 50) if product.image.attached? }
    column :name
    column :category
    column :sku
    column :price
    column :stock_quantity
    column :on_sale
    actions
  end

  filter :category
  filter :tags_id, as: :select, label: "Tag", collection: -> { Tag.order(:name) }
  filter :name
  filter :sku
  filter :on_sale
  filter :price

  show do
    attributes_table do
      row :name
      row :category
      row("Tags") { |product| product.tags.map(&:name).to_sentence }
      row :description
      row :sku
      row :price
      row :stock_quantity
      row :weight_grams
      row :on_sale
      row("Image") { |product| image_tag(url_for(product.image), width: 240) if product.image.attached? }
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    f.semantic_errors
    f.inputs do
      f.input :category # feature 1.5: assign a category
      f.input :tags, as: :check_boxes # feature 4.2.5: many-to-many, no join table editing
      f.input :name
      f.input :description
      f.input :sku
            f.input :price, input_html: { min: 0.01, step: 0.01 }
      f.input :stock_quantity
      f.input :weight_grams
      f.input :on_sale
      # feature 1.3: add or replace the product image
      f.input :image, as: :file,
                      hint: (image_tag(url_for(f.object.image), height: 80) if f.object.image.attached?)
    end
    f.actions
  end
end
