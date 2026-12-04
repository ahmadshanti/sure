require "test_helper"

class Zakat::ProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:family_admin)
    sign_in @user
    ensure_tailwind_build
  end

  test "edit renders" do
    get edit_zakat_profile_url

    assert_response :success
  end

  test "saves the profile" do
    patch zakat_profile_url, params: { zakat_profile: { nisab_standard: "silver", silver_price_per_gram: "1.25", hawl_method: "majority", calendar: "solar" } }

    assert_redirected_to zakat_url
    profile = Zakat::Profile.find_by!(user: @user)
    assert_equal "silver", profile.nisab_standard
    assert_equal "majority", profile.hawl_method
    assert_equal Zakat::SOLAR_RATE, profile.rate
    assert_equal BigDecimal("743.75"), profile.nisab_money.amount
  end

  test "the chosen metal needs a price" do
    patch zakat_profile_url, params: { zakat_profile: { nisab_standard: "gold", gold_price_per_gram: "" } }

    assert_response :unprocessable_entity
    assert_not Zakat::Profile.exists?(user: @user)
  end
end
