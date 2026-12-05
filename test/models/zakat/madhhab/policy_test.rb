require "test_helper"

class Zakat::Madhhab::PolicyTest < ActiveSupport::TestCase
  setup do
    @user = users(:family_admin)
  end

  test "gold sets the paper-money nisab except for Hanafi, where the user chooses" do
    %w[maliki shafii hanbali].each do |madhhab|
      policy = Zakat::Madhhab::Policy.for(madhhab)

      assert_equal "gold", policy.decision("nisab.paper_money_metal").value, madhhab
      assert_equal BigDecimal("85"), policy.nisab_grams(Zakat::Profile.new(user: @user, madhhab: madhhab)), madhhab
    end

    hanafi = Zakat::Madhhab::Policy.for(:hanafi)
    assert_equal "user_choice", hanafi.decision("nisab.paper_money_metal").value
    assert_equal BigDecimal("595"), hanafi.nisab_grams(Zakat::Profile.new(user: @user, madhhab: "hanafi", hanafi_nisab_metal: "silver"))
    assert_equal BigDecimal("85"), hanafi.nisab_grams(Zakat::Profile.new(user: @user, madhhab: "hanafi", hanafi_nisab_metal: "gold"))
  end

  test "each madhhab and version is loaded once" do
    assert_same Zakat::Madhhab::Policy.for(:maliki), Zakat::Madhhab::Policy.for("maliki", version: "v1")
  end

  test "to_h gives the madhhab, version and rulings for a snapshot" do
    snapshot = Zakat::Madhhab::Policy.for(:hanbali).to_h

    assert_equal "hanbali", snapshot["madhhab"]
    assert_equal 1, snapshot["version"]
    assert_equal "by_parts", snapshot.dig("combine", "gold_silver", "rule")
    assert snapshot.frozen?
  end

  test "zakat is the policy rate in BigDecimal, rounded half up to four places" do
    policy = Zakat::Madhhab::Policy.for(:shafii)

    assert_kind_of Zakat::Madhhab::Base, policy
    assert_equal BigDecimal("250"), policy.zakat_on(BigDecimal("10000"))
    assert_equal BigDecimal("0.0309"), policy.zakat_on(BigDecimal("1.23456"))
    assert_kind_of BigDecimal, policy.zakat_on(1000)
  end

  test "loads the policy version stored on the profile" do
    profile = Zakat::Profile.new(user: @user, madhhab: "shafii")

    policy = Zakat::Madhhab::Policy.for(profile.madhhab, version: profile.policy_version)

    assert_equal "none", policy.decision("combine.gold_silver").value
  end

  test "a malformed policy version raises instead of reaching the file system" do
    assert_raises(ArgumentError) { Zakat::Madhhab::Policy.for(:hanafi, version: "v1/../v1") }
  end

  test "a key that runs past a ruling is unsupported" do
    decision = Zakat::Madhhab::Policy.for(:hanafi).decision("rate.rule.extra")

    assert_not decision.supported?
  end

  test "an unknown madhhab raises" do
    assert_raises(ArgumentError) { Zakat::Madhhab::Policy.for("jafari") }
    assert_raises(ArgumentError) { Zakat::Madhhab::Policy.for("../v1/hanafi") }
  end

  test "a ruling the file does not give is unsupported, with no value" do
    decision = Zakat::Madhhab::Policy.for(:shafii).decision("hawl.no_such_rule")

    assert_kind_of Zakat::Decision, decision
    assert_equal :unsupported, decision.status
    assert_not decision.supported?
    assert_nil decision.value
    assert_nil decision.citation
  end

  test "documented and adopted rulings keep their status and citation" do
    policy = Zakat::Madhhab::Policy.for(:hanafi)

    documented = policy.decision("hawl.nisab_persistence")
    assert_equal :applied, documented.status
    assert_equal "ends_only", documented.value
    assert_equal "Radd al-Muhtar; Bidayat al-Mujtahid", documented.citation["book"]

    adopted = policy.decision("debts.deferred")
    assert adopted.adopted?
    assert adopted.supported?
  end
  # The page and the explanation show adopted rulings as the team's choice.
  test "a ruling is labelled by its status for the explanation" do
    policy = Zakat::Madhhab::Policy.for(:shafii)

    assert_equal "adopted by the team as the prevailing Shafi'i view", policy.decision("lots.value_changes").label("shafii")
    assert_equal "documented", policy.decision("hawl.after_break").label("shafii")
    assert_equal "unsupported: no ruling in the policy file", policy.decision("hawl.no_such_rule").label("shafii")
  end
  test "a ruling adopted for mufti review says so, and a cautious one is named as such" do
    maliki = Zakat::Madhhab::Policy.for(:maliki)
    shafii = Zakat::Madhhab::Policy.for(:shafii)

    assert_equal "adopted by the team as the cautious option, under which zakat is not missed; needs mufti review",
                 maliki.decision("assets.trade_goods_trader_type").label("maliki")
    assert_equal "adopted by the team as the prevailing Shafi'i view; needs mufti review",
                 shafii.decision("hawl.trade_goods_with_cash_dip").label("shafii")
  end
end
