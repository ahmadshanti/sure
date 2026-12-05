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

  # Team answers of 2026-12-05 on the Hanbali tolerance and on lots.
  test "the team's hawl and lot answers are recorded with their status" do
    expected = {
      "hanbali" => {
        "nisab.shortfall_tolerance_grams" => [ { "gold" => 0.118, "silver" => 0.118 }, :adopted ],
        "hawl.momentary_dip_tolerance" => [ "none_beyond_end_of_day", :adopted ],
        "hawl.profit_below_nisab_principal" => [ "join_forward_hawl_from_nisab_date", :applied ],
        "hawl.after_break" => [ "restart_all_as_one_lot", :applied ],
        "hawl.sub_nisab_new_money" => [ "accumulate_forward_hawl_from_nisab_date", :applied ],
        "debts.lot_order" => [ "newest_lot_first", :adopted ],
        "lots.value_changes" => [ "proportional_to_lot_value", :adopted ],
        "lots.investment_gains" => [ "proportional_to_lot_value", :adopted ]
      },
      "shafii" => {
        "hawl.momentary_dip_tolerance" => [ "none_beyond_end_of_day", :adopted ],
        "hawl.realised_profit_held" => [ "joins_principal", :adopted ],
        "hawl.after_break" => [ "restart_all_as_one_lot", :applied ],
        "hawl.sub_nisab_new_money" => [ "accumulate_forward_hawl_from_nisab_date", :applied ],
        "lots.value_changes" => [ "proportional_to_lot_value", :adopted ],
        "lots.investment_gains" => [ "proportional_to_lot_value", :adopted ]
      },
      "maliki" => {
        "debts.offset_categories" => [ %w[rental_property investment_holding], :adopted ],
        "debts.offset_min_holding" => [ "1_lunar_year", :applied ],
        "debts.lot_order" => [ "newest_lot_first", :applied ],
        "lots.value_changes" => [ "proportional_to_lot_value", :adopted ],
        "lots.investment_gains" => [ "proportional_to_lot_value", :adopted ]
      }
    }

    expected.each do |madhhab, rules|
      policy = Zakat::Madhhab::Policy.for(madhhab)

      rules.each do |key, (value, status)|
        decision = policy.decision(key)
        assert_equal [ value, status ], [ decision.value, decision.status ], "#{madhhab}: #{key}"
      end
    end
  end

  # Users see citations only (team decision 2026-12-05). An adopted entry
  # whose citation names the team, a policy key, the app or a missing text
  # carries a display_citation with the nearest real source instead.
  READS_ODDLY = [
    /team|cautious|mufti|adopt/i, /\b[a-z_]+\.[a-z_]+\b/, /text found|fatwa body found|not read|verify page/i,
    /\bSure\b|\bapp\b|tool summary/i, /\A[^(]*\)/
  ].freeze

  test "every adopted ruling shows users a source, never the team or an internal note" do
    odd = Zakat::MADHHABS.flat_map do |madhhab|
      policy = Zakat::Madhhab::Policy.for(madhhab)
      ruling_entries(madhhab).filter_map do |path, entry|
        next unless entry["status"] == "adopted"

        label = policy.decision(path).label.to_s
        next if label.match?(/\AGeneral rule of the \w+ school; see docs\/zakat\.md\z/)
        "#{madhhab}: #{path} => #{label.inspect}" if label.blank? || READS_ODDLY.any? { |pattern| label.match?(pattern) }
      end
    end

    assert_empty odd, odd.join("\n")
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
