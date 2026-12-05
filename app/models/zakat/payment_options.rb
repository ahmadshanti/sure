# What the payment form may offer and accept for one user. A payment is never
# typed in: the user picks a transaction from their own accounts (in an
# account that counts in their finances), and its amount, currency and date
# are the payment's. Only money going out, dated today or earlier, can be
# picked.
#
# The transaction's id is the idempotency key, so the same transaction is
# recorded once however often it is submitted, and a transaction already
# recorded is no longer offered.
class Zakat::PaymentOptions
  LINKABLE_LIMIT = 50

  def initialize(user:)
    @user = user
  end

  # Recent outgoing transactions not recorded as zakat yet.
  def linkable_entries
    linkable.order(date: :desc, created_at: :desc).limit(LINKABLE_LIMIT)
  end

  # The keyword arguments for Zakat::RecordPayment, or nil when the chosen
  # transaction cannot be recorded.
  def parse(params)
    entry = linkable.find_by(id: params[:entry_id]) if params[:entry_id].present?
    return nil if entry.nil?

    { amount: entry.amount, currency: entry.currency, paid_on: entry.date, idempotency_key: entry.id, entry: entry }
  end

  private
    def linkable
      Entry.where(account_id: accounts.select(:id), entryable_type: "Transaction")
           .where("entries.amount > 0").where(date: ..Date.current)
           .where.not(id: Zakat::LedgerEntry.where(user: @user).where.not(entry_id: nil).select(:entry_id))
    end

    def accounts
      Account.where(id: @user.family.accounts.included_in_finances_for(@user).select(:id))
    end
end
