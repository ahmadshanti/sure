# zakat_profiles.recalculated_at: when the last zakat recalculation that
# finished began. Zakat::RecalculateJob skips a request queued before that
# moment, since that run already read everything the request could have
# changed; several syncs in a row then cost one recalculation per user.
class AddRecalculatedAtToZakatProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :zakat_profiles, :recalculated_at, :datetime
  end
end
