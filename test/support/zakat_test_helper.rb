# Builders for zakat pool and hawl tests: accounts in an empty family, daily
# balances written straight into the balances table, and stored gold and
# silver prices, so no test needs a provider or the network.
module ZakatTestHelper
  # A user with no accounts, in a family whose currency is USD.
  def zakat_user
    users(:empty)
  end

  def zakat_profile(madhhab, user: zakat_user, hanafi_nisab_metal: nil)
    metal = hanafi_nisab_metal || ("gold" if madhhab.to_s == "hanafi")
    Zakat::Profile.create!(user: user, madhhab: madhhab.to_s, hanafi_nisab_metal: metal, policy_version: "v1")
  end

  def zakat_account(type, user: zakat_user, currency: "USD", subtype: nil, name: nil)
    user.family.accounts.create!(
      name: name || "#{type.name} #{SecureRandom.hex(3)}",
      owner: user,
      balance: 0,
      currency: currency,
      accountable: type.new(subtype: subtype),
      status: "active"
    )
  end

  # The user's answer for an account: category and share, confirmed.
  def zakat_setting(account, category, user: zakat_user, share: 100, confirmed: true)
    Zakat::AccountSetting.create!(
      account: account, user: user, category: category, share_percent: share,
      source: "user", confirmed_at: (Time.current if confirmed)
    )
  end

  # balances: { date => amount } or a date range => amount; a later key
  # overrides an earlier one for the days they share. cash: the cash part,
  # for investment accounts (defaults to the whole balance).
  def zakat_balances(account, balances, cash: nil)
    by_date = balances.each_with_object({}) do |(dates, amount), result|
      Array(dates.is_a?(Range) ? dates.to_a : dates).each { |date| result[date] = amount }
    end
    rows = by_date.map do |date, amount|
      cash_part = cash.nil? ? amount : cash
      {
        account_id: account.id, date: date, currency: account.currency,
        balance: amount, cash_balance: cash_part,
        start_cash_balance: cash_part, start_non_cash_balance: amount - cash_part
      }
    end
    Balance.upsert_all(rows, unique_by: %i[account_id date currency])
  end

  # Stores a gold (or silver) price per gram for each day, as the provider
  # would: per troy ounce, under XAU (or XAG).
  def zakat_metal_price(per_gram, dates, metal: "gold", currency: "USD")
    rows = Array(dates.is_a?(Range) ? dates.to_a : dates).map do |date|
      { from_currency: Zakat::METAL_CURRENCIES.fetch(metal), to_currency: currency, date: date,
        rate: BigDecimal(per_gram.to_s) * Zakat::GRAMS_PER_TROY_OUNCE }
    end
    ExchangeRate.upsert_all(rows, unique_by: %i[from_currency to_currency date])
  end

  def zakat_fx(from, to, rate, dates)
    rows = Array(dates.is_a?(Range) ? dates.to_a : dates).map do |date|
      { from_currency: from, to_currency: to, date: date, rate: rate }
    end
    ExchangeRate.upsert_all(rows, unique_by: %i[from_currency to_currency date])
  end

  # A resolver with no providers: prices come only from exchange_rates.
  def offline_resolver
    Zakat::PriceResolver.new(providers: {})
  end

  def zakat_pool(profile, from, to)
    Zakat::DailyPool.new(profile: profile, from: from, to: to, resolver: offline_resolver)
  end

  # The parameter keys a controller left unpermitted during the block, as
  # Rails reports them when unpermitted parameters are logged.
  def capture_unpermitted_params
    keys = []
    previous = ActionController::Parameters.action_on_unpermitted_parameters
    ActionController::Parameters.action_on_unpermitted_parameters = :log
    callback = ->(*, payload) { keys.concat(payload[:keys]) }
    ActiveSupport::Notifications.subscribed(callback, "unpermitted_parameters.action_controller") { yield }
    keys
  ensure
    ActionController::Parameters.action_on_unpermitted_parameters = previous
  end
end
