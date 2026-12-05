# Records zakat the user paid (Command). The payment goes to finalized hawls
# with something left to pay that accept a payment made that day
# (Zakat::EarlyPaymentLimit), the oldest due date first (team decision),
# one ledger row per hawl, all sharing one group_key. A payment in another
# currency is converted at the payment-day rate from the server; the
# obligation itself never changes.
#
# Paying an earlier year can change a later year that was reduced by the
# zakat then unpaid; that year gets a pending correction.
#
# Without a rate for the payment day nothing is recorded (status :held).
# The idempotency key makes a repeated request return the rows it first
# wrote (unique index on user, key and hawl).
class Zakat::RecordPayment
  Result = Data.define(:status, :entries)

  # No rate for the payment day: nothing is written.
  class PriceHeld < StandardError; end

  def self.call(...)
    new(...).call
  end

  def initialize(user:, amount:, currency:, paid_on:, idempotency_key:, entry: nil, resolver: Zakat::PriceResolver.new)
    @user = user
    @amount = BigDecimal(amount.to_s)
    @currency = currency
    @paid_on = paid_on
    @idempotency_key = idempotency_key
    @entry = entry
    @resolver = resolver
  end

  def call
    existing = existing_entries
    return Result.new(status: :duplicate, entries: existing) if existing.any?

    recorded = record
    retest_later_years(recorded.entries)
    recorded
  rescue PriceHeld
    Result.new(status: :held, entries: [])
  rescue ActiveRecord::RecordNotUnique
    # The same key recorded by a concurrent request: return its rows.
    Result.new(status: :duplicate, entries: existing_entries)
  end

  private
    def existing_entries
      Zakat::LedgerEntry.where(user: @user, idempotency_key: @idempotency_key).order(:created_at).to_a
    end

    def record
      group_key = SecureRandom.uuid
      left = @amount
      entries = []

      Zakat::Hawl.transaction do
        open_hawls.each do |hawl|
          break unless left.positive?

          remaining = hawl.remaining
          next unless remaining.positive? && Zakat::EarlyPaymentLimit.new(hawl).allows?(@paid_on)

          quote = @resolver.quote(from: @currency, to: hawl.currency, date: @paid_on)
          raise PriceHeld if quote.held?

          allocation = Zakat::Allocation.new(amount: left, rate: quote.value, remaining: remaining)
          left -= allocation.amount
          entries << row(kind: "payment", hawl: hawl, group_key: group_key, amount: allocation.amount,
                         in_hawl_currency: allocation.in_hawl_currency, rate: quote.value)
        end

        entries << row(kind: "advance", group_key: group_key, amount: left) if left.positive?
      end

      Result.new(status: :recorded, entries: entries)
    end

    # A later year whose base was reduced by zakat then still owed
    # (arrears.prior_zakat_reduces_later_base) was worked out with this
    # payment missing, when it was made before that year's due date. Its
    # recomputed figure goes to the user as a pending correction; with
    # Maliki detail.arrears.order this also re-tests the later year's nisab.
    def retest_later_years(entries)
      paid_due_dates = entries.filter_map { |entry| entry.hawl&.due_on }
      return if paid_due_dates.empty?

      Zakat::Hawl.finalized.joins(:profile).where(zakat_profiles: { user_id: @user.id })
                 .where("zakat_hawls.due_on > ?", [ paid_due_dates.min, @paid_on ].max)
                 .where("(zakat_hawls.snapshot -> 'prior_zakat' ->> 'unpaid')::numeric > 0")
                 .oldest_due_first
                 .each { |hawl| Zakat::ProposeCorrection.call(hawl: hawl, resolver: @resolver) }
    end

    def open_hawls
      Zakat::Hawl.finalized.joins(:profile).where(zakat_profiles: { user_id: @user.id }).oldest_due_first.lock
    end

    def row(kind:, group_key:, amount:, hawl: nil, in_hawl_currency: nil, rate: nil)
      Zakat::LedgerEntry.create!(
        user: @user, hawl: hawl, kind: kind, amount: amount, currency: @currency,
        amount_in_hawl_currency: in_hawl_currency, fx_rate_used: rate, paid_on: @paid_on, entry: @entry,
        group_key: group_key, idempotency_key: @idempotency_key, accepted_at: Time.current
      )
    end
end
