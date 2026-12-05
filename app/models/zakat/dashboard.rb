# What the zakat page shows for one assessment: the five figures, the hawl
# timeline, the open questions, the saving plan and the ledger. It reads the
# stored hawls and ledger rows in a few grouped queries so the page cost does
# not grow with the number of hawls.
#
#   Expected   2.5% of today's pool while a hawl runs (an estimate)
#   Due        obligations fixed on finalized hawls
#   Saved      what the user set aside for the running hawls
#   Paid       accepted payments toward finalized hawls
#   Remaining  due + accepted arrears - accepted overpayments, cancellations
#              and payments, per hawl, never below zero
class Zakat::Dashboard
  Figures = Data.define(:currency, :expected, :due, :saved, :paid, :remaining)
  TimelineRow = Data.define(:hawl, :state, :paid, :remaining)

  attr_reader :result, :user

  def initialize(result:, user:)
    @result = result
    @user = user
  end

  def figures
    finalized = hawls.select(&:finalized?)
    Figures.new(
      currency: result.currency,
      expected: result.expected,
      due: finalized.sum(BigDecimal("0"), &:amount_due),
      saved: hawls.select(&:running?).sum(BigDecimal("0"), &:saved_amount),
      paid: finalized.sum(BigDecimal("0")) { |hawl| paid_for(hawl) },
      remaining: finalized.sum(BigDecimal("0")) { |hawl| remaining_for(hawl) }
    )
  end

  # Newest first. The engine keeps a hawl past its due date "running" while
  # the price for that date is held; the page shows it as due, waiting for a
  # price, never as running.
  def timeline
    hawls.reverse.map do |hawl|
      TimelineRow.new(hawl: hawl, state: display_state(hawl), paid: (paid_for(hawl) if hawl.finalized?),
                      remaining: (remaining_for(hawl) if hawl.finalized?))
    end
  end

  def questions
    result.blockers.select { |blocker| blocker.kind == :needs_input }
  end

  # The accounts the questions are about, by id.
  def question_accounts
    @question_accounts ||= Account.where(id: question_account_ids).index_by(&:id)
  end

  # Of those, the ones whose category the user may set (Account.writable_by).
  def writable_account_ids
    @writable_account_ids ||= user.family.accounts.writable_by(user).where(id: question_account_ids).pluck(:id).to_set
  end

  def price_holds
    result.blockers.select { |blocker| blocker.kind == :price_hold }
  end

  # How much to set aside each month for the running hawl that falls due
  # first; nil without one or while today's figure is held.
  def planner
    hawl = next_running_hawl
    return nil if hawl.nil? || result.expected.nil?

    Zakat::Planner.for(hawl, expected: result.expected, as_of: result.as_of)
  end

  # Month-end wealth against the nisab for the running hawl that falls due
  # first and for the last finalized hawl, from the days already assessed.
  def monthly_breakdowns
    last_finalized = hawls.select(&:finalized?).max_by(&:due_on)
    [ next_running_hawl, last_finalized ].compact.map { |hawl| Zakat::MonthlyBreakdown.new(hawl: hawl, days: result.days) }
  end

  def pending_corrections
    @pending_corrections ||= ledger.select { |entry| entry.correction? && entry.pending? }
  end

  def ledger
    @ledger ||= Zakat::LedgerEntry.where(user: user).includes(:hawl).order(paid_on: :desc, created_at: :desc).to_a
  end

  private
    def hawls
      result.hawls
    end

    def next_running_hawl
      hawls.select { |row| row.running? && row.due_on > result.as_of }.min_by(&:due_on)
    end

    def question_account_ids
      questions.filter_map(&:account_id).uniq
    end

    def display_state(hawl)
      return "due_waiting_price" if hawl.running? && hawl.due_on <= result.as_of

      hawl.state
    end

    def paid_for(hawl)
      totals_for(hawl).fetch("payment", BigDecimal("0"))
    end

    def remaining_for(hawl)
      totals = totals_for(hawl)
      value = hawl.amount_due + totals.fetch("arrears", 0) - totals.fetch("overpayment", 0) -
              totals.fetch("cancellation", 0) - totals.fetch("payment", 0)
      [ value, BigDecimal("0") ].max
    end

    def totals_for(hawl)
      totals.fetch(hawl.id, {})
    end

    # { hawl_id => { kind => amount in the hawl's currency } } for accepted rows.
    def totals
      @totals ||= Zakat::LedgerEntry.accepted.where(hawl_id: hawls.map(&:id))
                                    .group(:hawl_id, :kind)
                                    .sum(Arel.sql("COALESCE(amount_in_hawl_currency, amount)"))
                                    .each_with_object(Hash.new { |hash, key| hash[key] = {} }) do |((hawl_id, kind), amount), grouped|
        grouped[hawl_id][kind] = amount
      end
    end
end
