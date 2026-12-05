# One account on one pool day: what the madhhab's rule made of it.
#
# side:   :asset or :debt
# status: :counted (adds to the pool), :deducted (a debt taken off it),
#         :excluded (the rule leaves it out), :needs_input (the user must answer
#         first), :unsupported (no ruling the engine can apply) or :held (no
#         price for that day). Only :counted and :deducted lines enter the sums.
# amount: in the pool currency, after the user's share; nil when not counted.
# offset_amount: for madhhabs that set debts against non-zakatable property
#         first, the value this line can absorb.
# decision: the Zakat::Decision behind the line, for the explanation.
Zakat::PoolLine = Data.define(:account_id, :category, :side, :status, :amount, :offset_amount, :decision) do
  def self.build(account_id:, category:, status:, side: :asset, amount: nil, offset_amount: nil, decision: nil)
    new(account_id: account_id, category: category, side: side, status: status,
        amount: amount, offset_amount: offset_amount, decision: decision)
  end

  def counted?
    status == :counted
  end

  def deducted?
    status == :deducted
  end
end
