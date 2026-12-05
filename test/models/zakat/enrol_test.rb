require "test_helper"

class Zakat::EnrolTest < ActiveSupport::TestCase
  include ZakatTestHelper

  setup do
    @today = Date.current
  end

  test "re-enrolling with another madhhab restarts the running hawl through ChangeMadhhab" do
    profile = disabled_profile(:maliki)
    running = profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: @today - 100)

    result = Zakat::Enrol.call(user: zakat_user, madhhab: "hanbali")

    assert_equal :enrolled, result.status
    profile.reload
    assert profile.enrolled?
    assert_equal [ "hanbali", @today ], [ profile.madhhab, profile.nisab_reached_on ]
    assert_equal [ "broken", "madhhab_change_restart" ], [ running.reload.state, running.break_reason ]
  end

  test "re-enrolling with another madhhab is refused while a hawl is due, and nothing changes" do
    profile = disabled_profile(:maliki)
    due = profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: @today - 400, state: "due")

    result = Zakat::Enrol.call(user: zakat_user, madhhab: "hanbali")

    assert_equal :obligation_pending, result.status
    profile.reload
    assert_not profile.enrolled?
    assert_equal "maliki", profile.madhhab
    assert_equal "due", due.reload.state
  end

  test "re-enrolling with the same madhhab keeps the running hawl" do
    profile = disabled_profile(:maliki)
    running = profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: @today - 100)

    assert_equal :enrolled, Zakat::Enrol.call(user: zakat_user, madhhab: "maliki").status

    assert profile.reload.enrolled?
    assert_equal "running", running.reload.state
  end

  test "a first opt-in creates the profile; Hanafi without a metal is invalid" do
    assert_equal :invalid, Zakat::Enrol.call(user: zakat_user, madhhab: "hanafi").status
    assert_not Zakat::Profile.exists?(user: zakat_user)

    result = Zakat::Enrol.call(user: zakat_user, madhhab: "hanafi", hanafi_nisab_metal: "silver")

    assert_equal :enrolled, result.status
    assert_equal "silver", result.profile.hanafi_nisab_metal
  end

  private
    def disabled_profile(madhhab)
      zakat_profile(madhhab).tap { |profile| profile.update!(disabled_at: 1.day.ago) }
    end
end
