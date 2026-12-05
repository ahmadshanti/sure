# Moves a profile to another madhhab (or another Hanafi nisab metal)
# (Command). The user chooses what happens to the hawl that is running
# (team decision, docs/zakat-architecture.md 8.6):
#
# - continue: a new row under the new madhhab, with the same start date and
#   continued_from pointing at the old one;
# - restart:  a new hawl from the change date.
#
# The old running rows keep their madhhab and end as broken on the change
# date, with the choice as break_reason. profile.nisab_reached_on becomes
# the start the engine works from (the continued start or the change date),
# so history before it is not reread under the new madhhab. Finalized
# hawls keep their madhhab and snapshot.
#
# A hawl that is due but not finalized belongs to the old madhhab's
# obligation, so the change waits until it is finalized (:obligation_pending).
# Keeping the same madhhab and continuing changes only the nisab metal.
class Zakat::ChangeMadhhab
  Result = Data.define(:status, :profile, :hawl)

  MODES = %i[continue restart].freeze

  def self.call(...)
    new(...).call
  end

  def initialize(profile:, madhhab:, mode:, hanafi_nisab_metal: nil, on: Date.current)
    raise ArgumentError, "unknown mode: #{mode.inspect}" unless MODES.include?(mode.to_sym)

    @profile = profile
    @madhhab = madhhab.to_s
    @metal = @madhhab == "hanafi" ? hanafi_nisab_metal : nil
    @mode = mode.to_sym
    @on = on
  end

  def call
    Zakat::Hawl.transaction do
      @profile.lock!
      return result(:obligation_pending) if @profile.hawls.where(state: "due").exists?

      if @madhhab == @profile.madhhab && @mode == :continue
        update_profile(@profile.nisab_reached_on)
        return result(:changed)
      end

      running = @profile.hawls.where(state: "running", madhhab: @profile.madhhab).order(:started_on).to_a
      start = @mode == :continue ? (running.first&.started_on || @on) : @on
      running.each { |hawl| hawl.update!(state: "broken", broken_on: @on, break_reason: "madhhab_change_#{@mode}") }
      update_profile(start)
      result(:changed, hawl: (open_hawl(start, continued_from: @mode == :continue ? running.first : nil) if running.any?))
    end
  rescue ActiveRecord::RecordInvalid => error
    raise unless error.record == @profile

    result(:invalid)
  end

  private
    def update_profile(start)
      @profile.update!(madhhab: @madhhab, hanafi_nisab_metal: @metal, nisab_reached_on: start)
    end

    def open_hawl(start, continued_from:)
      policy = Zakat::Madhhab::Policy.for(@madhhab, version: @profile.policy_version)
      @profile.hawls.find_or_create_by!(madhhab: @madhhab, lot_key: Zakat::HawlEngine.lot_key_for(policy, start), started_on: start) do |hawl|
        hawl.policy_version = @profile.policy_version
        hawl.state = "running"
        hawl.continued_from = continued_from
      end
    end

    def result(status, hawl: nil)
      Result.new(status: status, profile: @profile, hawl: hawl)
    end
end
