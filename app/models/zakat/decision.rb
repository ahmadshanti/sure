# One ruling as applied by the engine: which rule, its value, where it comes
# from, and whether it is a documented text or the prevailing view the team
# adopted. An unsupported decision carries no value, so callers cannot use a
# ruling that the policy file does not give.
#
# basis "cautious" marks a ruling the research did not settle, where the team
# took the option under which zakat is not missed; note "needs mufti review"
# marks one a mufti still has to confirm.
Zakat::Decision = Data.define(:rule_key, :status, :value, :citation, :basis, :note) do
  def initialize(rule_key:, status:, value:, citation:, basis: nil, note: nil)
    super
  end

  def self.unsupported(rule_key)
    new(rule_key: rule_key, status: :unsupported, value: nil, citation: nil)
  end

  def supported?
    status != :unsupported
  end

  # The team's choice of the madhhab's prevailing view; the page labels it so.
  def adopted?
    status == :adopted
  end

  # How the explanation names the ruling's standing, e.g. "adopted by the
  # team as the prevailing Shafi'i view".
  def label(madhhab)
    key = adopted? && basis == "cautious" ? "adopted_cautious" : status
    text = I18n.t("zakat.decision_labels.#{key}", madhhab: I18n.t("zakat.madhhabs.#{madhhab}"))
    needs_mufti_review? ? I18n.t("zakat.decision_labels.needs_mufti_review", label: text) : text
  end

  def needs_mufti_review?
    note.to_s.include?("needs mufti review")
  end
end
