require "test_helper"

class Zakat::PaymentsControllerTest < ActionDispatch::IntegrationTest
  include ZakatTestHelper

  setup do
    sign_in zakat_user
    resolver = offline_resolver
    Zakat::PriceResolver.stubs(:new).returns(resolver)
    profile = zakat_profile(:maliki)
    @older = finalized(profile, Date.current - 800, 100)
    @newer = finalized(profile, Date.current - 400, 100)
  end

  test "a payment is allocated to the oldest due hawl first" do
    post zakat_payments_url, params: payment(amount: "150")

    assert_redirected_to zakat_url(anchor: "payments")
    rows = Zakat::LedgerEntry.where(user: zakat_user).order(:created_at)
    assert_equal [ [ @older.id, BigDecimal("100") ], [ @newer.id, BigDecimal("50") ] ], rows.map { |row| [ row.hawl_id, row.amount ] }
  end

  test "submitting the same form twice records the payment once" do
    params = payment(amount: "60")

    2.times { post zakat_payments_url, params: params }

    assert_equal 1, Zakat::LedgerEntry.where(user: zakat_user).count
  end

  test "a currency outside the server's list is refused" do
    post zakat_payments_url, params: payment(amount: "60", currency: "XAU")

    assert_redirected_to zakat_url(anchor: "payments")
    assert_equal 0, Zakat::LedgerEntry.count
  end

  test "only the amount is accepted as a number" do
    keys = capture_unpermitted_params do
      post zakat_payments_url, params: payment(amount: "60").deep_merge(zakat_payment: { fx_rate_used: "9", amount_in_hawl_currency: "999", hawl_id: @newer.id })
    end

    assert_equal %w[amount_in_hawl_currency fx_rate_used hawl_id], keys.sort
    assert_equal [ @older.id ], Zakat::LedgerEntry.pluck(:hawl_id)
  end

  test "a transaction from another family cannot be linked" do
    post zakat_payments_url, params: payment(amount: "60").deep_merge(zakat_payment: { entry_id: entries(:transaction).id })

    assert_nil Zakat::LedgerEntry.sole.entry_id
  end

  private
    def payment(amount:, currency: "USD")
      { zakat_payment: { amount: amount, currency: currency, paid_on: Date.current.iso8601, idempotency_key: SecureRandom.uuid } }
    end

    def finalized(profile, started_on, amount)
      profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: started_on).tap do |hawl|
        hawl.finalize!(amount: amount, currency: "USD", snapshot: { "pool" => amount * 40 })
      end
    end
end
