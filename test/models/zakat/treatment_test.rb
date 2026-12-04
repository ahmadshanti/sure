require "test_helper"

class Zakat::TreatmentTest < ActiveSupport::TestCase
  test "cash-like treatments count the whole balance" do
    %w[cash crypto gold_silver trade_goods trading_shares].each do |key|
      assert_equal BigDecimal("1000"), Zakat::Treatment.new(key).contribution(balance: BigDecimal("1000")), key
    end
  end

  test "personal use and excluded accounts count nothing" do
    %w[personal_use excluded not_deducted].each do |key|
      assert_equal 0, Zakat::Treatment.new(key).contribution(balance: BigDecimal("250000")), key
    end
  end

  test "long-term shares count cash in full and holdings at the proxy" do
    treatment = Zakat::Treatment.new("long_term_shares")

    assert_equal BigDecimal("1000") + BigDecimal("9000") * BigDecimal("0.25"),
                 treatment.contribution(balance: BigDecimal("10000"), cash: BigDecimal("1000"))
  end

  test "a chosen percentage overrides the default" do
    assert_equal BigDecimal("6000"), Zakat::Treatment.new("retirement", percent: BigDecimal("60")).contribution(balance: BigDecimal("10000"))
    assert_equal BigDecimal("10000"), Zakat::Treatment.new("retirement").contribution(balance: BigDecimal("10000"))
  end

  test "debts due now are deducted in full" do
    assert_equal BigDecimal("-1200"), Zakat::Treatment.new("deduct_full").contribution(balance: BigDecimal("1200"))
  end

  test "a credit balance on a debt is not deducted" do
    assert_equal 0, Zakat::Treatment.new("deduct_full").contribution(balance: BigDecimal("-50"))
  end

  test "long-term debts deduct at most twelve instalments" do
    treatment = Zakat::Treatment.new("deduct_twelve_months", monthly_instalment: BigDecimal("500"))

    assert_equal BigDecimal("-6000"), treatment.contribution(balance: BigDecimal("150000"))
    assert_equal BigDecimal("-2000"), treatment.contribution(balance: BigDecimal("2000"))
  end

  test "a long-term debt without a known instalment deducts nothing" do
    assert_equal 0, Zakat::Treatment.new("deduct_twelve_months").contribution(balance: BigDecimal("150000"))
  end

  test "keys are offered by account side" do
    assert_includes Zakat::Treatment.keys_for("asset"), "personal_use"
    assert_not_includes Zakat::Treatment.keys_for("asset"), "deduct_full"
    assert_includes Zakat::Treatment.keys_for("liability"), "deduct_full"
    assert_includes Zakat::Treatment.keys_for("liability"), "excluded"
  end

  test "every source a treatment cites exists" do
    Zakat::Treatment::DEFINITIONS.each_value do |definition|
      definition.sources.each { |key| assert Zakat::Source.find(key), key }
    end
  end
end
