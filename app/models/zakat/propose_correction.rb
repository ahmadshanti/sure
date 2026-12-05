# Recomputes a finalized hawl from current data and, if the figure differs
# from the obligation as it stands (amount_due with accepted arrears and
# overpayments), proposes the difference as a pending arrears or
# overpayment row with both figures in the reason (Command). The hawl and
# its snapshot are never changed; the row counts only once the user
# accepts it.
#
# Proposing the same recomputed figure again returns the row already
# proposed. A hawl current data no longer makes due is recomputed as owing
# nothing, so the user is asked to review the whole amount.
class Zakat::ProposeCorrection
  Result = Data.define(:status, :entry, :recorded, :recomputed)

  def self.call(...)
    new(...).call
  end

  def initialize(hawl:, resolver: Zakat::PriceResolver.new)
    raise ArgumentError, "hawl #{hawl.id} is not finalized" unless hawl.finalized?

    @hawl = hawl
    @resolver = resolver
  end

  def call
    figures = Zakat::HawlFigures.new(hawl: @hawl, resolver: @resolver).call
    return result(figures.status) unless %i[final not_due].include?(figures.status)

    recomputed = in_hawl_currency(figures)
    return result(:held) if recomputed.nil?

    recorded = standing_obligation
    difference = recomputed - recorded
    return result(:unchanged, recorded: recorded, recomputed: recomputed) if difference.zero?

    entry = find_or_propose(difference, recorded, recomputed)
    result(:proposed, entry: entry, recorded: recorded, recomputed: recomputed)
  end

  private
    def result(status, entry: nil, recorded: nil, recomputed: nil)
      Result.new(status: status, entry: entry, recorded: recorded, recomputed: recomputed)
    end

    def in_hawl_currency(figures)
      amount = figures.status == :final ? figures.amount : BigDecimal("0")
      return amount if figures.currency == @hawl.currency || amount.zero?

      quote = @resolver.quote(from: figures.currency, to: @hawl.currency, date: @hawl.due_on)
      quote.held? ? nil : (amount * quote.value).round(Zakat::Madhhab::Base::AMOUNT_SCALE, BigDecimal::ROUND_HALF_UP)
    end

    def standing_obligation
      totals = @hawl.accepted_entries.where(kind: %w[arrears overpayment]).group(:kind).sum(:amount)
      @hawl.amount_due + totals.fetch("arrears", 0) - totals.fetch("overpayment", 0)
    end

    def find_or_propose(difference, recorded, recomputed)
      key = "correction:#{recomputed.to_s('F')}"
      @hawl.ledger_entries.find_by(idempotency_key: key) ||
        @hawl.ledger_entries.create!(
          user_id: @hawl.profile.user_id, kind: difference.positive? ? "arrears" : "overpayment",
          amount: difference.abs, currency: @hawl.currency, paid_on: Date.current, idempotency_key: key,
          reason: I18n.t("zakat.corrections.recomputed", recorded: recorded.to_s("F"), recomputed: recomputed.to_s("F"),
                                                         currency: @hawl.currency)
        )
    end
end
