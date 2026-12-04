class CreateZakatTables < ActiveRecord::Migration[8.1]
  def change
    create_table :zakat_profiles, id: :uuid do |t|
      t.references :user, null: false, type: :uuid, index: { unique: true }, foreign_key: { on_delete: :cascade }
      t.string :nisab_standard, null: false, default: "gold"
      t.string :hawl_method, null: false, default: "hanafi"
      t.string :calendar, null: false, default: "lunar"
      t.decimal :gold_price_per_gram, precision: 19, scale: 4
      t.decimal :silver_price_per_gram, precision: 19, scale: 4
      t.string :price_currency, null: false
      t.timestamps

      t.check_constraint "nisab_standard IN ('gold', 'silver')", name: "zakat_profiles_nisab_standard_known"
      t.check_constraint "hawl_method IN ('hanafi', 'majority')", name: "zakat_profiles_hawl_method_known"
      t.check_constraint "calendar IN ('lunar', 'solar')", name: "zakat_profiles_calendar_known"
    end

    create_table :zakat_account_settings, id: :uuid do |t|
      t.references :account, null: false, type: :uuid, index: { unique: true }, foreign_key: { on_delete: :cascade }
      t.string :treatment, null: false
      t.decimal :zakatable_percent, precision: 7, scale: 4
      t.decimal :monthly_instalment, precision: 19, scale: 4
      t.timestamps

      t.check_constraint "zakatable_percent IS NULL OR (zakatable_percent >= 0 AND zakatable_percent <= 100)",
                         name: "zakat_account_settings_percent_range"
    end
  end
end
