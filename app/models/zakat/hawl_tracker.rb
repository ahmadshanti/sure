# Walks a daily series of net zakatable wealth and finds each hawl: the year
# that starts on the day wealth reaches the nisab and ends on its anniversary.
#
# Two rulings on a dip below the nisab inside the year are supported:
#
# * hanafi   -- only the start and the end of the year count. A dip in between
#               does not matter unless the wealth is lost entirely (net wealth
#               of zero or less), which ends the year.
# * majority -- the Maliki, Shafi'i and Hanbali view. The nisab must be held
#               every day of the year; one day below it ends the year, and a
#               new one starts when wealth reaches the nisab again.
#
# At the anniversary zakat is due if wealth is still at or above the nisab,
# and the next year starts that day. Otherwise no zakat is due and the next
# year starts when wealth next reaches the nisab.
#
# The class only needs dates and numbers, so it is tested without a database.
class Zakat::HawlTracker
  Hawl = Struct.new(
    :start_date, :due_date, :status, :end_date, :wealth_at_end,
    :lowest_wealth, :lowest_wealth_date, :started_at_history_start,
    keyword_init: true
  ) do
    # completed:       reached the anniversary with the nisab -- zakat is due
    # below_nisab:     reached the anniversary below the nisab -- nothing due
    # interrupted:     ended early under the selected ruling
    # in_progress:     the anniversary is still ahead
    def zakat_due?
      status == :completed
    end

    def in_progress?
      status == :in_progress
    end
  end

  def initialize(points:, nisab:, method:, due_date_for:)
    @points = points
    @nisab = nisab
    @method = method.to_s
    @due_date_for = due_date_for
  end

  def hawls
    @hawls ||= walk
  end

  def current
    hawls.find(&:in_progress?)
  end

  def completed
    hawls.select(&:zakat_due?)
  end

  private
    attr_reader :points, :nisab, :method, :due_date_for

    def walk
      result = []
      active = nil
      first_date = points.first&.first

      points.each do |date, wealth|
        if active && date >= active.due_date
          active.end_date = date
          active.wealth_at_end = wealth

          if wealth >= nisab
            active.status = :completed
            result << active
            active = start_hawl(date, wealth, from_history_start: false)
          else
            active.status = :below_nisab
            result << active
            active = nil
          end
          next
        end

        if active
          track_low(active, date, wealth)

          if interrupts?(wealth)
            active.status = :interrupted
            active.end_date = date
            active.wealth_at_end = wealth
            result << active
            active = nil
          end
          next
        end

        active = start_hawl(date, wealth, from_history_start: date == first_date) if wealth >= nisab
      end

      if active
        active.status = :in_progress
        result << active
      end

      result
    end

    def start_hawl(date, wealth, from_history_start:)
      Hawl.new(
        start_date: date,
        due_date: due_date_for.call(date),
        lowest_wealth: wealth,
        lowest_wealth_date: date,
        started_at_history_start: from_history_start
      )
    end

    def track_low(hawl, date, wealth)
      return unless wealth < hawl.lowest_wealth

      hawl.lowest_wealth = wealth
      hawl.lowest_wealth_date = date
    end

    def interrupts?(wealth)
      case method
      when "majority" then wealth < nisab
      else wealth <= 0
      end
    end
end
