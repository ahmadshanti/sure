# Brings a user's zakat up to date after their balances changed (Observer,
# queued by Account::Syncer#perform_post_sync).
#
# The assessment reruns the hawl engine, which silently moves the running
# hawl's estimate. Finalized obligations are never rewritten: each one due
# within Zakat::LOOKBACK_DAYS is recomputed, and a different figure becomes a
# pending correction for the user to accept (Zakat::ProposeCorrection).
#
# Runs for one user are serialized (Zakat::UserLock) and coalesced: a request
# queued before the last finished run began is skipped, since that run read
# everything the request could have changed. A sync does not say which dates
# it changed, and coalesced requests come from different syncs, so every
# finalized hawl in the window is checked, not only those one sync touched.
#
# sidekiq-unique-jobs cannot do the coalescing: for an ActiveJob its lock
# arguments include the random job_id, so no two enqueues ever share a lock.
class Zakat::RecalculateJob < ApplicationJob
  def self.enqueue_for(account)
    Zakat::Profile.counting(account).includes(:user).each { |profile| perform_later(profile.user) }
  end

  def perform(user)
    Zakat::UserLock.with(user.id) do
      profile = Zakat::Profile.active.find_by(user: user)
      next if profile.nil? || covered?(profile)

      started_at = Time.current.floor(6)
      recalculate(user, profile)
      profile.update_columns(recalculated_at: started_at)
    end
  rescue => e
    DebugLogEntry.capture(
      category: "zakat", level: "error", source: self.class.name, user: user,
      message: "Zakat recalculation failed: #{e.class} - #{e.message}"
    )
    Sentry.capture_exception(e)
  end

  private
    def covered?(profile)
      enqueued_at.present? && profile.recalculated_at.present? && profile.recalculated_at >= enqueued_at
    end

    def recalculate(user, profile)
      resolver = Zakat::PriceResolver.new
      Zakat::Assessment.call(user: user, resolver: resolver)

      profile.hawls.finalized.where(due_on: (Date.current - Zakat::LOOKBACK_DAYS)..).oldest_due_first.each do |hawl|
        Zakat::ProposeCorrection.call(hawl: hawl, resolver: resolver)
      end
    end
end
