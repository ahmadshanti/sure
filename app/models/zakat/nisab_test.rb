# Whether holdings reach the nisab on one day, under the madhhab's combine
# rules (combine.gold_silver and combine.cash_with_metals):
#
# * by_value  -- everything is added by market value and compared with the
#                paper-money nisab (Hanafi).
# * by_parts  -- each kind counts as its share of its own nisab:
#                money / paper nisab + gold_g / gold nisab g + silver_g / silver
#                nisab g >= 1 (Maliki, Hanbali; money is measured in gold).
# * gold_only -- money is measured in gold and joins gold only; silver never
#                completes gold (Shafi'i).
#
# Gram thresholds arrive with any shortfall tolerance already taken off.
# Money is the non-metal value after debts, in the pool currency.
Zakat::NisabTest = Data.define(:mode, :paper_metal, :paper_grams, :gold_grams, :silver_grams, :gram_prices) do
  def meets?(money, gold, silver)
    case mode
    when :by_value
      money + value_of(gold, "gold") + value_of(silver, "silver") >= paper_grams * price("paper")
    when :by_parts
      money / (paper_grams * price("paper")) + gold / gold_grams + silver / silver_grams >= 1
    when :gold_only
      money / price("gold") + gold >= gold_grams || silver >= silver_grams
    end
  end

  private
    def value_of(grams, metal)
      grams.zero? ? 0 : grams * price(metal)
    end

    def price(metal)
      gram_prices.fetch(metal == "paper" ? paper_metal : metal)
    end
end
