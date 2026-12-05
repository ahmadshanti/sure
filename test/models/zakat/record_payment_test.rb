require "test_helper"

class Zakat::RecordPaymentTest < ActiveSupport::TestCase
  include ZakatTestHelper

  setup do
    ExchangeRate.delete_all
    @profile = zakat_profile(:hanafi)
  end

  test "team appendix: 2,500 due, payments of 1,000 and 500 leave 1,000" do
    hawl = finalized_hawl(started_on: Date.new(2024, 1, 10), amount: 2_500)

    pay(1_000, key: "first")
    pay(500, key: "second")

    assert_equal BigDecimal("1000"), hawl.reload.remaining
    assert_equal BigDecimal("1500"), hawl.paid
  end

  test "oldest due first: one payment split across years shares a group key" do
    older = finalized_hawl(started_on: Zakat::HijriDate.new(1445, 1, 1).to_date, amount: 2_000) # due 1446
    newer = finalized_hawl(started_on: older.due_on, amount: 3_000) # due 1447
    pay(500, key: "earlier")
    assert_equal BigDecimal("1500"), older.reload.remaining

    result = pay(2_000, key: "split", paid_on: newer.due_on + 1)

    assert_equal [ BigDecimal("0"), BigDecimal("2500") ], [ older.reload.remaining, newer.reload.remaining ]
    assert_equal [ [ older.id, BigDecimal("1500") ], [ newer.id, BigDecimal("500") ] ],
                 result.entries.map { |entry| [ entry.hawl_id, entry.amount ] }
    assert_equal 1, result.entries.map(&:group_key).uniq.size
  end

  test "a payment before any due hawl is an advance, applied when the next hawl is finalized" do
    start = Date.new(2024, 1, 10)
    due = Zakat::HijriDate.from_date(start).next_year.to_date
    cash_from(start, due + 5)

    result = pay(300, key: "early", paid_on: start + 100)

    advance = result.entries.sole
    assert_equal [ "advance", nil, BigDecimal("300") ], [ advance.kind, advance.hawl_id, advance.amount ]

    hawl = finalize_due(start, due + 5)
    assert_equal BigDecimal("200"), hawl.remaining
    applied = hawl.ledger_entries.sole
    assert_equal [ "payment", advance.group_key, start + 100 ], [ applied.kind, applied.group_key, applied.paid_on ]
  end

  test "Maliki: an advance counts only within one lunar month of the due date" do
    @profile.destroy!
    @profile = zakat_profile(:maliki)
    start = Date.new(2024, 1, 10)
    due = Zakat::HijriDate.from_date(start).next_year.to_date
    cash_from(start, due + 5)
    too_early = pay(100, key: "too-early", paid_on: due - 60).entries.sole
    in_time = pay(50, key: "in-time", paid_on: due - 20).entries.sole

    hawl = finalize_due(start, due + 5)

    assert_equal [ in_time.group_key ], hawl.ledger_entries.pluck(:group_key)
    assert_equal BigDecimal("450"), hawl.remaining
    assert_equal 0, Zakat::LedgerEntry.where(idempotency_key: Zakat::LedgerEntry.application_key(too_early)).count
  end

  test "the same idempotency key twice gives one set of rows" do
    hawl = finalized_hawl(started_on: Date.new(2024, 1, 10), amount: 2_500)

    first = pay(1_000, key: "once")
    second = pay(1_000, key: "once")

    assert_equal :duplicate, second.status
    assert_equal first.entries.map(&:id), second.entries.map(&:id)
    assert_equal BigDecimal("1500"), hawl.reload.remaining
  end

  test "a USD payment toward an ILS hawl is converted at the payment-day rate; the obligation stays" do
    hawl = finalized_hawl(started_on: Date.new(2024, 1, 10), amount: 10_000, currency: "ILS")
    paid_on = Date.new(2025, 3, 1)
    zakat_fx("USD", "ILS", 3.7, paid_on)
    zakat_fx("USD", "ILS", 3.2, paid_on - 1)

    row = pay(1_000, key: "usd", currency: "USD", paid_on: paid_on).entries.sole

    assert_equal [ BigDecimal("1000"), "USD", BigDecimal("3700"), BigDecimal("3.7") ],
                 [ row.amount, row.currency, row.amount_in_hawl_currency, row.fx_rate_used ]
    hawl.reload
    assert_equal [ BigDecimal("10000"), BigDecimal("6300") ], [ hawl.amount_due, hawl.remaining ]
  end

  test "no rate for the payment day records nothing and says the price is held" do
    finalized_hawl(started_on: Date.new(2024, 1, 10), amount: 10_000, currency: "ILS")

    result = pay(1_000, key: "no-rate", currency: "USD")

    assert_equal [ :held, [] ], [ result.status, result.entries ]
    assert_equal 0, Zakat::LedgerEntry.count
  end

  test "the leftover of an overpayment moves on only where the madhhab carries it forward" do
    { "hanafi" => [ BigDecimal("50") ], "shafii" => [] }.each do |madhhab, applied|
      Zakat::LedgerEntry.where(user: zakat_user).delete_all
      @profile.destroy!
      @profile = zakat_profile(madhhab)
      older = finalized_hawl(started_on: Date.new(2024, 1, 10), amount: 100)
      newer = @profile.hawls.create!(lot_key: "main", madhhab: madhhab, policy_version: "v1", started_on: older.due_on, state: "due")

      leftover = pay(150, key: "over-#{madhhab}", paid_on: older.due_on + 10).entries.last
      assert_equal [ "advance", BigDecimal("50") ], [ leftover.kind, leftover.amount ], madhhab
      newer.finalize!(amount: BigDecimal("300"), currency: "USD", snapshot: { "amount" => "300" })

      assert_equal applied, Zakat::ApplyAdvances.new(hawl: newer, resolver: offline_resolver).call.map(&:amount), madhhab
    end
  end

  test "Maliki: a payment dated more than a lunar month before a due date does not count toward it" do
    @profile.destroy!
    @profile = zakat_profile(:maliki)
    hawl = finalized_hawl(started_on: Date.new(2024, 1, 10), amount: 500, lot_key: "2024-01-10")

    early = pay(100, key: "dated-early", paid_on: hawl.due_on - 60).entries.sole
    in_time = pay(100, key: "dated-in-time", paid_on: hawl.due_on - 20).entries.sole

    assert_equal [ "advance", nil ], [ early.kind, early.hawl_id ]
    assert_equal [ "payment", hawl.id ], [ in_time.kind, in_time.hawl_id ]
    assert_equal BigDecimal("400"), hawl.reload.remaining
  end

  private
    def cash_from(start, to)
      zakat_metal_price(100, (start - 1)..to)
      account = zakat_account(Depository)
      zakat_balances(account, { start - 1 => 0, start..to => 20_000 })
      zakat_setting(account, "cash")
    end

    def finalize_due(start, to)
      Zakat::HawlEngine.new(profile: @profile, pool: zakat_pool(@profile, start - 1, to)).run
      hawl = @profile.hawls.find_by!(state: "due")
      assert_equal :finalized, Zakat::FinalizeObligation.call(hawl: hawl, as_of: to, resolver: offline_resolver).status
      hawl.reload
    end

    def pay(amount, key:, currency: "USD", paid_on: Date.new(2025, 3, 1))
      Zakat::RecordPayment.call(user: zakat_user, amount: BigDecimal(amount.to_s), currency: currency, paid_on: paid_on,
                                idempotency_key: key, resolver: offline_resolver)
    end

    def finalized_hawl(started_on:, amount:, currency: "USD", lot_key: "main")
      hawl = @profile.hawls.create!(lot_key: lot_key, madhhab: @profile.madhhab, policy_version: "v1",
                                    started_on: started_on, state: "due")
      hawl.finalize!(amount: BigDecimal(amount.to_s), currency: currency, snapshot: { "amount" => amount.to_s })
      hawl
    end
end
