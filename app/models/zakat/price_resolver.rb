# Resolves FX and metal prices for zakat on the server, never from the client.
#
# Order: a stored rate that is still valid, then each provider in turn, then
# HELD. A stored rate for a past date is valid forever (history does not
# change); one for today is valid for TTL after it was last written. Gold and
# silver are the currencies XAU and XAG, priced per troy ounce, and share the
# exchange_rates table and its providers.
class Zakat::PriceResolver
  TTL = 24.hours
  BREAKER_OPEN_FOR = 1.minute

  # providers: name => exchange-rate provider, asked in order. By default the
  # one Sure is configured with, then keyless Frankfurter, which also quotes
  # XAU and XAG.
  def initialize(providers: default_providers)
    @providers = providers
  end

  def quote(from:, to:, date:)
    if from == to
      return Zakat::PriceQuote.new(from: from, to: to, date: date, value: BigDecimal("1"),
                                   source: "identity", fetched_at: Time.current)
    end

    stored = ExchangeRate.where("rate > 0").find_by(from_currency: from, to_currency: to, date: date)
    if stored && (date < Date.current || stored.updated_at > TTL.ago)
      return Zakat::PriceQuote.new(from: from, to: to, date: date, value: stored.rate.to_d,
                                   source: "cached", fetched_at: stored.updated_at)
    end

    fetch(from: from, to: to, date: date) || Zakat::PriceQuote::HELD
  end

  # The quote for one gram of the metal, keeping the troy-ounce quote's
  # provenance. Not rounded: callers multiply it by the nisab grams first.
  def gram_price(metal:, currency:, date:)
    ounce = quote(from: Zakat::METAL_CURRENCIES.fetch(metal.to_s), to: currency, date: date)
    return ounce if ounce.held?

    ounce.with(value: ounce.value / Zakat::GRAMS_PER_TROY_OUNCE)
  end

  # Quotes for every day a provider answers in the range, from one range
  # request: the first provider that answers with usable rates wins, and
  # they are stored. { date => Zakat::PriceQuote }, empty when every
  # provider is down or skipped. The caller has already read what is stored
  # (Zakat::RateTable), so nothing is read here.
  def quotes(from:, to:, start_date:, end_date:)
    @providers.each do |name, provider|
      next if Rails.cache.read(breaker_key(name))

      response = provider.fetch_exchange_rates(from: from, to: to, start_date: start_date, end_date: end_date)
      trip_breaker(name) if !response.success? && response.error&.failure_code == :unreachable
      rates = response.success? ? Array(response.data).select { |rate| rate && ExchangeRate.valid_rate?(rate.rate) } : []
      next if rates.empty?

      store_all(rates)
      return rates.to_h do |rate|
        [ rate.date, Zakat::PriceQuote.new(from: rate.from, to: rate.to, date: rate.date, value: rate.rate.to_d,
                                           source: name, fetched_at: Time.current) ]
      end
    end
    {}
  end

  private
    def store_all(rates)
      rows = rates.map { |rate| { from_currency: rate.from, to_currency: rate.to, date: rate.date, rate: rate.rate } }
      ExchangeRate.upsert_all(rows.uniq { |row| row[:date] }, unique_by: %i[from_currency to_currency date])
    end

    def default_providers
      primary = ExchangeRate.provider_name
      chain = { primary => ExchangeRate.provider(primary) }
      chain["frankfurter"] ||= Provider::Registry.for_concept(:exchange_rates).get_provider(:frankfurter)
      chain.compact
    end

    # The first usable provider answer, stored; nil when every provider is
    # down, skipped or answers an unusable rate. A provider may answer with
    # the nearest trading day, so the quote carries the rate's own date.
    def fetch(from:, to:, date:)
      @providers.each do |name, provider|
        next if Rails.cache.read(breaker_key(name))

        response = provider.fetch_exchange_rate(from: from, to: to, date: date)
        trip_breaker(name) if !response.success? && response.error&.failure_code == :unreachable
        rate = response.data if response.success?
        next unless rate && ExchangeRate.valid_rate?(rate.rate)

        store(rate)
        return Zakat::PriceQuote.new(from: rate.from, to: rate.to, date: rate.date, value: rate.rate.to_d,
                                     source: name, fetched_at: Time.current)
      end
      nil
    end

    # Upsert, so an expired row for today is refreshed in place and its
    # updated_at restarts the TTL.
    def store(rate)
      ExchangeRate.upsert(
        { from_currency: rate.from, to_currency: rate.to, date: rate.date, rate: rate.rate },
        unique_by: %i[from_currency to_currency date]
      )
    end

    # A provider that gave no response (timeout, refused connection) is
    # skipped for a minute, so a day-by-day loop does not wait on it each
    # time. Frankfurter shares Sure's own key, so either side tripping it
    # spares the other. An error with a response (unknown pair) trips nothing.
    def breaker_key(name)
      name == "frankfurter" ? ExchangeRate::FALLBACK_DOWN_KEY : "zakat:price_breaker:#{name}"
    end

    def trip_breaker(name)
      Rails.cache.write(breaker_key(name), true, expires_in: BREAKER_OPEN_FOR)
    end
end
