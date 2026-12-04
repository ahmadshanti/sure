require "test_helper"

class Zakat::ProfileTest < ActiveSupport::TestCase
  setup do
    @user = users(:family_admin)
  end

  test "gold sets the nisab for Maliki, Shafi'i and Hanbali" do
    %w[maliki shafii hanbali].each do |madhhab|
      profile = Zakat::Profile.new(user: @user, madhhab: madhhab)

      assert profile.valid?, profile.errors.full_messages.to_sentence
      assert_equal "gold", profile.nisab_metal
      assert_equal Zakat::GOLD_NISAB_GRAMS, profile.nisab_grams
    end
  end

  test "a Hanafi user must choose gold or silver" do
    profile = Zakat::Profile.new(user: @user, madhhab: "hanafi")
    assert_not profile.valid?

    profile.hanafi_nisab_metal = "silver"
    assert profile.valid?
    assert_equal Zakat::SILVER_NISAB_GRAMS, profile.nisab_grams
  end

  test "only Hanafi users carry a nisab metal choice" do
    profile = Zakat::Profile.new(user: @user, madhhab: "shafii", hanafi_nisab_metal: "silver")

    assert_not profile.valid?
  end

  test "rejects unknown madhhabs" do
    assert_not Zakat::Profile.new(user: @user, madhhab: "saudi").valid?
  end

  test "the due date is one lunar year after the start" do
    profile = Zakat::Profile.new(user: @user, madhhab: "shafii")
    start = Date.new(2026, 2, 18) # 1 Ramadan 1447

    assert_equal Zakat::HijriDate.from_date(start).next_year.to_date, profile.due_date_for(start)
    assert_operator (profile.due_date_for(start) - start).to_i, :<, 356
  end

  test "enrolled until disabled" do
    profile = Zakat::Profile.create!(user: @user, madhhab: "maliki")
    assert profile.enrolled?

    profile.update!(disabled_at: Time.current)
    assert_not profile.enrolled?
  end
end
