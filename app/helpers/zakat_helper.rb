module ZakatHelper
  def zakat_hijri_date(date)
    hijri = Zakat::HijriDate.from_date(date)
    t("zakat.hijri_date", day: hijri.day, month: t("zakat.hijri_months.#{hijri.month_key}"), year: hijri.year)
  end

  # An amount in a currency, or the "waiting for a price" text when the
  # figure is unknown because a price is held.
  def zakat_money(amount, currency)
    return t("zakat.show.figures.waiting_for_price") if amount.nil? || currency.blank?

    format_money(Money.new(amount, currency))
  end

  def zakat_status_alert_variant(status)
    case status
    when :final then :success
    when :needs_input then :warning
    when :held, :partial then :info
    else :info
    end
  end

  def zakat_hawl_state_pill(state)
    tone = case state
    when "finalized", "due", "due_waiting_price" then :amber
    when "running" then :violet
    else :gray
    end

    render DS::Pill.new(label: t("zakat.hawl_states.#{state}"), tone: tone)
  end

  def zakat_madhhab_options
    Zakat::MADHHABS.map { |madhhab| [ t("zakat.madhhabs.#{madhhab}"), madhhab ] }
  end

  def zakat_metal_options
    Zakat::NISAB_METALS.map { |metal| [ t("zakat.metals.#{metal}"), metal ] }
  end

  # Categories that fit the account's side of the balance sheet.
  def zakat_category_options(account)
    categories = if Zakat::AccountSetting::LIABILITY_TYPES.include?(account.accountable_type)
      %w[debt excluded]
    else
      Zakat::AccountSetting::CATEGORIES - %w[debt]
    end
    categories.map { |category| [ t("zakat.categories.#{category}"), category ] }
  end
end
