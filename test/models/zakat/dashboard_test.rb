require "test_helper"

class Zakat::DashboardTest < ActiveSupport::TestCase
  include ZakatTestHelper

  setup do
    @as_of = Date.new(2026, 6, 1)
    @profile = zakat_profile(:maliki)
  end

  test "five figures: expected, due, saved, paid and remaining" do
    older = finalized_hawl(Date.new(2024, 1, 1), 300)
    newer = finalized_hawl(Date.new(2025, 1, 1), 200)
    pay(older, 300)
    pay(newer, 50)
    running_hawl(Date.new(2026, 1, 1), saved: 40)

    figures = dashboard(expected: BigDecimal("120")).figures

    assert_equal [ BigDecimal("120"), BigDecimal("500"), BigDecimal("40"), BigDecimal("350"), BigDecimal("150") ],
                 [ figures.expected, figures.due, figures.saved, figures.paid, figures.remaining ]
    assert_equal "USD", figures.currency
  end

  test "an accepted overpayment lowers what remains; a pending one does not" do
    hawl = finalized_hawl(Date.new(2025, 1, 1), 200)
    correction(hawl, "overpayment", 80, accepted: true)
    correction(hawl, "arrears", 30, accepted: false)

    assert_equal BigDecimal("120"), dashboard.figures.remaining
  end

  test "a running hawl past its due date shows as due and waiting for a price" do
    held = running_hawl(Date.new(2025, 5, 1))
    current = running_hawl(Date.new(2026, 5, 1), lot_key: "lot-2")
    hold = Zakat::Assessment::Blocker.new(kind: :price_hold, account_id: nil, rule: "due_date", date: held.due_on)

    states = dashboard(status: :held, blockers: [ hold ]).timeline.to_h { |row| [ row.hawl.id, row.state ] }

    assert_equal "due_waiting_price", states[held.id]
    assert_equal "running", states[current.id]
  end

  test "the open questions are needs-input blockers not about an account; account answers go to the review" do
    account_question = Zakat::Assessment::Blocker.new(kind: :needs_input, account_id: SecureRandom.uuid, rule: "category", date: @as_of)
    nisab_question = Zakat::Assessment::Blocker.new(kind: :needs_input, account_id: nil, rule: "nisab_start_date", date: nil)
    hold = Zakat::Assessment::Blocker.new(kind: :price_hold, account_id: nil, rule: "as_of", date: @as_of)

    board = dashboard(blockers: [ account_question, nisab_question, hold ])

    assert_equal [ nisab_question ], board.questions
    assert_instance_of Zakat::Review, board.review
  end

  test "hawl progress: days into the running hawl that falls due first" do
    hawl = running_hawl(@as_of - 100)
    running_hawl(@as_of - 20, lot_key: "lot-2")

    progress = dashboard.hawl_progress

    length = (hawl.due_on - hawl.started_on).to_i
    assert_equal [ hawl, 100, length, length - 100 ], [ progress.hawl, progress.day, progress.length, progress.days_left ]
    assert_equal (100 * 100 / length), progress.percent
  end

  test "no hawl progress without a running hawl" do
    finalized_hawl(Date.new(2024, 1, 1), 300)

    assert_nil dashboard.hawl_progress
  end

  test "monthly breakdowns: the running hawl, then the last finalized one, from the assessed days" do
    finalized_hawl(Date.new(2024, 1, 1), 300)
    last = finalized_hawl(Date.new(2024, 12, 20), 200)
    running = running_hawl(Date.new(2025, 12, 10))
    days = [ last.started_on + 3, running.started_on + 3 ].map { |date| pool_day(date) }

    breakdowns = dashboard(days: days).monthly_breakdowns

    assert_equal [ running, last ], breakdowns.map(&:hawl)
    assert_equal [ [ running.started_on + 3 ], [ last.started_on + 3 ] ], breakdowns.map { |b| b.rows.map(&:date) }
  end

  private
    def dashboard(status: :final, expected: BigDecimal("0"), blockers: [], days: [])
      result = Zakat::Assessment::Result.new(
        status: status, profile: @profile, as_of: @as_of, currency: "USD", expected: expected,
        hawls: @profile.hawls.order(:due_on, :lot_key).to_a, blockers: blockers, explanation: nil, day: nil, plans: [], decisions: [],
        days: days
      )
      Zakat::Dashboard.new(result: result, user: zakat_user)
    end

    def pool_day(date)
      zero = BigDecimal("0")
      Zakat::PoolDay.new(date: date, currency: "USD", assets_value: zero, debt_deduction: zero, zakatable_value: zero,
                         nisab_value: nil, money_value: zero, gold_grams: zero, silver_grams: zero, silver_value: zero,
                         trade_goods_value: zero, nisab_test: nil, lines: [], flags: [], new_money: zero, spending: zero)
    end

    def running_hawl(started_on, saved: 0, lot_key: "main")
      @profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: started_on, lot_key: lot_key, saved_amount: saved)
    end

    def finalized_hawl(started_on, amount)
      running_hawl(started_on).tap { |hawl| hawl.finalize!(amount: amount, currency: "USD", snapshot: { "pool" => amount * 40 }) }
    end

    def pay(hawl, amount)
      Zakat::LedgerEntry.create!(user: zakat_user, hawl: hawl, kind: "payment", amount: amount, currency: "USD",
                                 amount_in_hawl_currency: amount, paid_on: hawl.due_on, idempotency_key: SecureRandom.uuid,
                                 accepted_at: Time.current)
    end

    def correction(hawl, kind, amount, accepted:)
      Zakat::LedgerEntry.create!(user: zakat_user, hawl: hawl, kind: kind, amount: amount, currency: "USD", reason: "recomputed",
                                 paid_on: hawl.due_on, idempotency_key: SecureRandom.uuid, accepted_at: (Time.current if accepted))
    end
end
