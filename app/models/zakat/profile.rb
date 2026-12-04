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

  # Team decision: gold sets the nisab for cash in every school; Hanafi users
  # choose gold or silver when they opt in.
  def nisab_metal
    hanafi? ? hanafi_nisab_metal : "gold"
  end

  def nisab_grams
    nisab_metal == "silver" ? Zakat::SILVER_NISAB_GRAMS : Zakat::GOLD_NISAB_GRAMS
  end

  def due_date_for(start_date)
    Zakat::HijriDate.from_date(start_date).next_year.to_date
  end

  private
    def default_enrolled_at
      self.enrolled_at ||= Time.current
    end
end
