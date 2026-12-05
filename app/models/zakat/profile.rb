# A user's opt-in to zakat and the madhhab whose rulings apply. Zakat is owed
# by a person, so the profile belongs to a user rather than to the family.
# There are no prices here: gold and silver are priced on the server.
class Zakat::Profile < ApplicationRecord
  belongs_to :user
  has_many :hawls, class_name: "Zakat::Hawl", foreign_key: :profile_id, inverse_of: :profile, dependent: :destroy

  validates :madhhab, inclusion: { in: Zakat::MADHHABS }
  validates :hanafi_nisab_metal, inclusion: { in: Zakat::NISAB_METALS }, if: :hanafi?
  validates :hanafi_nisab_metal, absence: true, unless: :hanafi?
  validates :policy_version, :enrolled_at, presence: true

  scope :active, -> { where(disabled_at: nil) }

  # Enrolled profiles whose pool includes the account: its owner's, and those
  # of users it is shared with who count it in their finances (the users
  # Account.included_in_finances_for returns it for).
  scope :counting, ->(account) {
    sharers = AccountShare.where(account_id: account.id, include_in_finances: true).select(:user_id)
    active.where(user_id: account.owner_id).or(active.where(user_id: sharers))
  }

  before_validation :default_enrolled_at

  def self.for(user)
    find_or_initialize_by(user: user)
  end

  def enrolled?
    persisted? && disabled_at.nil?
  end

  def hanafi?
    madhhab == "hanafi"
  end

  # The rulings of the chosen madhhab: nisab metal and grams, rate and the
  # rest come from there, never from the profile.
  def policy
    Zakat::Madhhab::Policy.for(madhhab, version: policy_version)
  end

  private
    def default_enrolled_at
      self.enrolled_at ||= Time.current
    end
end
