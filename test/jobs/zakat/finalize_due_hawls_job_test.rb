require "test_helper"

class Zakat::FinalizeDueHawlsJobTest < ActiveJob::TestCase
  include ZakatTestHelper
  include SqlQueryCapture

  setup do
    ExchangeRate.delete_all
    zakat_metal_price(100, (Date.current - 500)..Date.current) # nisab 8,500 USD
    resolver = offline_resolver
    Zakat::PriceResolver.stubs(:new).returns(resolver)
  end

  test "finalizes a due hawl, skips a held one and finalizes it on a later run once the price is back" do
    ready = cash_holder(users(:empty), since: Date.current - 400)
    held = cash_holder(users(:josh), since: Date.current - 370)
    Zakat::Assessment.call(user: users(:josh))
    held_hawl = held.hawls.find_by!(state: "due")
    # No gold price on its due date or within the lookback before it.
    gap = (held_hawl.due_on - 6)..held_hawl.due_on
    ExchangeRate.where(date: gap).delete_all

    perform_enqueued_jobs { Zakat::FinalizeDueHawlsJob.perform_now }

    finalized = ready.hawls.finalized.sole
    assert_equal BigDecimal("500"), finalized.amount_due
    assert_not held_hawl.reload.finalized?
    assessment = Zakat::Assessment.call(user: users(:josh))
    assert_equal :held, assessment.status
    assert_includes assessment.blockers.map(&:rule), "due_date"

    zakat_metal_price(100, gap)
    perform_enqueued_jobs { Zakat::FinalizeDueHawlsJob.perform_now }

    assert held_hawl.reload.finalized?
    assert_equal finalized.reload.finalized_at, finalized.finalized_at
  end

  test "a failing run is logged with the user and family and left for the next day" do
    cash_holder(users(:empty), since: Date.current - 400)
    Zakat::Assessment.stubs(:call).raises(StandardError, "engine down")

    assert_nothing_raised { Zakat::FinalizeDueHawlsJob.perform_now(users(:empty)) }

    entry = DebugLogEntry.where(category: "zakat").sole
    assert_equal [ "error", users(:empty), users(:empty).family ], [ entry.level, entry.user, entry.family ]
    assert_match(/engine down/, entry.message)
  end

  test "the daily tick queues one run per enrolled user" do
    zakat_profile(:hanafi, user: users(:empty))
    zakat_profile(:maliki, user: users(:josh)).update!(disabled_at: Time.current)

    Zakat::FinalizeDueHawlsJob.perform_now

    assert_enqueued_jobs 1, only: Zakat::FinalizeDueHawlsJob
    assert_enqueued_with job: Zakat::FinalizeDueHawlsJob, args: [ users(:empty) ]
  end

  test "a user's run finalizes two Maliki hawls over the full lookback in a bounded number of queries" do
    zakat_metal_price(100, (Date.current - Zakat::LOOKBACK_DAYS)..Date.current)
    profile = zakat_profile(:maliki)
    2.times do
      account = zakat_account(Depository)
      zakat_setting(account, "cash")
      zakat_balances(account, { (Date.current - Zakat::LOOKBACK_DAYS)..(Date.current - 1061) => 0,
                                (Date.current - 1060)..Date.current => 20_000 })
    end

    queries = capture_sql_queries { Zakat::FinalizeDueHawlsJob.perform_now(zakat_user) }

    assert_equal 2, profile.hawls.finalized.count
    puts "\nFinalizeDueHawlsJob queries (Maliki, 2 accounts, 2 hawls finalized): #{queries.size}"
    assert_operator queries.size, :<=, 65
  end

  private
    def cash_holder(user, since:)
      profile = zakat_profile(:hanafi, user: user)
      account = zakat_account(Depository, user: user)
      zakat_setting(account, "cash", user: user)
      zakat_balances(account, { since - 1 => 0, since..Date.current => 20_000 })
      profile
    end
end
