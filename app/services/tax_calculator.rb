require "bigdecimal"
require "bigdecimal/util"

# Works out GST, PST and HST for a subtotal using a province's rates.
# Each tax is rounded to the cent.
class TaxCalculator
  Result = Struct.new(:gst, :pst, :hst, keyword_init: true) do
    def total_tax
      gst + pst + hst
    end
  end

  def initialize(subtotal, province)
    @subtotal = subtotal.to_d
    @province = province
  end

  def call
    Result.new(
      gst: tax_for(@province.gst_rate),
      pst: tax_for(@province.pst_rate),
      hst: tax_for(@province.hst_rate)
    )
  end

  private

  def tax_for(rate)
    (@subtotal * rate.to_d).round(2)
  end
end
