require "test_helper"

class Zakat::ProfilesControllerTest < ActionDispatch::IntegrationTest
  include ZakatTestHelper

  setup do
    sign_in zakat_user
    @profile = zakat_profile(:maliki)
  end

  test "settings link to the account answers" do
    get edit_zakat_profile_url

    assert_select "a[href=?]", zakat_review_path
  end

  test "settings render the madhhab change and the disable button" do
    get edit_zakat_profile_url

    assert_response :success
    assert_select "form[action=?] select[name=?]", zakat_profile_path, "zakat_profile[madhhab]"
    assert_select "form[action=?] input[name=_method][value=delete]", zakat_profile_path
  end

  test "changing the madhhab with a restart rechecks the user's zakat" do
    assert_enqueued_with(job: Zakat::RecalculateJob) do
      patch zakat_profile_url, params: { zakat_profile: { madhhab: "hanafi", hanafi_nisab_metal: "silver", mode: "restart" } }
    end

    assert_redirected_to zakat_url
    assert_equal [ "hanafi", "silver" ], [ @profile.reload.madhhab, @profile.hanafi_nisab_metal ]
  end

  test "the change waits while a hawl is due but not finalized, and says why" do
    @profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: Date.current - 400, state: "due")

    patch zakat_profile_url, params: { zakat_profile: { madhhab: "shafii", mode: "continue" } }

    assert_response :unprocessable_entity
    assert_includes response.body, I18n.t("zakat.profiles.update.obligation_pending")
    assert_equal "maliki", @profile.reload.madhhab
  end

  test "an unknown mode is refused" do
    patch zakat_profile_url, params: { zakat_profile: { madhhab: "shafii", mode: "rewrite" } }

    assert_response :unprocessable_entity
    assert_equal "maliki", @profile.reload.madhhab
  end

  test "disabling zakat keeps the records" do
    delete zakat_profile_url

    assert_redirected_to zakat_url
    assert_not @profile.reload.enrolled?
    assert Zakat::Profile.exists?(@profile.id)
  end

  test "the user answers the date their wealth reached the nisab" do
    assert_enqueued_with(job: Zakat::RecalculateJob) do
      patch zakat_nisab_start_url, params: { zakat_profile: { nisab_reached_on: "2025-03-01" } }
    end

    assert_redirected_to zakat_url(anchor: "questions")
    assert_equal Date.new(2025, 3, 1), @profile.reload.nisab_reached_on
  end
end
