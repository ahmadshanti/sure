require "test_helper"

class Zakat::AccountSettingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @member = users(:family_member)
    sign_in @member
  end

  test "saves a rule on an account shared with full control" do
    patch zakat_account_setting_url(accounts(:depository)), params: { zakat_account_setting: { treatment: "excluded" } }

    assert_redirected_to zakat_url(anchor: "breakdown")
    assert_equal "excluded", Zakat::AccountSetting.find_by!(account: accounts(:depository)).treatment
  end

  test "cannot change a rule on a read-only shared account" do
    patch zakat_account_setting_url(accounts(:credit_card)), params: { zakat_account_setting: { treatment: "not_deducted" } }

    assert_response :not_found
    assert_not Zakat::AccountSetting.exists?(account: accounts(:credit_card))
  end

  test "cannot change a rule on an account not shared with the user" do
    patch zakat_account_setting_url(accounts(:investment)), params: { zakat_account_setting: { treatment: "personal_use" } }

    assert_response :not_found
  end

  test "rejects a rule for the wrong side of the balance sheet" do
    patch zakat_account_setting_url(accounts(:depository)), params: { zakat_account_setting: { treatment: "deduct_full" } }

    assert_redirected_to zakat_url(anchor: "breakdown")
    assert_not Zakat::AccountSetting.exists?(account: accounts(:depository))
  end

  test "updates an existing rule with a percentage" do
    sign_in users(:family_admin)
    Zakat::AccountSetting.create!(account: accounts(:investment), treatment: "trading_shares")

    patch zakat_account_setting_url(accounts(:investment)), params: { zakat_account_setting: { treatment: "long_term_shares", zakatable_percent: "30" } }

    setting = Zakat::AccountSetting.find_by!(account: accounts(:investment))
    assert_equal "long_term_shares", setting.treatment
    assert_equal BigDecimal("30"), setting.zakatable_percent
  end
end
