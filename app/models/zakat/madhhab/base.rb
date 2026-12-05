# Steps shared by all four madhhabs. A subclass supplies the rulings (#rate
# from its policy file); the arithmetic stays the same everywhere, in
# BigDecimal and at the scale amounts are stored with (decimal(19,4)).
class Zakat::Madhhab::Base
  AMOUNT_SCALE = 4

  def zakat_on(amount)
    (BigDecimal(amount.to_s) * rate).round(AMOUNT_SCALE, BigDecimal::ROUND_HALF_UP)
  end

  def rate
    raise NotImplementedError, "#{self.class} must give the rate"
  end
end
