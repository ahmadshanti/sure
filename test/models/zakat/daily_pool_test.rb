require "test_helper"

class Zakat::DailyPoolTest < ActiveSupport::TestCase
  include ZakatTestHelper
  include EntriesTestHelper

  setup do
    ExchangeRate.delete_all
    @day = Date.new(2025, 6, 2)
    zakat_metal_price(100, @day) # nisab 85 g x 100 = 8,500 USD
  end

  test "a shared account counts only the user's confirmed share" do
    profile = zakat_profile(:shafii)
    account = zakat_account(Depository)
    zakat_balances(account, { @day => 50_000 })
    zakat_setting(account, "cash", share: 40)

    day = zakat_pool(profile, @day, @day).days.first

    assert_equal BigDecimal("20000"), day.zakatable_value
    assert_equal BigDecimal("8500"), day.nisab_value
    assert day.meets_nisab?
    assert_empty day.flags
  end
  test "a share the member has not stated is NEEDS_INPUT and not counted" do
    profile = zakat_profile(:shafii)
    account = zakat_account(Depository, user: users(:sso_only))
    AccountShare.create!(account: account, user: zakat_user, permission: "read_only", include_in_finances: true)
    zakat_balances(account, { @day => 50_000 })

    day = zakat_pool(profile, @day, @day).days.first

    assert_equal 0, day.zakatable_value
    assert_includes day.flags, :needs_input
    assert_equal :needs_input, day.lines.first.status
  end

  test "the owner's unsaved share is not counted at 100% once another user stated theirs" do
    profile = zakat_profile(:shafii)
    account = zakat_account(Depository)
    AccountShare.create!(account: account, user: users(:sso_only), permission: "read_only", include_in_finances: true)
    Zakat::AccountSetting.create!(account: account, user: users(:sso_only), category: "cash", share_percent: 50,
                                  source: "user", confirmed_at: Time.current)
    zakat_balances(account, { @day => 50_000 })

    day = zakat_pool(profile, @day, @day).days.first

    assert_equal 0, day.zakatable_value
    assert_equal :needs_input, day.lines.first.status
  end

  test "a personal-use home is excluded with its ruling" do
    profile = zakat_profile(:hanbali)
    home = zakat_account(Property)
    zakat_balances(home, { @day => 400_000 })
    zakat_setting(home, "personal_use")

    line = zakat_pool(profile, @day, @day).days.first.lines.first

    assert_equal :excluded, line.status
    assert_equal "assets.personal_use", line.decision.rule_key
    assert line.decision.adopted?
    assert_no_match(/team|cautious|mufti|adopt/i, line.decision.label.to_s)
  end

  test "a loan reduces the pool only where the madhhab deducts debt" do
    expected = { "hanafi" => 15_000, "maliki" => 15_000, "hanbali" => 15_000, "shafii" => 20_000 }

    expected.each do |madhhab, value|
      profile = zakat_profile(madhhab)
      cash = zakat_account(Depository)
      loan = zakat_account(Loan)
      zakat_balances(cash, { @day => 20_000 })
      zakat_balances(loan, { @day => 5_000 })
      zakat_setting(cash, "cash")
      zakat_setting(loan, "debt")

      day = zakat_pool(profile, @day, @day).days.first

      assert_equal BigDecimal(value.to_s), day.zakatable_value, madhhab
      profile.destroy!
      [ cash, loan ].each(&:destroy!)
    end
  end

  test "a day with no gold price is HELD" do
    profile = zakat_profile(:maliki)
    account = zakat_account(Depository)
    zakat_balances(account, { (@day - 1)..(@day + 7) => 20_000 })
    zakat_setting(account, "cash")
    ExchangeRate.delete_all
    zakat_metal_price(100, @day - 1)

    days = zakat_pool(profile, @day - 1, @day + 7).days

    assert_not days.first.held?
    assert days.first.meets_nisab?
    assert days.last.held?, "a price eight days old is not used"
    assert_nil days.last.meets_nisab?
  end

  test "a foreign-currency account is converted at that day's rate" do
    profile = zakat_profile(:hanafi)
    account = zakat_account(Depository, currency: "EUR")
    zakat_balances(account, { @day => 10_000 })
    zakat_setting(account, "cash")
    zakat_fx("EUR", "USD", 1.1, @day)

    day = zakat_pool(profile, @day, @day).days.first

    assert_equal BigDecimal("11000"), day.zakatable_value
  end

  test "a Hanafi who chose silver is measured against 595 g of silver" do
    profile = zakat_profile(:hanafi, hanafi_nisab_metal: "silver")
    account = zakat_account(Depository)
    zakat_balances(account, { @day => 1_000 })
    zakat_setting(account, "cash")
    zakat_metal_price(1, @day, metal: "silver")

    day = zakat_pool(profile, @day, @day).days.first

    assert_equal BigDecimal("595"), day.nisab_value
    assert day.meets_nisab?
  end

  test "the Hanbali two-grain tolerance applies to cash measured against gold" do
    short_by_a_grain = BigDecimal("8500") - BigDecimal("0.06") * 100 # 85 g less 0.06 g at 100 a gram

    { "hanbali" => true, "shafii" => false }.each do |madhhab, meets|
      profile = zakat_profile(madhhab)
      account = zakat_account(Depository)
      zakat_balances(account, { @day => short_by_a_grain })
      zakat_setting(account, "cash")

      assert_equal meets, zakat_pool(profile, @day, @day).days.first.meets_nisab?, madhhab
      profile.destroy!
      account.destroy!
    end
  end

  test "Maliki gold and silver combine by parts, not by value" do
    profile = zakat_profile(:maliki)
    gold = zakat_account(Investment, subtype: "gold")
    silver = zakat_account(OtherAsset)
    zakat_balances(gold, { @day => 4_250 })   # 42.5 g at 100: half the gold nisab
    zakat_balances(silver, { @day => 297.5 }) # 297.5 g at 1: half the silver nisab
    zakat_setting(gold, "gold")
    zakat_setting(silver, "silver")
    zakat_metal_price(1, @day, metal: "silver")

    day = zakat_pool(profile, @day, @day).days.first

    assert_equal BigDecimal("42.5"), day.gold_grams
    assert_equal BigDecimal("297.5"), day.silver_grams
    assert day.meets_nisab?, "half + half = one nisab, though the value is only 4,547.50"
  end

  test "Maliki sets debt first against a rental building held a lunar year" do
    profile = zakat_profile(:maliki)
    cash = zakat_account(Depository)
    loan = zakat_account(Loan)
    rental = zakat_account(Property, subtype: "investment_property")
    zakat_balances(cash, { @day => 20_000 })
    zakat_balances(loan, { @day => 5_000 })
    zakat_balances(rental, { (@day - 400) => 3_000, @day => 3_000 })
    zakat_setting(cash, "cash")
    zakat_setting(loan, "debt")
    zakat_setting(rental, "rental_property")

    day = zakat_pool(profile, @day, @day).days.first

    assert_equal BigDecimal("2000"), day.debt_deduction
    assert_equal BigDecimal("18000"), day.zakatable_value
  end

  test "Maliki does not offset debt with a building held less than a lunar year" do
    profile = zakat_profile(:maliki)
    cash = zakat_account(Depository)
    loan = zakat_account(Loan)
    rental = zakat_account(Property, subtype: "investment_property")
    zakat_balances(cash, { @day => 20_000 })
    zakat_balances(loan, { @day => 5_000 })
    zakat_balances(rental, { (@day - 100) => 3_000, @day => 3_000 })
    zakat_setting(cash, "cash")
    zakat_setting(loan, "debt")
    zakat_setting(rental, "rental_property")

    assert_equal BigDecimal("5000"), zakat_pool(profile, @day, @day).days.first.debt_deduction
  end

  # Team rule: nothing is unsupported. Every category under every madhhab
  # resolves to a ruling the engine applies.
  test "no category is unsupported in any madhhab" do
    accounts = {
      "cash" => Depository, "crypto" => Crypto, "gold" => OtherAsset, "silver" => OtherAsset,
      "trade_goods" => OtherAsset, "investment_trading" => Investment, "investment_holding" => Investment,
      "retirement_withdrawable" => Investment, "retirement_locked" => Investment, "personal_use" => Property,
      "rental_property" => Property, "debt" => Loan, "excluded" => OtherAsset
    }
    zakat_metal_price(1, @day, metal: "silver")

    Zakat::MADHHABS.each do |madhhab|
      profile = zakat_profile(madhhab)
      created = accounts.map do |category, type|
        account = zakat_account(type)
        zakat_balances(account, { @day => 1_000 })
        zakat_setting(account, category)
        account
      end

      day = zakat_pool(profile, @day, @day).days.first

      assert_not_includes day.flags, :unsupported, madhhab
      assert_equal [], day.lines.select { |line| line.status == :unsupported }.map(&:category), madhhab
      profile.destroy!
      created.each(&:destroy!)
    end
  end

  test "Maliki trade goods count as a mudir's, labelled for mufti review" do
    profile = zakat_profile(:maliki)
    stock = zakat_account(OtherAsset)
    zakat_balances(stock, { @day => 30_000 })
    zakat_setting(stock, "trade_goods")

    line = zakat_pool(profile, @day, @day).days.first.lines.first

    assert_equal [ :counted, BigDecimal("30000") ], [ line.status, line.amount ]
    assert line.decision.needs_mufti_review?
  end

  test "Maliki: money from a personal-use account is new money; for Shafi'i it is growth" do
    { "maliki" => 5_000, "shafii" => 0 }.each do |madhhab, expected|
      profile = zakat_profile(madhhab)
      car = zakat_account(Vehicle)
      checking = zakat_account(Depository)
      zakat_setting(car, "personal_use")
      zakat_setting(checking, "cash")
      zakat_balances(car, { @day => 0 })
      zakat_balances(checking, { @day => 5_000 })
      create_transfer(from_account: car, to_account: checking, amount: 5_000, date: @day)

      day = zakat_pool(profile, @day, @day).days.first

      assert_equal BigDecimal(expected.to_s), day.new_money, madhhab
      assert_equal 0, day.spending, madhhab
      profile.destroy!
      [ car, checking ].each(&:destroy!)
    end
  end

  test "salary is new money; a transfer between own accounts is not" do
    profile = zakat_profile(:maliki)
    checking = zakat_account(Depository)
    savings = zakat_account(Depository)
    zakat_setting(checking, "cash")
    zakat_setting(savings, "cash")
    zakat_balances(checking, { @day => 3_000 })
    zakat_balances(savings, { @day => 1_000 })
    checking.entries.create!(name: "Salary", date: @day, amount: -3_000, currency: "USD", entryable: Transaction.new(kind: "standard"))
    create_transfer(from_account: checking, to_account: savings, amount: 1_000, date: @day)

    day = zakat_pool(profile, @day, @day).days.first

    assert_equal BigDecimal("3000"), day.new_money
    assert_equal 0, day.spending
  end
  # A three-year pool is read in a fixed number of queries, however many
  # days and accounts; prices stored for every day need no resolver call.
  test "a three-year pool runs a fixed number of queries" do
    from = @day - Zakat::LOOKBACK_DAYS
    zakat_metal_price(100, from..@day)
    zakat_fx("EUR", "USD", 1.1, from..@day)
    profile = zakat_profile(:hanbali)
    3.times do |i|
      account = zakat_account(Depository, currency: i.zero? ? "EUR" : "USD")
      zakat_balances(account, { from..@day => 10_000 })
      zakat_setting(account, "cash")
    end
    pool = zakat_pool(profile, from, @day)

    queries = capture_sql_queries { pool.days }

    assert_equal Zakat::LOOKBACK_DAYS + 1, pool.days.size
    assert_operator queries.size, :<=, 12, queries.join("\n")
    assert_equal 0, pool.resolver_calls
  end

  test "a pair with no stored price goes to the resolver once for the whole period" do
    ExchangeRate.delete_all
    from = @day - 400
    profile = zakat_profile(:maliki)
    account = zakat_account(Depository)
    zakat_balances(account, { from..@day => 10_000 })
    zakat_setting(account, "cash")
    resolver = offline_resolver
    resolver.expects(:quotes).with(has_entries(from: "XAU", to: "USD")).once.returns({})

    pool = zakat_pool_with(profile, from, @day, resolver)

    assert pool.days.all?(&:held?)
    assert_equal 1, pool.resolver_calls
  end

  private
    def zakat_pool_with(profile, from, to, resolver)
      Zakat::DailyPool.new(profile: profile, from: from, to: to, resolver: resolver)
    end
end
