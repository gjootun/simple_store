# Lets ActiveAdmin's filters work with uploaded images (Active Storage records).
Rails.application.config.to_prepare do
  [ ActiveStorage::Attachment, ActiveStorage::Blob, ActiveStorage::VariantRecord ].each do |model|
    model.define_singleton_method(:ransackable_attributes) { |_auth_object = nil| column_names }
    model.define_singleton_method(:ransackable_associations) do |_auth_object = nil|
      reflect_on_all_associations.map { |association| association.name.to_s }
    end
  end
end
