# Daily net zakatable wealth, in one currency, from the balances Sure
# materializes for every account.
#
# Each day takes each account's latest balance on or before it, applies the
# account's treatment in the account's own currency, and converts the result
# at that day's exchange rate (the same stored-rate rule as the net worth
# chart: the latest rate on or before the day, else the earliest after it).
# An account whose currency has no stored rate is left out of the total and
# reported, never counted at parity.
#
# Because the balances are rebuilt whenever entries change, so is this series;
# nothing here is cached or stored.
class Zakat::WealthSeries
  Contribution = Struct.new(:account_id, :balance, :cash, :rate, :native_amount, :amount, keyword_init: true)

  attr_reader :currency, :start_date, :end_date

  # treatments: { account_id => Zakat::Treatment }
  def initialize(accounts:, treatments:, currency:, start_date:, end_date:)
    @accounts = accounts
    @treatments = treatments
    @currency = currency
    @start_date = start_date
    @end_date = end_date
  end

  # [[date, total], ...] in date order, one row per day.
  def points
    @points ||= dates.map { |date| [ date, total_on(date) ] }
  end

  def total_on(date)
    contributions_on(date).sum(BigDecimal("0")) { |contribution| contribution.amount }
  end

  # The accounts' contributions on a day. Accounts with no balance yet on that
  # day, or whose amount cannot be converted, are not listed.
  def contributions_on(date)
    contributions_by_date.fetch(date, [])
  end

  # Account ids left out on at least one day for want of an exchange rate.
  def accounts_missing_rate
    contributions_by_date
    @accounts_missing_rate.to_a
  end

  private
    attr_reader :accounts, :treatments

    def dates
      (start_date..end_date).to_a
    end

    def contributions_by_date
      @contributions_by_date ||= begin
        @accounts_missing_rate = Set.new
        rows.each_with_object(Hash.new { |hash, key| hash[key] = [] }) do |row, grouped|
          contribution = build_contribution(row)
          grouped[row.date] << contribution if contribution
        end
      end
    end

    def build_contribution(row)
      return nil if row.end_balance.nil?

      treatment = treatments.fetch(row.account_id)
      native = treatment.contribution(balance: row.end_balance.to_d, cash: row.end_cash_balance.to_d)

      if row.rate.nil?
        @accounts_missing_rate << row.account_id unless native.zero?
        return nil
      end

      Contribution.new(
        account_id: row.account_id,
        balance: row.end_balance.to_d,
        cash: row.end_cash_balance.to_d,
        rate: row.rate.to_d,
        native_amount: native,
        amount: native * row.rate.to_d
      )
    end

    def rows
      return [] if accounts.empty?

      Balance.find_by_sql([
        query,
        {
          account_ids: accounts.map(&:id),
          target_currency: currency,
          start_date: start_date,
          end_date: end_date
        }
      ])
    end

    def query
      <<~SQL
        WITH dates AS (
          SELECT generate_series(DATE :start_date, DATE :end_date, INTERVAL '1 day')::date AS date
        )
        SELECT
          d.date,
          accounts.id AS account_id,
          last_bal.end_balance,
          last_bal.end_cash_balance,
          #{ExchangeRate.rate_sql(from: "accounts.currency", to: ":target_currency", on: "d.date")} AS rate
        FROM dates d
        CROSS JOIN accounts
        LEFT JOIN LATERAL (
          SELECT b.end_balance, b.end_cash_balance
          FROM balances b
          WHERE b.account_id = accounts.id
            AND b.currency = accounts.currency
            AND b.date <= d.date
          ORDER BY b.date DESC
          LIMIT 1
        ) last_bal ON TRUE
        WHERE accounts.id = ANY(array[:account_ids]::uuid[])
        ORDER BY d.date
      SQL
    end
end
