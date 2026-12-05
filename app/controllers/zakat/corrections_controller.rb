# The user's answer to a correction proposed for a finalized hawl. Accepted,
# it counts toward what remains; rejected, it never counts. Either way the
# user's zakat is rechecked, since a later year can depend on it.
class Zakat::CorrectionsController < ApplicationController
  before_action :set_correction

  def accept
    @correction.accept!
    Zakat::RecalculateJob.perform_later(Current.user)
    redirect_to zakat_path(anchor: "payments"), notice: t(".success")
  end

  def reject
    @correction.reject!
    Zakat::RecalculateJob.perform_later(Current.user)
    redirect_to zakat_path(anchor: "payments"), notice: t(".success")
  end

  private
    def set_correction
      @correction = Zakat::LedgerEntry.pending.where(user: Current.user, kind: Zakat::LedgerEntry::CORRECTIONS).find(params[:id])
    end
end
