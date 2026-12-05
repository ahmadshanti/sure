require "test_helper"

class Zakat::AccountSettingTest < ActiveSupport::TestCase
  setup do
    @owner = users(:family_admin)
    @member = users(:family_member)
  end

  test "an account shared with nobody who counts it is wholly the owner's" do
    setting = Zakat::AccountSetting.for(accounts(:investment), @owner)

    assert_equal 100, setting.share_percent
    assert_equal 1, setting.share_fraction
  end

  test "the owner and a user who counts the shared account hold half each, and neither is asked" do
    owner = Zakat::AccountSetting.for(accounts(:depository), @owner)
    member = Zakat::AccountSetting.for(accounts(:depository), @member)

    assert_equal [ 50, 50 ], [ owner.share_percent, member.share_percent ]
    assert_equal "cash", owner.category
    assert_not owner.needs_input?
    assert_not member.needs_input?
  end

  test "every user who counts the account takes an equal part, adding up to the whole" do
    third = User.create!(family: @owner.family, first_name: "Third", last_name: "Holder", email: "third-holder@example.com",
                         password: "password123456")
    AccountShare.create!(account: accounts(:depository), user: third, permission: "read_only", include_in_finances: true)
    settings = [ @owner, @member, third ].map { |user| Zakat::AccountSetting.for(accounts(:depository), user) }

    assert_equal [ BigDecimal("33.33") ] * 3, settings.map(&:share_percent)
    assert_in_delta 1, settings.sum(&:share_fraction), BigDecimal("1e-15")
  end

  test "a user who leaves a shared account out of their finances holds none of it" do
    account_shares(:depository_shared_with_member).update!(include_in_finances: false)

    assert_equal 0, Zakat::AccountSetting.for(accounts(:depository), @member).share_percent
    assert_equal 100, Zakat::AccountSetting.for(accounts(:depository), @owner).share_percent
  end

  test "intent-dependent categories need confirmation" do
    assert Zakat::AccountSetting.for(accounts(:property), @owner).needs_input?
    assert Zakat::AccountSetting.for(accounts(:investment), @owner).needs_input?
  end

  test "a confirmed setting needs no input" do
    setting = Zakat::AccountSetting.create!(account: accounts(:property), user: @owner, category: "personal_use",
                                            confirmed_at: Time.current)

    assert_not setting.needs_input?
  end

  test "liabilities are debts and assets cannot be debts" do
    assert_equal "debt", Zakat::AccountSetting.for(accounts(:loan), @owner).category

    setting = Zakat::AccountSetting.new(account: accounts(:depository), user: @owner, category: "debt")
    assert_not setting.valid?
  end
end
