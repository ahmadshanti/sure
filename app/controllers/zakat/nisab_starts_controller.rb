# The user's answer to "when did your wealth reach the nisab?", asked when
# the history Sure holds starts above the nisab.
class Zakat::NisabStartsController < ApplicationController
  def update
    profile = Zakat::Profile.active.find_by!(user: Current.user)
    date = parse_date(params.require(:zakat_profile).permit(:nisab_reached_on)[:nisab_reached_on])

    if date && date <= Date.current && profile.update(nisab_reached_on: date)
      Zakat::RecalculateJob.perform_later(Current.user)
      redirect_to zakat_path(anchor: "questions"), notice: t(".success")
    else
      redirect_to zakat_path(anchor: "questions"), alert: t(".invalid")
    end
  end

  private
    def parse_date(value)
      Date.iso8601(value.to_s)
    rescue Date::Error
      nil
    end
end
