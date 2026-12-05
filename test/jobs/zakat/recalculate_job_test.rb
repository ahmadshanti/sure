require "test_helper"

class Zakat::RecalculateJobTest < ActiveJob::TestCase
  include ZakatTestHelper
  include SqlQueryCapture

  setup do
    ExchangeRate.delete_all
    @start = Date.current - 400
    @due = Zakat::HijriDate.from_date(@start).next_year.to_date
    zakat_metal_price(100, (@start - 1)..Date.current) # nisab 8,500 USD
    resolver = offline_resolver
    Zakat::PriceResolver.stubs(:new).returns(resolver)
    @profile = zakat_profile(:hanafi)
    @account = zakat_account(Depository)
    zakat_setting(@account, "cash")
    zakat_balances(@account, { @start - 1 => 0, @start..Date.current => 20_000 })
  end

  test "a back-dated change proposes a correction for a finalized hawl and moves the running estimate" do
    hawl = finalized_hawl
    zakat_balances(@account, { @start..Date.current => 24_000 })

    Zakat::RecalculateJob.perform_now(zakat_user)

    proposed = hawl.reload.ledger_entries.pending.sole
    assert_equal [ "arrears", BigDecimal("100") ], [ proposed.kind, proposed.amount ]
    assert_equal BigDecimal("500"), hawl.amount_due
    running = @profile.hawls.find_by!(state: "running")
    assert_equal @due, running.started_on
  end

  test "two requests for one user queued before a run are served by one run" do
    Zakat::Assessment.expects(:call).once

    2.times { Zakat::RecalculateJob.perform_later(zakat_user) }
    perform_enqueued_jobs

    Zakat::Assessment.expects(:call).once
    Zakat::RecalculateJob.perform_later(zakat_user)
    perform_enqueued_jobs
  end

  test "does nothing for a user who is not enrolled" do
    @profile.update!(disabled_at: Time.current)
    Zakat::Assessment.expects(:call).never

    Zakat::RecalculateJob.perform_now(zakat_user)
  end

  test "one run with two finalized hawls to recheck stays within a bounded number of queries" do
    zakat_metal_price(100, (Date.current - Zakat::LOOKBACK_DAYS)..Date.current)
    @profile.update!(madhhab: "maliki", hanafi_nisab_metal: nil)
    zakat_balances(@account, { (Date.current - Zakat::LOOKBACK_DAYS)..(Date.current - 1061) => 0,
                               (Date.current - 1060)..Date.current => 20_000 })
    Zakat::FinalizeDueHawlsJob.perform_now(zakat_user)
    assert_equal 2, @profile.hawls.finalized.count
    zakat_balances(@account, { (Date.current - 1060)..Date.current => 30_000 })

    queries = capture_sql_queries { Zakat::RecalculateJob.perform_now(zakat_user) }

    assert_equal 2, Zakat::LedgerEntry.pending.count
    puts "\nRecalculateJob queries (Maliki, 2 finalized hawls, 2 corrections proposed): #{queries.size}"
    assert_operator queries.size, :<=, 60
  end

  private
    def finalized_hawl
      Zakat::Assessment.call(user: zakat_user)
      hawl = @profile.hawls.find_by!(state: "due")
      assert_equal :finalized, Zakat::FinalizeObligation.call(hawl: hawl).status
      hawl
    end
end
