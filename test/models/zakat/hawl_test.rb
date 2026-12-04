require "test_helper"

class Zakat::HawlTest < ActiveSupport::TestCase
  setup do
    @user = users(:family_admin)
    @profile = Zakat::Profile.create!(user: @user, madhhab: "shafii")
    @hawl = @profile.hawls.create!(madhhab: "shafii", policy_version: "v1", started_on: Date.new(2025, 3, 1))
  end

  test "fills the hijri start and the lunar due date" do
    assert_equal Zakat::HijriDate.from_date(@hawl.started_on).to_s, @hawl.started_on_hijri
    assert_equal Zakat::HijriDate.from_date(@hawl.started_on).next_year.to_date, @hawl.due_on
    assert @hawl.running?
  end

  test "the obligation is fixed once on finalization" do
    @hawl.finalize!(amount: 2_500, currency: "ILS", snapshot: { "pool" => 100_000 })

    assert @hawl.finalized?
    assert_equal 2_500, @hawl.amount_due
    assert @hawl.checksum.present?
    assert_raises(ArgumentError) { @hawl.finalize!(amount: 5_000, currency: "ILS", snapshot: {}) }
  end

  test "a finalized hawl cannot be rewritten" do
    @hawl.finalize!(amount: 2_500, currency: "ILS", snapshot: { "pool" => 100_000 })

    assert_not @hawl.update(amount_due: 5_000)
    assert_equal 2_500, @hawl.reload.amount_due
  end

  test "saved money can change after finalization; it is planning only" do
    @hawl.finalize!(amount: 2_500, currency: "ILS", snapshot: { "pool" => 100_000 })

    assert @hawl.update(saved_amount: 600)
  end

  test "remaining is due minus payments, with accepted corrections" do
    @hawl.finalize!(amount: 2_500, currency: "ILS", snapshot: { "pool" => 100_000 })
    pay(1_000)
    pay(500)
    assert_equal 1_000, @hawl.remaining

    arrears = @hawl.ledger_entries.create!(user: @user, kind: "arrears", amount: 300, currency: "ILS",
                                           paid_on: Date.current, idempotency_key: "arr-1", reason: "back-dated import")
    assert_equal 1_000, @hawl.remaining, "pending corrections do not count"

    arrears.accept!
    assert_equal 1_300, @hawl.remaining
  end

  private
    def pay(amount)
      @hawl.ledger_entries.create!(user: @user, kind: "payment", amount: amount, currency: "ILS",
                                   paid_on: Date.current, idempotency_key: SecureRandom.uuid, accepted_at: Time.current)
    end
end
