require "test_helper"

class Zakat::ExplanationTest < ActiveSupport::TestCase
  include ZakatTestHelper

  setup do
    ExchangeRate.delete_all
    @as_of = Date.new(2025, 6, 2)
    from = @as_of - Zakat::LOOKBACK_DAYS
    zakat_metal_price(100, from..@as_of)
    zakat_profile(:maliki)
    @cash = zakat_account(Depository, name: "Checking")
    zakat_balances(@cash, { from => 0, (from + 1)..@as_of => 20_000 })
    zakat_setting(@cash, "cash")
    @stock = zakat_account(OtherAsset, name: "Shop stock")
    zakat_balances(@stock, { from => 0, (from + 1)..@as_of => 4_000 })
    zakat_setting(@stock, "trade_goods")
  end

  test "result -> pool -> lines -> decisions -> citations, with adopted rulings labelled" do
    tree = Zakat::Assessment.call(user: zakat_user, as_of: @as_of, resolver: offline_resolver).explanation

    assert_equal [ :result, :final, BigDecimal("600") ], [ tree.kind, tree.key, tree.value ]
    pool = tree.children.find { |node| node.kind == :pool }
    assert_equal BigDecimal("24000"), pool.value

    stock = pool.children.find { |node| node.key == @stock.id }
    assert_equal [ :line, "Shop stock", BigDecimal("4000") ], [ stock.kind, stock.label, stock.value ]
    trader = stock.children.sole
    assert_equal [ :decision, "assets.trade_goods_trader_type", "mudir" ], [ trader.kind, trader.key, trader.value ]
    assert_equal "adopted by the team as the cautious option, under which zakat is not missed; needs mufti review", trader.label
    citation = trader.children.sole
    assert_equal :citation, citation.kind
    assert citation.label.present?

    rules = tree.children.find { |node| node.kind == :rules }
    rate = rules.children.find { |node| node.key == "rate" }
    assert_equal "documented", rate.label
    transfer = rules.children.find { |node| node.key == "lots.transfer_in_from_uncounted" }
    assert_match(/; needs mufti review\z/, transfer.label)
    assert_equal tree.to_a.size, tree.count
  end
end
