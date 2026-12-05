# How one user's zakat treats one account: the zakat category of the money in
# it and the share of it the user owns.
#
# The share is never typed in: it comes from who holds the account in Sure.
# An account shared with nobody who counts it is wholly its owner's; otherwise
# the owner and every user who includes it in their finances hold equal parts,
# so the parts always add up to the whole account. A user it is shared with
# who leaves it out of their finances holds none of it. (The share_percent
# column is no longer read or written.)
#
# A setting that has not been saved is a proposal from Zakat::AccountSetting.for
# and is never treated as the user's answer.
class Zakat::AccountSetting < ApplicationRecord
  self.ignored_columns += [ "share_percent" ]

  belongs_to :account
  belongs_to :user

  CATEGORIES = %w[
    cash crypto gold silver trade_goods
    investment_trading investment_holding
    retirement_withdrawable retirement_locked
    personal_use rental_property debt excluded
  ].freeze

  # Categories that need the user's intent before they count.
  INTENT_DEPENDENT = %w[investment_trading investment_holding retirement_withdrawable retirement_locked
                        personal_use rental_property trade_goods].freeze

  LIABILITY_TYPES = %w[CreditCard Loan OtherLiability].freeze

  # Investment subtypes that are pension wrappers. Whether the money can be
  # withdrawn is always asked; the tax wrapper is never used to decide it.
  RETIREMENT_SUBTYPES = %w[
    401k roth_401k 403b 457b tsp ira roth_ira sep_ira simple_ira sipp workplace_pension_uk
    rrsp dpsp prpp lira rrif lif lrif prif rlif
  ].freeze

  validates :category, inclusion: { in: CATEGORIES }
  validates :source, inclusion: { in: %w[user subtype_map default] }
  validates :user_id, uniqueness: { scope: :account_id }
  validate :category_matches_account_side

  scope :confirmed, -> { where.not(confirmed_at: nil) }

  # The saved setting, or a proposal the user has not confirmed yet.
  def self.for(account, user)
    find_by(account: account, user: user) || propose(account, user)
  end

  def self.propose(account, user)
    category, source = proposed_category(account)
    new(account: account, user: user, category: category, source: source)
  end

  def self.proposed_category(account)
    subtype = account.accountable.try(:subtype).to_s

    case account.accountable_type
    when "Depository" then [ "cash", "default" ]
    when "Crypto" then [ "crypto", "default" ]
    when "Investment"
      if subtype == "gold" then [ "gold", "subtype_map" ]
      elsif RETIREMENT_SUBTYPES.include?(subtype) then [ "retirement_locked", "subtype_map" ]
      else [ "investment_trading", "default" ]
      end
    when "Property"
      subtype == "investment_property" ? [ "rental_property", "subtype_map" ] : [ "personal_use", "default" ]
    when "Vehicle" then [ "personal_use", "default" ]
    when *LIABILITY_TYPES then [ "debt", "default" ]
    else [ "excluded", "default" ]
    end
  end

  def confirmed?
    persisted? && confirmed_at.present?
  end

  def owner?
    account.owned_by?(user)
  end

  def liability?
    LIABILITY_TYPES.include?(account.accountable_type)
  end

  # A question the page must ask before this account can count: the intent
  # behind an account whose category depends on it.
  def needs_input?
    !confirmed? && INTENT_DEPENDENT.include?(category)
  end

  # The part of the account the user holds, from 0 to 1.
  def share_fraction
    return BigDecimal("0") if account.nil? || user_id.nil?

    counting = account.account_shares.select(&:include_in_finances)
    holds = account.owner_id == user_id || counting.any? { |share| share.user_id == user_id }
    holds ? BigDecimal("1") / (counting.size + 1) : BigDecimal("0")
  end

  def share_percent
    (share_fraction * 100).round(2)
  end

  private
    def category_matches_account_side
      return if account.nil? || category.blank?

      if liability?
        errors.add(:category, :inclusion) unless %w[debt excluded].include?(category)
      elsif category == "debt"
        errors.add(:category, :inclusion)
      end
    end
end
