require "test_helper"

class Zakat::ReviewTest < ActiveSupport::TestCase
  include ZakatTestHelper

  setup do
    @member = users(:family_member)
    @depository = accounts(:depository)
    @credit_card = accounts(:credit_card)
  end

  test "an account holding money that needs an answer is pending and blocking" do
    review = review_with(blocker(:needs_input, @depository, "category"))

    assert_equal [ @depository ], review.pending.map(&:account)
    assert review.pending.first.blocking
    assert review.pending?
  end

  test "an unanswered account worth zero is pending but not blocking" do
    review = review_with(blocker(:unknown, @depository, "needs_input"))

    assert_equal [ @depository ], review.pending.map(&:account)
    assert_not review.pending.first.blocking
  end

  test "an unpriced zero line is not a question" do
    assert_not review_with(blocker(:unknown, @depository, "held")).pending?
  end

  test "blocking rows come first, then by name, each account once" do
    empty = Depository.new.then { |type| @member.family.accounts.create!(name: "AAA empty", owner: users(:family_admin), balance: 0, currency: "USD", accountable: type, status: "active") }
    AccountShare.create!(account: empty, user: @member, permission: "full_control", include_in_finances: true)

    review = review_with(
      blocker(:unknown, empty, "needs_input"),
      blocker(:needs_input, @depository, "category"),
      blocker(:needs_input, @depository, "share_percent")
    )

    assert_equal [ @depository, empty ], review.pending.map(&:account)
  end

  test "the share is asked on accounts shared with the user and on owned accounts shared with others" do
    own_alone = zakat_account(Depository, user: users(:family_admin))
    admin_review = review_with(blocker(:needs_input, @depository, "category"), blocker(:needs_input, own_alone, "category"),
                               user: users(:family_admin))

    assert_equal({ @depository => true, own_alone => false }, admin_review.pending.to_h { |row| [ row.account, row.share_asked ] })
    assert review_with(blocker(:needs_input, @credit_card, "share_percent")).pending.first.share_asked
  end

  test "answered lists the user's confirmed settings, not pending ones" do
    zakat_setting(@credit_card, "debt", user: @member, share: 50)
    zakat_setting(@depository, "cash", user: @member, share: 50, confirmed: false)

    review = review_with

    assert_equal [ @credit_card ], review.answered.map(&:account)
    assert_equal BigDecimal("50"), review.answered.first.setting.share_percent
  end

  test "answered leaves out accounts no longer in the user's finances" do
    zakat_setting(@credit_card, "debt", user: @member, share: 50)
    AccountShare.where(account: @credit_card, user: @member).update_all(include_in_finances: false)

    assert_empty review_with.answered
  end

  test "a blocker for an account outside the user's finances is ignored" do
    foreign = zakat_account(Depository)

    assert_not review_with(blocker(:needs_input, foreign, "category")).pending?
  end

  private
    def review_with(*blockers, user: @member)
      result = Zakat::Assessment::Result.new(
        status: :needs_input, profile: nil, as_of: Date.current, currency: "USD", expected: nil, hawls: [],
        blockers: blockers, explanation: nil, day: nil, plans: [], decisions: [], days: []
      )
      Zakat::Review.new(result: result, user: user)
    end

    def blocker(kind, account, rule)
      Zakat::Assessment::Blocker.new(kind: kind, account_id: account.id, rule: rule, date: Date.current)
    end
end
