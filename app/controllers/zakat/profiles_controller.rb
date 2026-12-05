# Zakat settings: change the madhhab (continuing or restarting the running
# hawl) and turn zakat off. Prices never come from here; they are resolved
# on the server.
class Zakat::ProfilesController < ApplicationController
  before_action :set_profile

  def edit
  end

  def update
    attrs = params.require(:zakat_profile).permit(:madhhab, :hanafi_nisab_metal, :mode)
    return refuse(t(".invalid")) unless Zakat::MADHHABS.include?(attrs[:madhhab]) && Zakat::ChangeMadhhab::MODES.map(&:to_s).include?(attrs[:mode])

    result = Zakat::ChangeMadhhab.call(profile: @profile, madhhab: attrs[:madhhab], mode: attrs[:mode],
                                       hanafi_nisab_metal: attrs[:hanafi_nisab_metal].presence)
    case result.status
    when :changed
      Zakat::RecalculateJob.perform_later(Current.user)
      redirect_to zakat_path, notice: t(".success")
    when :obligation_pending
      refuse(t(".obligation_pending"))
    else
      refuse(@profile.errors.full_messages.to_sentence.presence || t(".invalid"))
    end
  end

  # Turns zakat off. The hawls and ledger stay, so opting in again resumes.
  def destroy
    @profile.update!(disabled_at: Time.current)
    redirect_to zakat_path, notice: t(".success")
  end

  private
    def set_profile
      @profile = Zakat::Profile.active.find_by(user: Current.user)
      return redirect_to(zakat_path) if @profile.nil?

      @breadcrumbs = [ [ t("breadcrumbs.home"), root_path ], [ t("zakat.show.title"), zakat_path ], [ t("zakat.profiles.edit.title"), nil ] ]
    end

    def refuse(message)
      @error = message
      @profile.restore_attributes
      render :edit, status: :unprocessable_entity
    end
end
