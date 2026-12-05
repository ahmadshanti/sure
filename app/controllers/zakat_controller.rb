# The zakat page. A user who has not opted in sees only the opt-in; an
# enrolled user sees the assessment, the open questions and the ledger.
class ZakatController < ApplicationController
  def show
    @breadcrumbs = [ [ t("breadcrumbs.home"), root_path ], [ t("zakat.show.title"), nil ] ]
    @result = Zakat::Assessment.call(user: Current.user)

    if @result.status == :not_enrolled
      @profile = Zakat::Profile.find_by(user: Current.user) || Zakat::Profile.new
      render "zakat/opt_in"
    else
      @dashboard = Zakat::Dashboard.new(result: @result, user: Current.user)
      @payment_options = Zakat::PaymentOptions.new(user: Current.user)
    end
  end
end
