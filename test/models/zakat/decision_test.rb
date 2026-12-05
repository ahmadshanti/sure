require "test_helper"

class Zakat::DecisionTest < ActiveSupport::TestCase
  test "label prefers the display citation written for users" do
    decision = Zakat::Decision.new(rule_key: "lots.value_changes", status: :adopted, value: "proportional_to_lot_value",
                                   citation: { "book" => "Team decision 2026-12-05", "ref" => "-" },
                                   display_citation: "Hashiyat al-Dasuqi 1/461-462 (matrix B6)")

    assert_equal "Hashiyat al-Dasuqi 1/461-462 (matrix B6)", decision.label
  end

  test "label keeps abbreviations such as Res. and p. whole and drops review sentences" do
    decision = Zakat::Decision.new(rule_key: "assets.crypto", status: :adopted, value: "market_value",
                                   citation: { "book" => "Team: cautious option. IIFA Res. 28 (3/4); Zawa'id p. 209",
                                               "ref" => "matrix contemporary table: shares" })

    assert_equal "IIFA Res. 28 (3/4); Zawa'id p. 209, matrix contemporary table: shares", decision.label
  end
end
