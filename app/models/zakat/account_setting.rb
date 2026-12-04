# The zakat treatment a user chose for one account. Accounts without a row use
# Zakat::AccountSetting.default_for, and the page asks the user to review the
# defaults that depend on intent (a house to live in or to sell, shares to
# trade or to keep).
class Zakat::AccountSetting < ApplicationRecord
  belongs_to :account

  validates :treatment, inclusion: { in: Zakat::Treatment::KEYS }
  validates :account_id, uniqueness: true
  validates :zakatable_percent, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true
  validates :monthly_instalment, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validate :treatment_matches_classification

  # Types whose default rarely needs a second look.
  SETTLED_TYPES = %w[Depository Crypto CreditCard].freeze

  RETIREMENT_TAX_TREATMENTS = %i[tax_deferred tax_exempt tax_advantaged].freeze

  def self.default_treatment_key(account)
    case account.accountable_type
    when "Depository" then "cash"
    when "Crypto" then "crypto"
    when "Investment" then retirement?(account) ? "retirement" : "trading_shares"
    when "Property", "Vehicle", "OtherAsset" then "personal_use"
    when "CreditCard", "OtherLiability" then "deduct_full"
    when "Loan" then "deduct_twelve_months"
    else "excluded"
    end
  end

  def self.default_for(account)
    new(account: account, treatment: default_treatment_key(account))
  end

  def self.retirement?(account)
    accountable = account.accountable
    accountable.respond_to?(:tax_treatment) && RETIREMENT_TAX_TREATMENTS.include?(accountable.tax_treatment)
  end

  def to_treatment
    Zakat::Treatment.new(treatment, percent: zakatable_percent, monthly_instalment: instalment_amount)
  end

  # The instalment the user entered, else the loan's contracted payment.
  def instalment_amount
    return monthly_instalment if monthly_instalment.present?
    return nil unless account&.accountable.is_a?(Loan)

    account.accountable.monthly_payment&.amount
  end

  # A default the user has not confirmed and that depends on their intent.
  def needs_review?
    new_record? && !SETTLED_TYPES.include?(account.accountable_type)
  end

  private
    def treatment_matches_classification
      return if account.nil? || treatment.blank?
      return if Zakat::Treatment.keys_for(account.classification).include?(treatment)

      errors.add(:treatment, :inclusion)
    end
end
