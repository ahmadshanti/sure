require "test_helper"

class Zakat::MonthlyBreakdownTest < ActiveSupport::TestCase
  include ZakatTestHelper

  setup do
    ExchangeRate.delete_all
    @start = Zakat::HijriDate.new(1446, 1, 1).to_date
    @end = Zakat::HijriDate.new(1446, 3, 30).to_date
    zakat_metal_price(100, (@start - 5)..@end) # nisab 85 g x 100 = 8,500 USD
    @profile = zakat_profile(:maliki)
    account = zakat_account(Depository)
    zakat_setting(account, "cash")
    month_two = Zakat::HijriDate.new(1446, 2, 10).to_date
    zakat_balances(account, { @start..@end => 10_000, month_two..@end => 5_000 })
    @days = zakat_pool(@profile, @start - 1, @end).days
  end

  test "one row per hijri month of the hawl: the value on its last day, the nisab and whether it was met" do
    hawl = @profile.hawls.new(started_on: @start, due_on: @end + 1)

    rows = Zakat::MonthlyBreakdown.new(hawl: hawl, days: @days).rows

    assert_equal [ [ 1446, 1 ], [ 1446, 2 ], [ 1446, 3 ] ], rows.map { |row| [ row.month.year, row.month.month ] }
    assert_equal Zakat::HijriDate.new(1446, 1, 30).to_date, rows.first.date
    assert_equal [ 10_000, 5_000, 5_000 ], rows.map { |row| row.zakatable_value.to_i }
    assert_equal [ 8_500 ] * 3, rows.map { |row| row.nisab_value.round.to_i }
    assert_equal [ true, false, false ], rows.map(&:meets_nisab)
  end
end
