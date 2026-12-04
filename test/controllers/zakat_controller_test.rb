require "test_helper"

class ZakatControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:family_admin)
    sign_in @user
    ensure_tailwind_build
  end

  test "asks for setup before a profile exists" do
    get zakat_url

    assert_response :success
    assert_select "h2", text: I18n.t("zakat.show.setup.title")
  end

  test "shows the assessment once the profile is set up" do
    Zakat::Profile.create!(user: @user, gold_price_per_gram: 100, price_currency: @user.family.primary_currency_code)

    get zakat_url

    assert_response :success
    assert_select "#breakdown"
    assert_select "#rules"
    assert_match I18n.t("zakat.show.summary.expected"), response.body
  end

  test "lists only accounts that count in the user's finances" do
    member = users(:family_member)
    sign_in member
    Zakat::Profile.create!(user: member, gold_price_per_gram: 100, price_currency: member.family.primary_currency_code)

    get zakat_url

    assert_response :success
    assert_no_match accounts(:investment).name, response.body
  end
end
