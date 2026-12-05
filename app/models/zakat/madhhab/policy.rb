# The rulings of one madhhab, read from config/zakat/policies/<version>/<madhhab>.yml.
# Rulings live in data so they can be reviewed against the research without
# reading Ruby, and every one carries its citation.
class Zakat::Madhhab::Policy < Zakat::Madhhab::Base
  POLICY_DIR = Rails.root.join("config/zakat/policies")

  STATUSES = { "documented" => :applied, "adopted" => :adopted }.freeze

  # The form stored in zakat_profiles.policy_version and zakat_hawls.policy_version.
  VERSION_FORMAT = /\Av\d+\z/

  CACHE = Concurrent::Map.new

  def self.for(madhhab, version: "v1")
    CACHE.compute_if_absent([ madhhab.to_s, version.to_s ]) { new(madhhab, version) }
  end

  attr_reader :madhhab, :version

  def initialize(madhhab, version)
    @madhhab = madhhab.to_s
    @version = version.to_s
    raise ArgumentError, "unknown madhhab: #{@madhhab.inspect}" unless Zakat::MADHHABS.include?(@madhhab)
    raise ArgumentError, "malformed policy version: #{@version.inspect}" unless VERSION_FORMAT.match?(@version)

    @rules = deep_freeze(YAML.safe_load_file(POLICY_DIR.join(@version, "#{@madhhab}.yml")))
  end

  # The whole policy as loaded, for the snapshot frozen with a finalized hawl.
  def to_h
    @rules
  end

  # "hawl.nisab_persistence" -> Decision. Anything the file does not state
  # with a known status is unsupported, never a default.
  def decision(key)
    entry = key.to_s.split(".").reduce(@rules) { |node, part| node.is_a?(Hash) ? node[part] : nil }
    status = entry.is_a?(Hash) && entry.key?("rule") ? STATUSES[entry["status"]] : nil
    return Zakat::Decision.unsupported(key.to_s) unless status

    Zakat::Decision.new(rule_key: key.to_s, status: status, value: entry["rule"], citation: entry["citation"],
                        basis: entry["basis"], note: entry["note"], display_citation: entry["display_citation"])
  end

  def rate
    BigDecimal(decision("rate").value.to_s)
  end

  # The pure-metal weight that sets the nisab for paper money. Where the file
  # leaves the metal to the user (Hanafi), the profile's choice decides.
  def nisab_grams(profile)
    BigDecimal(decision("nisab.#{nisab_metal(profile)}_grams").value.to_s)
  end

  # "gold" or "silver": the metal whose nisab paper money is measured by.
  def nisab_metal(profile)
    metal = decision("nisab.paper_money_metal").value
    metal == "user_choice" ? profile.hanafi_nisab_metal : metal
  end

  private
    def deep_freeze(node)
      case node
      when Hash then node.each_value { |value| deep_freeze(value) }
      when Array then node.each { |value| deep_freeze(value) }
      end
      node.freeze
    end
end
