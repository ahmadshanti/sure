# How much of a payment (or advance) goes to one hawl: the payment converted
# into the hawl's currency at the payment-day rate, capped at what the hawl
# still owes. amount is the part of the payment used, in its own currency.
class Zakat::Allocation
  SCALE = Zakat::Madhhab::Base::AMOUNT_SCALE

  attr_reader :amount, :in_hawl_currency

  def initialize(amount:, rate:, remaining:)
    converted = (amount * rate).round(SCALE, BigDecimal::ROUND_HALF_UP)
    if converted <= remaining
      @amount = amount
      @in_hawl_currency = converted
    else
      @in_hawl_currency = remaining
      @amount = [ (remaining / rate).round(SCALE, BigDecimal::ROUND_HALF_UP), amount ].min
    end
  end
end
