# Prices for a whole pool period, read in bulk so a three-year pool does not
# ask for each day separately.
#
# Stored rates for every pair are read in one query per batch of currencies.
# A day uses the stored rate on that date or the nearest earlier one within
# LOOKBACK_DAYS, so a weekend or holiday takes the last trading day, as the
# providers do. Only a (pair, date) with nothing stored in that window goes to
# Zakat::PriceResolver, once. When the resolver holds, the price is nil: never
# parity and never a rate from further away.
class Zakat::RateTable
  LOOKBACK_DAYS = ExchangeRate::NEAREST_RATE_LOOKBACK_DAYS

  attr_reader :currency, :resolver_calls

  def initialize(currency:, from:, to:, resolver:)
    @currency = currency
    @from = from
    @to = to
    @resolver = resolver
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
                .pluck(:from_currency, :date, :rate)
                .each { |source, date, rate| @stored[source][date] = rate.to_d }
    @loaded.merge(missing)
  end

  # BigDecimal units of the target currency per unit of source, or nil.
  def rate(source, date)
    return BigDecimal("1") if source == currency

    preload([ source ])
    stored_rate(source, date) || resolved_rate(source, date)
  end

  # Price of one gram of gold or silver in the target currency, or nil.
  def gram_price(metal, date)
    ounce = rate(Zakat::METAL_CURRENCIES.fetch(metal), date)
    ounce && ounce / Zakat::GRAMS_PER_TROY_OUNCE
  end

  private
    def stored_rate(source, date)
      0.upto(LOOKBACK_DAYS) do |back|
        found = @stored[source][date - back]
        return found if found
      end
      nil
    end

    def resolved_rate(source, date)
      key = [ source, date ]
      return @resolved[key] if @resolved.key?(key)

      @resolver_calls += 1
      quote = @resolver.quote(from: source, to: currency, date: date)
      # A provider answers a weekend with the last trading day; keeping it
      # under its own date lets the next days in the window reuse it.
      @stored[source][quote.date] = quote.value unless quote.held?
      @resolved[key] = quote.held? ? nil : quote.value
    end
end
