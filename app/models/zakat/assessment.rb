# A user's zakat as of a date: the nisab, the hawl the user is in, the zakat
# that fell due in the history checked, and how each account adds to it.
#
#   assessment = Zakat::Assessment.new(user: Current.user)
#   assessment.expected_zakat  # => Money, 2.5% of today's net zakatable wealth
#   assessment.current_hawl    # => Zakat::HawlTracker::Hawl
#
# Accounts are the ones that count in the user's own finances (owned, or
# shared with "include in my finances"), so a family member's private account
# never reaches another member's zakat.
class Zakat::Assessment
  Line = Struct.new(:account, :setting, :treatment, :balance, :contribution, keyword_init: true)
  Month = Struct.new(:date, :wealth, :above_nisab, :zakat_if_due, keyword_init: true)

  attr_reader :user, :as_of

  def initialize(user:, as_of: Date.current)
    @user = user
    @as_of = as_of
  end

  def profile
    @profile ||= Zakat::Profile.for(user)
  end

  def currency
    user.family.primary_currency_code
  end

  def ready?
    profile.ready? && nisab.present?
  end

  def accounts
    @accounts ||= user.finance_accounts.visible.includes(:accountable).order(:name).to_a
  end

  # The saved setting for each account, or its unsaved default.
  def settings
    @settings ||= begin
      saved = Zakat::AccountSetting.where(account_id: accounts.map(&:id)).index_by(&:account_id)
      accounts.to_h { |account| [ account.id, saved[account.id] || Zakat::AccountSetting.default_for(account) ] }
    end
  end

  def accounts_needing_review
    accounts.select { |account| settings[account.id].needs_review? }
  end

  # The nisab converted into the family currency, or nil without a price or a rate.
  def nisab
    return @nisab if defined?(@nisab)

    money = profile.nisab_money
    @nisab = if money.nil?
      nil
    elsif money.currency.iso_code == currency
      money
    else
      rate = ExchangeRate.find_stored_rate(from: money.currency.iso_code, to: currency, date: as_of)&.rate
      rate.present? ? Money.new(money.amount * rate, currency) : nil
    end
  end

  def rate
    profile.rate
  end

  def series
    @series ||= Zakat::WealthSeries.new(
      accounts: accounts,
      treatments: settings.transform_values(&:to_treatment),
      currency: currency,
      start_date: history_start,
      end_date: as_of
    )
  end

  def tracker
    @tracker ||= Zakat::HawlTracker.new(
      points: series.points,
      nisab: nisab.amount,
      method: profile.hawl_method,
      due_date_for: ->(date) { profile.due_date_for(date) }
    )
  end

  def current_wealth
    Money.new(series.total_on(as_of), currency)
  end

  def above_nisab?
    current_wealth.amount >= nisab.amount
  end

  def current_hawl
    tracker.current
  end

  # Hawls that reached their anniversary with the nisab, newest first.
  def completed_hawls
    tracker.completed.reverse
  end

  def hawls
    tracker.hawls.reverse
  end

  # What will be due at the end of the current hawl if wealth stays as it is
  # today; zero when wealth is below the nisab.
  def expected_zakat
    return Money.new(0, currency) unless above_nisab?

    Money.new(current_wealth.amount * rate, currency)
  end

  def zakat_for(hawl)
    Money.new(hawl.wealth_at_end * rate, currency)
  end

  def days_remaining
    current_hawl && (current_hawl.due_date - as_of).to_i
  end

  # How each account adds to or takes from net zakatable wealth on a day.
  def lines_on(date)
    contributions = series.contributions_on(date).index_by(&:account_id)

    accounts.filter_map do |account|
      contribution = contributions[account.id]
      next if contribution.nil?

      setting = settings[account.id]
      Line.new(
        account: account,
        setting: setting,
        treatment: setting.to_treatment,
        balance: Money.new(contribution.balance, account.currency),
        contribution: Money.new(contribution.amount, currency)
      )
    end
  end

  # Net zakatable wealth at the end of each month since the current hawl began
  # (or over the last year without one), and the zakat it would carry if the
  # year closed then.
  def monthly_breakdown
    first = current_hawl&.start_date || (as_of << 12)
    first = [ first, history_start ].max
    month_ends(first).map do |date|
      wealth = series.total_on(date)
      Month.new(
        date: date,
        wealth: Money.new(wealth, currency),
        above_nisab: wealth >= nisab.amount,
        zakat_if_due: Money.new(wealth >= nisab.amount ? wealth * rate : 0, currency)
      )
    end
  end

  def accounts_missing_rate
    ids = series.accounts_missing_rate
    accounts.select { |account| ids.include?(account.id) }
  end

  def history_start
    @history_start ||= begin
      earliest = Balance.where(account_id: accounts.map(&:id)).minimum(:date)
      floor = as_of - Zakat::LOOKBACK_DAYS
      [ earliest || as_of, floor ].max
    end
  end

  def hijri(date)
    Zakat::HijriDate.from_date(date)
  end

  private
    def month_ends(first)
      dates = []
      date = first.end_of_month
      while date < as_of
        dates << date
        date = (date + 1).end_of_month
      end
      dates << as_of
    end
end
