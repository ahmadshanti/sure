# Saves the zakat rule of one account. Only someone who may edit the account
# (its owner, or a member it is shared with at full control) can change it;
# anyone else gets a 404, as for the account itself.
class Zakat::AccountSettingsController < ApplicationController
  def update
    account = Current.family.accounts.writable_by(Current.user).find(params[:id])
    setting = Zakat::AccountSetting.find_or_initialize_by(account: account)

    if setting.update(setting_params)
      redirect_to zakat_path(anchor: "breakdown"), notice: t(".success", account: account.name)
    else
      redirect_to zakat_path(anchor: "breakdown"), alert: setting.errors.full_messages.to_sentence
    end
  end

  private
    def setting_params
      params.require(:zakat_account_setting).permit(:treatment, :zakatable_percent, :monthly_instalment)
    end
end
