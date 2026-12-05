# A date in the tabular (arithmetic) Islamic calendar.
#
# The tabular calendar alternates 30- and 29-day months and adds a day to the
# last month in 11 years of every 30. It needs no lookup tables or network,
# but it can differ by a day or two from a calendar based on moon sighting or
# Umm al-Qura, which is why the zakat page labels hijri dates as approximate.
class Zakat::HijriDate
  include Comparable

  # Julian Day Number of 1 Muharram 1 AH (16 July 622, Julian calendar).
  EPOCH_JDN = 1_948_440

  MONTH_KEYS = %w[
    muharram safar rabi_al_awwal rabi_al_thani jumada_al_ula jumada_al_akhirah
    rajab shaban ramadan shawwal dhu_al_qadah dhu_al_hijjah
  ].freeze

  attr_reader :year, :month, :day

  def self.from_date(date)
    jdn = date.jd
    year = ((30 * (jdn - EPOCH_JDN)) + 10_646) / 10_631
    month = [ 12, ((jdn - (29 + first_jdn_of(year, 1))) / 29.5).ceil + 1 ].min
    month = 1 if month < 1
    day = jdn - first_jdn_of(year, month) + 1
    new(year, month, day)
  end

  def self.leap_year?(year)
    ((14 + 11 * year) % 30) < 11
  end

  def self.days_in_month(year, month)
    return 30 if month.odd?
    return 30 if month == 12 && leap_year?(year)

    29
  end

  def self.first_jdn_of(year, month)
    (29.5 * (month - 1)).ceil + (year - 1) * 354 + ((3 + 11 * year) / 30) + EPOCH_JDN
  end

  def initialize(year, month, day)
    @year = year
    @month = month
    @day = day
  end

  def to_date
    Date.jd(self.class.first_jdn_of(year, month) + day - 1)
  end

  # The same day and month one hijri year later. The 30th of a month that has
  # 29 days in the next year falls on the 29th.
  def next_year
    next_year = year + 1
    self.class.new(next_year, month, [ day, self.class.days_in_month(next_year, month) ].min)
  end

  # The same day n hijri months later (earlier when n is negative), on the
  # month's last day when it is shorter.
  def shift_months(count)
    index = year * 12 + (month - 1) + count
    shifted_year, shifted_month = index.divmod(12)
    shifted_month += 1
    self.class.new(shifted_year, shifted_month, [ day, self.class.days_in_month(shifted_year, shifted_month) ].min)
  end

  def month_key
    MONTH_KEYS[month - 1]
  end

  def <=>(other)
    [ year, month, day ] <=> [ other.year, other.month, other.day ]
  end

  def to_s
    format("%d-%02d-%02d AH", year, month, day)
  end
end
