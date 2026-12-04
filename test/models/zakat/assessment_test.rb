require "test_helper"

class Zakat::AssessmentTest < ActiveSupport::TestCase
  include EntriesTestHelper

  setup do
    @family = families(:empty)
    @family.update!(currency: "USD")
    @user = users(:empty)
    @today = Date.current
    # Nisab: 85 g x 100 = 8,500 USD
    Zakat::Profile.create!(user: @user, nisab_standard: "gold", gold_price_per_gram: 100, price_currency: "USD")
  end

  test "is not ready without a profile" do
    Zakat::Profile.where(user: @user).delete_all

    assert_not Zakat::Assessment.new(user: @user).ready?
  end

  test "zakat is 2.5% of wealth held above the nisab for a lunar year" do
    savings = create_account(Depository, 20_000)
    add_balances(savings, 20_000, from: @today - 400)

    assessment = Zakat::Assessment.new(user: @user)
    completed = assessment.completed_hawls.first

    assert assessment.ready?
    assert_equal Money.new(8_500, "USD"), assessment.nisab
    assert_equal Money.new(20_000, "USD"), assessment.current_wealth
    assert_equal Money.new(500, "USD"), assessment.expected_zakat
    assert_equal @today - 400, completed.start_date
    assert_equal Zakat::HijriDate.from_date(@today - 400).next_year.to_date, completed.due_date
    assert_equal Money.new(500, "USD"), assessment.zakat_for(completed)
    assert assessment.current_hawl.in_progress?
  end

  test "nothing builds up below the nisab" do
    savings = create_account(Depository, 5_000)
    add_balances(savings, 5_000)

    assessment = Zakat::Assessment.new(user: @user)

    assert_equal Money.new(0, "USD"), assessment.expected_zakat
    assert_nil assessment.current_hawl
  end

  test "a home is exempt and a credit card balance is deducted" do
    add_balances(create_account(Depository, 20_000), 20_000)
    home = create_account(Property, 300_000)
    add_balances(home, 300_000)
    add_balances(create_account(CreditCard, 2_000), 2_000)

    assessment = Zakat::Assessment.new(user: @user)

    assert_equal Money.new(18_000, "USD"), assessment.current_wealth
    assert_includes assessment.accounts_needing_review, home
  end

  test "a saved rule replaces the default" do
    shares = create_account(Investment, 40_000)
    add_balances(shares, 40_000, cash: 0)
    Zakat::AccountSetting.create!(account: shares, treatment: "long_term_shares")

    assessment = Zakat::Assessment.new(user: @user)

    assert_equal Money.new(10_000, "USD"), assessment.current_wealth
    assert_empty assessment.accounts_needing_review
  end

  test "other currencies convert at the stored rate" do
    dinars = create_account(Depository, 10_000, currency: "JOD")
    add_balances(dinars, 10_000)
    ExchangeRate.create!(from_currency: "JOD", to_currency: "USD", date: @today - 30, rate: 1.41)

    assert_equal Money.new(14_100, "USD"), Zakat::Assessment.new(user: @user).current_wealth
  end

  test "an account without any exchange rate is left out and reported" do
    add_balances(create_account(Depository, 20_000), 20_000)
    shekels = create_account(Depository, 50_000, currency: "ILS")
    add_balances(shekels, 50_000)

    assessment = Zakat::Assessment.new(user: @user)

    assert_equal Money.new(20_000, "USD"), assessment.current_wealth
    assert_equal [ shekels ], assessment.accounts_missing_rate
  end

  test "another member's private account is not counted" do
    mine = create_account(Depository, 1_000)
    add_balances(mine, 1_000)
    theirs = create_account(Depository, 50_000, owner: users(:new_email))
    add_balances(theirs, 50_000)

    assessment = Zakat::Assessment.new(user: @user)

    assert_includes assessment.accounts, mine
    assert_not_includes assessment.accounts, theirs
    assert_equal Money.new(1_000, "USD"), assessment.current_wealth
  end

  test "editing or deleting an entry from an earlier month changes the result once the account syncs" do
    account = create_account(Depository, 0)
    entry = create_transaction(account: account, date: @today - 200, amount: -20_000, currency: "USD", name: "Salary")
    materialize(account)

    assert_equal Money.new(500, "USD"), Zakat::Assessment.new(user: @user).expected_zakat

    entry.update!(amount: -4_000)
    materialize(account)

    assert_equal Money.new(0, "USD"), Zakat::Assessment.new(user: @user).expected_zakat

    entry.update!(amount: -40_000)
    materialize(account)

    assert_equal Money.new(1_000, "USD"), Zakat::Assessment.new(user: @user).expected_zakat

    entry.destroy!
    materialize(account)

    assert_equal Money.new(0, "USD"), Zakat::Assessment.new(user: @user).current_wealth
  end

  test "the monthly breakdown ends today" do
    add_balances(create_account(Depository, 20_000), 20_000, from: @today - 100)

    months = Zakat::Assessment.new(user: @user).monthly_breakdown

    assert_equal @today, months.last.date
    assert months.all?(&:above_nisab)
    assert_equal Money.new(500, "USD"), months.last.zakat_if_due
  end

  private
    def create_account(type, balance, currency: "USD", owner: @user)
      @family.accounts.create!(
        name: "#{type.name} #{SecureRandom.hex(3)}",
        balance: balance,
        currency: currency,
        owner: owner,
        accountable: type.new
      )
    end

    # One balance row per day, as the materializer writes them.
    def add_balances(account, amount, from: @today - 30, cash: amount)
      flows_factor = account.accountable_type.constantize.classification == "liability" ? -1 : 1
      rows = (from..@today).map do |date|
        {
          account_id: account.id,
          date: date,
          balance: amount,
          cash_balance: cash,
          currency: account.currency,
          start_cash_balance: cash,
          start_non_cash_balance: amount - cash,
          flows_factor: flows_factor
        }
      end
      Balance.insert_all!(rows)
    end

    def materialize(account)
      Balance::Materializer.new(account.reload, strategy: :forward).materialize_balances
    end
end
