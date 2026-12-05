require "test_helper"

class Zakat::ProposeCorrectionTest < ActiveSupport::TestCase
  include ZakatTestHelper

  setup do
    ExchangeRate.delete_all
    @start = Date.new(2024, 1, 10)
    @due = Zakat::HijriDate.from_date(@start).next_year.to_date
    @to = @due + 30
    zakat_metal_price(100, (@start - 1)..@to)
    @profile = zakat_profile(:hanafi)
    @cash = zakat_account(Depository)
    zakat_balances(@cash, { @start - 1 => 0, @start..@to => 20_000 })
    zakat_setting(@cash, "cash")
    Zakat::HawlEngine.new(profile: @profile, pool: zakat_pool(@profile, @start - 1, @to)).run
    @hawl = @profile.hawls.find_by!(state: "due")
    Zakat::FinalizeObligation.call(hawl: @hawl, as_of: @to, resolver: offline_resolver)
    @hawl.reload
  end

  test "a back-dated import after finalization proposes pending arrears; remaining waits for acceptance" do
    zakat_balances(@cash, { (@due - 200)..@to => 30_000 }) # an import rewrote the balances

    result = propose

    row = result.entry
    assert_equal :proposed, result.status
    assert_equal [ "arrears", BigDecimal("250"), "USD", nil ], [ row.kind, row.amount, row.currency, row.accepted_at ]
    assert_includes row.reason, "500"
    assert_includes row.reason, "750"
    assert_equal [ BigDecimal("500"), BigDecimal("500") ], [ @hawl.reload.amount_due, @hawl.remaining ]

    assert_equal row, propose.entry
    assert_equal 1, @hawl.ledger_entries.count

    row.accept!
    assert_equal BigDecimal("750"), @hawl.reload.remaining
    assert_equal BigDecimal("500"), @hawl.amount_due
  end

  test "lower figures propose an overpayment; unchanged figures propose nothing" do
    assert_equal :unchanged, propose.status

    zakat_balances(@cash, { (@due - 200)..@to => 12_000 })

    row = propose.entry
    assert_equal [ "overpayment", BigDecimal("200") ], [ row.kind, row.amount ]
  end

  private
    def propose
      Zakat::ProposeCorrection.call(hawl: @hawl, resolver: offline_resolver)
    end
end
