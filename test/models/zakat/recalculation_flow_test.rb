require "test_helper"

# End to end, the brief's third requirement: a change to earlier records,
# written through Sure's own entries and account sync, updates the running
# hawl and proposes a correction for a finalized one. Nothing is stubbed
# between the entry and the assessment except the price providers (offline;
# every price is stored).
class Zakat::RecalculationFlowTest < ActiveSupport::TestCase
  include ZakatTestHelper
  include EntriesTestHelper
  include ActiveJob::TestHelper

  setup do
    ExchangeRate.delete_all
    resolver = offline_resolver # built before the stub, which would return nil to it
    Zakat::PriceResolver.stubs(:new).returns(resolver)
    @today = Date.current
    zakat_metal_price(100, (@today - Zakat::LOOKBACK_DAYS)..@today) # nisab 85 g x 100 = 8,500 USD

    @profile = zakat_profile(:hanafi)
    @account = zakat_account(Depository)
    zakat_setting(@account, "cash")
    create_valuation(account: @account, date: @today - 410, amount: 0, kind: "opening_anchor")
    @deposit = create_transaction(account: @account, date: @today - 400, amount: -20_000, name: "Savings")
    sync!

    # The first hawl (from the deposit) fell due about 46 days ago; fix it.
    Zakat::Assessment.call(user: zakat_user, resolver: offline_resolver)
    @finalized = @profile.hawls.where(state: "due").sole
    Zakat::FinalizeObligation.call(hawl: @finalized, as_of: @today, resolver: offline_resolver)
    @finalized.reload
  end

  test "an entry back-dated 8 months, then synced, moves the running hawl and proposes arrears for the finalized one" do
    # By hand: 2.5% of 20,000 = 500 due; the running hawl expects 500 too.
    assert_equal BigDecimal("500"), @finalized.amount_due
    assert_equal BigDecimal("500"), assess.expected

    create_transaction(account: @account, date: @today - 240, amount: -4_000, name: "Back-dated deposit")
    sync!

    # By hand: 24,000 on both due dates; 2.5% = 600, so 100 more for the
    # finalized hawl, which itself stays fixed at 500.
    assert_equal BigDecimal("600"), assess.expected
    correction = @finalized.ledger_entries.where(kind: "arrears").sole
    assert_equal BigDecimal("100"), correction.amount
    assert_nil correction.accepted_at
    assert_equal BigDecimal("500"), @finalized.reload.amount_due
  end

  test "deleting the deposit, then syncing, drops the running hawl and proposes an overpayment" do
    @deposit.destroy!
    sync!

    # By hand: nothing held, so no hawl runs and the 500 fixed on the due
    # date is proposed back as an overpayment; the obligation stays 500.
    assert_equal BigDecimal("0"), assess.expected
    correction = @finalized.ledger_entries.where(kind: "overpayment").sole
    assert_equal BigDecimal("500"), correction.amount
    assert_equal BigDecimal("500"), @finalized.reload.amount_due
  end

  test "a CSV import of a back-dated deposit, then synced, proposes arrears for the finalized one" do
    import = zakat_user.family.imports.create!(
      type: "TransactionImport", account: @account,
      raw_file_str: "date,name,amount\n#{(@today - 240).iso8601},Imported deposit,4000\n",
      date_col_label: "date", name_col_label: "name", amount_col_label: "amount", date_format: "%Y-%m-%d",
      amount_type_strategy: "signed_amount", signage_convention: "inflows_positive"
    )
    import.generate_rows_from_csv
    import.reload.publish
    assert_equal "complete", import.reload.status
    sync! # the import queued a family sync; this account's part of it

    # By hand: as for the back-dated entry, 24,000 x 2.5% = 600; 100 more.
    assert_equal BigDecimal("600"), assess.expected
    assert_equal BigDecimal("100"), @finalized.ledger_entries.where(kind: "arrears").sole.amount
  end

  private
    def sync!
      perform_enqueued_jobs(only: Zakat::RecalculateJob) { @account.syncs.create!.perform }
    end

    def assess
      Zakat::Assessment.call(user: zakat_user, resolver: offline_resolver)
    end
end
