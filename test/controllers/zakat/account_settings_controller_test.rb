require "test_helper"

class Zakat::AccountSettingsControllerTest < ActionDispatch::IntegrationTest
  include ZakatTestHelper

  setup do
    @member = users(:family_member)
    sign_in @member
  end

  test "someone who can edit the account answers its category and their share" do
    assert_enqueued_with(job: Zakat::RecalculateJob) do
      patch zakat_account_setting_url(accounts(:depository)), params: { zakat_account_setting: { category: "excluded", share_percent: "40" } }
    end

    assert_redirected_to zakat_url(anchor: "questions")
    setting = Zakat::AccountSetting.find_by!(account: accounts(:depository), user: @member)
    assert_equal [ "excluded", BigDecimal("40"), "user" ], [ setting.category, setting.share_percent, setting.source ]
    assert setting.confirmed?
  end

  test "a member cannot change the category of an account they cannot edit" do
    patch zakat_account_setting_url(accounts(:credit_card)), params: { zakat_account_setting: { category: "excluded" } }

    assert_response :not_found
    assert_not Zakat::AccountSetting.exists?(account: accounts(:credit_card), user: @member)
  end

  test "a member states their own share of a read-only shared account" do
    patch zakat_account_setting_url(accounts(:credit_card)), params: { zakat_account_setting: { share_percent: "50" } }

    setting = Zakat::AccountSetting.find_by!(account: accounts(:credit_card), user: @member)
    assert_equal [ "debt", BigDecimal("50") ], [ setting.category, setting.share_percent ]
  end

  test "an account not shared with the user is not found" do
    patch zakat_account_setting_url(accounts(:investment)), params: { zakat_account_setting: { share_percent: "50" } }

    assert_response :not_found
  end

  test "a category on the wrong side of the balance sheet is refused" do
    patch zakat_account_setting_url(accounts(:depository)), params: { zakat_account_setting: { category: "debt" } }

    assert_redirected_to zakat_url(anchor: "questions")
    assert_not Zakat::AccountSetting.exists?(account: accounts(:depository), user: @member)
  end

  test "no amount or price is permitted" do
    keys = capture_unpermitted_params do
      patch zakat_account_setting_url(accounts(:depository)),
            params: { zakat_account_setting: { category: "cash", share_percent: "100", balance: "1", user_id: users(:family_admin).id } }
    end

    assert_equal %w[balance user_id], keys.sort
    assert Zakat::AccountSetting.exists?(account: accounts(:depository), user: @member)
  end
end
