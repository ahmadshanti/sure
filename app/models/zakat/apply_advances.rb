# Applies the user's waiting advances to a hawl just finalized, oldest
# first, until it is paid. Each application is a payment row on the hawl
# that keeps the advance's group_key, currency and date, converted at the
# advance's payment-day rate; the advance row itself never changes. What
# is not applied stays as unallocated credit.
#
# An advance counts only if the hawl's madhhab accepts it:
# - payment.early_payment_limit (Zakat::EarlyPaymentLimit);
# - payment.overpayment_carry_forward: the leftover of a payment that also
#   paid earlier hawls moves on only where this is true.
class Zakat::ApplyAdvances
  def initialize(hawl:, resolver: Zakat::PriceResolver.new)
    @hawl = hawl
    @resolver = resolver
  end

  # The payment rows written.
  def call
    remaining = @hawl.remaining
    return [] unless remaining.positive?

    advances = eligible_advances
    applied = applied_amounts(advances)

    rows = []
    advances.each do |advance|
      break unless remaining.positive?

      left = advance.amount - applied.fetch(Zakat::LedgerEntry.application_key(advance), 0)
      next unless left.positive?

      quote = @resolver.quote(from: advance.currency, to: @hawl.currency, date: advance.paid_on)
      next if quote.held?

      row = Zakat::Allocation.new(amount: left, rate: quote.value, remaining: remaining)
      remaining -= row.in_hawl_currency
      rows << @hawl.ledger_entries.create!(
        user: advance.user, kind: "payment", amount: row.amount, currency: advance.currency,
        amount_in_hawl_currency: row.in_hawl_currency, fx_rate_used: quote.value, paid_on: advance.paid_on,
        entry_id: advance.entry_id, group_key: advance.group_key,
        idempotency_key: Zakat::LedgerEntry.application_key(advance), accepted_at: Time.current
      )
    end
    rows
  end

  private
    def policy
      Zakat::Madhhab::Policy.for(@hawl.madhhab, version: @hawl.policy_version)
    end

    def eligible_advances
      limit = Zakat::EarlyPaymentLimit.new(@hawl)
      advances = Zakat::LedgerEntry.where(user_id: @hawl.profile.user_id, kind: "advance").order(:paid_on, :created_at).lock.to_a
      advances = advances.select { |advance| limit.allows?(advance.paid_on) }
      return advances if policy.decision("payment.overpayment_carry_forward").value == true

      leftovers = Zakat::LedgerEntry.where(user_id: @hawl.profile.user_id, kind: "payment",
                                           idempotency_key: advances.map(&:idempotency_key)).distinct.pluck(:idempotency_key)
      advances.reject { |advance| leftovers.include?(advance.idempotency_key) }
    end

    def applied_amounts(advances)
      Zakat::LedgerEntry.where(user_id: @hawl.profile.user_id, idempotency_key: advances.map { |advance| Zakat::LedgerEntry.application_key(advance) })
                        .group(:idempotency_key).sum(:amount)
    end
end
