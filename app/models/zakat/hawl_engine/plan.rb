# One hawl the engine worked out, before it is written to zakat_hawls.
#
# unknown: the hawl began before Sure's first recorded day, so its start (and
#          due date) cannot be known; it is never written, and the user is
#          asked when they first reached the nisab.
# amount_on_due: the lot's value on the due date, and base_on_due the same
#          after the debts set against it, for the obligation in step 5.
Zakat::HawlEngine::Plan = Struct.new(
  :lot_key, :started_on, :due_on, :state, :broken_on, :break_reason, :unknown,
  :amount_on_due, :base_on_due,
  keyword_init: true
) do
  def self.start(lot_key:, on:, unknown: false)
    new(lot_key: lot_key, started_on: on, due_on: Zakat::HijriDate.from_date(on).next_year.to_date,
        state: "running", unknown: unknown)
  end

  def break!(on:, reason:)
    self.state = "broken"
    self.broken_on = on
    self.break_reason = reason
  end

  def due!(amount:, base:)
    self.state = "due"
    self.amount_on_due = amount
    self.base_on_due = base
  end

  def due_by?(date)
    date >= due_on
  end
end
