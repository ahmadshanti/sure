# Works out the user's hawls from the daily pool and writes them to
# zakat_hawls (state machine: running -> due | broken).
#
# The madhhab's policy picks the walk (Strategy):
#   ends_only + join_current_hawl          -> EndsOnlyWalk (Hanafi)
#   whole_year(_tolerant) + separate lots  -> LotWalk (Maliki, Shafi'i, Hanbali)
# Any other combination, or a lot rule the policy does not give, makes the
# result unsupported and writes nothing.
#
# Running it twice gives the same rows: rows are matched on (lot_key,
# started_on), updated in place, and unfinalized rows the walk no longer
# produces are removed. Finalized hawls are never touched, and the walk does
# not write a hawl that overlaps one: that period's obligation is fixed, and
# later changes reach it only as ledger corrections.
class Zakat::HawlEngine
  Result = Data.define(:plans, :needs_input, :unsupported, :held_on, :decisions)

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

  attr_reader :profile, :pool

  def initialize(profile:, pool:)
    @profile = profile
    @pool = pool
  end

  def run
    walker = build_walker
    return result(plans: [], unsupported: unsupported_keys, held_on: nil) if walker.nil?

    walkers = [ walker, silver_walker ].compact.each(&:walk)
    plans = walkers.flat_map(&:plans)
    persist(plans)
    # A hawl that began before the first recorded day matters only while it
    # can still owe: running or due.
    needs_input = plans.any? { |plan| plan.unknown && plan.state != "broken" } ? [ :nisab_start_date ] : []
    result(plans: plans, needs_input: needs_input, held_on: walkers.filter_map(&:held_on).min,
           unsupported: walkers.flat_map(&:unsupported))
  end

  private
    def policy
      pool.policy
    end

    def build_walker
      return nil if unsupported_keys.any?

      case strategy
      when :ends_only then Zakat::HawlEngine::EndsOnlyWalk.new(pool.days)
      when :lots then lot_walker(separate_silver? ? pool.days.map(&:without_silver) : pool.days)
      end
    end

    # Shafi'i: silver is not combined with gold or cash, so it has its own
    # hawl against its own nisab (combine.silver_hawl).
    def silver_walker
      lot_walker(pool.days.map(&:silver_only), key_prefix: "silver:") if strategy == :lots && separate_silver?
    end

    def separate_silver?
      pool.nisab_mode == :gold_only && value("combine.silver_hawl") == "separate_silver_hawl"
    end

    def lot_walker(days, key_prefix: "")
      Zakat::HawlEngine::LotWalk.new(
        days, dip_rule: dip_rule, key_prefix: key_prefix,
        trade_goods_year_end: value("hawl.trade_goods_with_cash_dip") == "hawl_continues_while_trade_goods_held",
        ribh_principal_date: value("detail.acquired_wealth.ribh_principal_date") == "earliest_holding_date"
      )
    end

    def strategy
      persistence = value("hawl.nisab_persistence")
      acquired = value("hawl.acquired_wealth")

      if persistence == "ends_only" && acquired == "join_current_hawl"
        :ends_only
      elsif WHOLE_YEAR.include?(persistence) && SEPARATE_LOTS.include?(acquired)
        :lots
      end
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

    def result(plans:, held_on:, unsupported: [], needs_input: [])
      Result.new(plans: plans, needs_input: needs_input, unsupported: unsupported, held_on: held_on, decisions: decisions)
    end

    def persist(plans)
      Zakat::Hawl.transaction do
        existing = profile.hawls.lock.to_a
        finalized, open = existing.partition(&:finalized?)

        kept = plans.reject(&:unknown).filter_map do |plan|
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

    def overlaps?(hawl, plan)
      hawl.lot_key == plan.lot_key && hawl.started_on < plan.due_on && plan.started_on < hawl.due_on
    end
end
