# Month by month through one hawl: the zakatable wealth on the last day of
# each hijri month (or the last day there is, for the month in progress),
# that day's nisab and whether the wealth met it. Built from the pool days
# the assessment already loaded; nothing is stored or read again.
class Zakat::MonthlyBreakdown
  # meets_nisab: true or false; nil when that day's price is held.
  Row = Data.define(:month, :date, :zakatable_value, :nisab_value, :meets_nisab)

  attr_reader :hawl

  def initialize(hawl:, days:)
    @hawl = hawl
    @days = days
  end

  def rows
    @rows ||= @days.select { |day| day.date >= hawl.started_on && day.date <= hawl.due_on }
                   .group_by { |day| month_of(day.date) }
                   .map { |(year, month), days| row(Zakat::HijriDate.new(year, month, 1), days.max_by(&:date)) }
  end

  private
    def month_of(date)
      hijri = Zakat::HijriDate.from_date(date)
      [ hijri.year, hijri.month ]
    end

    def row(month, day)
      Row.new(month: month, date: day.date, zakatable_value: day.zakatable_value, nisab_value: day.nisab_value,
              meets_nisab: day.meets_nisab?)
    end
end
