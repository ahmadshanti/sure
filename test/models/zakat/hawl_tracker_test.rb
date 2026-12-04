require "test_helper"

class Zakat::HawlTrackerTest < ActiveSupport::TestCase
  NISAB = BigDecimal("5000")
  START = Date.new(2024, 1, 1)

  test "a year held above the nisab completes and the next one starts on the due date" do
    hawls = track(series { 10_000 }, "hanafi")

    first = hawls.first
    assert_equal :completed, first.status
    assert_equal START, first.start_date
    assert_equal lunar_anniversary(START), first.due_date
    assert_equal BigDecimal("10000"), first.wealth_at_end
    assert_equal first.due_date, hawls.second.start_date
  end

  test "the year starts on the first day wealth reaches the nisab" do
    hawls = track(series { |day| day < 30 ? 1_000 : 6_000 }, "hanafi")

    assert_equal START + 30, hawls.first.start_date
  end

  test "hanafi ignores a dip below the nisab that recovers by the anniversary" do
    hawls = track(series { |day| (100..120).cover?(day) ? 3_000 : 10_000 }, "hanafi")

    assert_equal :completed, hawls.first.status
    assert_equal BigDecimal("3000"), hawls.first.lowest_wealth
  end

  test "hanafi ends the year when net wealth is lost entirely" do
    hawls = track(series { |day| day == 50 ? 0 : 10_000 }, "hanafi")

    assert_equal :interrupted, hawls.first.status
    assert_equal START + 50, hawls.first.end_date
    assert_equal START + 51, hawls.second.start_date
  end

  test "the majority view restarts the year after any day below the nisab" do
    hawls = track(series { |day| (100..120).cover?(day) ? 3_000 : 10_000 }, "majority")

    assert_equal :interrupted, hawls.first.status
    assert_equal START + 100, hawls.first.end_date
    assert_equal START + 121, hawls.second.start_date
  end

  test "below the nisab on the anniversary means nothing is due" do
    due = lunar_anniversary(START)
    hawls = track(series { |day| START + day >= due ? 2_000 : 10_000 }, "hanafi")

    assert_equal :below_nisab, hawls.first.status
    assert_empty hawls.select(&:zakat_due?)
  end

  test "an unfinished year is in progress" do
    hawls = track(series(days: 100) { 10_000 }, "hanafi")

    assert_equal 1, hawls.size
    assert hawls.first.in_progress?
    assert hawls.first.started_at_history_start
  end

  private
    def series(days: 800)
      (0..days).map { |day| [ START + day, BigDecimal(yield(day).to_s) ] }
    end

    def track(points, method)
      Zakat::HawlTracker.new(points: points, nisab: NISAB, method: method, due_date_for: ->(date) { lunar_anniversary(date) }).hawls
    end

    def lunar_anniversary(date)
      Zakat::HijriDate.from_date(date).next_year.to_date
    end
end
