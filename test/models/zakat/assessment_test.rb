require "test_helper"

class Zakat::AssessmentTest < ActiveSupport::TestCase
  include ZakatTestHelper
  include EntriesTestHelper
  include SqlQueryCapture

  setup do
    ExchangeRate.delete_all
    @as_of = Date.new(2025, 6, 2)
    @from = @as_of - Zakat::LOOKBACK_DAYS
    zakat_metal_price(100, @from..@as_of) # nisab 85 g x 100 = 8,500 USD
  end

  test "a user who has not opted in is not enrolled" do
    result = assess

    assert_equal :not_enrolled, result.status
    assert_nil result.expected
    assert_empty result.hawls
  end

  test "an unanswered share on a material account needs input, with the account in blockers" do
    zakat_profile(:shafii)
    cash_account({ @from => 0, (@from + 1)..@as_of => 20_000 })
    shared = zakat_account(Depository, user: users(:sso_only))
    AccountShare.create!(account: shared, user: zakat_user, permission: "read_only", include_in_finances: true)
    zakat_balances(shared, { @from..@as_of => 50_000 })
    empty_shared = zakat_account(Depository, user: users(:sso_only))
    AccountShare.create!(account: empty_shared, user: zakat_user, permission: "read_only", include_in_finances: true)
    zakat_balances(empty_shared, { @from..@as_of => 0 })

    result = assess

    assert_equal :needs_input, result.status
    assert_equal [ [ :needs_input, shared.id, "share_percent" ], [ :unknown, empty_shared.id, "needs_input" ] ],
                 result.blockers.map { |blocker| [ blocker.kind, blocker.account_id, blocker.rule ] }
  end

  # Team rule: a line is material when its value is not zero. An unanswered
  # line worth nothing cannot change the figure, so the result is partial,
  # not final, and names the line.
  test "an unanswered share on an empty account makes the result partial" do
    zakat_profile(:shafii)
    cash_account({ @from => 0, (@from + 1)..@as_of => 20_000 })
    empty_shared = zakat_account(Depository, user: users(:sso_only))
    AccountShare.create!(account: empty_shared, user: zakat_user, permission: "read_only", include_in_finances: true)
    zakat_balances(empty_shared, { @from..@as_of => 0 })

    result = assess

    assert_equal :partial, result.status
    assert_equal [ [ :unknown, empty_shared.id, "needs_input" ] ],
                 result.blockers.map { |blocker| [ blocker.kind, blocker.account_id, blocker.rule ] }
    assert_equal BigDecimal("500"), result.expected
  end

  test "an empty account with no exchange rate makes the result partial, not held" do
    zakat_profile(:shafii)
    cash_account({ @from => 0, (@from + 1)..@as_of => 20_000 })
    empty_yen = zakat_account(Depository, currency: "JPY")
    zakat_setting(empty_yen, "cash")
    zakat_balances(empty_yen, { @from..@as_of => 0 })

    result = assess

    assert_equal :partial, result.status
    assert_equal [ [ :unknown, empty_yen.id, "held" ] ],
                 result.blockers.map { |blocker| [ blocker.kind, blocker.account_id, blocker.rule ] }
    assert_equal BigDecimal("500"), result.expected
  end

  test "a non-zero account with no exchange rate holds the result" do
    zakat_profile(:shafii)
    cash_account({ @from => 0, (@from + 1)..@as_of => 20_000 })
    yen = zakat_account(Depository, currency: "JPY")
    zakat_setting(yen, "cash")
    zakat_balances(yen, { @from..@as_of => 1_000 })

    result = assess

    assert_equal :held, result.status
    assert_nil result.expected
  end

  test "no price for today holds the result" do
    zakat_profile(:hanbali)
    cash_account({ @from => 0, (@from + 1)..@as_of => 20_000 })
    ExchangeRate.where(date: (@as_of - 10)..@as_of).delete_all

    result = assess

    assert_equal :held, result.status
    assert_includes result.blockers.map { |blocker| [ blocker.kind, blocker.rule, blocker.date ] }, [ :price_hold, "as_of", @as_of ]
    assert_nil result.expected
  end

  test "everything resolved is final, with 2.5% of today's pool expected" do
    zakat_profile(:hanafi)
    cash_account({ @from => 0, (@from + 1)..@as_of => 20_000 })

    result = assess

    assert_equal :final, result.status
    assert_empty result.blockers
    assert_equal BigDecimal("500"), result.expected
    assert result.hawls.any?(&:running?)
  end

  test "team rule: no madhhab leaves any category unsupported" do
    zakat_metal_price(1, @from..@as_of, metal: "silver")
    accounts = every_category

    Zakat::MADHHABS.each do |madhhab|
      profile = zakat_profile(madhhab)

      result = assess

      unsupported = result.day.lines.select { |line| line.status == :unsupported }.map(&:category)
      assert_empty unsupported, madhhab
      assert_equal [], result.blockers.select { |blocker| blocker.kind == :unsupported }, madhhab
      assert_equal :final, result.status, madhhab
      profile.destroy!
    end
    assert_equal Zakat::AccountSetting::CATEGORIES.sort, accounts.keys.sort
  end

  test "a policy key missing by mistake is caught by the guard and makes the result partial" do
    zakat_profile(:hanafi)
    cash_account({ @from => 0, (@from + 1)..@as_of => 20_000 })
    coins = zakat_account(Crypto)
    zakat_balances(coins, { @from..@as_of => 1_000 })
    zakat_setting(coins, "crypto")
    real = Zakat::Madhhab::Policy.for("hanafi")
    missing = Class.new(SimpleDelegator) do
      def decision(key)
        key == "assets.crypto" ? Zakat::Decision.unsupported(key) : __getobj__.decision(key)
      end
    end
    Zakat::Madhhab::Policy.stubs(:for).returns(missing.new(real))

    result = assess

    assert_equal :partial, result.status
    assert_equal [ [ :unsupported, coins.id, "assets.crypto" ] ],
                 result.blockers.map { |blocker| [ blocker.kind, blocker.account_id, blocker.rule ] }
  end

  test "one pool over the lookback and one engine run, in a fixed number of queries" do
    zakat_profile(:maliki)
    cash_account({ @from => 0, (@from + 1)..@as_of => 20_000 })
    savings = cash_account({ @from => 0, (@from + 1)..@as_of => 5_000 })
    savings.entries.create!(name: "Salary", date: @as_of - 30, amount: -1_000, currency: "USD", entryable: Transaction.new(kind: "standard"))

    queries = capture_sql_queries { assess }

    puts "\nAssessment queries (Maliki, #{Zakat::LOOKBACK_DAYS} days, 2 accounts, hawls written): #{queries.size}"
    assert_operator queries.size, :<=, 20
  end

  private
    # One account per zakat category, each with a balance and a confirmed
    # setting.
    def every_category
      types = {
        "cash" => Depository, "crypto" => Crypto, "gold" => OtherAsset, "silver" => OtherAsset,
        "trade_goods" => OtherAsset, "investment_trading" => Investment, "investment_holding" => Investment,
        "retirement_withdrawable" => Investment, "retirement_locked" => Investment,
        "personal_use" => Property, "rental_property" => Property, "debt" => Loan, "excluded" => Depository
      }
      types.to_h do |category, type|
        account = zakat_account(type)
        zakat_balances(account, { @from => 0, (@from + 1)..@as_of => 20_000 })
        zakat_setting(account, category)
        [ category, account ]
      end
    end

    def assess(as_of: @as_of)
      Zakat::Assessment.call(user: zakat_user, as_of: as_of, resolver: offline_resolver)
    end

    def cash_account(balances, user: zakat_user)
      account = zakat_account(Depository, user: user)
      zakat_balances(account, balances)
      zakat_setting(account, "cash", user: user) if user == zakat_user
      account
    end
end
