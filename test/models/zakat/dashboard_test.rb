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

  test "the open questions are the needs-input blockers" do
    question = Zakat::Assessment::Blocker.new(kind: :needs_input, account_id: SecureRandom.uuid, rule: "category", date: @as_of)
    hold = Zakat::Assessment::Blocker.new(kind: :price_hold, account_id: nil, rule: "as_of", date: @as_of)

    assert_equal [ question ], dashboard(blockers: [ question, hold ]).questions
  end

  private
    def dashboard(status: :final, expected: BigDecimal("0"), blockers: [])
      result = Zakat::Assessment::Result.new(
        status: status, profile: @profile, as_of: @as_of, currency: "USD", expected: expected,
        hawls: @profile.hawls.order(:due_on, :lot_key).to_a, blockers: blockers, explanation: nil, day: nil, plans: [], decisions: []
      )
      Zakat::Dashboard.new(result: result, user: zakat_user)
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
