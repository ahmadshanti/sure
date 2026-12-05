require "test_helper"

class ZakatControllerTest < ActionDispatch::IntegrationTest
  include ZakatTestHelper
  include SqlQueryCapture

  # The dashboard request with one account and two hawls, prices stored:
  # measured at 51 queries (including session and layout). The
  # limit leaves room for small changes but fails on a per-hawl or
  # per-account query loop.
  QUERY_LIMIT = 60

  setup do
    sign_in zakat_user
    resolver = offline_resolver
    Zakat::PriceResolver.stubs(:new).returns(resolver)
  end

  test "a user who has not opted in sees the opt-in only" do
    get zakat_url

    assert_response :success
    assert_select "form[action=?]", zakat_enrolment_path
    assert_select "#zakat-dashboard", count: 0
  end

  test "the opt-in offers each madhhab as a choice that says what it changes" do
    get zakat_url

    Zakat::MADHHABS.each do |madhhab|
      assert_select "input[type=radio][name='zakat_profile[madhhab]'][value=?]", madhhab
      assert_select "[data-zakat-madhhab-choice=?]", madhhab, text: /#{Regexp.escape(I18n.t("zakat.opt_in.madhhab_choices.#{madhhab}"))}/
    end
  end

  test "an enrolled user sees the status, the five figures and the payment form" do
    zakat_profile(:maliki)

    get zakat_url

    assert_response :success
    assert_select "#zakat-dashboard"
    assert_select "[data-zakat-figure]", count: 5
    assert_select "[data-zakat-figure] .privacy-sensitive", count: 5
    assert_select "form[action=?] input[name=?][type=hidden]", zakat_payments_path, "zakat_payment[idempotency_key]"
    assert_select "form[action=?]", zakat_enrolment_path, count: 0
  end

  test "the monthly breakdown lists month-end wealth against the nisab for the running hawl" do
    zakat_metal_price(100, (Date.current - Zakat::LOOKBACK_DAYS)..Date.current)
    zakat_profile(:maliki).update!(nisab_reached_on: Date.current - 60)
    account = zakat_account(Depository)
    zakat_setting(account, "cash")
    zakat_balances(account, { (Date.current - 60)..Date.current => 10_000 })

    get zakat_url

    assert_select "#monthly-breakdown [data-zakat-month]", minimum: 2
    assert_select "#monthly-breakdown [data-zakat-month][data-zakat-meets-nisab=true]", minimum: 1
  end

  # The engine keeps such a hawl "running" with a due_date price hold
  # (team decision); the assessment is stubbed with that result so the test
  # is about what the page shows.
  test "a hawl held past its due date shows as due, waiting for a price" do
    profile = zakat_profile(:maliki)
    hawl = profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: Date.current - 400)
    hold = Zakat::Assessment::Blocker.new(kind: :price_hold, account_id: nil, rule: "due_date", date: hawl.due_on)
    Zakat::Assessment.stubs(:call).returns(
      Zakat::Assessment::Result.new(status: :held, profile: profile, as_of: Date.current, currency: "USD", expected: nil,
                                    hawls: [ hawl ], blockers: [ hold ], explanation: nil, day: nil, plans: [], decisions: [])
    )

    get zakat_url

    assert_select "[data-zakat-hawl-state=due_waiting_price]", text: /#{I18n.t("zakat.hawl_states.due_waiting_price")}/
    assert_select "[data-zakat-figure=expected]", text: /#{I18n.t("zakat.show.figures.waiting_for_price")}/
  end

  test "the dashboard stays within its query budget" do
    zakat_metal_price(100, (Date.current - Zakat::LOOKBACK_DAYS)..Date.current)
    profile = zakat_profile(:maliki)
    account = zakat_account(Depository)
    zakat_setting(account, "cash")
    zakat_balances(account, { (Date.current - 30)..Date.current => 10_000 })
    hawl = profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: Date.current - 800)
    hawl.finalize!(amount: 100, currency: "USD", snapshot: { "pool" => 4_000 })
    profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: Date.current - 100)

    queries = capture_sql_queries { get zakat_url }

    assert_response :success
    puts "\nzakat dashboard queries: #{queries.size}" if ENV["ZAKAT_QUERY_REPORT"]
    assert_operator queries.size, :<=, QUERY_LIMIT, "dashboard ran #{queries.size} queries"
  end

  # No gold or silver price stored for any day: the page holds, and each
  # missing pair is looked up once for the whole period, not once per day.
  test "the dashboard stays within its query budget with no metal prices stored" do
    zakat_profile(:maliki)
    account = zakat_account(Depository)
    zakat_setting(account, "cash")
    zakat_balances(account, { (Date.current - 30)..Date.current => 10_000 })

    queries = capture_sql_queries { get zakat_url }

    assert_response :success
    assert_operator queries.size, :<=, QUERY_LIMIT, "dashboard ran #{queries.size} queries"
  end

  test "accounts waiting for an answer show as one link to the review, not a form each" do
    zakat_profile(:maliki)
    account = zakat_account(Investment)
    zakat_balances(account, { Date.current => 5_000 })

    get zakat_url

    assert_select "#questions a[href=?]", zakat_review_path
    assert_select "#questions form", count: 0
  end

  test "the nisab start date is still asked on the dashboard" do
    zakat_profile(:maliki)
    nisab = Zakat::Assessment::Blocker.new(kind: :needs_input, account_id: nil, rule: "nisab_start_date", date: nil)
    Zakat::Assessment.stubs(:call).returns(
      Zakat::Assessment::Result.new(status: :needs_input, profile: Zakat::Profile.find_by!(user: zakat_user), as_of: Date.current,
                                    currency: "USD", expected: nil, hawls: [], blockers: [ nisab ], explanation: nil, day: nil,
                                    plans: [], decisions: [], days: [])
    )

    get zakat_url

    assert_select "#questions form[action=?]", zakat_nisab_start_path
    assert_select "#questions a[href=?]", zakat_review_path, count: 0
  end

  test "a running hawl shows as a ring of the lunar year, filled once on load" do
    profile = zakat_profile(:maliki)
    hawl = profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: Date.current - 100)
    Zakat::Assessment.stubs(:call).returns(
      Zakat::Assessment::Result.new(status: :final, profile: profile, as_of: Date.current, currency: "USD", expected: BigDecimal("0"),
                                    hawls: [ hawl ], blockers: [], explanation: nil, day: nil, plans: [], decisions: [], days: [])
    )

    get zakat_url

    assert_select "#hawl-progress[data-controller=zakat-hawl-ring]" do
      assert_select "[role=progressbar][aria-valuenow=?]", (100 * 100 / (hawl.due_on - hawl.started_on).to_i).to_s
      assert_select "[data-zakat-hawl-days-left]", text: /#{(hawl.due_on - Date.current).to_i}\s+days left/
      assert_select "[aria-hidden]", text: /%/, count: 0
      assert_select "[data-zakat-hawl-expected].privacy-sensitive", text: /\$0/
    end
  end

  test "no ring without a running hawl" do
    zakat_profile(:maliki)

    get zakat_url

    assert_select "#hawl-progress", count: 0
  end
end
