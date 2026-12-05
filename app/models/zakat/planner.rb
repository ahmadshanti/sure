# How much to set aside each hijri month so the expected zakat is saved by
# the due date: max(0, (expected - saved) / months left). Saving is planning
# only; it is never a payment (docs/zakat-architecture.md, 6.10).
class Zakat::Planner
  attr_reader :expected, :saved, :as_of, :due_on

  def self.for(hawl, expected:, as_of: Date.current)
    new(expected: expected, saved: hawl.saved_amount, as_of: as_of, due_on: hawl.due_on)
  end

  def initialize(expected:, saved:, as_of:, due_on:)
    @expected = BigDecimal(expected.to_s)
    @saved = BigDecimal(saved.to_s)
    @as_of = as_of
    @due_on = due_on
  end

  # Whole hijri months from as_of to the due date.
  def months_left
    from = Zakat::HijriDate.from_date(as_of)
    to = Zakat::HijriDate.from_date(due_on)
    months = (to.year * 12 + to.month) - (from.year * 12 + from.month)
    months -= 1 if to.day < from.day
    [ months, 0 ].max
  end

  def due_now?
    months_left.zero?
  end

  # nil when due now: the page shows "due now" instead of a monthly figure.
  def monthly_saving
    return nil if due_now?

    left_to_save = [ expected - saved, BigDecimal("0") ].max
    (left_to_save / months_left).round(Zakat::Madhhab::Base::AMOUNT_SCALE, BigDecimal::ROUND_HALF_UP)
  end
end
