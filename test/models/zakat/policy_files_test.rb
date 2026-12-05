require "test_helper"

# Checks the madhhab policy files themselves: shape, citations and team values.
class Zakat::PolicyFilesTest < ActiveSupport::TestCase
  REQUIRED_KEYS = %w[
    rate calendar
    nisab.gold_grams nisab.silver_grams nisab.paper_money_metal
    combine.gold_silver combine.cash_with_metals combine.trade_goods_with_cash
    hawl.nisab_persistence hawl.break_on hawl.acquired_wealth hawl.profit_joins_principal
    debts.owed_by_payer debts.deferred debts.offset_with_non_zakatable_assets
    assets.personal_use assets.rental_property assets.rent_income assets.investment_holding
    assets.retirement_locked assets.retirement_withdrawable assets.crypto assets.trade_goods_valuation
    payment.early_payment_limit payment.overpayment_carry_forward
    arrears.prior_zakat_reduces_later_base loss_after_due
  ].freeze

  test "every policy file has every required ruling" do
    Zakat::MADHHABS.each do |madhhab|
      policy = Zakat::Madhhab::Policy.for(madhhab)

      REQUIRED_KEYS.each do |key|
        assert policy.decision(key).supported?, "#{madhhab}.yml is missing #{key}"
      end
    end
  end

  test "every documented or adopted ruling cites a book" do
    uncited = Zakat::MADHHABS.flat_map do |madhhab|
      ruling_entries(madhhab).filter_map do |path, entry|
        next unless %w[documented adopted].include?(entry["status"])
        "#{madhhab}: #{path}" if entry.dig("citation", "book").blank?
      end
    end

    assert_empty uncited
  end

  test "every madhhab uses 2.5% on a lunar year" do
    Zakat::MADHHABS.each do |madhhab|
      policy = Zakat::Madhhab::Policy.for(madhhab)

      assert_equal BigDecimal("0.025"), policy.rate, madhhab
      assert_equal "lunar", policy.decision("calendar").value, madhhab
    end
  end

  # Matrix row A6 (combining gold with silver):
  #   Hanafi  - combined by value (Abu Hanifa, the matn's view), Radd 2/303
  #   Maliki  - combined by parts, 1 dinar = 10 dirhams (supplement), Dasuqi 1/454
  #   Shafi'i - not combined, Rawda 2/257
  #   Hanbali - combined by parts, not value, al-Qu'aymi p. 206
  test "gold and silver are combined as the matrix records" do
    expected = { "hanafi" => "by_value", "maliki" => "by_parts", "shafii" => "none", "hanbali" => "by_parts" }

    expected.each do |madhhab, rule|
      assert_equal rule, Zakat::Madhhab::Policy.for(madhhab).decision("combine.gold_silver").value, madhhab
    end
  end

  # Team rule: where sources disagree or are silent, the prevailing view is
  # adopted, so no ruling is left unsupported. Out-of-scope topics are listed
  # apart from the rulings.
  test "no ruling is left unsupported, inferred or contested" do
    Zakat::MADHHABS.each do |madhhab|
      statuses = ruling_entries(madhhab).map { |_, entry| entry["status"] }.uniq

      assert_empty statuses - %w[documented adopted], madhhab
      assert_includes policy_file(madhhab)["out_of_scope"], "jewellery", madhhab
    end
  end

  private
    def policy_file(madhhab)
      YAML.safe_load_file(Rails.root.join("config/zakat/policies/v1/#{madhhab}.yml"))
    end

    # Every hash that carries a status, with its dotted path.
    def ruling_entries(madhhab, node = policy_file(madhhab), path = nil)
      return [] unless node.is_a?(Hash)
      return [ [ path, node ] ] if node.key?("status")

      node.flat_map { |key, child| ruling_entries(madhhab, child, [ path, key ].compact.join(".")) }
    end
end
