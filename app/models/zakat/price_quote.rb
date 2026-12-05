# A price the server resolved for one pair on one day, with where it came
# from, so a hawl snapshot can show which price it used. HELD means no
# trustworthy price exists yet: callers hold the result rather than guess.
Zakat::PriceQuote = Data.define(:from, :to, :date, :value, :source, :fetched_at) do
  def held?
    source == "held"
  end
end

Zakat::PriceQuote::HELD = Zakat::PriceQuote.new(from: nil, to: nil, date: nil, value: nil, source: "held", fetched_at: nil)
