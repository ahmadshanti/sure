# Fixes the obligation of every hawl whose due date has come (daily, from
# config/schedule.yml; docs/zakat-architecture.md, section 8.3).
#
# Without a user it queues one run per enrolled user. A run first assesses
# the user, so the hawl engine has marked every hawl that reached its due
# date, then finalizes the due ones oldest first (Zakat::FinalizeObligation),
# which also applies waiting advances in that order. A hawl that is held or
# waiting for the user's answer stays due and is tried again the next day.
#
# Every enrolled user is assessed, not only those with a stored hawl due:
# the engine writes hawls only when it runs, and one may have come due since.
class Zakat::FinalizeDueHawlsJob < ApplicationJob
  queue_as :scheduled

  def perform(user = nil)
    user ? finalize_for(user) : fan_out
  end

  private
    def fan_out
      Zakat::Profile.active.includes(:user).find_each do |profile|
        self.class.perform_later(profile.user)
      end
    end

    def finalize_for(user)
      Zakat::UserLock.with(user.id) do
        today = Date.current
        resolver = Zakat::PriceResolver.new
        result = Zakat::Assessment.call(user: user, as_of: today, resolver: resolver)
        next if result.status == :not_enrolled

        result.profile.hawls.where(state: "due", due_on: ..today).oldest_due_first.each do |hawl|
          Zakat::FinalizeObligation.call(hawl: hawl, as_of: today, resolver: resolver)
        end
      end
    rescue => e
      DebugLogEntry.capture(
        category: "zakat", level: "error", source: self.class.name, user: user,
        message: "Zakat finalization failed: #{e.class} - #{e.message}"
      )
      Sentry.capture_exception(e)
    end
end
