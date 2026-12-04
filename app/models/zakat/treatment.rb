# How one account counts towards zakat, and the rule behind it.
#
# Each treatment turns an account's balance on a day into the amount it adds
# to (assets) or takes from (deductible debts) net zakatable wealth. The keys
# are stored on Zakat::AccountSetting, and docs/zakat.md lists the source of
# every rule.
class Zakat::Treatment
  # Market value of long-term shares that NZF's proxy counts as the company's
  # zakatable assets, when the balance sheets are not looked through.
  LONG_TERM_PROXY_PERCENT = BigDecimal("25")
  # Twelve monthly instalments of a long-term debt may be deducted.
  INSTALMENT_MONTHS = 12

  Definition = Struct.new(:key, :side, :percent_input, :instalment_input, :sources, keyword_init: true)

  DEFINITIONS = [
    Definition.new(key: "cash", side: :asset, sources: %w[hawl_hadith nisab_gold nisab_silver aaoifi_35]),
    Definition.new(key: "crypto", side: :asset, sources: %w[nzf_crypto]),
    Definition.new(key: "gold_silver", side: :asset, sources: %w[aaoifi_35 nzf_jewellery]),
    Definition.new(key: "trade_goods", side: :asset, sources: %w[islamqa_personal_use trade_goods]),
    Definition.new(key: "trading_shares", side: :asset, sources: %w[nzf_shares]),
    Definition.new(key: "long_term_shares", side: :asset, percent_input: true, sources: %w[nzf_shares aaoifi_35]),
    Definition.new(key: "retirement", side: :asset, percent_input: true, sources: %w[amja_retirement]),
    Definition.new(key: "custom_percent", side: :asset, percent_input: true, sources: []),
    Definition.new(key: "personal_use", side: :asset, sources: %w[islamqa_personal_use]),
    Definition.new(key: "excluded", side: :any, sources: []),
    Definition.new(key: "deduct_full", side: :liability, sources: %w[nzf_debts]),
    Definition.new(key: "deduct_twelve_months", side: :liability, instalment_input: true, sources: %w[nzf_debts seekers_long_term_debt]),
    Definition.new(key: "not_deducted", side: :liability, sources: %w[zakat_org_mortgage])
  ].index_by(&:key).freeze

  KEYS = DEFINITIONS.keys.freeze

  def self.find(key)
    DEFINITIONS.fetch(key.to_s)
  end

  def self.keys_for(classification)
    side = classification.to_s == "liability" ? :liability : :asset
    DEFINITIONS.values.select { |definition| definition.side == side || definition.side == :any }.map(&:key)
  end

  attr_reader :key, :percent, :monthly_instalment

  # percent: BigDecimal 0..100 for treatments that take one.
  # monthly_instalment: BigDecimal in the account's currency, for
  # deduct_twelve_months.
  def initialize(key, percent: nil, monthly_instalment: nil)
    @definition = self.class.find(key)
    @key = key.to_s
    @percent = percent
    @monthly_instalment = monthly_instalment
  end

  def sources
    @definition.sources
  end

  def percent_input?
    @definition.percent_input.present?
  end

  def instalment_input?
    @definition.instalment_input.present?
  end

  def liability?
    @definition.side == :liability
  end

  # The signed contribution, in the account's currency, of a balance:
  # balance - the account's end balance (owed amount for a liability)
  # cash    - the cash part of it (investment accounts)
  def contribution(balance:, cash: BigDecimal("0"))
    case key
    when "cash", "crypto", "gold_silver", "trade_goods", "trading_shares"
      balance
    when "long_term_shares"
      holdings = balance - cash
      cash + holdings * fraction
    when "retirement", "custom_percent"
      balance * fraction
    when "deduct_full"
      -positive(balance)
    when "deduct_twelve_months"
      -[ positive(balance), positive(monthly_instalment.to_d) * INSTALMENT_MONTHS ].min
    else
      BigDecimal("0")
    end
  end

  # The share of the balance that counts, for display.
  def fraction
    (percent.presence || default_percent).to_d / 100
  end

  def default_percent
    key == "long_term_shares" ? LONG_TERM_PROXY_PERCENT : BigDecimal("100")
  end

  private
    def positive(amount)
      amount.positive? ? amount : BigDecimal("0")
    end
end
