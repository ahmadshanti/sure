class AddRejectedAtToZakatLedgerEntries < ActiveRecord::Migration[8.1]
  def change
    add_column :zakat_ledger_entries, :rejected_at, :datetime
    add_check_constraint :zakat_ledger_entries, "accepted_at IS NULL OR rejected_at IS NULL",
                         name: "zakat_ledger_entries_accepted_or_rejected"
  end
end
