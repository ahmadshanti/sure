module ZakatHelper
  def zakat_hijri_date(date)
    hijri = Zakat::HijriDate.from_date(date)
    t("zakat.hijri_date", day: hijri.day, month: t("zakat.hijri_months.#{hijri.month_key}"), year: hijri.year)
  end

  def zakat_rate_label(rate)
    number_to_percentage(rate * 100, precision: 4, strip_insignificant_zeros: true)
  end

  def zakat_treatment_options(account)
    Zakat::Treatment.keys_for(account.classification).map do |key|
      [ t("zakat.treatments.#{key}.label"), key ]
    end
  end

  # The rule a treatment applies, with its own figures filled in.
  def zakat_rule_text(treatment, currency)
    if treatment.key == "deduct_twelve_months"
      return t("zakat.treatments.deduct_twelve_months.rule_missing_instalment") if treatment.monthly_instalment.blank?

      return t("zakat.treatments.deduct_twelve_months.rule", instalment: format_money(Money.new(treatment.monthly_instalment, currency)))
    end

    t("zakat.treatments.#{treatment.key}.rule", percent: number_with_precision(treatment.fraction * 100, precision: 2, strip_insignificant_zeros: true))
  end

  def zakat_status_pill(status)
    tone = case status
    when :completed then :amber
    when :in_progress then :violet
    else :gray
    end

    render DS::Pill.new(label: t("zakat.statuses.#{status}"), tone: tone)
  end
end
