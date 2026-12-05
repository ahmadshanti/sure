# Opting in to zakat: the user chooses a madhhab (and, for Hanafi, the
# nisab metal) and confirms. Zakat stays off for everyone else. Opting in
# again with another madhhab is a madhhab change (Zakat::Enrol).
class Zakat::EnrolmentsController < ApplicationController
  def create
    return refuse(t(".confirmation_required")) unless confirmed?

    result = Zakat::Enrol.call(user: Current.user, madhhab: enrolment_params[:madhhab],
                               hanafi_nisab_metal: enrolment_params[:hanafi_nisab_metal])
    @profile = result.profile

    case result.status
    when :enrolled
      Zakat::RecalculateJob.perform_later(Current.user)
      redirect_to zakat_review_path, notice: t(".success")
    when :obligation_pending
      refuse(t(".obligation_pending"))
    else
      refuse
    end
  end

  private
    def enrolment_params
      @enrolment_params ||= params.require(:zakat_profile).permit(:madhhab, :hanafi_nisab_metal, :confirmed)
    end

    def confirmed?
      enrolment_params[:confirmed] == "1"
    end

    def refuse(message = nil)
      @profile ||= Zakat::Profile.find_by(user: Current.user) || Zakat::Profile.new
      @profile.assign_attributes(madhhab: enrolment_params[:madhhab]) if @profile.new_record?
      @profile.errors.add(:base, message) if message
      @breadcrumbs = [ [ t("breadcrumbs.home"), root_path ], [ t("zakat.show.title"), nil ] ]
      render "zakat/opt_in", status: :unprocessable_entity
    end
end
