require "test_helper"

class Zakat::HijriDateTest < ActiveSupport::TestCase
  test "converts known dates" do
    assert_equal [ 1447, 9, 1 ], hijri_parts(Date.new(2026, 2, 18))   # 1 Ramadan 1447
    assert_equal [ 1447, 10, 1 ], hijri_parts(Date.new(2026, 3, 20))  # Eid al-Fitr 1447
    assert_equal [ 1, 1, 1 ], hijri_parts(Date.new(622, 7, 16, Date::JULIAN))
  end

  test "round-trips every day for forty years" do
    (Date.new(2000, 1, 1)..Date.new(2040, 1, 1)).each do |date|
      assert_equal date, Zakat::HijriDate.from_date(date).to_date
    end
  end

  test "a hijri year is 354 or 355 days" do
    (Date.new(2020, 1, 1)..Date.new(2030, 1, 1)).step(17).each do |date|
      days = (Zakat::HijriDate.from_date(date).next_year.to_date - date).to_i
      assert_includes 353..355, days, "#{date} -> #{days} days"
    end
  end

  test "the 30th of a month moves to the 29th when the next year's month is shorter" do
    leap_year = (1440..1470).find { |year| Zakat::HijriDate.leap_year?(year) && !Zakat::HijriDate.leap_year?(year + 1) }

    next_year = Zakat::HijriDate.new(leap_year, 12, 30).next_year

    assert_equal [ leap_year + 1, 12, 29 ], [ next_year.year, next_year.month, next_year.day ]
  end

  private
    def hijri_parts(date)
      hijri = Zakat::HijriDate.from_date(date)
      [ hijri.year, hijri.month, hijri.day ]
    end
end
