# Zakat estimates a user's zakat from the balances Sure already keeps.
#
# The rules, their sources and the cases left out are documented in
# docs/zakat.md. Every figure is recomputed from the materialized daily
# balances when the page is read, so an added, edited, deleted or imported
# entry -- however old -- changes the result as soon as its account has synced.
module Zakat
  def self.table_name_prefix
    "zakat_"
  end

  # One dinar weighs 4.25 g of gold and one dirham 2.975 g of silver; the
  # nisab is 20 dinars (Abu Dawud 1573) or 200 dirhams, i.e. five awaq
  # (Bukhari 1447). AAOIFI Shari'ah Standard No. 35 uses the same weights.
  GOLD_NISAB_GRAMS = BigDecimal("85")
  SILVER_NISAB_GRAMS = BigDecimal("595")

  # A quarter of a tenth for a lunar (hijri) year. AAOIFI adjusts it to
  # 2.5775% when the zakat year is a solar (Gregorian) year, which is about
  # 11 days longer.
  LUNAR_RATE = BigDecimal("0.025")
  SOLAR_RATE = BigDecimal("0.025775")

  NISAB_STANDARDS = %w[gold silver].freeze
  HAWL_METHODS = %w[hanafi majority].freeze
  CALENDARS = %w[lunar solar].freeze

  # How far back the hawl is traced. Three lunar years are enough to place the
  # current hawl and the last completed one while keeping the daily series
  # bounded; an older start is reported as "before the history checked".
  LOOKBACK_DAYS = 3 * 355
end
