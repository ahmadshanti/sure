# Zakat estimates a user's zakat from the balances Sure already keeps.
#
# The design is in docs/zakat-architecture.md; the rulings, their sources and
# the limits are in docs/zakat.md and docs/zakat-research/. Rulings come from
# the policy file of the madhhab the user chose when opting in
# (config/zakat/policies/v1/<madhhab>.yml). The year is always lunar.
module Zakat
  def self.table_name_prefix
    "zakat_"
  end

  MADHHABS = %w[hanafi maliki shafii hanbali].freeze
  NISAB_METALS = %w[gold silver].freeze

  # Pure-metal nisab weights used by the four schools' contemporary bodies:
  # 20 mithqal of gold and 200 dirhams of silver, in the 7:10 weight ratio.
  GOLD_NISAB_GRAMS = BigDecimal("85")
  SILVER_NISAB_GRAMS = BigDecimal("595")

  # A quarter of a tenth, on a lunar (hijri) year. Agreed by all four schools.
  RATE = BigDecimal("0.025")

  # Gold and silver are priced as currencies, per troy ounce.
  GRAMS_PER_TROY_OUNCE = BigDecimal("31.1034768")
  METAL_CURRENCIES = { "gold" => "XAU", "silver" => "XAG" }.freeze

  # How far back the hawl is traced. Three lunar years are enough to place the
  # current hawl and the last completed one while keeping the daily series
  # bounded.
  LOOKBACK_DAYS = 3 * 355
end
