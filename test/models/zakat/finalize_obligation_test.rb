require "test_helper"

class Zakat::FinalizeObligationTest < ActiveSupport::TestCase
  include ZakatTestHelper
  include EntriesTestHelper

  setup do
    ExchangeRate.delete_all
    @start = Date.new(2024, 1, 10)
    @due = Zakat::HijriDate.from_date(@start).next_year.to_date
    @to = @due + 30
    zakat_metal_price(100, (@start - 1)..@to) # nisab 8,500 USD
  end

  test "fixes the amount with a snapshot of prices and citations; a second run does nothing" do
    profile = zakat_profile(:hanafi)
    cash_account({ @start - 1 => 0, @start..@to => 20_000 })
    hawl = due_hawl(profile)

    result = finalize(hawl)

    hawl.reload
    assert_equal :finalized, result.status
    assert hawl.finalized?
    assert_equal [ BigDecimal("500"), "USD" ], [ hawl.amount_due, hawl.currency ]
    gold = hawl.snapshot["prices"].find { |price| price["from"] == "XAU" }
    assert_equal [ "USD", "cached" ], [ gold["to"], gold["source"] ]
    assert gold["fetched_at"].present?
    assert_equal "20000.0", hawl.snapshot.dig("pool", "zakatable_value")
    assert_equal [ "cash" ], hawl.snapshot["lines"].map { |line| line["category"] }
    rate = hawl.snapshot["decisions"].find { |decision| decision["rule_key"] == "rate" }
    assert_equal "Radd al-Muhtar", rate.dig("citation", "book")
    assert_equal "applied", rate["status"]
    assert_equal "Radd al-Muhtar, 2/298", rate["label"]

    before = hawl.attributes
    assert_equal :already_finalized, finalize(hawl).status
    assert_equal before, hawl.reload.attributes
  end

  test "Maliki: zakat still owed for the year before reduces the next year's base" do
    profile = zakat_profile(:maliki)
    second_due = two_years_of_cash(20_000)
    first, second = due_hawls(profile, second_due)

    finalize(first, as_of: second_due + 5)
    finalize(second, as_of: second_due + 5)

    assert_equal BigDecimal("500"), first.reload.amount_due
    assert_equal BigDecimal("487.5"), second.reload.amount_due # (20,000 - 500) x 2.5%
    assert_equal "500.0", second.snapshot.dig("prior_zakat", "deduction")
    assert_includes second.snapshot["decisions"].map { |decision| decision["rule_key"] }, "detail.arrears.order"
  end

  test "Maliki: when the unpaid zakat takes the holdings below the nisab, nothing is due that year" do
    profile = zakat_profile(:maliki)
    second_due = two_years_of_cash(8_700)
    first, second = due_hawls(profile, second_due)

    finalize(first, as_of: second_due + 5)
    finalize(second, as_of: second_due + 5)

    assert_equal BigDecimal("217.5"), first.reload.amount_due
    assert_equal BigDecimal("0"), second.reload.amount_due # 8,700 - 217.5 is below the 8,500 nisab
    assert_equal false, second.snapshot.dig("prior_zakat", "meets_nisab")
  end

  test "Maliki: paying the earlier year before the later due date proposes the later year's arrears" do
    profile = zakat_profile(:maliki)
    second_due = two_years_of_cash(20_000)
    first, second = due_hawls(profile, second_due)
    finalize(first, as_of: second_due + 5)
    finalize(second, as_of: second_due + 5)

    Zakat::RecordPayment.call(user: zakat_user, amount: 500, currency: "USD", paid_on: second_due - 10,
                              idempotency_key: "late-record", resolver: offline_resolver)

    assert_equal BigDecimal("0"), first.reload.remaining
    proposed = second.reload.ledger_entries.pending.sole
    assert_equal [ "arrears", BigDecimal("12.5") ], [ proposed.kind, proposed.amount ]
  end

  private
    # Cash held from @start for two lunar years; returns the second due date.
    def two_years_of_cash(amount)
      second_due = Zakat::HijriDate.from_date(@due).next_year.to_date
      zakat_metal_price(100, @to..(second_due + 5))
      cash_account({ @start - 1 => 0, @start..(second_due + 5) => amount })
      second_due
    end

    def due_hawls(profile, second_due)
      Zakat::HawlEngine.new(profile: profile, pool: zakat_pool(profile, @start - 1, second_due + 5)).run
      profile.hawls.where(state: "due").order(:due_on).to_a.tap { |hawls| assert_equal 2, hawls.size }
    end

    def cash_account(balances)
      account = zakat_account(Depository)
      zakat_balances(account, balances)
      zakat_setting(account, "cash")
      account
    end

    def due_hawl(profile)
      Zakat::HawlEngine.new(profile: profile, pool: zakat_pool(profile, @start - 1, @to)).run
      profile.hawls.find_by!(state: "due")
    end

    def finalize(hawl, as_of: @to)
      Zakat::FinalizeObligation.call(hawl: hawl, as_of: as_of, resolver: offline_resolver)
    end
end
