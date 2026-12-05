# Prices for a whole pool period, read in bulk so a three-year pool does not
# ask for each day separately.
#
# Stored rates for every pair are read in one query per batch of currencies.
# A day uses the stored rate on that date or the nearest earlier one within
# LOOKBACK_DAYS, so a weekend or holiday takes the last trading day, as the
# providers do. A pair with nothing stored for a day goes to Zakat::PriceResolver
# once, for the rest of the period. When no price is found the rate is nil: never
# parity and never a rate from further away.
class Zakat::RateTable
  LOOKBACK_DAYS = ExchangeRate::NEAREST_RATE_LOOKBACK_DAYS

  attr_reader :currency, :resolver_calls

  def initialize(currency:, from:, to:, resolver:)
    @currency = currency
    @from = from
    @to = to
    @resolver = resolver
    # source => { date => Zakat::PriceQuote }
    @stored = Hash.new { |hash, key| hash[key] = {} }
    @loaded = Set.new
    @resolved = {}
    @resolver_calls = 0
  end

  # Reads the stored rates of these currencies into the target currency.
  def preload(sources)
    missing = sources.uniq - [ currency ] - @loaded.to_a
    return if missing.empty?

    ExchangeRate.where(from_currency: missing, to_currency: currency, date: (@from - LOOKBACK_DAYS)..@to)
                .where("rate > 0")
                .pluck(:from_currency, :date, :rate, :updated_at)
                .each do |source, date, rate, updated_at|
                  @stored[source][date] = Zakat::PriceQuote.new(from: source, to: currency, date: date, value: rate.to_d,
                                                                source: "cached", fetched_at: updated_at)
                end
    @loaded.merge(missing)
  end

  # BigDecimal units of the target currency per unit of source, or nil.
  def rate(source, date)
    found = quote(source, date)
    found.held? ? nil : found.value
  end

  # The quote behind #rate, with the date it was quoted for and where it
  # came from, for snapshots. Zakat::PriceQuote::HELD when there is none.
  def quote(source, date)
    if source == currency
      return Zakat::PriceQuote.new(from: source, to: currency, date: date, value: BigDecimal("1"), source: "identity", fetched_at: nil)
    end

    preload([ source ])
    stored_quote(source, date) || resolved_quote(source, date)
  end

  # Price of one gram of gold or silver in the target currency, or nil.
  def gram_price(metal, date)
    ounce = rate(Zakat::METAL_CURRENCIES.fetch(metal), date)
    ounce && ounce / Zakat::GRAMS_PER_TROY_OUNCE
  end

  private
    def stored_quote(source, date)
      0.upto(LOOKBACK_DAYS) do |back|
        found = @stored[source][date - back]
        return found if found
      end
      nil
    end

    # The first day of a pair with nothing stored asks the resolver for the
    # rest of the period in one range request (from the lookback before that
    # day to the end), so a pair with no stored prices costs one call, not
    # one per day. A later day that range does not cover is held.
    def resolved_quote(source, date)
      covered = @resolved[source]
      if covered.nil? || date < covered.first
        start = date - LOOKBACK_DAYS
        @resolver_calls += 1
        @resolver.quotes(from: source, to: currency, start_date: start, end_date: @to).each_value do |quote|
          @stored[source][quote.date] = quote
        end
        @resolved[source] = start..@to
      end

      stored_quote(source, date) || Zakat::PriceQuote::HELD
    end
end
