require "test_helper"

# Feature 5.x: unit tests for the money maths behind feature 3.2.3 and 3.3.2.
class TaxCalculatorTest < ActiveSupport::TestCase
  Rates = Struct.new(:gst_rate, :pst_rate, :hst_rate)

  test "Manitoba charges 5% GST and 7% PST" do
    taxes = TaxCalculator.new(100, Rates.new(0.05, 0.07, 0)).call

    assert_equal BigDecimal("5.00"), taxes.gst
    assert_equal BigDecimal("7.00"), taxes.pst
    assert_equal BigDecimal("0"), taxes.hst
    assert_equal BigDecimal("12.00"), taxes.total_tax
  end

  test "Ontario charges only HST" do
    taxes = TaxCalculator.new(BigDecimal("59.99"), Rates.new(0, 0, 0.13)).call

    assert_equal BigDecimal("7.80"), taxes.hst
    assert_equal BigDecimal("0"), taxes.gst
    assert_equal BigDecimal("7.80"), taxes.total_tax
  end

  test "Quebec's 9.975% QST is rounded to the cent" do
    taxes = TaxCalculator.new(BigDecimal("11.99"), Rates.new(0.05, 0.09975, 0)).call

    assert_equal BigDecimal("0.60"), taxes.gst
    assert_equal BigDecimal("1.20"), taxes.pst
  end

  test "a province with no tax rates charges nothing" do
    taxes = TaxCalculator.new(50, Rates.new(nil, nil, nil)).call

    assert_equal BigDecimal("0"), taxes.total_tax
  end
end
