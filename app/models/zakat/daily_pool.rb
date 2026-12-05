# The user's zakatable holdings for every day of a period (Pipes & Filters):
# balances -> the user's share -> the madhhab's rule for the account's
# category -> that day's price -> debts -> the nisab test.
#
# Accounts are those that count in the user's finances, shared ones
# included. Balances come from the table Sure rebuilds whenever entries
# change, so a back-dated entry changes the pool on the next run; nothing
# here is stored.
#
# Queries for a whole period, however long: accounts, settings, balances in
# range, the last balance before it, first balance dates, transaction flows
# and stored rates (one each), plus one resolver call per (currency, date)
# with no stored rate within Zakat::RateTable::LOOKBACK_DAYS.
class Zakat::DailyPool
  # How each rule value turns a balance into a counted amount.
  MEASURES = {
    "market_value_on_due_date" => :full,
    "market_value_as_trade_goods" => :full,
    "market_value" => :full,
    "full_balance" => :full,
    "dividends_only" => :cash, # the holdings are not counted; their cash (dividends) is
    "excluded" => :none,
    "building_excluded" => :none
  }.freeze

  # The policy key behind each category. cash, gold and silver are
  # zakatable in themselves and need none.
  CATEGORY_RULES = {
    "trade_goods" => "assets.trade_goods_valuation",
    "crypto" => "assets.crypto",
    "investment_trading" => "assets.investment_trading",
    "investment_holding" => "assets.investment_holding",
    "retirement_withdrawable" => "assets.retirement_withdrawable",
    "retirement_locked" => "assets.retirement_locked",
    "personal_use" => "assets.personal_use",
    "rental_property" => "assets.rental_property"
  }.freeze

  METAL_CATEGORIES = %w[gold silver].freeze

  NISAB_MODES = {
    %w[by_value by_value] => :by_value,
    %w[by_parts by_parts] => :by_parts,
    %w[none with_gold_only] => :gold_only
  }.freeze
  TRADE_GOODS_WITH_CASH = %w[by_value by_value_in_purchase_currency].freeze

  PROFIT_LABELS = %w[Dividend Interest].freeze

  attr_reader :profile, :from, :to, :policy, :currency

  def initialize(profile:, from:, to:, resolver: Zakat::PriceResolver.new)
    @profile = profile
    @from = from
    @to = to
    @policy = Zakat::Madhhab::Policy.for(profile.madhhab, version: profile.policy_version)
    @currency = profile.user.family.primary_currency_code
    @rates = Zakat::RateTable.new(currency: currency, from: from, to: to, resolver: resolver)
  end

  def days
    @days ||= begin
      @rates.preload(accounts.map(&:currency) + flows.values.flatten.map { |flow| flow[:currency] } +
                     Zakat::METAL_CURRENCIES.values)
      latest = latest_before_range
      (from..to).map do |date|
        balances_on(date).each { |account_id, row| latest[account_id] = row }
        build_day(date, latest)
      end
    end
  end

  # :by_value, :by_parts or :gold_only (see Zakat::NisabTest).
  def nisab_mode
    @nisab_mode ||= begin
      trade = policy.decision("combine.trade_goods_with_cash").value
      pair = [ policy.decision("combine.gold_silver").value, policy.decision("combine.cash_with_metals").value ]
      TRADE_GOODS_WITH_CASH.include?(trade) ? NISAB_MODES[pair] : nil
    end
  end

  # How many (currency, date) pairs went to the price resolver.
  def resolver_calls
    @rates.resolver_calls
  end

  # The quote the pool used for this currency (or "XAU"/"XAG") on this date.
  def quote(source, date)
    @rates.quote(source, date)
  end

  def accounts_by_id
    accounts.index_by(&:id)
  end

  def setting_for(account_id)
    settings[account_id]
  end

  # The first day Sure holds a balance for any of the user's accounts, before
  # the pool's range included.
  def history_starts_on
    first_balance_dates.values.min
  end

  private
    def user
      profile.user
    end

    def accounts
      @accounts ||= Account.included_in_finances_for(user).visible.preload(:account_shares).to_a
    end

    def settings
      @settings ||= begin
        saved = Zakat::AccountSetting.where(user: user, account_id: accounts.map(&:id)).index_by(&:account_id)
        accounts.to_h do |account|
          setting = saved[account.id] || Zakat::AccountSetting.propose(account, user)
          setting.account = account
          [ account.id, setting ]
        end
      end
    end

    def build_day(date, latest)
      lines = accounts.filter_map do |account|
        row = latest[account.id]
        line_for(account, settings[account.id], row, date) if row
      end

      flags = Set.new
      flags << :needs_input if lines.any? { |line| line.status == :needs_input }
      flags << :unsupported if lines.any? { |line| line.status == :unsupported }
      # An unpriced line worth nothing cannot change the pool (team rule);
      # the assessment reports it as partial instead.
      flags << :held if lines.any? { |line| line.status == :held && line.material? }

      assets = sum(lines.select(&:counted?))
      metal_values = METAL_CATEGORIES.to_h { |metal| [ metal, sum(lines.select { |l| l.counted? && l.category == metal }) ] }
      deduction = debt_deduction(lines)
      new_money, spending = flows_on(date, lines, flags)

      test = nisab_test(date, metal_values, flags)
      grams = METAL_CATEGORIES.to_h do |metal|
        value = metal_values[metal]
        [ metal, value.zero? || test.nil? ? BigDecimal("0") : value / test.gram_prices.fetch(metal) ]
      end

      Zakat::PoolDay.new(
        date: date, currency: currency,
        assets_value: assets, debt_deduction: deduction, zakatable_value: assets - deduction,
        nisab_value: test && policy.nisab_grams(profile) * test.gram_prices.fetch(test.paper_metal),
        money_value: assets - metal_values.values.sum - deduction,
        gold_grams: grams["gold"], silver_grams: grams["silver"], silver_value: metal_values["silver"],
        trade_goods_value: sum(lines.select { |l| l.counted? && l.category == "trade_goods" }), nisab_test: test,
        lines: lines, flags: flags.to_a, new_money: new_money, spending: spending
      )
    end

    def sum(lines)
      lines.sum(BigDecimal("0")) { |line| line.amount }
    end

    # --- lines -------------------------------------------------------------

    def line_for(account, setting, row, date)
      category = setting.category
      base = { account_id: account.id, category: category, balance: row[:balance] }
      return Zakat::PoolLine.build(**base, side: side_of(category), status: :needs_input) if setting.needs_input?
      return debt_line(account, setting, row, date, base) if category == "debt"
      return Zakat::PoolLine.build(**base, status: :excluded) if category == "excluded"

      decision = CATEGORY_RULES[category] && policy.decision(CATEGORY_RULES[category])
      measure = decision ? MEASURES[decision.value] : :full
      decision, measure = trader_rule(decision, measure) if category == "trade_goods"
      return Zakat::PoolLine.build(**base, status: :unsupported, decision: decision) if measure.nil?
      return excluded_line(account, setting, row, date, base, decision) if measure == :none

      rate = @rates.rate(account.currency, date)
      return Zakat::PoolLine.build(**base, status: :held, decision: decision) if rate.nil?

      native = measure == :cash ? row[:cash] : row[:balance]
      amount = native * setting.share_fraction * rate
      offset = offset_categories.include?(category) ? offset_amount(account, row, date, setting, rate, measure) : nil
      Zakat::PoolLine.build(**base, status: :counted, amount: amount, offset_amount: offset, decision: decision)
    end

    # Maliki trade goods follow the trader type the policy adopts: a mudir's
    # stock is valued and counted every year. Other madhhabs give no type.
    def trader_rule(decision, measure)
      trader = policy.decision("assets.trade_goods_trader_type")
      return [ decision, measure ] unless trader.supported?

      [ trader, trader.value == "mudir" ? measure : nil ]
    end

    def side_of(category)
      category == "debt" ? :debt : :asset
    end

    def excluded_line(account, setting, row, date, base, decision)
      offset = nil
      if offset_categories.include?(base[:category])
        rate = @rates.rate(account.currency, date)
        return Zakat::PoolLine.build(**base, status: :held, decision: decision) if rate.nil?

        offset = offset_amount(account, row, date, setting, rate, :none)
      end
      Zakat::PoolLine.build(**base, status: :excluded, offset_amount: offset, decision: decision)
    end

    def debt_line(account, setting, row, date, base)
      owed = policy.decision("debts.owed_by_payer")
      case owed.value
      when "no_deduction"
        Zakat::PoolLine.build(**base, side: :debt, status: :excluded, decision: owed)
      when "deduct"
        deferred = policy.decision("debts.deferred")
        return Zakat::PoolLine.build(**base, side: :debt, status: :unsupported, decision: deferred) unless deferred.value == "full_outstanding"

        rate = @rates.rate(account.currency, date)
        return Zakat::PoolLine.build(**base, side: :debt, status: :held, decision: owed) if rate.nil?

        owed_amount = [ row[:balance], 0 ].max * setting.share_fraction * rate
        Zakat::PoolLine.build(**base, side: :debt, status: :deducted, amount: owed_amount, decision: owed)
      else
        Zakat::PoolLine.build(**base, side: :debt, status: :unsupported, decision: owed)
      end
    end

    # --- debts -------------------------------------------------------------

    def debt_deduction(lines)
      owed = sum(lines.select(&:deducted?))
      return owed unless offsets_debts?

      offset = lines.sum(BigDecimal("0")) { |line| line.offset_amount || 0 }
      [ owed - offset, BigDecimal("0") ].max
    end

    def offsets_debts?
      policy.decision("debts.offset_with_non_zakatable_assets").value == true
    end

    def offset_categories
      @offset_categories ||= offsets_debts? ? Array(policy.decision("debts.offset_categories").value) : []
    end

    # The non-zakatable value of a line that can absorb debt: a rental
    # building's value, or the holdings (not the cash) of a holding account.
    # It counts only if Sure held a balance for the account a lunar year
    # before the day (debts.offset_min_holding).
    def offset_amount(account, row, date, setting, rate, measure)
      return BigDecimal("0") unless held_a_lunar_year?(account, date)

      native = measure == :cash ? row[:balance] - row[:cash] : row[:balance]
      [ native, 0 ].max * setting.share_fraction * rate
    end

    def held_a_lunar_year?(account, date)
      return false unless policy.decision("debts.offset_min_holding").value == "1_lunar_year"

      first = first_balance_dates[account.id]
      first.present? && Zakat::HijriDate.from_date(first).next_year.to_date <= date
    end

    # --- nisab -------------------------------------------------------------

    def nisab_test(date, metal_values, flags)
      mode = nisab_mode
      if mode.nil?
        flags << :unsupported
        return nil
      end

      paper_metal = policy.nisab_metal(profile)
      needed = [ paper_metal ]
      needed << "gold" if mode == :gold_only
      needed += METAL_CATEGORIES.select { |metal| metal_values[metal].nonzero? }
      prices = needed.uniq.to_h { |metal| [ metal, @rates.gram_price(metal, date) ] }
      if prices.value?(nil)
        flags << :held
        return nil
      end

      Zakat::NisabTest.new(
        mode: mode, paper_metal: paper_metal, gram_prices: prices,
        paper_grams: policy.nisab_grams(profile) - tolerance(paper_metal),
        gold_grams: nisab_grams("gold") - tolerance("gold"),
        silver_grams: nisab_grams("silver") - tolerance("silver")
      )
    end

    def nisab_grams(metal)
      BigDecimal(policy.decision("nisab.#{metal}_grams").value.to_s)
    end

    # nisab.shortfall_tolerance_grams (Hanbali: two grains); none elsewhere.
    def tolerance(metal)
      value = policy.decision("nisab.shortfall_tolerance_grams").value
      value.is_a?(Hash) ? BigDecimal(value.fetch(metal).to_s) : BigDecimal("0")
    end

    # --- flows -------------------------------------------------------------

    # [new money, spending] for the day, from transactions on counted asset
    # lines. Transfers between the user's own accounts are not new money; a
    # net transfer out of the pool (into a loan, a pension, a home) is spending.
    def flows_on(date, lines, flags)
      new_money = BigDecimal("0")
      spending = BigDecimal("0")
      transfers = BigDecimal("0")

      lines.select(&:counted?).each do |line|
        share = settings[line.account_id].share_fraction
        Array(flows[[ line.account_id, date ]]).each do |flow|
          rate = @rates.rate(flow[:currency], date)
          if rate.nil?
            flags << :held
            next
          end
          weight = share * rate
          new_money += flow[:new_money] * weight
          spending += flow[:spending] * weight
          transfers += flow[:transfers] * weight
        end
      end

      sales = personal_use_sales_on(date, lines, flags)
      new_money += sales
      transfers -= sales

      spending -= transfers if transfers.negative?
      [ new_money, spending ]
    end

    # Money moved in from a personal-use account (a car or home sold), where
    # the madhhab gives that price its own hawl
    # (lots.transfer_in_from_personal_use). Elsewhere a transfer from an
    # account that does not count is growth of the open lots
    # (lots.transfer_in_from_uncounted).
    def personal_use_sales_on(date, lines, flags)
      counted = lines.select(&:counted?).to_h { |line| [ line.account_id, line ] }
      Array(transfers_in[date]).sum(BigDecimal("0")) do |account_id, flow_currency, amount, source_id|
        next 0 unless counted[account_id] && settings[source_id]&.category == "personal_use"

        rate = @rates.rate(flow_currency, date)
        flags << :held if rate.nil?
        rate ? amount * settings[account_id].share_fraction * rate : 0
      end
    end

    # { date => [[account_id, currency, amount in, source account_id]] }
    def transfers_in
      @transfers_in ||= begin
        if policy.decision("lots.transfer_in_from_personal_use").value == "new_lot_from_receipt"
          Entry.joins("INNER JOIN transactions ON transactions.id = entries.entryable_id AND entries.entryable_type = 'Transaction'")
               .joins("INNER JOIN transfers ON transfers.inflow_transaction_id = transactions.id")
               .joins("INNER JOIN entries source ON source.entryable_id = transfers.outflow_transaction_id AND source.entryable_type = 'Transaction'")
               .where(account_id: accounts.map(&:id), date: from..to, excluded: false)
               .pluck("entries.date", "entries.account_id", "entries.currency", "entries.amount", "source.account_id")
               .group_by(&:first)
               .transform_values { |rows| rows.map { |_, account_id, cur, amount, source| [ account_id, cur, -amount.to_d, source ] } }
        else
          {}
        end
      end
    end

    # { [account_id, date] => [{ currency:, new_money:, spending:, transfers: }] }
    # Entry amounts are positive for money out, negative for money in.
    # Dividends and interest are growth of what is held, not new money.
    def flows
      @flows ||= begin
        internal = Transaction::TRANSFER_KINDS
        labels = Transaction::INTERNAL_MOVEMENT_LABELS
        transfer = "(transactions.kind IN (:internal) OR COALESCE(transactions.investment_activity_label IN (:labels), false))"
        profit = "transactions.investment_activity_label IN (:profit)"
        values = { internal: internal, labels: labels, profit: PROFIT_LABELS }

        rows = Entry.joins("INNER JOIN transactions ON transactions.id = entries.entryable_id AND entries.entryable_type = 'Transaction'")
                    .where(account_id: accounts.map(&:id), date: from..to, excluded: false)
                    .excluding_pending
                    .excluding_split_parents
                    .group("entries.account_id", "entries.date", "entries.currency")
                    .pluck(
                      "entries.account_id", "entries.date", "entries.currency",
                      Arel.sql(Entry.sanitize_sql_array([ "SUM(CASE WHEN entries.amount < 0 AND NOT #{transfer} AND NOT COALESCE(#{profit}, false) THEN -entries.amount ELSE 0 END)", values ])),
                      Arel.sql(Entry.sanitize_sql_array([ "SUM(CASE WHEN entries.amount > 0 AND NOT #{transfer} THEN entries.amount ELSE 0 END)", values ])),
                      Arel.sql(Entry.sanitize_sql_array([ "SUM(CASE WHEN #{transfer} THEN -entries.amount ELSE 0 END)", values ]))
                    )

        rows.each_with_object({}) do |(account_id, date, flow_currency, new_money, spending, transfers), grouped|
          (grouped[[ account_id, date ]] ||= []) << {
            currency: flow_currency, new_money: new_money.to_d, spending: spending.to_d, transfers: transfers.to_d
          }
        end
      end
    end

    # --- balances ----------------------------------------------------------

    def balance_rows
      Balance.joins(:account).where("balances.currency = accounts.currency").where(account_id: accounts.map(&:id))
    end

    def balances_by_date
      @balances_by_date ||= balance_rows.where(date: from..to)
                                        .pluck(:account_id, :date, :end_balance, :end_cash_balance)
                                        .group_by { |row| row[1] }
    end

    def balances_on(date)
      Array(balances_by_date[date]).to_h { |account_id, _, balance, cash| [ account_id, { balance: balance.to_d, cash: cash.to_d } ] }
    end

    # The last balance of each account before the period, carried into it.
    def latest_before_range
      balance_rows.where("balances.date < ?", from)
                  .select("DISTINCT ON (balances.account_id) balances.account_id, balances.end_balance, balances.end_cash_balance")
                  .order("balances.account_id, balances.date DESC")
                  .to_h { |row| [ row.account_id, { balance: row.end_balance.to_d, cash: row.end_cash_balance.to_d } ] }
    end

    def first_balance_dates
      @first_balance_dates ||= balance_rows.group(:account_id).minimum(:date)
    end
end
