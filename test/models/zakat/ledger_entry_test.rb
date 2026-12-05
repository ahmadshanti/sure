require "test_helper"

class Zakat::LedgerEntryTest < ActiveSupport::TestCase
  setup do
    @user = users(:family_admin)
    @profile = Zakat::Profile.create!(user: @user, madhhab: "maliki")
    @hawl = @profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: Date.new(2025, 3, 1))
  end

  test "payments need a finalized hawl" do
    entry = build_entry(kind: "payment", hawl: @hawl)
    assert_not entry.valid?

    @hawl.finalize!(amount: 2_500, currency: "ILS", snapshot: { "pool" => 100_000 })
    assert build_entry(kind: "payment", hawl: @hawl).valid?
  end

  test "an advance can wait without a hawl" do
    assert build_entry(kind: "advance", hawl: nil).valid?
    assert_not build_entry(kind: "payment", hawl: nil).valid?
  end

  test "corrections need a reason" do
    @hawl.finalize!(amount: 2_500, currency: "ILS", snapshot: { "pool" => 100_000 })

    assert_not build_entry(kind: "cancellation", hawl: @hawl).valid?
    assert build_entry(kind: "cancellation", hawl: @hawl, reason: "lost after the due date without negligence").valid?
  end

  test "entries are append-only except acceptance" do
    @hawl.finalize!(amount: 2_500, currency: "ILS", snapshot: { "pool" => 100_000 })
    entry = build_entry(kind: "arrears", hawl: @hawl, reason: "import").tap(&:save!)

    assert_not entry.update(amount: 999)
    entry.reload.accept!
    assert entry.reload.accepted_at.present?
  end

  test "a rejected correction is no longer pending and cannot then be accepted" do
    @hawl.finalize!(amount: 2_500, currency: "ILS", snapshot: { "pool" => 100_000 })
    entry = build_entry(kind: "overpayment", hawl: @hawl, reason: "recomputed").tap(&:save!)

    entry.reject!

    assert entry.reload.rejected?
    assert_not_includes Zakat::LedgerEntry.pending, entry
    assert_raises(ActiveRecord::RecordInvalid) { entry.accept! }
    assert_equal BigDecimal("2500"), @hawl.reload.remaining
  end

  test "the same idempotency key cannot be recorded twice for a hawl" do
    @hawl.finalize!(amount: 2_500, currency: "ILS", snapshot: { "pool" => 100_000 })
    build_entry(kind: "payment", hawl: @hawl, idempotency_key: "k1").save!

    assert_raises(ActiveRecord::RecordNotUnique) do
      build_entry(kind: "payment", hawl: @hawl, idempotency_key: "k1").save!
    end
  end

  private
    def build_entry(kind:, hawl:, reason: nil, idempotency_key: SecureRandom.uuid)
      Zakat::LedgerEntry.new(user: @user, hawl: hawl, kind: kind, amount: 100, currency: "ILS",
                             paid_on: Date.current, idempotency_key: idempotency_key, reason: reason)
    end
end
