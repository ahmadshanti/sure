# Answers a zakat question about one account for the current user: the
# category of the money in it, or the user's share of it.
#
# Only someone who may edit the account (Account.writable_by) can set its
# category; anyone it is shared with can state their own share. Any other
# account is a 404, as for the account itself. No amount is accepted.
class Zakat::AccountSettingsController < ApplicationController
  def update
    account = Current.family.accounts.included_in_finances_for(Current.user).find(params[:id])
    raise ActiveRecord::RecordNotFound if setting_params.key?(:category) && !writable?(account)

    setting = Zakat::AccountSetting.for(account, Current.user)
    setting.assign_attributes(setting_params)
    setting.source = "user" if setting_params.key?(:category)
    setting.confirmed_at = Time.current if setting_params.key?(:category) || !Zakat::AccountSetting::INTENT_DEPENDENT.include?(setting.category)

    if setting.save
      Zakat::RecalculateJob.perform_later(Current.user)
      redirect_to zakat_path(anchor: "questions"), notice: t(".success", account: account.name)
    else
      redirect_to zakat_path(anchor: "questions"), alert: setting.errors.full_messages.to_sentence
    end
  end

  private
    def setting_params
      @setting_params ||= params.require(:zakat_account_setting).permit(:category, :share_percent)
    end

    def writable?(account)
      Current.family.accounts.writable_by(Current.user).exists?(account.id)
    end
end
