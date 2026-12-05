# Opting in to zakat: the user chooses a madhhab (and, for Hanafi, the
# nisab metal) and confirms. Zakat stays off for everyone else.
class Zakat::EnrolmentsController < ApplicationController
  def create
    @profile = Zakat::Profile.find_or_initialize_by(user: Current.user)
    @profile.assign_attributes(
      madhhab: enrolment_params[:madhhab],
      hanafi_nisab_metal: (enrolment_params[:hanafi_nisab_metal].presence if enrolment_params[:madhhab] == "hanafi"),
      enrolled_at: Time.current, disabled_at: nil
    )

    if confirmed? && @profile.save
      Zakat::RecalculateJob.perform_later(Current.user)
      redirect_to zakat_path, notice: t(".success")
    else
      @profile.errors.add(:base, t(".confirmation_required")) unless confirmed?
      @breadcrumbs = [ [ t("breadcrumbs.home"), root_path ], [ t("zakat.show.title"), nil ] ]
      render "zakat/opt_in", status: :unprocessable_entity
    end
  end

  private
    def enrolment_params
      @enrolment_params ||= params.require(:zakat_profile).permit(:madhhab, :hanafi_nisab_metal, :confirmed)
    end

    def confirmed?
      enrolment_params[:confirmed] == "1"
    end
end
