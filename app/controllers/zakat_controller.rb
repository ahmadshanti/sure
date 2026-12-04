class ZakatController < ApplicationController
  def show
    @assessment = Zakat::Assessment.new(user: Current.user)
    @writable_account_ids = Current.family.accounts.writable_by(Current.user).pluck(:id).to_set
    @breadcrumbs = [ [ t("breadcrumbs.home"), root_path ], [ t("zakat.show.title"), nil ] ]
  end
end
