# Works out the user's hawls from the daily pool and writes them to
# zakat_hawls (state machine: running -> due | broken).
#
# The madhhab's policy picks the walk (Strategy):
#   ends_only + join_current_hawl          -> EndsOnlyWalk (Hanafi)
#   whole_year(_tolerant) + separate lots  -> LotWalk (Maliki, Shafi'i, Hanbali)
# Any other combination, or a lot rule the policy does not give, makes the
# result unsupported and writes nothing.
#
# The start is never asked; it comes from the user's accounts. The anchor is
# profile.nisab_reached_on when a madhhab change set it, otherwise the first
# day Sure holds a balance for any of the user's accounts (the pool only
# covers Zakat::LOOKBACK_DAYS, so its own first day would move every day).
# Days before the anchor are not walked, and a hawl already running on the
# first walked day starts on the anchor's latest hijri anniversary.
# assumed_start in the result is that start when it came from the history
# alone, so the page can say so.
#
# Running it twice gives the same rows: rows are matched on (lot_key,
# started_on), updated in place, and unfinalized rows the walk no longer
# produces are removed. Only rows of the profile's current madhhab from the
# stated start on are the engine's to change; older ones are history.
# Finalized hawls are never touched, and the walk does not write a hawl that
# overlaps one: that period's obligation is fixed, and later changes reach it
# only as ledger corrections.
class Zakat::HawlEngine
  Result = Data.define(:plans, :unsupported, :held_on, :decisions, :assumed_start) do
    def initialize(assumed_start: nil, **rest)
      super
    end
  end

  WHOLE_YEAR = %w[whole_year whole_year_tolerant].freeze
  SEPARATE_LOTS = %w[separate_lot separate_lot_joined_for_nisab].freeze
  PROPORTIONAL = "proportional_to_lot_value".freeze

  # Rulings reported with the result, for the explanation.
  DECISION_KEYS = %w[
    hawl.nisab_persistence hawl.acquired_wealth hawl.break_on hawl.profit_joins_principal
    hawl.momentary_dip_tolerance hawl.after_break hawl.sub_nisab_new_money hawl.profit_below_nisab_principal
    hawl.realised_profit_held detail.hawl.dip_restored_by_ribh detail.hawl.dip_restored_by_new_inflow
    detail.hawl.ribh_completes_after_due_date detail.acquired_wealth.sub_nisab_lots
    detail.acquired_wealth.ribh_principal_date hawl.trade_goods_nisab_check hawl.trade_goods_with_cash_dip
    combine.silver_hawl combine.valuation_currency assets.trade_goods_trader_type
    lots.value_changes lots.investment_gains lots.transfer_in_from_personal_use lots.transfer_in_from_uncounted
    debts.lot_order
  ].freeze

  attr_reader :profile, :pool, :anchor

  # anchor: the start to walk from; by default the profile's nisab_reached_on,
  # else the first day of the user's balance history. Recomputing one hawl
  # passes the start of its chain.
  def initialize(profile:, pool:, anchor: profile&.nisab_reached_on || pool&.history_starts_on)
    @profile = profile
    @pool = pool
    @anchor = anchor
  end

  def run
    walked = walk
    return walked if walked.is_a?(Result)

    persist(walked.flat_map(&:plans))
    summarize(walked)
  end

  # The same result as #run without writing anything: for recomputing one
  # hawl (Zakat::HawlFigures).
  def preview
    walked = walk
    walked.is_a?(Result) ? walked : summarize(walked)
  end

  # :ends_only, :lots, or nil when the policy gives no combination the
  # engine walks.
  def self.strategy_for(policy)
    persistence = policy.decision("hawl.nisab_persistence").value
    acquired = policy.decision("hawl.acquired_wealth").value

    if persistence == "ends_only" && acquired == "join_current_hawl"
      :ends_only
    elsif WHOLE_YEAR.include?(persistence) && SEPARATE_LOTS.include?(acquired)
      :lots
    end
  end

  # The lot key a hawl starting on this date gets under the policy.
  def self.lot_key_for(policy, date)
    strategy_for(policy) == :ends_only ? Zakat::HawlEngine::EndsOnlyWalk::LOT_KEY : date.iso8601
  end

  private
    def walk
      walker = build_walker
      return result(plans: [], unsupported: unsupported_keys, held_on: nil) if walker.nil?

      [ walker, silver_walker ].compact.each(&:walk)
    end

    def summarize(walkers)
      plans = walkers.flat_map(&:plans)
      Result.new(plans: plans, held_on: walkers.filter_map(&:held_on).min, unsupported: walkers.flat_map(&:unsupported),
                 decisions: decisions, assumed_start: assumed_start(plans))
    end

    def policy
      pool.policy
    end

    # The start taken from the first day of the balance history, when a
    # hawl runs from it: the user's wealth was already at the nisab then.
    def assumed_start(plans)
      return nil if profile&.nisab_reached_on || known_start.nil?

      known_start if plans.any? { |plan| plan.started_on == known_start }
    end

    def build_walker
      return nil if unsupported_keys.any?

      case strategy
      when :ends_only then Zakat::HawlEngine::EndsOnlyWalk.new(days, known_start: known_start)
      when :lots then lot_walker(separate_silver? ? days.map(&:without_silver) : days)
      end
    end

    def days
      @days ||= anchor ? pool.days.reject { |day| day.date < anchor } : pool.days
    end

    # The stated start moved on by whole hijri years to the last anniversary
    # on or before the first walked day: the start of the hawl running then.
    def known_start
      first = anchor && days.find(&:recorded?)&.date
      return nil if first.nil?

      @known_start ||= begin
        start = anchor
        while (following = Zakat::HijriDate.from_date(start).next_year.to_date) <= first
          start = following
        end
        start
      end
    end

    # Shafi'i: silver is not combined with gold or cash, so it has its own
    # hawl against its own nisab (combine.silver_hawl).
    def silver_walker
      lot_walker(days.map(&:silver_only), key_prefix: "silver:") if strategy == :lots && separate_silver?
    end

    def separate_silver?
      pool.nisab_mode == :gold_only && value("combine.silver_hawl") == "separate_silver_hawl"
    end

    def lot_walker(days, key_prefix: "")
      Zakat::HawlEngine::LotWalk.new(
        days, dip_rule: dip_rule, key_prefix: key_prefix, known_start: known_start,
        trade_goods_year_end: value("hawl.trade_goods_with_cash_dip") == "hawl_continues_while_trade_goods_held",
        ribh_principal_date: value("detail.acquired_wealth.ribh_principal_date") == "earliest_holding_date"
      )
    end

    def strategy
      self.class.strategy_for(policy)
    end

    # Maliki: detail.hawl.dip_restored_by_ribh / _by_new_inflow.
    # Shafi'i and Hanbali: hawl.after_break.
    def dip_rule
      if value("detail.hawl.dip_restored_by_ribh") == "keep_original_hawl_date" &&
         value("detail.hawl.dip_restored_by_new_inflow") == "restart_from_completion_date"
        :ribh_restores
      elsif value("hawl.after_break") == "restart_all_as_one_lot"
        :restart_all
      end
    end

    # Every rule the chosen walk relies on that the policy does not give in
    # a form the engine applies.
    def unsupported_keys
      @unsupported_keys ||= case strategy
      when nil then %w[hawl.nisab_persistence hawl.acquired_wealth]
      when :ends_only then []
      when :lots then lot_rule_gaps
      end
    end

    def lot_rule_gaps
      gaps = []
      gaps << "hawl.after_break" if dip_rule.nil?
      gaps << "hawl.momentary_dip_tolerance" if value("hawl.nisab_persistence") == "whole_year_tolerant" &&
                                               value("hawl.momentary_dip_tolerance") != "none_beyond_end_of_day"
      gaps += %w[lots.value_changes lots.investment_gains].reject { |key| value(key) == PROPORTIONAL }
      gaps << "hawl.sub_nisab_new_money" unless value("hawl.sub_nisab_new_money") == "accumulate_forward_hawl_from_nisab_date" ||
                                                value("detail.acquired_wealth.sub_nisab_lots") == "accumulate_forward_hawl_from_completion_date"
      gaps << "debts.lot_order" if value("debts.owed_by_payer") == "deduct" && value("debts.lot_order") != "newest_lot_first"
      gaps
    end

    def value(key)
      policy.decision(key).value
    end

    # The rulings behind the result that this madhhab's file gives, each with
    # its status for the explanation ("adopted by the team ..." where adopted).
    def decisions
      DECISION_KEYS.map { |key| policy.decision(key) }.select(&:supported?)
    end

    def result(plans:, held_on:, unsupported: [])
      Result.new(plans: plans, unsupported: unsupported, held_on: held_on, decisions: decisions)
    end

    def persist(plans)
      Zakat::Hawl.transaction do
        existing = profile.hawls.lock.to_a
        finalized, open = existing.partition(&:finalized?)
        open.select! { |hawl| managed?(hawl) }

        kept = plans.filter_map do |plan|
          next if finalized.any? { |hawl| overlaps?(hawl, plan) }

          row = open.find { |hawl| hawl.lot_key == plan.lot_key && hawl.started_on == plan.started_on } ||
                profile.hawls.build(lot_key: plan.lot_key, started_on: plan.started_on)
          row.assign_attributes(
            madhhab: profile.madhhab, policy_version: profile.policy_version, due_on: plan.due_on,
            state: plan.state, broken_on: plan.broken_on, break_reason: plan.break_reason
          )
          row.save! if row.new_record? || row.changed?
          row
        end

        (open - kept).each(&:destroy!)
      end
    end

    def managed?(hawl)
      hawl.madhhab == profile.madhhab && (anchor.nil? || hawl.started_on >= anchor)
    end

    def overlaps?(hawl, plan)
      hawl.lot_key == plan.lot_key && hawl.started_on < plan.due_on && plan.started_on < hawl.due_on
    end
end
