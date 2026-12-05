require "test_helper"

class Zakat::ProfileTest < ActiveSupport::TestCase
  setup do
    @user = users(:family_admin)
  end

  test "gold sets the nisab for Maliki, Shafi'i and Hanbali" do
    %w[maliki shafii hanbali].each do |madhhab|
      profile = Zakat::Profile.new(user: @user, madhhab: madhhab)

      assert profile.valid?, profile.errors.full_messages.to_sentence
      assert_equal "gold", profile.policy.nisab_metal(profile)
      assert_equal BigDecimal("85"), profile.policy.nisab_grams(profile)
    end
  end

  test "a Hanafi user must choose gold or silver" do
    profile = Zakat::Profile.new(user: @user, madhhab: "hanafi")
    assert_not profile.valid?

    profile.hanafi_nisab_metal = "silver"
    assert profile.valid?
    assert_equal BigDecimal("595"), profile.policy.nisab_grams(profile)
  end

  test "only Hanafi users carry a nisab metal choice" do
    profile = Zakat::Profile.new(user: @user, madhhab: "shafii", hanafi_nisab_metal: "silver")

    assert_not profile.valid?
  end

  test "rejects unknown madhhabs" do
    assert_not Zakat::Profile.new(user: @user, madhhab: "saudi").valid?
  end

  test "enrolled until disabled" do
    profile = Zakat::Profile.create!(user: @user, madhhab: "maliki")
    assert profile.enrolled?

    profile.update!(disabled_at: Time.current)
    assert_not profile.enrolled?
  end
end
