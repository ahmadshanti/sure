# One ruling as applied by the engine: which rule, its value, where it comes
# from, and whether it is a documented text or the prevailing view the team
# adopted. An unsupported decision carries no value, so callers cannot use a
# ruling that the policy file does not give.
Zakat::Decision = Data.define(:rule_key, :status, :value, :citation) do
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
    I18n.t("zakat.decision_labels.#{status}", madhhab: I18n.t("zakat.madhhabs.#{madhhab}"))
  end
end
