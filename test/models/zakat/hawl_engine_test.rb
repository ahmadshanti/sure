require "test_helper"

class Zakat::HawlEngineTest < ActiveSupport::TestCase
  include ZakatTestHelper
  include EntriesTestHelper

  setup do
    ExchangeRate.delete_all
    @start = Date.new(2024, 1, 10)
    @to = @start + 420
    zakat_metal_price(100, (@start - 1)..@to) # nisab 8,500 USD
  end

  test "cash above the nisab for a lunar year: one hawl due on the hijri anniversary" do
    profile = zakat_profile(:hanafi)
    cash = cash_account({ @start - 1 => 0, @start..@to => 20_000 })

    result = run_engine(profile)

    due = profile.hawls.where(state: "due").to_a
    assert_equal 1, due.size
    assert_equal @start, due.first.started_on
    assert_equal hijri_anniversary(@start), due.first.due_on
    assert_equal [ hijri_anniversary(@start) ], profile.hawls.where(state: "running").pluck(:started_on)
    assert cash
  end

  test "below the nisab all year: no hawl" do
    profile = zakat_profile(:hanafi)
    cash_account({ @start - 1 => 0, @start..@to => 8_000 })

    run_engine(profile)

    assert_empty profile.hawls
  end

  test "Hanafi: a dip below the nisab mid-year does not break the hawl" do
    profile = zakat_profile(:hanafi)
    cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 100)..(@start + 130) => 2_000 })

    run_engine(profile)

    assert_equal [ [ @start, "due" ], [ hijri_anniversary(@start), "running" ] ],
                 profile.hawls.order(:started_on).pluck(:started_on, :state)
  end

  test "Hanafi: losing everything breaks the hawl" do
    profile = zakat_profile(:hanafi)
    cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 100)..(@start + 130) => 0 })

    run_engine(profile)

    broken = profile.hawls.find_by!(started_on: @start)
    assert_equal [ "broken", @start + 100, "total_loss" ], [ broken.state, broken.broken_on, broken.break_reason ]
    assert_equal @start + 131, profile.hawls.where.not(id: broken.id).pick(:started_on)
  end

  test "history that starts above the nisab starts the hawl on its first day; zakat waits a full lunar year" do
    %w[hanafi shafii].each do |madhhab|
      profile = zakat_profile(madhhab)
      cash = cash_account({ @start..@to => 20_000 })

      result = run_engine(profile, from: @start)

      first = profile.hawls.order(:started_on).first
      assert_equal [ @start, "due", hijri_anniversary(@start) ], [ first.started_on, first.state, first.due_on ], madhhab
      assert_equal @start, result.assumed_start, madhhab
      profile.destroy!
      cash.destroy!
    end
  end

  test "the assumed start does not move when the pool starts after the history does" do
    profile = zakat_profile(:hanafi)
    cash_account({ @start..@to => 20_000 })

    run_engine(profile, from: @start)
    first_run = profile.hawls.order(:started_on).pluck(:started_on, :due_on)
    result = run_engine(profile, from: @start + 30)

    assert_equal first_run, profile.hawls.order(:started_on).pluck(:started_on, :due_on)
    assert_equal @start, result.assumed_start
  end

  test "history that starts below the nisab assumes nothing" do
    profile = zakat_profile(:hanafi)
    cash_account({ @start - 1 => 0, @start..@to => 20_000 })

    assert_nil run_engine(profile).assumed_start
  end

  test "the start set by a madhhab change is used; its latest anniversary starts the hawl" do
    %w[hanafi shafii].each do |madhhab|
      profile = zakat_profile(madhhab)
      stated = @start - 380 # a lunar year and about a month before the history starts
      profile.update!(nisab_reached_on: stated)
      cash = cash_account({ @start..@to => 20_000 })

      result = run_engine(profile, from: @start)

      latest = hijri_anniversary(stated)
      assert_operator latest, :<=, @start
      assert_nil result.assumed_start, madhhab
      first = profile.hawls.order(:started_on).first
      assert_equal [ latest, "due", hijri_anniversary(latest) ], [ first.started_on, first.state, first.due_on ], madhhab
      profile.destroy!
      cash.destroy!
    end
  end

  test "no price on the due date holds the hawl as running" do
    profile = zakat_profile(:hanafi)
    cash_account({ @start - 1 => 0, @start..@to => 20_000 })
    due = hijri_anniversary(@start)
    ExchangeRate.where(date: (due - 10)..@to).delete_all

    result = run_engine(profile)

    assert_equal due, result.held_on
    assert_equal [ [ @start, "running" ] ], profile.hawls.pluck(:started_on, :state)
  end

  test "running twice gives the same rows and never touches a finalized hawl" do
    profile = zakat_profile(:hanafi)
    cash_account({ @start - 1 => 0, @start..@to => 20_000 })
    run_engine(profile)
    first = profile.hawls.find_by!(started_on: @start)
    first.finalize!(amount: 500, currency: "USD", snapshot: { "pool" => 20_000 })
    before = profile.hawls.order(:started_on).map { |hawl| hawl.attributes.except("updated_at") }

    run_engine(profile)
    run_engine(profile)

    assert_equal before, profile.hawls.order(:started_on).map { |hawl| hawl.attributes.except("updated_at") }
    assert_equal 500, first.reload.amount_due
  end

  test "Shafi'i and Maliki: a dip breaks the hawl; it restarts when new money restores the nisab" do
    %w[shafii maliki].each do |madhhab|
      profile = zakat_profile(madhhab)
      cash = cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 100)..(@start + 130) => 2_000 })
      deposit(cash, 18_000, on: @start + 131)

      run_engine(profile)

      rows = profile.hawls.order(:started_on).pluck(:lot_key, :started_on, :state, :broken_on)
      assert_equal [ [ @start.iso8601, @start, "broken", @start + 100 ],
                     [ (@start + 131).iso8601, @start + 131, "running", nil ] ], rows, madhhab
      profile.destroy!
      cash.destroy!
    end
  end

  test "every school: a full lunar year above the nisab is due on the anniversary" do
    Zakat::MADHHABS.each do |madhhab|
      profile = zakat_profile(madhhab)
      cash = cash_account({ @start - 1 => 0, @start..@to => 20_000 })

      result = run_engine(profile)

      assert_equal [ @start ], profile.hawls.where(state: "due").pluck(:started_on), madhhab
      assert_equal [ hijri_anniversary(@start) ], profile.hawls.where(state: "due").pluck(:due_on), madhhab
      assert_empty result.unsupported, madhhab
      profile.destroy!
      cash.destroy!
    end
  end

  test "Hanbali: an end-of-day balance below the nisab breaks the hawl" do
    profile = zakat_profile(:hanbali)
    cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 50) => 8_000 })

    run_engine(profile)

    assert_equal [ [ @start, "broken", @start + 50 ], [ @start + 51, "due", nil ] ],
                 profile.hawls.order(:started_on).limit(2).pluck(:started_on, :state, :broken_on)
  end

  test "Maliki: profit that restores a dip keeps the original hawl date" do
    profile = zakat_profile(:maliki)
    cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 100)..(@start + 130) => 8_000 })

    run_engine(profile)

    assert_equal [ [ @start, "due", hijri_anniversary(@start) ], [ hijri_anniversary(@start), "running", hijri_anniversary(hijri_anniversary(@start)) ] ],
                 profile.hawls.order(:started_on).pluck(:started_on, :state, :due_on)
  end

  test "Maliki: profit that restores the nisab after the anniversary makes it due that day" do
    profile = zakat_profile(:maliki)
    anniversary = hijri_anniversary(@start)
    cash_account({ @start - 1 => 0, @start..@to => 20_000, (anniversary - 10)..(anniversary + 5) => 8_000 })

    run_engine(profile)

    first = profile.hawls.find_by!(started_on: @start)
    assert_equal [ "due", anniversary + 6 ], [ first.state, first.due_on ]
    assert profile.hawls.exists?(started_on: anniversary + 6, state: "running")
  end

  test "Maliki: a salary deposit opens its own lot; a transfer between own accounts does not" do
    profile = zakat_profile(:maliki)
    checking = cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 40)..@to => 23_000 })
    savings = cash_account({ @start - 1 => 0, @start..@to => 1_000, (@start + 60)..@to => 2_000 })
    deposit(checking, 4_000, on: @start + 40)
    zakat_balances(checking, { (@start + 60)..@to => 22_000 })
    create_transfer(from_account: checking, to_account: savings, amount: 1_000, date: @start + 60)

    run_engine(profile)

    assert profile.hawls.exists?(lot_key: (@start + 40).iso8601, started_on: @start + 40, state: "due")
    assert_not profile.hawls.exists?(lot_key: (@start + 60).iso8601)
  end

  test "spending reduces the oldest lot first" do
    profile = zakat_profile(:shafii)
    cash = cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 30)..@to => 35_000, (@start + 60)..@to => 15_000 })
    deposit(cash, 15_000, on: @start + 30)
    cash.entries.create!(name: "Car", date: @start + 60, amount: 20_000, currency: "USD", entryable: Transaction.new(kind: "standard"))

    run_engine(profile)

    oldest = profile.hawls.find_by!(started_on: @start)
    assert_equal [ "broken", @start + 60, "spent" ], [ oldest.state, oldest.broken_on, oldest.break_reason ]
    newer = profile.hawls.find_by!(started_on: @start + 30)
    assert_equal [ "due", hijri_anniversary(@start + 30) ], [ newer.state, newer.due_on ]
  end

  test "growth with no money in or out is shared by the lots in proportion" do
    profile = zakat_profile(:shafii)
    cash = cash_account({ @start - 1 => 0, @start..@to => 10_000, (@start + 30)..@to => 20_000, (@start + 90)..@to => 24_000 })
    deposit(cash, 10_000, on: @start + 30)

    result = run_engine(profile)

    first_due = result.plans.find { |plan| plan.started_on == @start && plan.state == "due" }
    assert_equal BigDecimal("12000"), first_due.amount_on_due
  end

  test "Hanbali: debts are set against the newest lot first" do
    profile = zakat_profile(:hanbali)
    cash = cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 30)..@to => 30_000 })
    deposit(cash, 10_000, on: @start + 30)
    loan = zakat_account(Loan)
    zakat_balances(loan, { (@start - 1)..@to => 4_000 })
    zakat_setting(loan, "debt")

    result = run_engine(profile)

    first_due = result.plans.find { |plan| plan.started_on == @start && plan.state == "due" }
    assert_equal [ BigDecimal("20000"), BigDecimal("20000") ], [ first_due.amount_on_due, first_due.base_on_due ]
    assert_includes result.decisions.map(&:rule_key), "debts.lot_order"
  end

  test "lots: running twice gives the same rows" do
    profile = zakat_profile(:hanbali)
    cash = cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 30)..@to => 30_000 })
    deposit(cash, 10_000, on: @start + 30)

    run_engine(profile)
    before = profile.hawls.order(:lot_key, :started_on).map { |hawl| hawl.attributes.except("updated_at") }
    run_engine(profile)

    assert_equal before, profile.hawls.order(:lot_key, :started_on).map { |hawl| hawl.attributes.except("updated_at") }
  end

  test "adopted lot rulings are not labelled as the team's" do
    profile = zakat_profile(:shafii)
    cash_account({ @start - 1 => 0, @start..@to => 20_000 })

    decision = run_engine(profile).decisions.find { |d| d.rule_key == "lots.value_changes" }

    assert decision.adopted?
    assert_equal decision.display_citation, decision.label, "users see the nearest source, never the team decision"
    assert_no_match(/team/i, decision.label)
  end

  test "a back-dated entry 8 months ago moves the running hawl after a re-run" do
    today = Date.current
    zakat_metal_price(100, (today - 300)..today)
    profile = zakat_profile(:shafii)
    cash = zakat_account(Depository)
    zakat_setting(cash, "cash")
    create_valuation(account: cash, date: today - 300, amount: 0, kind: "opening_anchor")
    deposit(cash, 20_000, on: today - 100)
    Balance::Materializer.new(cash, strategy: :forward).materialize_balances

    run_engine(profile, from: today - 300, to: today)
    assert_equal [ [ (today - 100).iso8601, today - 100, "running" ] ], profile.hawls.pluck(:lot_key, :started_on, :state)

    deposit(cash, 20_000, on: today - 240)
    Balance::Materializer.new(cash, strategy: :forward).materialize_balances
    run_engine(profile, from: today - 300, to: today)

    # The hawl now starts with the back-dated deposit; the later deposit came
    # while it was running, so it is a lot of its own.
    assert_equal [ [ (today - 240).iso8601, today - 240, "running" ], [ (today - 100).iso8601, today - 100, "running" ] ],
                 profile.hawls.order(:started_on).pluck(:lot_key, :started_on, :state)
  end

  test "Shafi'i: while trade goods are held, a mid-year dip does not break the hawl" do
    profile = zakat_profile(:shafii)
    cash_account({ @start - 1 => 0, @start..@to => 20_000, (@start + 100)..(@start + 130) => 2_000 })
    stock = zakat_account(OtherAsset)
    zakat_balances(stock, { (@start - 1)..@to => 1_000 })
    zakat_setting(stock, "trade_goods")

    run_engine(profile)

    assert_equal [ [ @start, "due" ] ], profile.hawls.where(started_on: @start).pluck(:started_on, :state)
  end

  test "Shafi'i: silver keeps its own hawl against its own nisab" do
    profile = zakat_profile(:shafii)
    zakat_metal_price(1, (@start - 1)..@to, metal: "silver")
    cash_account({ @start - 1 => 0, @start..@to => 1_000 })
    silver = zakat_account(OtherAsset)
    zakat_balances(silver, { @start - 1 => 0, @start..@to => 600 }) # 600 g at 1 a gram
    zakat_setting(silver, "silver")

    result = run_engine(profile)

    assert_equal [ [ "silver:#{@start.iso8601}", @start, "due" ] ],
                 profile.hawls.where(state: "due").pluck(:lot_key, :started_on, :state)
    assert_equal BigDecimal("600"), result.plans.find { |plan| plan.state == "due" }.amount_on_due
  end

  test "Maliki: profit that completes a principal below the nisab dates the hawl from the principal" do
    profile = zakat_profile(:maliki)
    cash_account({ @start - 1 => 0, @start..@to => 5_000, (@start + 100)..@to => 10_000 })

    result = run_engine(profile)

    first = profile.hawls.order(:started_on).first
    assert_equal [ @start, "due", hijri_anniversary(@start) ], [ first.started_on, first.state, first.due_on ]
    assert_empty result.unsupported
  end

  private
    def cash_account(balances, category: "cash")
      account = zakat_account(Depository)
      zakat_balances(account, balances)
      zakat_setting(account, category)
      account
    end

    # Salary or another inflow that is not a transfer: new money.
    def deposit(account, amount, on:)
      account.entries.create!(name: "Salary", date: on, amount: -amount, currency: account.currency,
                              entryable: Transaction.new(kind: "standard"))
    end

    def run_engine(profile, from: @start - 1, to: @to)
      Zakat::HawlEngine.new(profile: profile, pool: zakat_pool(profile, from, to)).run
    end

    def hijri_anniversary(date)
      Zakat::HijriDate.from_date(date).next_year.to_date
    end
end
