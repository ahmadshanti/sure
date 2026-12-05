require "test_helper"

class Zakat::ReviewsControllerTest < ActionDispatch::IntegrationTest
  include ZakatTestHelper

  setup do
    @member = users(:family_member)
    sign_in @member
    @profile = zakat_profile(:shafii, user: @member)
  end

  test "without zakat on, the review sends the user to the opt-in" do
    @profile.destroy!

    get zakat_review_url

    assert_redirected_to zakat_url
  end

  test "a user who turned zakat off cannot save answers" do
    @profile.update!(disabled_at: Time.current)

    patch zakat_review_url, params: { zakat_review: { rows: [ { account_id: accounts(:depository).id, category: "cash", share_percent: "40" } ] } }

    assert_redirected_to zakat_url
    assert_not Zakat::AccountSetting.exists?(account: accounts(:depository), user: @member)
  end

  test "the review lists the accounts waiting for an answer, with the proposal selected" do
    get zakat_review_url

    assert_response :success
    assert_select "[data-zakat-review-row='#{accounts(:depository).id}']" do
      assert_select "select option[selected][value=cash]"
      assert_select "input[type=number][name='zakat_review[rows][][share_percent]']"
    end
  end

  test "with nothing to answer, the review goes back to the dashboard" do
    Zakat::Assessment.stubs(:call).returns(stub(blockers: [], status: :final))

    get zakat_review_url

    assert_redirected_to zakat_url
  end

  test "confirming saves every row and recalculates once" do
    assert_enqueued_jobs 1, only: Zakat::RecalculateJob do
      patch zakat_review_url, params: { zakat_review: { rows: [
        { account_id: accounts(:depository).id, category: "excluded", share_percent: "40" },
        { account_id: accounts(:credit_card).id, share_percent: "50" }
      ] } }
    end

    assert_redirected_to zakat_url
    depository = Zakat::AccountSetting.find_by!(account: accounts(:depository), user: @member)
    assert_equal [ "excluded", BigDecimal("40"), "user" ], [ depository.category, depository.share_percent, depository.source ]
    assert depository.confirmed?
    assert_equal BigDecimal("50"), Zakat::AccountSetting.find_by!(account: accounts(:credit_card), user: @member).share_percent
  end

  test "one invalid row saves nothing and shows the error under it" do
    assert_no_difference "Zakat::AccountSetting.count" do
      patch zakat_review_url, params: { zakat_review: { rows: [
        { account_id: accounts(:depository).id, category: "debt", share_percent: "40" },
        { account_id: accounts(:credit_card).id, share_percent: "50" }
      ] } }
    end

    assert_response :unprocessable_entity
    assert_select "[data-zakat-review-row='#{accounts(:depository).id}'] [role=alert]"
  end

  test "an account not shared with the user saves nothing" do
    assert_no_difference "Zakat::AccountSetting.count" do
      patch zakat_review_url, params: { zakat_review: { rows: [
        { account_id: accounts(:depository).id, category: "cash", share_percent: "40" },
        { account_id: accounts(:investment).id, share_percent: "50" }
      ] } }
    end

    assert_redirected_to zakat_review_url
    assert_equal I18n.t("zakat.reviews.update.unavailable"), flash[:alert]
  end

  test "a view-only user states the category of a shared account for their own zakat" do
    patch zakat_review_url, params: { zakat_review: { rows: [ { account_id: accounts(:credit_card).id, category: "excluded", share_percent: "50" } ] } }

    setting = Zakat::AccountSetting.find_by!(account: accounts(:credit_card), user: @member)
    assert_equal [ "excluded", BigDecimal("50") ], [ setting.category, setting.share_percent ]
  end

  test "no amount, price or other user is permitted" do
    keys = capture_unpermitted_params do
      patch zakat_review_url, params: { zakat_review: { rows: [
        { account_id: accounts(:depository).id, category: "cash", share_percent: "100", balance: "1", user_id: users(:family_admin).id }
      ] } }
    end

    assert_equal %w[balance user_id], keys.sort
    assert Zakat::AccountSetting.exists?(account: accounts(:depository), user: @member)
  end

  test "without zakat on, answers are not saved" do
    @profile.destroy!

    patch zakat_review_url, params: { zakat_review: { rows: [ { account_id: accounts(:depository).id, category: "cash", share_percent: "40" } ] } }

    assert_redirected_to zakat_url
    assert_not Zakat::AccountSetting.exists?(account: accounts(:depository), user: @member)
  end

  test "no rows is a no-op" do
    patch zakat_review_url, params: { zakat_review: { rows: [] } }

    assert_redirected_to zakat_url
  end
end
