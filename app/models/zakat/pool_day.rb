# The user's zakatable holdings on one day, in the pool currency.
#
# assets_value:    every counted line, before debts.
# debt_deduction:  what the madhhab takes off for debts that day.
# zakatable_value: assets_value - debt_deduction.
# nisab_value:     the paper-money nisab (grams x that day's gram price).
# money_value, gold_grams, silver_grams: the parts the nisab test combines.
# new_money:       inflows that are not internal transfers (salary, gifts):
#                  each opens its own lot where the madhhab separates lots.
# spending:        money that left the pool; it reduces the oldest lot first.
# flags:           :held (a price is missing), :needs_input, :unsupported.
Zakat::PoolDay = Data.define(
  :date, :currency, :assets_value, :debt_deduction, :zakatable_value, :nisab_value,
  :money_value, :gold_grams, :silver_grams, :nisab_test, :lines, :flags, :new_money, :spending
) do
  def held?
    flags.include?(:held)
  end

  # true or false; nil when it cannot be decided (a missing price or a
  # combine rule the engine cannot apply).
  def meets_nisab?
    meets_nisab_without?(0)
  end

  # Whether the day would reach the nisab without this much of its money,
  # e.g. without the day's new money.
  def meets_nisab_without?(amount)
    return nil if held? || nisab_test.nil?

    nisab_test.meets?(money_value - amount, gold_grams, silver_grams)
  end

  # A day on which Sure holds a balance for at least one account.
  def recorded?
    lines.any?
  end
end
