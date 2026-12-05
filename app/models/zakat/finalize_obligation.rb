# Fixes a hawl's obligation once, on or after its due date (Command).
#
# The figures are worked out from current data (Zakat::HawlFigures) and must
# be final: a held price or an unanswered question leaves the hawl due, to be
# retried. The row is locked and checked again before it is written, so two
# runs never finalize it twice. Advances waiting for a hawl are then applied,
# oldest first (Zakat::ApplyAdvances).
class Zakat::FinalizeObligation
  Result = Data.define(:status, :hawl, :figures, :applied)

  def self.call(...)
    new(...).call
  end

  def initialize(hawl:, as_of: Date.current, resolver: Zakat::PriceResolver.new)
    @hawl = hawl
    @as_of = as_of
    @resolver = resolver
  end

  def call
    return result(:already_finalized) if @hawl.finalized?
    return result(:not_due) if @as_of < @hawl.due_on

    figures = Zakat::HawlFigures.new(hawl: @hawl, resolver: @resolver).call
    return result(figures.status, figures: figures) unless figures.status == :final

    Zakat::Hawl.transaction do
      @hawl.lock!
      return result(:already_finalized) if @hawl.finalized?

      @hawl.finalize!(amount: figures.amount, currency: figures.currency, snapshot: figures.snapshot)
      applied = Zakat::ApplyAdvances.new(hawl: @hawl, resolver: @resolver).call
      result(:finalized, figures: figures, applied: applied)
    end
  end

  private
    def result(status, figures: nil, applied: [])
      Result.new(status: status, hawl: @hawl, figures: figures, applied: applied)
    end
end
