require "test_helper"

class Zakat::EnrolmentsControllerTest < ActionDispatch::IntegrationTest
  include ZakatTestHelper

  setup do
    sign_in zakat_user
  end

  test "enrolling as Maliki saves the madhhab and no Hanafi metal" do
    assert_enqueued_with(job: Zakat::RecalculateJob) do
      post zakat_enrolment_url, params: { zakat_profile: { madhhab: "maliki", hanafi_nisab_metal: "silver", confirmed: "1" } }
    end

    assert_redirected_to zakat_review_url
    profile = Zakat::Profile.find_by!(user: zakat_user)
    assert_equal [ "maliki", nil ], [ profile.madhhab, profile.hanafi_nisab_metal ]
    assert profile.enrolled?
  end

  test "with nothing to review, the dashboard still says zakat is on" do
    post zakat_enrolment_url, params: { zakat_profile: { madhhab: "maliki", confirmed: "1" } }
    follow_redirect!

    assert_redirected_to zakat_url
    follow_redirect!
    assert_equal I18n.t("zakat.enrolments.create.success"), flash[:notice]
  end

  test "enrolling as Hanafi needs a nisab metal" do
    post zakat_enrolment_url, params: { zakat_profile: { madhhab: "hanafi", confirmed: "1" } }

    assert_response :unprocessable_entity
    assert_not Zakat::Profile.exists?(user: zakat_user)
  end

  test "enrolling as Hanafi with silver" do
    post zakat_enrolment_url, params: { zakat_profile: { madhhab: "hanafi", hanafi_nisab_metal: "silver", confirmed: "1" } }

    assert_equal "silver", Zakat::Profile.find_by!(user: zakat_user).hanafi_nisab_metal
  end

  test "opting in needs the user's confirmation" do
    post zakat_enrolment_url, params: { zakat_profile: { madhhab: "shafii" } }

    assert_response :unprocessable_entity
    assert_not Zakat::Profile.exists?(user: zakat_user)
  end

  test "price, rate and nisab params are not permitted" do
    keys = capture_unpermitted_params do
      post zakat_enrolment_url, params: { zakat_profile: { madhhab: "shafii", confirmed: "1", gold_price_per_gram: "1",
                                                           silver_price_per_gram: "1", nisab: "1", rate: "0.03" } }
    end

    assert_equal %w[gold_price_per_gram nisab rate silver_price_per_gram], keys.sort
    assert_equal "shafii", Zakat::Profile.find_by!(user: zakat_user).madhhab
  end

  test "a user who disabled zakat can opt in again" do
    profile = zakat_profile(:maliki)
    profile.update!(disabled_at: Time.current)

    post zakat_enrolment_url, params: { zakat_profile: { madhhab: "hanbali", confirmed: "1" } }

    assert profile.reload.enrolled?
    assert_equal "hanbali", profile.madhhab
  end

  test "opting in again with another madhhab is refused while a hawl is due" do
    profile = zakat_profile(:maliki)
    profile.update!(disabled_at: Time.current)
    profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: Date.current - 400, state: "due")

    post zakat_enrolment_url, params: { zakat_profile: { madhhab: "hanbali", confirmed: "1" } }

    assert_response :unprocessable_entity
    assert_match I18n.t("zakat.enrolments.create.obligation_pending"), response.body
    assert_equal "maliki", profile.reload.madhhab
    assert_not profile.enrolled?
  end
end
