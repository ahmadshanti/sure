# The obligation of one hawl worked out from current data, with the snapshot
# that explains it. FinalizeObligation fixes it; ProposeCorrection compares a
# finalized hawl with it.
#
# The pool covers only the hawl's own chain: from the day its lots began
# (the hawl's start for a single-lot madhhab; for separate lots, the first
# lot opened since the holdings last fell below the nisab) to its due date.
# The engine walks that window from a known start and gives the lot's value
# on the due date after debts (Plan#base_on_due); the amount is that base x
# the rate, not a fresh total.
#
# Zakat still owed for earlier hawls on the due date reduces the base where
# the madhhab says so (arrears.prior_zakat_reduces_later_base); if that
# takes the holdings below the nisab nothing is due (Maliki
# detail.arrears.order: oldest first, stop when the nisab breaks). Maliki
# first sets that debt against non-zakatable property the debts left free
# (detail.arrears.prior_zakat_reduces_later_base).
#
# status: :final, or why not: :not_due (current data gives no due hawl with
# this start), :needs_input, :held or :partial.
class Zakat::HawlFigures
  Figures = Data.define(:status, :amount, :currency, :base, :plan, :day, :snapshot)

  SNAPSHOT_VERSION = 1

  # Rulings every obligation rests on, cited in the snapshot with those the
  # pool lines and the engine used.
  CORE_KEYS = %w[
    rate calendar nisab.gold_grams nisab.silver_grams nisab.paper_money_metal combine.gold_silver
    combine.cash_with_metals combine.trade_goods_with_cash debts.owed_by_payer debts.deferred
    arrears.prior_zakat_reduces_later_base detail.arrears.prior_zakat_reduces_later_base detail.arrears.order
  ].freeze

  attr_reader :hawl

  def initialize(hawl:, resolver: Zakat::PriceResolver.new)
    @hawl = hawl
    @resolver = resolver
  end

  def call
    plan = engine_result.plans.find { |candidate| candidate.lot_key == hawl.lot_key && candidate.started_on == hawl.started_on }
    return figures(:not_due, plan: plan) unless plan&.state == "due"

    day = pool.days.find { |candidate| candidate.date == plan.due_on }
    status = status_on(day)
    return figures(status, plan: plan, day: day) unless status == :final

    prior = prior_zakat(day)
    return figures(:held, plan: plan, day: day) if prior.nil?

    base = prior[:meets_nisab] ? [ plan.base_on_due - prior[:deduction], BigDecimal("0") ].max : BigDecimal("0")
    amount = policy.zakat_on(base)
    figures(:final, plan: plan, day: day, base: base, amount: amount,
            snapshot: snapshot(plan, day, prior, base, amount))
  end

  private
    def figures(status, plan: nil, day: nil, base: nil, amount: nil, snapshot: nil)
      Figures.new(status: status, amount: amount, currency: pool.currency, base: base, plan: plan, day: day, snapshot: snapshot)
    end

    def policy
      pool.policy
    end

    # The profile as it was for this hawl: its madhhab, policy version and
    # nisab metal, which a later madhhab change does not alter.
    def hawl_profile
      @hawl_profile ||= hawl.profile.dup.tap do |profile|
        profile.madhhab = hawl.madhhab
        profile.policy_version = hawl.policy_version
        profile.hanafi_nisab_metal = hawl_nisab_metal
      end
    end

    def hawl_nisab_metal
      return nil unless hawl.madhhab == "hanafi"

      hawl.snapshot&.dig("nisab_metal") || hawl.profile.hanafi_nisab_metal || "gold"
    end

    def pool
      @pool ||= Zakat::DailyPool.new(profile: hawl_profile, from: origin, to: hawl.due_on, resolver: @resolver)
    end

    def engine_result
      @engine_result ||= Zakat::HawlEngine.new(profile: hawl_profile, pool: pool, anchor: origin).preview
    end

    # The first day of the hawl's chain of lots.
    def origin
      @origin ||= begin
        prefix = hawl.lot_key.start_with?("silver:") ? "silver:" : ""
        if Zakat::HawlEngine.strategy_for(Zakat::Madhhab::Policy.for(hawl.madhhab, version: hawl.policy_version)) == :lots
          lot_chain_start(prefix)
        else
          hawl.started_on
        end
      end
    end

    # Lots opened since the holdings last fell below the nisab all belong to
    # one chain; the earliest of them started it with everything then held.
    def lot_chain_start(prefix)
      rows = hawl.profile.hawls.where(madhhab: hawl.madhhab).where(started_on: ..hawl.started_on)
                 .pluck(:lot_key, :break_reason, :broken_on)
                 .select { |key, _, _| key.start_with?(prefix) && (prefix.present? || !key.start_with?("silver:")) }
      last_dip = rows.filter_map { |_, reason, broken_on| broken_on if reason == "below_nisab" && broken_on < hawl.started_on }.max
      starts = rows.filter_map do |key, _, _|
        date = Date.iso8601(key.delete_prefix(prefix))
        date if last_dip.nil? || date > last_dip
      rescue Date::Error
        nil
      end
      [ starts.min, hawl.started_on ].compact.min
    end

    def status_on(day)
      return :held if day.nil? || day.held?
      return :needs_input if day.lines.any? { |line| line.status == :needs_input && line.material? }
      return :partial if day.flags.include?(:unsupported)

      :final
    end

    # { unpaid:, deduction:, meets_nisab: } in the pool currency, or nil when
    # an earlier hawl's currency cannot be converted that day.
    def prior_zakat(day)
      none = { unpaid: BigDecimal("0"), deduction: BigDecimal("0"), day_deduction: BigDecimal("0"), meets_nisab: true }
      return none unless reduces_later_base?

      unpaid = BigDecimal("0")
      earlier_hawls(day.date).each do |earlier|
        owed = earlier.remaining_on(day.date)
        next if owed.zero?

        rate = pool.quote(earlier.currency, day.date)
        return nil if rate.held?

        unpaid += owed * rate.value
      end

      day_deduction = [ unpaid - free_offset(day), BigDecimal("0") ].max
      taken = taken_by_same_day_hawls(day.date)
      deduction = [ day_deduction - taken, BigDecimal("0") ].max
      { unpaid: unpaid, deduction: deduction, day_deduction: day_deduction, meets_nisab: day.meets_nisab_without?(day_deduction) != false }
    end

    def reduces_later_base?
      value = policy.decision("arrears.prior_zakat_reduces_later_base").value
      value == true || value.to_s.start_with?("true")
    end

    def earlier_hawls(date)
      hawl.profile.hawls.finalized.where(due_on: ...date).where.not(id: hawl.id)
    end

    # Maliki: prior zakat is a debt like others; non-zakatable property the
    # day's debts left free absorbs it first.
    def free_offset(day)
      return BigDecimal("0") unless policy.decision("detail.arrears.prior_zakat_reduces_later_base").value == "true_unless_offset_by_non_zakatable_goods"

      offsets = day.lines.sum(BigDecimal("0")) { |line| line.offset_amount || 0 }
      owed = day.lines.select(&:deducted?).sum(BigDecimal("0"), &:amount)
      [ offsets - owed, BigDecimal("0") ].max
    end

    # Lots due the same day share one prior-zakat deduction.
    def taken_by_same_day_hawls(date)
      hawl.profile.hawls.finalized.where(due_on: date).where.not(id: hawl.id)
          .filter_map { |other| other.snapshot&.dig("prior_zakat", "deduction") }
          .sum(BigDecimal("0")) { |value| BigDecimal(value.to_s) }
    end

    # --- snapshot ----------------------------------------------------------

    def snapshot(plan, day, prior, base, amount)
      {
        "version" => SNAPSHOT_VERSION,
        "madhhab" => hawl.madhhab, "policy_version" => hawl.policy_version, "nisab_metal" => policy.nisab_metal(hawl_profile),
        "lot_key" => hawl.lot_key, "started_on" => hawl.started_on.iso8601, "due_on" => plan.due_on.iso8601,
        "currency" => pool.currency,
        "pool" => {
          "assets_value" => day.assets_value.to_s, "debt_deduction" => day.debt_deduction.to_s,
          "zakatable_value" => day.zakatable_value.to_s, "nisab_value" => day.nisab_value.to_s
        },
        "lot" => { "amount_on_due" => plan.amount_on_due.to_s, "base_on_due" => plan.base_on_due.to_s },
        "prior_zakat" => { "unpaid" => prior[:unpaid].to_s, "deduction" => prior[:deduction].to_s, "meets_nisab" => prior[:meets_nisab] },
        "base" => base.to_s, "rate" => policy.rate.to_s, "amount" => amount.to_s,
        "lines" => day.lines.map { |line| line_snapshot(line) },
        "prices" => prices(day),
        "decisions" => decisions(day).map { |decision| decision_snapshot(decision) }
      }
    end

    def line_snapshot(line)
      account = pool.accounts_by_id[line.account_id]
      {
        "account_id" => line.account_id, "account_name" => account&.name, "account_currency" => account&.currency,
        "category" => line.category, "side" => line.side.to_s, "status" => line.status.to_s,
        "balance" => line.balance&.to_s, "share_percent" => pool.setting_for(line.account_id)&.share_percent&.to_s,
        "amount" => line.amount&.to_s, "offset_amount" => line.offset_amount&.to_s,
        "rule_key" => line.decision&.rule_key
      }
    end

    def prices(day)
      sources = day.lines.filter_map { |line| pool.accounts_by_id[line.account_id]&.currency } + Zakat::METAL_CURRENCIES.values
      sources.uniq.excluding(pool.currency).filter_map do |source|
        quote = pool.quote(source, day.date)
        next if quote.held?

        { "from" => quote.from, "to" => quote.to, "date" => quote.date.iso8601, "value" => quote.value.to_s,
          "source" => quote.source, "fetched_at" => quote.fetched_at&.iso8601 }
      end
    end

    def decisions(day)
      used = CORE_KEYS.map { |key| policy.decision(key) } + day.lines.filter_map(&:decision) + engine_result.decisions
      used.select(&:supported?).uniq(&:rule_key)
    end

    def decision_snapshot(decision)
      {
        "rule_key" => decision.rule_key, "status" => decision.status.to_s, "value" => decision.value,
        "citation" => decision.citation, "basis" => decision.basis, "note" => decision.note,
        "label" => decision.label(hawl.madhhab)
      }
    end
end
