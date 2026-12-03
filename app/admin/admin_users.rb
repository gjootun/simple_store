# Admin screen for managing the people who can log in to the admin dashboard.
ActiveAdmin.register AdminUser do
  permit_params :email, :password, :password_confirmation

  # The table shown on the Admin Users list page.
  index do
    selectable_column # checkboxes for choosing several rows at once
    id_column
    column :email
    column :current_sign_in_at # last time this admin logged in
    column :sign_in_count      # how many times they have logged in
    column :created_at
    actions # View / Edit / Delete links
  end

  # The search filters shown in the sidebar of the list page.
  filter :email
  filter :current_sign_in_at
  filter :sign_in_count
  filter :created_at

  # The form used for New and Edit.
  form do |f|
    f.inputs do
      f.input :email
      f.input :password
      f.input :password_confirmation # must match the password above
    end
    f.actions # Submit and Cancel buttons
  end
end
