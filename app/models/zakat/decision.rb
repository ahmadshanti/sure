# One ruling as applied by the engine: which rule, its value, where it comes
# from, and whether it is a documented text or the prevailing view the team
# adopted. An unsupported decision carries no value, so callers cannot use a
# ruling that the policy file does not give.
#
# basis "cautious" marks a ruling the research did not settle, where the team
# took the option under which zakat is not missed; note "needs mufti review"
# marks one a mufti still has to confirm.
#
# display_citation: for an adopted ruling whose citation names only the
# team or reads oddly once the review clauses are removed, the nearest real
# source from docs/zakat-research, written for users.
Zakat::Decision = Data.define(:rule_key, :status, :value, :citation, :basis, :note, :display_citation) do
  def initialize(rule_key:, status:, value:, citation:, basis: nil, note: nil, display_citation: nil)
    super
  end

  def self.unsupported(rule_key)
    new(rule_key: rule_key, status: :unsupported, value: nil, citation: nil)
  end

  def supported?
    status != :unsupported
  end

  # The team's choice of the madhhab's prevailing view (internal review only).
  def adopted?
    status == :adopted
  end

  # Clauses of a citation that describe the team's own review (adoption, the
  # cautious option, mufti review) rather than a source.
  INTERNAL_CLAUSE = /team|cautious|mufti|adopt/i

  # What the user sees for a ruling: the display citation where there is
  # one, otherwise its citation without the clauses meant for internal
  # review; nil when nothing else is left. Status, basis
  # and note stay in the policy file (team decision, 2026-12-05).
  def label
    return display_citation if display_citation.present?
    return nil unless citation.is_a?(Hash)

    book = citation["book"].to_s.split(/;\s*|(?<=\.)\s+(?=[A-Z])/).map { |part| part.strip.delete_suffix(".") }
                                .reject { |part| part.blank? || part.match?(INTERNAL_CLAUSE) }.join("; ")
    return nil if book.blank?

    ref = citation["ref"].to_s.strip
    [ book, (ref unless ref == "-" || ref.match?(INTERNAL_CLAUSE)) ].compact_blank.join(", ")
  end

  def needs_mufti_review?
    note.to_s.include?("needs mufti review")
  end
end
