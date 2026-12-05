# - zakat_profiles.nisab_reached_on: the date the user's current hawl chain
#   began, as the user stated it. It answers "when did you first reach the
#   nisab?" when Sure's history starts above the nisab, and it is set when the
#   madhhab changes (the continued hawl's start, or the restart date). The
#   hawl engine works out hawls from this date instead of guessing.
# - The hawl key gains the madhhab: a hawl continued under a new madhhab keeps
#   the old one's start date (and, between two lot madhhabs, its lot key),
#   while the old row stays as it was.
class AddNisabReachedOnToZakatProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :zakat_profiles, :nisab_reached_on, :date

    remove_index :zakat_hawls, %i[profile_id lot_key started_on], unique: true
    add_index :zakat_hawls, %i[profile_id madhhab lot_key started_on], unique: true,
              name: "index_zakat_hawls_on_profile_madhhab_lot_start"
  end
end
