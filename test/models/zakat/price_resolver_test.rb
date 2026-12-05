require "test_helper"

class Zakat::PriceResolverTest < ActiveSupport::TestCase
  include ProviderTestHelper

  setup do
    @primary = mock("primary")
    @fallback = mock("fallback")
    @resolver = Zakat::PriceResolver.new(providers: { "twelve_data" => @primary, "frankfurter" => @fallback })
    @today = Date.current
  end

  test "primary up: quote comes from the primary and is stored" do
    @primary.expects(:fetch_exchange_rate).with(from: "XAU", to: "USD", date: @today)
            .returns(rate_response("XAU", "USD", @today, 2650.5))
    @fallback.expects(:fetch_exchange_rate).never

    quote = @resolver.quote(from: "XAU", to: "USD", date: @today)

    assert_equal BigDecimal("2650.5"), quote.value
    assert_equal "twelve_data", quote.source
    assert_equal @today, quote.date
    assert_equal BigDecimal("2650.5"), ExchangeRate.find_by!(from_currency: "XAU", to_currency: "USD", date: @today).rate
  end

  test "past date already stored: no provider call, valid however old" do
    past = @today - 400
    ExchangeRate.create!(from_currency: "XAU", to_currency: "USD", date: past, rate: 1800, updated_at: 300.days.ago)
    @primary.expects(:fetch_exchange_rate).never
    @fallback.expects(:fetch_exchange_rate).never

    quote = @resolver.quote(from: "XAU", to: "USD", date: past)

    assert_equal BigDecimal("1800"), quote.value
    assert_equal past, quote.date
    assert_equal "cached", quote.source
  end

  test "today stored 2 hours ago, primary down: stored rate used within TTL" do
    ExchangeRate.create!(from_currency: "XAU", to_currency: "USD", date: @today, rate: 2600, updated_at: 2.hours.ago)
    @primary.stubs(:fetch_exchange_rate).returns(down_response)
    @fallback.expects(:fetch_exchange_rate).never

    quote = @resolver.quote(from: "XAU", to: "USD", date: @today)

    assert_equal BigDecimal("2600"), quote.value
    assert_equal "cached", quote.source
  end

  test "today stored 30 hours ago, primary down, fallback up: fallback value refreshes the row" do
    ExchangeRate.create!(from_currency: "XAU", to_currency: "USD", date: @today, rate: 2600, updated_at: 30.hours.ago)
    @primary.expects(:fetch_exchange_rate).returns(down_response)
    @fallback.expects(:fetch_exchange_rate).with(from: "XAU", to: "USD", date: @today)
             .returns(rate_response("XAU", "USD", @today, 2700))

    quote = @resolver.quote(from: "XAU", to: "USD", date: @today)

    assert_equal BigDecimal("2700"), quote.value
    assert_equal "frankfurter", quote.source
    row = ExchangeRate.find_by!(from_currency: "XAU", to_currency: "USD", date: @today)
    assert_equal BigDecimal("2700"), row.rate
    assert_operator row.updated_at, :>, 1.minute.ago
  end

  test "primary and fallback down, no valid stored rate: HELD" do
    ExchangeRate.create!(from_currency: "XAU", to_currency: "USD", date: @today, rate: 2600, updated_at: 30.hours.ago)
    @primary.expects(:fetch_exchange_rate).returns(down_response)
    @fallback.expects(:fetch_exchange_rate).returns(down_response)

    quote = @resolver.quote(from: "XAU", to: "USD", date: @today)

    assert_same Zakat::PriceQuote::HELD, quote
    assert quote.held?
  end

  test "gram_price divides the troy-ounce price by 31.1034768, for gold and silver" do
    @primary.expects(:fetch_exchange_rate).with(from: "XAU", to: "USD", date: @today)
            .returns(rate_response("XAU", "USD", @today, BigDecimal("3110.34768")))
    @primary.expects(:fetch_exchange_rate).with(from: "XAG", to: "USD", date: @today)
            .returns(rate_response("XAG", "USD", @today, BigDecimal("31.1034768")))

    gold = @resolver.gram_price(metal: "gold", currency: "USD", date: @today)
    silver = @resolver.gram_price(metal: "silver", currency: "USD", date: @today)

    assert_equal BigDecimal("100.0000"), gold.value.round(4)
    assert_equal "XAU", gold.from
    assert_equal "twelve_data", gold.source
    assert_equal BigDecimal("1.0000"), silver.value.round(4)
    assert_equal "XAG", silver.from
  end

  test "gram_price stays HELD when the metal price is held" do
    @primary.stubs(:fetch_exchange_rate).returns(down_response)
    @fallback.stubs(:fetch_exchange_rate).returns(down_response)

    assert_same Zakat::PriceQuote::HELD, @resolver.gram_price(metal: "gold", currency: "USD", date: @today)
  end

  test "same currency: value 1 from identity, no provider call" do
    @primary.expects(:fetch_exchange_rate).never
    @fallback.expects(:fetch_exchange_rate).never

    quote = @resolver.quote(from: "USD", to: "USD", date: @today)

    assert_equal BigDecimal("1"), quote.value
    assert_equal "identity", quote.source
  end

  test "a provider answering an unusable rate counts as down; the fallback is tried" do
    @primary.expects(:fetch_exchange_rate).returns(rate_response("XAU", "USD", @today, 0))
    @fallback.expects(:fetch_exchange_rate).returns(rate_response("XAU", "USD", @today, 2700))

    quote = @resolver.quote(from: "XAU", to: "USD", date: @today)

    assert_equal "frankfurter", quote.source
    assert_equal BigDecimal("2700"), quote.value
  end

  test "by default the configured provider is primary and Frankfurter the fallback" do
    ExchangeRate.stubs(:provider_name).returns("twelve_data")
    ExchangeRate.stubs(:provider).with("twelve_data").returns(@primary)
    Provider::Frankfurter.stubs(:new).returns(@fallback)
    @primary.expects(:fetch_exchange_rate).returns(down_response)
    @fallback.expects(:fetch_exchange_rate).returns(rate_response("XAG", "EUR", @today, 40.863))

    quote = Zakat::PriceResolver.new.quote(from: "XAG", to: "EUR", date: @today)

    assert_equal "frankfurter", quote.source
  end

  test "Frankfurter is asked once when it is already the primary" do
    ExchangeRate.stubs(:provider_name).returns("frankfurter")
    ExchangeRate.stubs(:provider).with("frankfurter").returns(@fallback)
    Provider::Frankfurter.stubs(:new).returns(@fallback)
    @fallback.expects(:fetch_exchange_rate).once.returns(down_response)

    assert Zakat::PriceResolver.new.quote(from: "XAG", to: "EUR", date: @today).held?
  end

  test "an unreachable provider is skipped for a minute (circuit breaker)" do
    Rails.stubs(:cache).returns(ActiveSupport::Cache::MemoryStore.new)
    @primary.expects(:fetch_exchange_rate).twice.returns(down_response)
    @fallback.expects(:fetch_exchange_rate).twice.returns(down_response)

    3.times { |i| assert @resolver.quote(from: "XAU", to: "USD", date: @today - i).held? }
    travel 61.seconds
    assert @resolver.quote(from: "XAU", to: "USD", date: @today).held?
  end

  test "a provider error with a response does not open the breaker" do
    Rails.stubs(:cache).returns(ActiveSupport::Cache::MemoryStore.new)
    not_found = provider_error_response(Provider::Error.new("no such pair"))
    @primary.expects(:fetch_exchange_rate).twice.returns(not_found)
    @fallback.expects(:fetch_exchange_rate).twice.returns(not_found)

    2.times { assert @resolver.quote(from: "XAU", to: "USD", date: @today).held? }
  end

  test "quotes: a range comes from one provider request and is stored" do
    start = @today - 3
    rates = (start..@today).map { |date| Provider::ExchangeRateConcept::Rate.new(date: date, from: "XAU", to: "USD", rate: 2600) }
    @primary.expects(:fetch_exchange_rates).with(from: "XAU", to: "USD", start_date: start, end_date: @today)
            .once.returns(provider_success_response(rates))
    @fallback.expects(:fetch_exchange_rates).never

    quotes = @resolver.quotes(from: "XAU", to: "USD", start_date: start, end_date: @today)

    assert_equal (start..@today).to_a, quotes.keys.sort
    assert_equal "twelve_data", quotes[@today].source
    assert_equal 4, ExchangeRate.where(from_currency: "XAU", to_currency: "USD", date: start..@today).count
  end

  test "quotes: every provider down gives no quotes" do
    @primary.expects(:fetch_exchange_rates).returns(down_response)
    @fallback.expects(:fetch_exchange_rates).returns(down_response)

    assert_empty @resolver.quotes(from: "XAU", to: "USD", start_date: @today - 3, end_date: @today)
  end

  private
    def rate_response(from, to, date, rate)
      provider_success_response(Provider::ExchangeRateConcept::Rate.new(date: date, from: from, to: to, rate: rate))
    end

    def down_response
      provider_error_response(Provider::Error.new("down", failure_code: :unreachable))
    end
end
