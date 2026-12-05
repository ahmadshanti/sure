# Records zakat the user paid. The amount is the only number accepted: the
# currency must be one the server offers, the rate comes from the server on
# the payment day, and the idempotency key generated when the form rendered
# makes a double submit record once.
class Zakat::PaymentsController < ApplicationController
  def create
    options = Zakat::PaymentOptions.new(user: Current.user)
    payment = options.parse(payment_params)
    return redirect_to(zakat_path(anchor: "payments"), alert: t(".invalid")) if payment.nil?

    result = Zakat::RecordPayment.call(user: Current.user, **payment)
    redirect_to zakat_path(anchor: "payments"), **flash_for(result.status)
  end

  private
    def payment_params
      params.require(:zakat_payment).permit(:amount, :currency, :paid_on, :entry_id, :idempotency_key)
    end

    def flash_for(status)
      case status
      when :recorded then { notice: t("zakat.payments.create.recorded") }
      when :duplicate then { notice: t("zakat.payments.create.duplicate") }
      else { alert: t("zakat.payments.create.held") }
      end
    end
end
