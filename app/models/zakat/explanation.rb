# Why the assessment came out as it did, as a tree (Composite):
#
#   result (status, expected)
#   ├── pool (zakatable value on as_of)
#   │   ├── nisab (value on as_of)
#   │   └── line per account (amount) -> decision -> citation
#   └── rules: the madhhab's rulings the pool and hawls rest on -> citation
#
# Each decision's label says its standing ("documented", "adopted by the
# team as the prevailing Maliki view", "...; needs mufti review"), from
# Zakat::Decision#label. The page and the docs render from this tree, so no
# ruling text is written twice.
class Zakat::Explanation
  # kind: :result, :pool, :nisab, :line, :rules, :decision or :citation.
  # key: status, account id or rule key. value: an amount, a rule value or a URL.
  Node = Data.define(:kind, :key, :label, :value, :status, :children) do
    include Enumerable

    def self.leaf(kind:, key: nil, label: nil, value: nil, status: nil)
      new(kind: kind, key: key, label: label, value: value, status: status, children: [])
    end

    # Depth-first, this node first.
    def each(&block)
      return enum_for(:each) unless block

      yield self
      children.each { |child| child.each(&block) }
    end
  end

  # Rulings every assessment rests on, shown with those the engine used.
  CORE_KEYS = Zakat::HawlFigures::CORE_KEYS

  def self.build(...)
    new(...).build
  end

  def initialize(madhhab:, policy:, status:, expected:, day:, decisions:, accounts:)
    @madhhab = madhhab
    @policy = policy
    @status = status
    @expected = expected
    @day = day
    @decisions = decisions
    @accounts = accounts
  end

  def build
    Node.new(kind: :result, key: @status, label: nil, value: @expected, status: @status,
             children: [ pool_node, rules_node ].compact)
  end

  private
    def pool_node
      return nil if @day.nil?

      nisab = Node.leaf(kind: :nisab, value: @day.nisab_value)
      Node.new(kind: :pool, key: @day.date, label: nil, value: @day.zakatable_value, status: nil,
               children: [ nisab ] + @day.lines.map { |line| line_node(line) })
    end

    def line_node(line)
      account = @accounts[line.account_id]
      Node.new(kind: :line, key: line.account_id, label: account&.name, value: line.amount, status: line.status,
               children: [ line.decision ].compact.select(&:supported?).map { |decision| decision_node(decision) })
    end

    def rules_node
      decisions = (CORE_KEYS.map { |key| @policy.decision(key) } + @decisions).select(&:supported?).uniq(&:rule_key)
      Node.new(kind: :rules, key: @madhhab, label: nil, value: nil, status: nil,
               children: decisions.map { |decision| decision_node(decision) })
    end

    def decision_node(decision)
      Node.new(kind: :decision, key: decision.rule_key, label: decision.label(@madhhab), value: decision.value,
               status: decision.status, children: [ citation_node(decision.citation) ].compact)
    end

    def citation_node(citation)
      return nil unless citation.is_a?(Hash) && citation["book"].present?

      Node.leaf(kind: :citation, label: [ citation["book"], citation["ref"] ].compact_blank.join(", "), value: citation["url"])
    end
end
