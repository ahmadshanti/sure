# How one user's zakat treats one account: the zakat category of the money in
# it and the share of it the user owns. Sure has no ownership percentages, so
# the owner starts at 100% and anyone the account is shared with must state
# their share before it counts (docs/zakat-architecture.md, D4). Once one of
# them has, the owner is asked as well.
#
# A setting that has not been saved is a proposal from Zakat::AccountSetting.for
# and is never treated as the user's answer.
class Zakat::AccountSetting < ApplicationRecord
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
  validates :share_percent, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :user_id, uniqueness: { scope: :account_id }
  validate :category_matches_account_side
  validate :shares_do_not_exceed_whole_account

  scope :confirmed, -> { where.not(confirmed_at: nil) }

  # The saved setting, or a proposal the user has not confirmed yet.
  def self.for(account, user)
    find_by(account: account, user: user) || propose(account, user)
  end

  # The owner starts at 100% until someone the account is shared with states
  # a share; from then on the owner is asked too, so the shares are never
  # counted as more than the whole account. others_share: the other users'
  # saved shares, when the caller has already loaded them.
  def self.propose(account, user, others_share: nil)
    category, source = proposed_category(account)
    share = if account.owned_by?(user)
      others_share ||= where(account: account).where.not(user: user).sum(:share_percent)
      others_share.zero? ? 100 : nil
    end
    new(account: account, user: user, category: category, source: source, share_percent: share)
  end

  # account id => the saved shares of users other than this one.
  def self.others_shares(account_ids, user)
    where(account_id: account_ids).where.not(user: user).group(:account_id).sum(:share_percent)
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

  # A question the page must ask before this account can count: the user's
  # share of an account shared with them, or the intent behind an account
  # whose category depends on it.
  def needs_input?
    return false if confirmed?
    return true if share_percent.nil?

    INTENT_DEPENDENT.include?(category)
  end

  def share_fraction
    (share_percent || 0).to_d / 100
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

    def shares_do_not_exceed_whole_account
      return if account_id.nil? || share_percent.nil?

      others = self.class.where(account_id: account_id).where.not(id: id).sum(:share_percent)
      errors.add(:share_percent, :less_than_or_equal_to, count: 100 - others) if others + share_percent > 100
    end
end
