require "test_helper"

RakeTaskTestHelper.load_task("zakat:demo", "zakat_demo")

class ZakatDemoTest < ActiveSupport::TestCase
  setup do
    RakeTaskTestHelper.prepare("zakat:demo")
  end

  test "running the demo twice leaves the same rows" do
    run_demo
    first = row_counts
    run_demo

    assert_equal first, row_counts
    assert_operator first[Zakat::Hawl], :>, 0
  end

  test "the demo has a broken, a finalized and a running hawl, and open questions" do
    output = run_demo

    profile = Zakat::Profile.find_by!(user: demo_user)
    assert_equal "maliki", profile.madhhab
    assert_equal %w[broken finalized running], profile.hawls.order(:started_on).pluck(:state)
    assert_includes output, Demo::ZakatGenerator::EMAIL

    result = assess
    assert_equal :needs_input, result.status
    assert_equal %w[category], result.blockers.select { |b| b.kind == :needs_input }.map(&:rule).sort
  end

  test "the finalized hawl has two payments on two dates and a pending correction" do
    run_demo

    hawl = Zakat::Profile.find_by!(user: demo_user).hawls.finalized.sole
    payments = hawl.ledger_entries.where(kind: "payment").order(:paid_on).to_a
    assert_equal 2, payments.size
    assert_operator payments.first.paid_on, :<, payments.last.paid_on
    assert_equal %w[USD EUR], payments.map(&:currency)
    # By hand: Maliki nisab 85 g x 100 = 8,500; 2.5% of 12,000 = 300 due.
    # Paid 120 USD + 100 EUR x 1.08 = 228, so 72 remains.
    assert_equal BigDecimal("300"), hawl.amount_due
    assert_equal BigDecimal("72"), hawl.remaining

    dashboard = Zakat::Dashboard.new(result: assess, user: demo_user)
    correction = dashboard.pending_corrections.sole
    assert_equal hawl, correction.hawl
    assert_equal "arrears", correction.kind
    # By hand: 14,000 after the back-dated change x 2.5% = 350, so 50 more.
    assert_equal BigDecimal("50"), correction.amount
  end

  test "a zakat transaction waits to be recorded live and pays exactly what remains after the correction" do
    run_demo
    dashboard = Zakat::Dashboard.new(result: assess, user: demo_user)
    dashboard.pending_corrections.each { |entry| entry.update!(accepted_at: Time.current) }

    options = Zakat::PaymentOptions.new(user: demo_user)
    charity = options.linkable_entries.find_by!(name: "Zakat — charity")
    Zakat::RecordPayment.call(user: demo_user, **options.parse(entry_id: charity.id), resolver: Zakat::PriceResolver.new(providers: {}))

    assert_equal BigDecimal("0"), Zakat::Profile.find_by!(user: demo_user).hawls.finalized.sole.remaining
  end

  test "the second user's history starts above the nisab, even after a sync: his hawl starts on its first day without asking" do
    output = run_demo
    yusuf = User.find_by!(email: Demo::ZakatGenerator::START_EMAIL)
    first_day = Date.current - Demo::ZakatGenerator::HISTORY_START

    Account.where(owner: yusuf).find_each { |account| Balance::Materializer.new(account, strategy: :forward).materialize_balances }
    result = Zakat::Assessment.call(user: yusuf, resolver: Zakat::PriceResolver.new(providers: {}))

    assert_includes output, Demo::ZakatGenerator::START_EMAIL
    assert_equal :final, result.status
    assert_equal first_day, result.assumed_start
    hawl = Zakat::Profile.find_by!(user: yusuf).hawls.sole
    assert_equal [ first_day, "running", Zakat::HijriDate.from_date(first_day).next_year.to_date ], [ hawl.started_on, hawl.state, hawl.due_on ]
  end

  test "syncing the demo accounts rebuilds the same balances, so the figures do not move" do
    run_demo
    before = assess

    Account.where(family: demo_user.family).find_each do |account|
      Balance::Materializer.new(account, strategy: :forward).materialize_balances
    end
    after = assess

    assert_equal BigDecimal("421.95"), before.expected
    assert_equal [ before.status, before.expected, before.day.zakatable_value ], [ after.status, after.expected, after.day.zakatable_value ]
    joint = after.day.lines.find { |line| Account.find(line.account_id).name == "Joint account" }
    assert_equal BigDecimal("3000"), joint.amount
    review = Zakat::Review.new(result: after, user: demo_user)
    assert_equal [ [ "Joint account", BigDecimal("50") ] ],
                 review.answered.select(&:shared).map { |row| [ row.account.name, row.setting.share_percent ] }
  end

  test "the held demo shows the latest due hawl as due, waiting for a price" do
    run_demo("zakat:demo:held")

    result = assess
    assert result.blockers.any? { |blocker| blocker.kind == :price_hold && blocker.rule == "due_date" }
    states = Zakat::Dashboard.new(result: result, user: demo_user).timeline.map(&:state)
    assert_includes states, "due_waiting_price"
    assert_not_includes states, "finalized"
  end

  private
    def assess
      Zakat::Assessment.call(user: demo_user, resolver: Zakat::PriceResolver.new(providers: {}))
    end

    def run_demo(task = "zakat:demo")
      RakeTaskTestHelper.prepare(task)
      capture_io { Rake::Task[task].invoke }.first
    end

    def row_counts
      [ Family, User, Account, AccountShare, Balance, Entry, ExchangeRate, Zakat::Profile, Zakat::AccountSetting,
        Zakat::Hawl, Zakat::LedgerEntry ].index_with(&:count)
    end

    def demo_user
      User.find_by!(email: Demo::ZakatGenerator::EMAIL)
    end
end
