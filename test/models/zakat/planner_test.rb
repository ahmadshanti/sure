require "test_helper"

class Zakat::PlannerTest < ActiveSupport::TestCase
  test "monthly saving spreads what is left to save over the remaining hijri months" do
    as_of = Zakat::HijriDate.new(1447, 3, 10).to_date
    due_on = Zakat::HijriDate.new(1447, 9, 10).to_date

    plan = Zakat::Planner.new(expected: BigDecimal("3000"), saved: BigDecimal("600"), as_of: as_of, due_on: due_on)

    assert_equal 6, plan.months_left
    assert_equal BigDecimal("400"), plan.monthly_saving
    assert_not plan.due_now?
  end

  test "zero months left means due now, never a division by zero" do
    due_on = Zakat::HijriDate.new(1447, 9, 10).to_date

    plan = Zakat::Planner.new(expected: BigDecimal("3000"), saved: BigDecimal("600"), as_of: due_on - 5, due_on: due_on)

    assert_equal 0, plan.months_left
    assert plan.due_now?
    assert_nil plan.monthly_saving
  end

  test "saving more than expected needs nothing more each month" do
    as_of = Zakat::HijriDate.new(1447, 3, 10).to_date
    due_on = Zakat::HijriDate.new(1447, 9, 10).to_date

    plan = Zakat::Planner.new(expected: BigDecimal("500"), saved: BigDecimal("600"), as_of: as_of, due_on: due_on)

    assert_equal BigDecimal("0"), plan.monthly_saving
  end
end
