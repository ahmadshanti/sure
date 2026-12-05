require "test_helper"

class Zakat::AnswerAccountsTest < ActiveSupport::TestCase
  include ZakatTestHelper

  setup do
    @member = users(:family_member)
    @depository = accounts(:depository)
    @credit_card = accounts(:credit_card)
  end

  test "confirms every row in one call" do
    result = answer(
      { account_id: @depository.id, category: "cash" },
      { account_id: @credit_card.id }
    )

    assert_equal :saved, result.status
    depository = setting_for(@depository)
    assert_equal [ "cash", "user" ], [ depository.category, depository.source ]
    assert depository.confirmed?
    credit_card = setting_for(@credit_card)
    assert_equal "debt", credit_card.category
    assert credit_card.confirmed?
  end

  test "a share sent with the answer is ignored: it comes from who holds the account" do
    answer({ account_id: @depository.id, category: "cash" })

    assert_equal BigDecimal("50"), setting_for(@depository).share_percent
  end

  test "a category on the wrong side of the balance sheet is invalid" do
    result = answer({ account_id: @depository.id, category: "debt" })

    assert_equal :invalid, result.status
    assert result.errors[@depository.id].present?
    assert_nil setting_for(@depository)
  end

  test "an account outside the user's finances saves nothing" do
    foreign = zakat_account(Depository)

    result = answer(
      { account_id: @depository.id, category: "cash" },
      { account_id: foreign.id, category: "excluded" }
    )

    assert_equal :unknown_account, result.status
    assert_nil setting_for(@depository)
    assert_not Zakat::AccountSetting.exists?(account: foreign)
  end

  test "a view-only user answers the category for their own zakat only" do
    pension = accounts(:investment)
    AccountShare.create!(account: pension, user: @member, permission: "read_only", include_in_finances: true)
    owner_setting = zakat_setting(pension, "investment_trading", user: users(:family_admin))

    result = answer({ account_id: pension.id, category: "investment_holding" })

    assert_equal :saved, result.status
    assert_equal "investment_holding", setting_for(pension).category
    assert setting_for(pension).confirmed?
    assert_equal "investment_trading", owner_setting.reload.category
  end

  test "an unchanged confirmed row is left alone" do
    saved = zakat_setting(@depository, "cash", user: @member)
    saved.update_columns(confirmed_at: 2.days.ago, updated_at: 2.days.ago)

    result = answer({ account_id: @depository.id, category: "cash" })

    assert_equal :saved, result.status
    saved.reload
    assert_in_delta 2.days.ago, saved.confirmed_at, 5
    assert_in_delta 2.days.ago, saved.updated_at, 5
  end

  test "a changed confirmed row is confirmed again" do
    saved = zakat_setting(@depository, "cash", user: @member)
    saved.update_columns(confirmed_at: 2.days.ago, source: "default")

    answer({ account_id: @depository.id, category: "excluded" })

    saved.reload
    assert_equal [ "excluded", "user" ], [ saved.category, saved.source ]
    assert_in_delta Time.current, saved.confirmed_at, 5
  end

  test "a row with no category leaves an intent-dependent proposal unconfirmed" do
    pension = accounts(:investment)
    AccountShare.create!(account: pension, user: @member, permission: "read_only", include_in_finances: true)

    answer({ account_id: pension.id })

    assert Zakat::AccountSetting.for(pension, @member).needs_input?
  end

  private
    def answer(*rows)
      Zakat::AnswerAccounts.call(user: @member, rows: rows)
    end

    def setting_for(account)
      Zakat::AccountSetting.find_by(account: account, user: @member)
    end
end
