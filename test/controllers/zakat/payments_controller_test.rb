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
    @account = zakat_account(Depository)
  end

  test "a payment is the chosen transaction's amount and date, allocated to the oldest due hawl first" do
    paid = spend(150, on: Date.current - 3)

    post zakat_payments_url, params: { zakat_payment: { entry_id: paid.id } }

    assert_redirected_to zakat_url(anchor: "payments")
    rows = Zakat::LedgerEntry.where(user: zakat_user).order(:created_at)
    assert_equal [ [ @older.id, BigDecimal("100") ], [ @newer.id, BigDecimal("50") ] ], rows.map { |row| [ row.hawl_id, row.amount ] }
    assert_equal [ [ paid.id, Date.current - 3, "USD" ] ], rows.map { |row| [ row.entry_id, row.paid_on, row.currency ] }.uniq
  end

  test "a transaction is recorded once however often it is submitted" do
    paid = spend(60)

    2.times { post zakat_payments_url, params: { zakat_payment: { entry_id: paid.id } } }

    assert_equal 1, Zakat::LedgerEntry.where(user: zakat_user).count
  end

  test "an amount, currency or date typed in is not accepted" do
    paid = spend(60)

    keys = capture_unpermitted_params do
      post zakat_payments_url, params: { zakat_payment: { entry_id: paid.id, amount: "999", currency: "EUR", paid_on: "2020-01-01",
                                                          idempotency_key: SecureRandom.uuid, fx_rate_used: "9", hawl_id: @newer.id } }
    end

    assert_equal %w[amount currency fx_rate_used hawl_id idempotency_key paid_on], keys.sort
    row = Zakat::LedgerEntry.sole
    assert_equal [ @older.id, BigDecimal("60"), "USD", Date.current ], [ row.hawl_id, row.amount, row.currency, row.paid_on ]
  end

  test "without a transaction nothing is recorded" do
    post zakat_payments_url, params: { zakat_payment: { amount: "60" } }

    assert_redirected_to zakat_url(anchor: "payments")
    assert_equal I18n.t("zakat.payments.create.invalid"), flash[:alert]
    assert_equal 0, Zakat::LedgerEntry.count
  end

  test "money coming in cannot be recorded as a payment" do
    income = spend(-500)

    post zakat_payments_url, params: { zakat_payment: { entry_id: income.id } }

    assert_equal 0, Zakat::LedgerEntry.count
  end

  test "a transaction from another family cannot be recorded" do
    post zakat_payments_url, params: { zakat_payment: { entry_id: entries(:transaction).id } }

    assert_equal 0, Zakat::LedgerEntry.count
  end

  private
    # amount > 0 is money going out, as Sure stores it.
    def spend(amount, on: Date.current)
      @account.entries.create!(name: "Zakat", date: on, amount: amount, currency: "USD", entryable: Transaction.new(kind: "standard"))
    end

    def finalized(profile, started_on, amount)
      profile.hawls.create!(madhhab: "maliki", policy_version: "v1", started_on: started_on).tap do |hawl|
        hawl.finalize!(amount: amount, currency: "USD", snapshot: { "pool" => amount * 40 })
      end
    end
end
