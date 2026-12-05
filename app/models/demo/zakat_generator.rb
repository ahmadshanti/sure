# Builds a zakat demo: one family, one user enrolled Maliki, and accounts
# whose daily balances walk through every state the zakat page shows (a
# broken hawl, a finalized one with payments and a pending correction, a
# running one, and open questions). Dates are relative to today.
#
# Balances are written straight into the balances table, as the zakat tests
# do, so syncing these demo accounts would rebuild them from their entries.
# Prices are stored in exchange_rates for every day used and the resolver
# has no providers, so nothing goes to the network. Running it again
# replaces the previous demo family.
#
# held: true leaves out the gold price for the days up to the latest due
# date, so that hawl cannot be finalized and shows as due, waiting for a price.
class Demo::ZakatGenerator
  EMAIL = "zakat-demo@example.com".freeze
  PARTNER_EMAIL = "zakat-partner@example.com".freeze
  PASSWORD = "Password1!".freeze

  GOLD_PER_GRAM = BigDecimal("100")
  SILVER_PER_GRAM = BigDecimal("1.25")
  EUR_IN_USD = BigDecimal("1.08")

  # Days before today. The account opens below the nisab at OPENING (so the
  # hawl start is known), hawl A runs from FIRST_DEPOSIT and breaks at
  # WITHDRAWAL; hawl B starts at SECOND_DEPOSIT, falls due about 354 days
  # later and hawl C runs on from its due date.
  OPENING = 1060
  FIRST_DEPOSIT = 1050
  WITHDRAWAL = 950
  SECOND_DEPOSIT = 700
  RECENT = 30
  # The back-dated balance change behind the correction, inside hawl B.
  BACKDATED = 500

  attr_reader :today, :user, :profile

  def initialize(held: false, today: Date.current)
    @held = held
    @today = today
    @resolver = Zakat::PriceResolver.new(providers: {})
  end

  def generate!
    ActiveRecord::Base.transaction do
      clear!
      create_family_and_users!
      store_prices!
      create_accounts!
      @profile = Zakat::Profile.create!(user: user, madhhab: "maliki", policy_version: "v1", enrolled_at: day(OPENING))
      Zakat::Assessment.call(user: user, as_of: today, resolver: @resolver)
      finalize_due_hawls!
      pay_and_correct! unless @held
    end
    self
  end

  # One line per hawl, oldest first, for the task's output.
  def summary
    profile.hawls.order(:started_on).map do |hawl|
      "hawl #{hawl.started_on} -> #{hawl.due_on}: #{hawl.state}#{" (#{hawl.amount_due.to_s('F')} #{hawl.currency})" if hawl.finalized?}"
    end
  end

  private
    # What Zakat::FinalizeDueHawlsJob does each day, with the offline resolver.
    def finalize_due_hawls!
      profile.hawls.where(state: "due", due_on: ..today).oldest_due_first.each do |hawl|
        Zakat::FinalizeObligation.call(hawl: hawl, as_of: today, resolver: @resolver)
      end
    end

    # Two payments after the due date, the second in euros (converted at that
    # day's stored rate), each allocated to the oldest due hawl. Then a
    # balance change back-dated into that hawl, which the user is asked to
    # accept as a correction.
    def pay_and_correct!
      hawl = profile.hawls.finalized.oldest_due_first.first
      return if hawl.nil?

      pay(120, "USD", hawl.due_on + 15, "zakat-demo-payment-1")
      pay(100, "EUR", hawl.due_on + 90, "zakat-demo-payment-2")

      backdate_balance_change!
      Zakat::ProposeCorrection.call(hawl: hawl, resolver: @resolver)
    end

    def pay(amount, currency, paid_on, key)
      Zakat::RecordPayment.call(user: user, amount: amount, currency: currency, paid_on: paid_on,
                                idempotency_key: key, resolver: @resolver)
    end

    # A balance reconciliation entered today for a date inside the finalized
    # hawl: the savings held 2,000 more than recorded from then on.
    def backdate_balance_change!
      @savings.entries.create!(date: day(BACKDATED), amount: 14_000, currency: "USD", name: "Balance correction",
                               entryable: Valuation.new(kind: "reconciliation"))
      write_balances(@savings, { BACKDATED => 14_000 })
    end

    def day(days_ago)
      today - days_ago
    end

    def clear!
      User.where(email: [ EMAIL, PARTNER_EMAIL ]).find_each do |demo_user|
        Zakat::LedgerEntry.where(user: demo_user).delete_all
        Zakat::AccountSetting.where(user: demo_user).delete_all
        Zakat::Profile.where(user: demo_user).destroy_all
      end
      Family.where(id: User.where(email: [ EMAIL, PARTNER_EMAIL ]).select(:family_id)).find_each(&:destroy!)
    end

    def create_family_and_users!
      family = Family.create!(name: "Zakat Demo Family", currency: "USD", locale: "en", country: "US",
                              timezone: "America/New_York", date_format: "%m-%d-%Y")
      @user = family.users.create!(email: EMAIL, first_name: "Amina", last_name: "Demo", role: "admin",
                                   password: PASSWORD, onboarded_at: Time.current)
      @partner = family.users.create!(email: PARTNER_EMAIL, first_name: "Omar", last_name: "Demo", role: "member",
                                      password: PASSWORD, onboarded_at: Time.current)
    end

    # --- prices ------------------------------------------------------------

    def price_days
      (today - Zakat::LOOKBACK_DAYS - Zakat::RateTable::LOOKBACK_DAYS)..today
    end

    def store_prices!
      gold = price_days.to_a
      gold -= ((held_due_date - Zakat::RateTable::LOOKBACK_DAYS)..held_due_date).to_a if @held
      upsert_rates("XAU", GOLD_PER_GRAM * Zakat::GRAMS_PER_TROY_OUNCE, gold)
      upsert_rates("XAG", SILVER_PER_GRAM * Zakat::GRAMS_PER_TROY_OUNCE, price_days.to_a)
      upsert_rates("EUR", EUR_IN_USD, price_days.to_a)
    end

    # The due date of the hawl that starts with the second deposit.
    def held_due_date
      Zakat::HijriDate.from_date(day(SECOND_DEPOSIT)).next_year.to_date
    end

    def upsert_rates(from, rate, dates)
      rows = dates.map { |date| { from_currency: from, to_currency: "USD", date: date, rate: rate } }
      ExchangeRate.upsert_all(rows, unique_by: %i[from_currency to_currency date]) if rows.any?
    end

    # --- accounts ----------------------------------------------------------

    def create_accounts!
      savings = @savings = create_account("Savings", Depository, owner: user)
      Zakat::AccountSetting.create!(account: savings, user: user, category: "cash", share_percent: 100,
                                    source: "user", confirmed_at: Time.current)
      deposit(savings, OPENING, 500, "Opening deposit")
      deposit(savings, FIRST_DEPOSIT, 8_500, "Salary savings")
      deposit(savings, WITHDRAWAL, -7_000, "Home repairs")
      deposit(savings, SECOND_DEPOSIT, 10_000, "Bonus")
      write_balances(savings, { OPENING => 500, FIRST_DEPOSIT => 9_000, WITHDRAWAL => 2_000, SECOND_DEPOSIT => 12_000 })

      # Owned by the partner and shared: the demo user must state their share.
      joint = create_account("Joint account", Depository, owner: @partner)
      AccountShare.create!(account: joint, user: user, permission: "read_only", include_in_finances: true)
      write_balances(joint, { RECENT => 6_000 })

      # A brokerage account: trading or holding is the user's intent, so asked.
      brokerage = create_account("Brokerage", Investment, owner: user, subtype: "brokerage")
      write_balances(brokerage, { RECENT => 5_000 }, cash: 500)
    end

    def create_account(name, type, owner:, subtype: nil)
      owner.family.accounts.create!(name: name, owner: owner, balance: 0, currency: "USD",
                                    accountable: type.new(subtype: subtype), status: "active")
    end

    # amount > 0 is money in. Sure stores money in as a negative amount.
    def deposit(account, days_ago, amount, name)
      account.entries.create!(date: day(days_ago), amount: -amount, currency: account.currency, name: name,
                              entryable: Transaction.new(kind: "standard"))
    end

    # changes: { days ago => balance from that day on }.
    def write_balances(account, changes, cash: nil)
      steps = changes.sort_by { |days_ago, _| -days_ago }
      rows = steps.each_with_index.flat_map do |(days_ago, amount), index|
        last = index + 1 < steps.size ? steps[index + 1].first + 1 : 0
        (day(days_ago)..day(last)).map do |date|
          cash_part = cash || amount
          { account_id: account.id, date: date, currency: account.currency, balance: amount, cash_balance: cash_part,
            start_cash_balance: cash_part, start_non_cash_balance: amount - cash_part }
        end
      end
      Balance.upsert_all(rows, unique_by: %i[account_id date currency])
      account.update!(balance: steps.last.last, cash_balance: cash || steps.last.last)
    end
end
