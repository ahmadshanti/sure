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

    patch zakat_review_url, params: { zakat_review: { rows: [ { account_id: accounts(:depository).id, category: "cash" } ] } }

    assert_redirected_to zakat_url
    assert_not Zakat::AccountSetting.exists?(account: accounts(:depository), user: @member)
  end

  test "the review lists the accounts waiting for an answer, with the proposal selected and the share shown, not asked" do
    share_brokerage

    get zakat_review_url

    assert_response :success
    assert_select "[data-zakat-review-row='#{accounts(:investment).id}']" do
      assert_select "select option[selected][value=investment_trading]"
      assert_select "input[name='zakat_review[rows][][share_percent]']", count: 0
      assert_select "p", text: /50%/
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
        { account_id: accounts(:depository).id, category: "excluded" },
        { account_id: accounts(:credit_card).id }
      ] } }
    end

    assert_redirected_to zakat_url
    depository = Zakat::AccountSetting.find_by!(account: accounts(:depository), user: @member)
    assert_equal [ "excluded", "user" ], [ depository.category, depository.source ]
    assert depository.confirmed?
    assert Zakat::AccountSetting.find_by!(account: accounts(:credit_card), user: @member).confirmed?
  end

  test "one invalid row saves nothing and shows the error under it" do
    share_brokerage

    assert_no_difference "Zakat::AccountSetting.count" do
      patch zakat_review_url, params: { zakat_review: { rows: [
        { account_id: accounts(:investment).id, category: "debt" },
        { account_id: accounts(:credit_card).id }
      ] } }
    end

    assert_response :unprocessable_entity
    assert_select "[data-zakat-review-row='#{accounts(:investment).id}'] [role=alert]"
  end

  test "an account not shared with the user saves nothing" do
    assert_no_difference "Zakat::AccountSetting.count" do
      patch zakat_review_url, params: { zakat_review: { rows: [
        { account_id: accounts(:depository).id, category: "cash" },
        { account_id: accounts(:investment).id }
      ] } }
    end

    assert_redirected_to zakat_review_url
    assert_equal I18n.t("zakat.reviews.update.unavailable"), flash[:alert]
  end

  test "a view-only user states the category of a shared account for their own zakat" do
    patch zakat_review_url, params: { zakat_review: { rows: [ { account_id: accounts(:credit_card).id, category: "excluded" } ] } }

    assert_equal "excluded", Zakat::AccountSetting.find_by!(account: accounts(:credit_card), user: @member).category
  end

  test "no share, amount, price or other user is permitted" do
    keys = capture_unpermitted_params do
      patch zakat_review_url, params: { zakat_review: { rows: [
        { account_id: accounts(:depository).id, category: "cash", share_percent: "100", balance: "1", user_id: users(:family_admin).id }
      ] } }
    end

    assert_equal %w[balance share_percent user_id], keys.sort
    assert Zakat::AccountSetting.exists?(account: accounts(:depository), user: @member)
  end

  test "without zakat on, answers are not saved" do
    @profile.destroy!

    patch zakat_review_url, params: { zakat_review: { rows: [ { account_id: accounts(:depository).id, category: "cash" } ] } }

    assert_redirected_to zakat_url
    assert_not Zakat::AccountSetting.exists?(account: accounts(:depository), user: @member)
  end

  test "no rows is a no-op" do
    patch zakat_review_url, params: { zakat_review: { rows: [] } }

    assert_redirected_to zakat_url
  end

  private
    # The admin's brokerage, shared with the member and holding money today:
    # its category depends on intent, so it waits on the review.
    def share_brokerage
      AccountShare.create!(account: accounts(:investment), user: @member, permission: "read_only", include_in_finances: true)
      zakat_balances(accounts(:investment), { (Date.current - 2)..Date.current => 10_000 })
    end
end
