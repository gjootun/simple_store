# Admin screen for managing each province's tax rates
ActiveAdmin.register Province do
  # Only these fields can be saved from the form.
  permit_params :name, :abbreviation, :gst_rate, :pst_rate, :hst_rate

  # Admins can add, view and edit provinces, but not delete them, because old orders still point to their province.
  actions :all, except: [ :destroy ]

  # The table shown on the Provinces list page.
  # Rates are stored as decimals (0.05) and shown as percentages (5%).
  index do
    id_column
    column :name
    column :abbreviation
    column("GST") { |province| number_to_percentage(province.gst_rate * 100, precision: 3, strip_insignificant_zeros: true) }
    column("PST") { |province| number_to_percentage(province.pst_rate * 100, precision: 3, strip_insignificant_zeros: true) }
    column("HST") { |province| number_to_percentage(province.hst_rate * 100, precision: 3, strip_insignificant_zeros: true) }
    actions # View / Edit links
  end

  # The search filters shown in the sidebar of the list page.
  filter :name
  filter :abbreviation

  # The form used for New and Edit.

  form do |f|
    f.semantic_errors # shows any validation errors at the top
    f.inputs do
      f.input :name
      f.input :abbreviation
      f.input :gst_rate, input_html: { min: 0, max: 0.99999, step: 0.00001 }, hint: "As a decimal: 0.05 means 5%"
      f.input :pst_rate, input_html: { min: 0, max: 0.99999, step: 0.00001 }, hint: "Provincial sales tax (PST, RST or QST). 0.07 means 7%"
      f.input :hst_rate, input_html: { min: 0, max: 0.99999, step: 0.00001 }, hint: "Harmonized sales tax. 0.13 means 13%. Leave PST and GST at 0 when HST applies."
    end
    f.actions # Submit and Cancel buttons
  end
end
