# Four tables hold everything zakat needs (docs/zakat-architecture.md, section 5):
#
# - zakat_profiles: the user's opt-in and madhhab. No prices: gold and silver
#   come from the server as XAU/XAG exchange rates.
# - zakat_account_settings: per account and user, the zakat category and the
#   user's ownership share.
# - zakat_hawls: one row per lunar year (and per lot where the madhhab gives
#   new money its own year). Holds the obligation fixed on the due date and the
#   snapshot of every input used.
# - zakat_ledger_entries: append-only payments, advances and corrections.
class CreateZakatTables < ActiveRecord::Migration[8.1]
  MADHHABS = %w[hanafi maliki shafii hanbali].freeze

  def change
    create_table :zakat_profiles, id: :uuid do |t|
      t.references :user, null: false, type: :uuid, index: { unique: true }, foreign_key: { on_delete: :cascade }
      t.string :madhhab, null: false
      t.string :hanafi_nisab_metal
      t.string :policy_version, null: false, default: "v1"
      t.datetime :enrolled_at, null: false
      t.datetime :disabled_at
      t.timestamps

      t.check_constraint "madhhab IN ('hanafi', 'maliki', 'shafii', 'hanbali')", name: "zakat_profiles_madhhab_known"
      t.check_constraint "(madhhab = 'hanafi' AND hanafi_nisab_metal IN ('gold', 'silver')) OR (madhhab <> 'hanafi' AND hanafi_nisab_metal IS NULL)",
                         name: "zakat_profiles_hanafi_metal_only_for_hanafi"
    end

    create_table :zakat_account_settings, id: :uuid do |t|
      t.references :account, null: false, type: :uuid, foreign_key: { on_delete: :cascade }
      t.references :user, null: false, type: :uuid, foreign_key: { on_delete: :cascade }
      t.string :category, null: false
      t.decimal :share_percent, precision: 7, scale: 4, null: false, default: 100
      t.string :source, null: false, default: "user"
      t.datetime :confirmed_at
      t.timestamps

      t.index [ :account_id, :user_id ], unique: true
      t.check_constraint "share_percent >= 0 AND share_percent <= 100", name: "zakat_account_settings_share_range"
      t.check_constraint "source IN ('user', 'subtype_map', 'default')", name: "zakat_account_settings_source_known"
    end

    create_table :zakat_hawls, id: :uuid do |t|
      t.references :profile, null: false, type: :uuid, foreign_key: { to_table: :zakat_profiles, on_delete: :cascade }
      t.references :continued_from, type: :uuid, foreign_key: { to_table: :zakat_hawls, on_delete: :nullify }
      t.string :lot_key, null: false, default: "main"
      t.string :madhhab, null: false
      t.string :policy_version, null: false
      t.date :started_on, null: false
      t.string :started_on_hijri, null: false
      t.date :due_on, null: false
      t.string :state, null: false, default: "running"
      t.date :broken_on
      t.string :break_reason
      t.decimal :amount_due, precision: 19, scale: 4
      t.string :currency
      t.jsonb :snapshot
      t.string :checksum
      t.datetime :finalized_at
      t.decimal :saved_amount, precision: 19, scale: 4, null: false, default: 0
      t.timestamps

      t.index [ :profile_id, :lot_key, :started_on ], unique: true
      t.index [ :state, :due_on ]
      t.check_constraint "state IN ('running', 'broken', 'due', 'finalized')", name: "zakat_hawls_state_known"
      t.check_constraint "madhhab IN ('hanafi', 'maliki', 'shafii', 'hanbali')", name: "zakat_hawls_madhhab_known"
      t.check_constraint "state <> 'finalized' OR (amount_due IS NOT NULL AND currency IS NOT NULL AND snapshot IS NOT NULL AND finalized_at IS NOT NULL)",
                         name: "zakat_hawls_finalized_has_obligation"
      t.check_constraint "amount_due IS NULL OR amount_due >= 0", name: "zakat_hawls_amount_due_not_negative"
      t.check_constraint "saved_amount >= 0", name: "zakat_hawls_saved_amount_not_negative"
    end

    create_table :zakat_ledger_entries, id: :uuid do |t|
      t.references :user, null: false, type: :uuid, foreign_key: { on_delete: :cascade }
      t.references :hawl, type: :uuid, foreign_key: { to_table: :zakat_hawls, on_delete: :cascade }
      t.references :entry, type: :uuid, foreign_key: { on_delete: :nullify }
      t.string :kind, null: false
      t.decimal :amount, precision: 19, scale: 4, null: false
      t.string :currency, null: false
      t.decimal :amount_in_hawl_currency, precision: 19, scale: 4
      t.decimal :fx_rate_used, precision: 24, scale: 10
      t.date :paid_on, null: false
      t.uuid :group_key, null: false
      t.string :idempotency_key, null: false
      t.text :reason
      t.datetime :accepted_at
      t.timestamps

      t.index [ :user_id, :idempotency_key, :hawl_id ], unique: true, nulls_not_distinct: true,
              name: "index_zakat_ledger_entries_idempotency"
      t.index :group_key
      t.check_constraint "kind IN ('payment', 'advance', 'arrears', 'overpayment', 'cancellation')", name: "zakat_ledger_entries_kind_known"
      t.check_constraint "amount > 0", name: "zakat_ledger_entries_amount_positive"
      t.check_constraint "kind = 'advance' OR hawl_id IS NOT NULL", name: "zakat_ledger_entries_hawl_required"
    end
  end
end
