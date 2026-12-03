# Feature 3.2.3: the admin can set the tax rates for every province and territory.
# Rates are stored as decimals, so 0.07 means 7%.
ActiveAdmin.register Province do
  permit_params :name, :abbreviation, :gst_rate, :pst_rate, :hst_rate
  actions :all, except: [ :destroy ]

  index do
    id_column
    column :name
    column :abbreviation
    column("GST") { |province| number_to_percentage(province.gst_rate * 100, precision: 3, strip_insignificant_zeros: true) }
    column("PST") { |province| number_to_percentage(province.pst_rate * 100, precision: 3, strip_insignificant_zeros: true) }
    column("HST") { |province| number_to_percentage(province.hst_rate * 100, precision: 3, strip_insignificant_zeros: true) }
    actions
  end

  filter :name
  filter :abbreviation

  form do |f|
    f.semantic_errors
    f.inputs do
      f.input :name
      f.input :abbreviation
      f.input :gst_rate, input_html: { min: 0, max: 0.99999, step: 0.00001 }, hint: "As a decimal: 0.05 means 5%"
      f.input :pst_rate, input_html: { min: 0, max: 0.99999, step: 0.00001 }, hint: "Provincial sales tax (PST, RST or QST). 0.07 means 7%"
      f.input :hst_rate, input_html: { min: 0, max: 0.99999, step: 0.00001 }, hint: "Harmonized sales tax. 0.13 means 13%. Leave PST and GST at 0 when HST applies."
    end
    f.actions
  end
end
