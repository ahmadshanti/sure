# How early money may be paid and still count toward a hawl, from the
# hawl's madhhab (payment.early_payment_limit): several_years (any time),
# 1_year or 1_month, counted in hijri months back from the due date. A
# limit the engine does not know accepts nothing, so zakat is not missed.
class Zakat::EarlyPaymentLimit
  MONTHS = { "1_year" => 12, "1_month" => 1 }.freeze

  def initialize(hawl)
    @hawl = hawl
  end

  def allows?(paid_on)
    case limit
    when "several_years" then true
    when *MONTHS.keys then paid_on >= earliest
    else false
    end
  end

  private
    def limit
      @limit ||= Zakat::Madhhab::Policy.for(@hawl.madhhab, version: @hawl.policy_version)
                                       .decision("payment.early_payment_limit").value
    end

    def earliest
      @earliest ||= Zakat::HijriDate.from_date(@hawl.due_on).shift_months(-MONTHS.fetch(limit)).to_date
    end
end
