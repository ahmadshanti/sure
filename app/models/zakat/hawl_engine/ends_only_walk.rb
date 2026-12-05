# hawl.nisab_persistence: ends_only with hawl.acquired_wealth:
# join_current_hawl (Hanafi). One pool, one hawl at a time, lot "main".
#
# The nisab matters at the two ends only. In between, the hawl breaks only
# on total loss (hawl.break_on: total_loss), when nothing zakatable is left;
# a debt taken on mid-year does not break it (hawl.debt_arising_mid_year).
# New money joins the running hawl. On the hijri anniversary the hawl is due
# if the pool meets the nisab, and the next one starts that day; otherwise
# it is broken and the next starts when the pool next meets the nisab.
#
# known_start: the user's start for a hawl already running on the first
# recorded day; without it that hawl's start is unknown.
class Zakat::HawlEngine::EndsOnlyWalk
  LOT_KEY = "main".freeze

  attr_reader :plans, :held_on

  def initialize(days, known_start: nil)
    @days = days
    @known_start = known_start
    @plans = []
    @held_on = nil
  end

  # Every ruling this walk needs is in the Hanafi file.
  def unsupported
    []
  end

  def walk
    current = nil
    first_recorded = @days.find(&:recorded?)&.date

    @days.each do |day|
      next unless day.recorded?

      meets = day.meets_nisab?
      if meets.nil?
        next unless current&.due_by?(day.date)

        @held_on = day.date
        break
      end

      if current&.due_by?(day.date)
        if meets
          current.due!(amount: day.zakatable_value, base: day.zakatable_value)
          current = start(day.date, unknown: current.unknown)
        else
          current.break!(on: day.date, reason: "below_nisab_on_due_date")
          current = nil
        end
      elsif current
        if day.assets_value <= 0
          current.break!(on: day.date, reason: "total_loss")
          current = nil
        end
      elsif meets && day.date == first_recorded
        current = @known_start ? start(@known_start, unknown: false) : start(day.date, unknown: true)
      elsif meets
        current = start(day.date, unknown: false)
      end
    end

    self
  end

  private
    def start(date, unknown:)
      Zakat::HawlEngine::Plan.start(lot_key: LOT_KEY, on: date, unknown: unknown).tap { |plan| @plans << plan }
    end
end
