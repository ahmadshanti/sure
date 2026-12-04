# A user's zakat choices: which metal sets the nisab, today's metal prices,
# which ruling decides whether a dip below the nisab ends the year, and
# whether the year is lunar or solar. Zakat is owed by a person, so the
# profile belongs to a user rather than to the family.
class Zakat::Profile < ApplicationRecord
  belongs_to :user

  validates :nisab_standard, inclusion: { in: Zakat::NISAB_STANDARDS }
  validates :hawl_method, inclusion: { in: Zakat::HAWL_METHODS }
  validates :calendar, inclusion: { in: Zakat::CALENDARS }
  validates :gold_price_per_gram, :silver_price_per_gram,
            numericality: { greater_than: 0 }, allow_nil: true
  validates :price_currency, presence: true
  validate :selected_metal_has_price

  def self.for(user)
    find_or_initialize_by(user: user) do |profile|
      profile.price_currency = user.family.primary_currency_code
    end
  end

  def nisab_grams
    nisab_standard == "silver" ? Zakat::SILVER_NISAB_GRAMS : Zakat::GOLD_NISAB_GRAMS
  end

  def price_per_gram
    nisab_standard == "silver" ? silver_price_per_gram : gold_price_per_gram
  end

  def ready?
    persisted? && price_per_gram.present?
  end

  # The nisab in the price currency.
  def nisab_money
    return nil if price_per_gram.blank?

    Money.new(nisab_grams * price_per_gram, price_currency)
  end

  def rate
    calendar == "solar" ? Zakat::SOLAR_RATE : Zakat::LUNAR_RATE
  end

  def due_date_for(start_date)
    if calendar == "solar"
      start_date.next_year
    else
      Zakat::HijriDate.from_date(start_date).next_year.to_date
    end
  end

  private
    def selected_metal_has_price
      return if price_per_gram.present?

      attribute = nisab_standard == "silver" ? :silver_price_per_gram : :gold_price_per_gram
      errors.add(attribute, :blank)
    end
end
