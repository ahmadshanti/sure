# What the payment form may offer and accept for one user. The currency must
# come from this list, a linked transaction must be one of the user's own
# (in an account that counts in their finances), and the idempotency key
# must be the UUID the server put in the form, so a client cannot reuse the
# keys the engine writes itself ("advance:...", "correction:...").
class Zakat::PaymentOptions
  UUID = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/
  LINKABLE_LIMIT = 50

  def initialize(user:)
    @user = user
  end

  def currencies
    @currencies ||= ([ @user.family.primary_currency_code ] + accounts.distinct.pluck(:currency)).uniq
  end

  # Recent transactions the user may link a payment to.
  def linkable_entries
    Entry.where(account_id: accounts.select(:id), entryable_type: "Transaction")
         .order(date: :desc, created_at: :desc).limit(LINKABLE_LIMIT)
  end

  def new_idempotency_key
    SecureRandom.uuid
  end

  # The keyword arguments for Zakat::RecordPayment, or nil when the form is
  # not acceptable.
  def parse(params)
    amount = parse_amount(params[:amount])
    paid_on = parse_date(params[:paid_on])
    return nil unless amount&.positive? && paid_on && paid_on <= Date.current
    return nil unless currencies.include?(params[:currency]) && UUID.match?(params[:idempotency_key].to_s)

    entry = linkable_entries.unscope(:limit, :order).find_by(id: params[:entry_id]) if params[:entry_id].present?
    { amount: amount, currency: params[:currency], paid_on: paid_on, idempotency_key: params[:idempotency_key], entry: entry }
  end

  private
    def accounts
      Account.where(id: @user.family.accounts.included_in_finances_for(@user).select(:id))
    end

    def parse_amount(value)
      BigDecimal(value.to_s)
    rescue ArgumentError
      nil
    end

    def parse_date(value)
      Date.iso8601(value.to_s)
    rescue Date::Error
      nil
    end
end
