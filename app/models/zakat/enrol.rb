# Opts a user in to zakat (Command). A first opt-in creates the profile.
#
# A user who turned zakat off keeps their profile, hawls and ledger. Opting in
# again with the same madhhab (and Hanafi nisab metal) picks up where they
# left off. Opting in with a different one is a madhhab change, made through
# Zakat::ChangeMadhhab in restart mode: the running hawl ends and a new one
# starts from today, and the change is refused while a hawl is due
# (:obligation_pending), leaving the profile as it was.
class Zakat::Enrol
  Result = Data.define(:status, :profile)

  def self.call(...)
    new(...).call
  end

  def initialize(user:, madhhab:, hanafi_nisab_metal: nil, on: Date.current)
    @user = user
    @madhhab = madhhab.to_s
    @metal = @madhhab == "hanafi" ? hanafi_nisab_metal.presence : nil
    @on = on
  end

  def call
    profile = Zakat::Profile.find_by(user: @user)
    return create if profile.nil?

    status = :enrolled
    Zakat::Profile.transaction do
      if changed?(profile)
        status = Zakat::ChangeMadhhab.call(profile: profile, madhhab: @madhhab, mode: :restart,
                                           hanafi_nisab_metal: @metal, on: @on).status
        status = :enrolled if status == :changed
        raise ActiveRecord::Rollback unless status == :enrolled
      end
      profile.update!(enrolled_at: Time.current, disabled_at: nil)
    end
    profile.restore_attributes unless status == :enrolled
    Result.new(status: status, profile: profile)
  end

  private
    def create
      profile = Zakat::Profile.new(user: @user, madhhab: @madhhab, hanafi_nisab_metal: @metal, policy_version: "v1",
                                   enrolled_at: Time.current)
      Result.new(status: profile.save ? :enrolled : :invalid, profile: profile)
    end

    def changed?(profile)
      profile.madhhab != @madhhab || profile.hanafi_nisab_metal != @metal
    end
end
