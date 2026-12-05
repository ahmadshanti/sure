require "test_helper"

class Zakat::AccountSettingTest < ActiveSupport::TestCase
  setup do
    @owner = users(:family_admin)
    @member = users(:family_member)
  end

  test "the owner's cash account is proposed at 100% and needs no question" do
    setting = Zakat::AccountSetting.for(accounts(:depository), @owner)

    assert_equal "cash", setting.category
    assert_equal 100, setting.share_percent
    assert_not setting.needs_input?
  end

  test "an account shared with a member needs their share first" do
    setting = Zakat::AccountSetting.for(accounts(:depository), @member)

    assert_nil setting.share_percent
    assert setting.needs_input?
  end

  test "the owner is asked their share once someone the account is shared with has stated theirs" do
    Zakat::AccountSetting.create!(account: accounts(:depository), user: @member, category: "cash", share_percent: 40,
                                  source: "user", confirmed_at: Time.current)

    setting = Zakat::AccountSetting.for(accounts(:depository), @owner)

    assert_nil setting.share_percent
    assert setting.needs_input?
  end

  test "an owner's saved share is kept whatever others state" do
    Zakat::AccountSetting.create!(account: accounts(:depository), user: @owner, category: "cash", share_percent: 60,
                                  source: "user", confirmed_at: Time.current)
    Zakat::AccountSetting.create!(account: accounts(:depository), user: @member, category: "cash", share_percent: 40,
                                  source: "user", confirmed_at: Time.current)

    assert_equal BigDecimal("60"), Zakat::AccountSetting.for(accounts(:depository), @owner).share_percent
  end

  test "intent-dependent categories need confirmation" do
    assert Zakat::AccountSetting.for(accounts(:property), @owner).needs_input?
    assert Zakat::AccountSetting.for(accounts(:investment), @owner).needs_input?
  end

  test "a confirmed setting needs no input" do
    setting = Zakat::AccountSetting.create!(account: accounts(:property), user: @owner, category: "personal_use",
                                            share_percent: 100, confirmed_at: Time.current)

    assert_not setting.needs_input?
  end

  test "liabilities are debts and assets cannot be debts" do
    assert_equal "debt", Zakat::AccountSetting.for(accounts(:loan), @owner).category

    setting = Zakat::AccountSetting.new(account: accounts(:depository), user: @owner, category: "debt", share_percent: 100)
    assert_not setting.valid?
  end

  test "shares of one account cannot add up to more than 100%" do
    Zakat::AccountSetting.create!(account: accounts(:depository), user: @owner, category: "cash", share_percent: 60)
    member = Zakat::AccountSetting.new(account: accounts(:depository), user: @member, category: "cash", share_percent: 50)

    assert_not member.valid?
    member.share_percent = 40
    assert member.valid?
  end

  test "a share counts as its fraction" do
    setting = Zakat::AccountSetting.new(share_percent: 40)

    assert_equal BigDecimal("0.4"), setting.share_fraction
  end
end
