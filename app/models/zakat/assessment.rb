# One entry point for the zakat page and jobs (Facade over the pipeline):
# daily pool -> hawl engine -> blockers and status -> explanation.
#
#   result = Zakat::Assessment.call(user: Current.user, as_of: Date.current)
#   result.status    # :not_enrolled | :needs_input | :held | :partial | :final
#   result.expected  # 2.5% of the running hawl's pool on as_of; an estimate
#
# Status (docs/zakat-architecture.md, section 7), first match wins:
#   needs_input  a material account needs the user's answer, or the user's
#                nisab date is needed
#   held         a price for as_of, or for a due date, could not be resolved
#   partial      a rule is unsupported (only a policy key missing by mistake
#                can do this; no current policy does), or an unanswered or
#                unpriced line is worth zero (blocker kind :unknown)
#   final        everything resolved
# Material means a non-zero value (team rule): any unanswered or unpriced
# line with a value blocks final as needs_input or held.
class Zakat::Assessment
  # days: every pool day the assessment walked (for the monthly breakdown).
  Result = Data.define(:status, :profile, :as_of, :currency, :expected, :hawls, :blockers, :explanation, :day, :plans, :decisions, :days) do
    def initialize(days: [], **rest)
      super
    end
  end

  # kind: :needs_input, :price_hold or :unsupported. rule: the question
  # (share_percent, category, nisab_start_date), the held point (as_of,
  # due_date) or the missing policy key.
  Blocker = Data.define(:kind, :account_id, :rule, :date)

  def self.call(...)
    new(...).call
  end

  def initialize(user:, as_of: Date.current, resolver: Zakat::PriceResolver.new)
    @user = user
    @as_of = as_of
    @resolver = resolver
  end

  def call
    @profile = Zakat::Profile.find_by(user: @user)
    return not_enrolled unless @profile&.enrolled?

    pool = Zakat::DailyPool.new(profile: @profile, from: @as_of - Zakat::LOOKBACK_DAYS, to: @as_of, resolver: @resolver)
    engine = Zakat::HawlEngine.new(profile: @profile, pool: pool).run
    day = pool.days.last
    blockers = line_blockers(day) + engine_blockers(engine, day)
    status = status_for(blockers)
    expected = expected(pool.policy, engine, day)
    explanation = Zakat::Explanation.build(madhhab: @profile.madhhab, policy: pool.policy, status: status, expected: expected,
                                           day: day, decisions: engine.decisions, accounts: pool.accounts_by_id)

    Result.new(
      status: status, profile: @profile, as_of: @as_of, currency: pool.currency, expected: expected,
      hawls: @profile.hawls.order(:due_on, :lot_key).to_a, blockers: blockers, explanation: explanation,
      day: day, plans: engine.plans, decisions: engine.decisions, days: pool.days
    )
  end

  private
    def status_for(blockers)
      kinds = blockers.map(&:kind)
      if kinds.include?(:needs_input) then :needs_input
      elsif kinds.include?(:price_hold) then :held
      elsif kinds.include?(:unsupported) || kinds.include?(:unknown) then :partial
      else :final
      end
    end

    # 2.5% of the pool while a hawl runs; nothing when none does; unknown
    # (nil) while today's prices are held.
    def expected(policy, engine, day)
      return nil if day.held?
      return BigDecimal("0") if engine.plans.none? { |plan| plan.state == "running" }

      policy.zakat_on([ day.zakatable_value, BigDecimal("0") ].max)
    end

    def line_blockers(day)
      unresolved = day.lines.select { |line| %i[needs_input unsupported].include?(line.status) && line.material? }
      questions = unresolved.select { |line| line.status == :needs_input }
      unanswered_shares = unanswered_share_ids(questions.map(&:account_id))

      material = unresolved.map do |line|
        if line.status == :needs_input
          rule = unanswered_shares.include?(line.account_id) ? "share_percent" : "category"
          Blocker.new(kind: :needs_input, account_id: line.account_id, rule: rule, date: day.date)
        else
          Blocker.new(kind: :unsupported, account_id: line.account_id, rule: line.decision&.rule_key, date: day.date)
        end
      end
      material + zero_value_unknowns(day)
    end

    # Team rule: an unanswered or unpriced line worth nothing that day cannot
    # change the figure; it makes the result partial instead of final.
    def zero_value_unknowns(day)
      day.lines.select { |line| %i[needs_input held].include?(line.status) && !line.material? }.map do |line|
        Blocker.new(kind: :unknown, account_id: line.account_id, rule: line.status.to_s, date: day.date)
      end
    end

    # Accounts the user has not stated a share of: shared with them, with
    # no saved setting.
    def unanswered_share_ids(account_ids)
      return [] if account_ids.empty?

      answered = Zakat::AccountSetting.where(user: @user, account_id: account_ids).pluck(:account_id)
      owned = Account.where(id: account_ids, owner_id: @user.id).pluck(:id)
      account_ids - answered - owned
    end

    def engine_blockers(engine, day)
      blockers = engine.needs_input.map { |rule| Blocker.new(kind: :needs_input, account_id: nil, rule: rule.to_s, date: nil) }
      blockers << Blocker.new(kind: :price_hold, account_id: nil, rule: "as_of", date: day.date) if day.held?
      blockers << Blocker.new(kind: :price_hold, account_id: nil, rule: "due_date", date: engine.held_on) if engine.held_on
      blockers += engine.unsupported.map { |key| Blocker.new(kind: :unsupported, account_id: nil, rule: key, date: nil) }
      if day.flags.include?(:unsupported) && day.nisab_test.nil? && !day.held?
        blockers << Blocker.new(kind: :unsupported, account_id: nil, rule: "combine", date: day.date)
      end
      blockers
    end

    def not_enrolled
      Result.new(status: :not_enrolled, profile: nil, as_of: @as_of, currency: nil, expected: nil, hawls: [],
                 blockers: [], explanation: nil, day: nil, plans: [], decisions: [])
    end
end
