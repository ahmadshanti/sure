require "test_helper"

class Zakat::CorrectionsControllerTest < ActionDispatch::IntegrationTest
  include ZakatTestHelper

  setup do
    sign_in zakat_user
    profile = zakat_profile(:maliki)
    hawl = profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: Date.current - 800)
    hawl.finalize!(amount: 100, currency: "USD", snapshot: { "pool" => 4_000 })
    @correction = Zakat::LedgerEntry.create!(user: zakat_user, hawl: hawl, kind: "arrears", amount: 20, currency: "USD",
                                             paid_on: Date.current, idempotency_key: "correction:120", reason: "recomputed")
  end

  test "accepting a correction counts it and rechecks the user's zakat" do
    assert_enqueued_with(job: Zakat::RecalculateJob) do
      patch accept_zakat_correction_url(@correction)
    end

    assert_redirected_to zakat_url(anchor: "payments")
    assert @correction.reload.accepted_at.present?
  end

  test "rejecting a correction" do
    patch reject_zakat_correction_url(@correction)

    assert @correction.reload.rejected?
  end

  test "another user's correction is not found" do
    sign_in users(:family_admin)

    patch accept_zakat_correction_url(@correction)

    assert_response :not_found
    assert_nil @correction.reload.accepted_at
  end
end
