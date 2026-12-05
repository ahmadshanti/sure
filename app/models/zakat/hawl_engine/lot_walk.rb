# hawl.nisab_persistence whole_year (or whole_year_tolerant) with separate
# lots for new money (Maliki, Shafi'i, Hanbali). Each lot has its own hawl;
# the nisab is always tested on the total.
#
# Each day, in order:
# 1. Value changes with no money in or out (FX, gold and silver prices,
#    market moves, investment gains) spread over the open lots in proportion
#    to their value (lots.value_changes, lots.investment_gains). Spending
#    then reduces the oldest lot first (team decision); an emptied lot's
#    hawl ends as "spent".
# 2. The nisab test on the total:
#    - nothing running: below-nisab holdings accumulate, and everything held
#      starts one lot on the day the total reaches the nisab
#      (hawl.sub_nisab_new_money; Maliki detail.acquired_wealth.sub_nisab_lots);
#    - running and below the nisab at the end of the day: every hawl breaks
#      and holdings accumulate again (dip_rule :restart_all; Shafi'i and
#      Hanbali hawl.after_break). Maliki (dip_rule :ribh_restores) waits: if
#      profit restores the nisab, the hawls keep their dates and one whose
#      anniversary passed in the dip falls due on the day of restoring; if
#      new money restores it, the hawls broke on the dip day and everything
#      restarts as one lot that day;
#    - running at the nisab: each lot whose anniversary has come is due and
#      starts its next hawl that day.
# 3. New money (not internal transfers) opens its own lot, keyed by its date.
#
# Debts are set against the newest lots first (debts.lot_order) when the
# due lot's base is worked out.
#
# Options from the policy:
#   key_prefix: "silver:" for silver's own hawl (Shafi'i combine.silver_hawl).
#   trade_goods_year_end: while trade goods are held, a mid-year dip does
#     not break the hawl; the nisab is tested on the due date
#     (Shafi'i hawl.trade_goods_with_cash_dip).
#   ribh_principal_date: when profit, not new money, completes holdings
#     that were below the nisab, the hawl runs from the earliest date they
#     were held; if that anniversary has passed, zakat is due that day
#     (Maliki detail.acquired_wealth.ribh and ribh_principal_date).
#   known_start: the user's start for holdings already at the nisab on the
#     first recorded day; without it that hawl's start is unknown.
class Zakat::HawlEngine::LotWalk
  Lot = Struct.new(:key, :amount, :plan)

  EPSILON = BigDecimal("0.0001")

  attr_reader :plans, :held_on

  def initialize(days, dip_rule:, key_prefix: "", known_start: nil, trade_goods_year_end: false, ribh_principal_date: false)
    @days = days
    @known_start = known_start
    @dip_rule = dip_rule
    @key_prefix = key_prefix
    @trade_goods_year_end = trade_goods_year_end
    @ribh_principal_date = ribh_principal_date
    @plans = []
    @held_on = nil
    @lots = []
    @dipped_since = nil
    @holding_since = nil
    @prev_assets = BigDecimal("0")
  end

  # Every ruling this walk needs is in the policy files.
  def unsupported
    []
  end

  def walk
    first_recorded = @days.find(&:recorded?)&.date
    carried_new = carried_spent = BigDecimal("0")

    @days.each do |day|
      next unless day.recorded?

      meets = day.meets_nisab?
      if meets.nil?
        if @lots.any? { |lot| lot.plan.due_by?(day.date) }
          @held_on = day.date
          break
        end
        carried_new += day.new_money
        carried_spent += day.spending
        next
      end

      new_money = day.new_money + carried_new
      spending = day.spending + carried_spent
      carried_new = carried_spent = BigDecimal("0")

      move_lots(day, new_money, spending)
      track_holding(day)
      started_today = test_nisab(day, meets, new_money, first_recorded)
      add_new_money_lot(day, new_money) unless started_today || @lots.empty?
      align_to(day.assets_value)
      @prev_assets = day.assets_value
    end

    @lots.each { |lot| lot.plan.break!(on: @dipped_since, reason: "below_nisab") } if @dipped_since
    self
  end

  private
    def move_lots(day, new_money, spending)
      return if @lots.empty?

      spread(day.assets_value - @prev_assets - new_money + spending)
      spend(spending, day.date)
    end

    def spread(change)
      total = @lots.sum(&:amount)
      return unless total.positive?

      @lots.each { |lot| lot.amount += change * lot.amount / total }
    end

    def spend(amount, date)
      remaining = amount
      @lots.each do |lot|
        break unless remaining.positive?

        taken = [ lot.amount, remaining ].min
        lot.amount -= taken
        remaining -= taken
      end

      spent, @lots = @lots.partition { |lot| lot.amount <= EPSILON }
      spent.each { |lot| lot.plan.break!(on: date, reason: "spent") }
    end

    # true when everything held started one new lot today.
    def test_nisab(day, meets, new_money, first_recorded)
      if @lots.empty?
        return false unless meets

        since = ribh_completed?(day, new_money) ? @holding_since : day.date
        return start_all(day, unknown: false, since: @known_start) if since == first_recorded && @known_start

        start_all(day, unknown: since == first_recorded, since: since)
      elsif @dipped_since
        resolve_dip(day, meets, new_money)
      elsif !meets
        dip(day) unless trade_goods_carry?(day)
        false
      else
        complete_due(day)
        false
      end
    end

    def dip(day)
      if @dip_rule == :ribh_restores
        @dipped_since = day.date
      else
        @lots.each { |lot| lot.plan.break!(on: day.date, reason: "below_nisab") }
        @lots = []
      end
    end

    def resolve_dip(day, meets, new_money)
      return false unless meets

      dipped_since = @dipped_since
      @dipped_since = nil
      if day.meets_nisab_without?(new_money)
        # Profit restored the nisab: the hawls keep their dates; one whose
        # anniversary passed in the dip is due today
        # (detail.hawl.ribh_completes_after_due_date).
        complete_due(day, move_due_to_today: true)
        false
      else
        @lots.each { |lot| lot.plan.break!(on: dipped_since, reason: "below_nisab") }
        @lots = []
        start_all(day, unknown: false)
      end
    end

    def complete_due(day, move_due_to_today: false)
      bases = debt_bases(day)
      @lots.each do |lot|
        next unless lot.plan.due_by?(day.date)

        lot.plan.due_on = day.date if move_due_to_today
        lot.plan.due!(amount: lot.amount, base: bases.fetch(lot))
        lot.plan = start_plan(lot.key, day.date, unknown: lot.plan.unknown)
      end
    end

    # Each lot's value after the day's debts, set against the newest lots
    # first (debts.lot_order).
    def debt_bases(day)
      remaining = day.debt_deduction
      @lots.sort_by(&:key).reverse.each_with_object({}.compare_by_identity) do |lot, bases|
        taken = [ lot.amount, remaining ].min
        remaining -= taken
        bases[lot] = lot.amount - taken
      end
    end

    def start_all(day, unknown:, since: day.date)
      key = lot_key(since)
      @lots = [ Lot.new(key, day.assets_value, start_plan(key, since, unknown: unknown)) ]
      @holding_since = nil
      complete_due(day, move_due_to_today: true) if since < day.date
      true
    end

    def add_new_money_lot(day, new_money)
      return unless new_money.positive?

      key = lot_key(day.date)
      @lots << Lot.new(key, new_money, start_plan(key, day.date, unknown: false))
    end

    def start_plan(key, date, unknown:)
      Zakat::HawlEngine::Plan.start(lot_key: key, on: date, unknown: unknown).tap { |plan| @plans << plan }
    end

    # Rounding and clamping aside, the lots always add up to the day's assets.
    def align_to(assets)
      spread(assets - @lots.sum(&:amount)) if @lots.any?
    end

    def lot_key(date)
      "#{@key_prefix}#{date.iso8601}"
    end

    # The first day of the current stretch of holdings below the nisab.
    def track_holding(day)
      return unless @lots.empty?

      @holding_since = day.assets_value.positive? ? (@holding_since || day.date) : nil
    end

    def ribh_completed?(day, new_money)
      @ribh_principal_date && @holding_since && @prev_assets.positive? && day.meets_nisab_without?(new_money)
    end

    # A dip while trade goods are held waits for the due date (Shafi'i).
    def trade_goods_carry?(day)
      @trade_goods_year_end && day.trade_goods_value.positive? && @lots.none? { |lot| lot.plan.due_by?(day.date) }
    end
end
