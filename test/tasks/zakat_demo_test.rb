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
    assert_equal %w[category share_percent], result.blockers.select { |b| b.kind == :needs_input }.map(&:rule).sort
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
