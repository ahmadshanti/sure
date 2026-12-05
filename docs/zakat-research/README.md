# بحث الزكاة - فريق QalTech

هذا المجلد هو المرجع المشترك للبحث الفقهي. كل سؤال في ملف مستقل، وكل ملف يتبع القالب في
`_template.md`

القواعد:
- براء يرفع ملفات البحث هنا فقط.
- الكود والتوثيق النهائي في
  `docs/zakat.md`
- اعمل
  `git pull`
  قبل أن تبدأ.
- إذا غيّر البحث قراراً، اكتب ذلك في قسم "قرارنا في التطبيق" وحدّث الحالة.

## الأسئلة

| # | السؤال | الملف | الحالة |
|---|---|---|---|
| 1 | النصاب بالذهب أم بالفضة؟ | [01](01-nisab-gold-silver.md) | تم |
| 2 | لماذا 85 غم أو 87.48 أو 92؟ | [02](02-nisab-weights.md) | تم |
| 3 | السنة هجرية أم ميلادية؟ | 03-lunar-vs-solar.md | لم يبدأ |
| 4 | شرط الملك التام (التقاعد، المال المحجوز) | 04-full-ownership.md | لم يبدأ |
| 5 | نزول المال عن النصاب أثناء السنة | 05-dip-below-nisab.md | لم يبدأ |
| 6 | المال المستفاد أثناء السنة (الراتب، الهدايا) | 06-acquired-wealth.md | لم يبدأ |
| 7 | تاريخ ثابت كل سنة (رمضان مثلاً) | 07-fixed-date.md | لم يبدأ |
| 8 | جمع المال من حسابات متعددة | 08-pooling-accounts.md | لم يبدأ |
| 9 | النقد والحسابات البنكية والودائع | 09-cash.md | لم يبدأ |
| 10 | الأسهم: متاجرة أم استثمار طويل؟ | 10-shares.md | لم يبدأ |
| 11 | صناديق التقاعد | 11-retirement.md | لم يبدأ |
| 12 | العملات الرقمية | 12-crypto.md | لم يبدأ |
| 13 | العقار: سكن، تأجير، بنية البيع | 13-real-estate.md | لم يبدأ |
| 14 | السيارة والأغراض الشخصية | 14-personal-use.md | لم يبدأ |
| 15 | الذهب والفضة والحلي | 15-gold-jewellery.md | لم يبدأ |
| 16 | الديون التي لك عند الناس | 16-receivables.md | لم يبدأ |
| 17 | هل تُخصم الديون التي عليك؟ | 17-debts.md | لم يبدأ |
| 18 | الدين الحالّ والدين طويل الأجل | 18-long-term-debt.md | لم يبدأ |
| 19 | القيمة السوقية أم سعر الشراء؟ | 19-valuation.md | لم يبدأ |
| 20 | سعر الصرف للعملات المختلفة | 20-currency.md | لم يبدأ |
| 21 | سعر الذهب المتغيّر للنصاب | 21-gold-price.md | لم يبدأ |
| 22 | التقدير التقريبي (25%، التقسيم الشهري) | 22-estimates.md | لم يبدأ |
| 23 | ما يجب أن يُدخله المستخدم | 23-user-inputs.md | لم يبدأ |
| 24 | مقارنة الحاسبات الموجودة | 24-existing-calculators.md | لم يبدأ |

## Research files (English)

The policy files `config/zakat/policies/v1/<madhhab>.yml` are copied from these:

- [en/01-asset-types.md](en/01-asset-types.md): asset types and how Sure's accounts map to them.
- [en/02-nisab-and-hawl.md](en/02-nisab-and-hawl.md): nisab weights, the paper-money metal and the hawl.
- [en/03-obligations-ledger.md](en/03-obligations-ledger.md): obligations, payments and corrections.
- [en/04-madhhab-ruling-matrix.md](en/04-madhhab-ruling-matrix.md): the four madhhabs, ruling by ruling.
- [en/05-maliki-supplement.md](en/05-maliki-supplement.md): the Maliki rulings from Hashiyat al-Dasuqi.

## Decisions

The team's product decisions. They are not research findings; the rulings themselves come from the files above. How the code applies them is in [docs/zakat.md](../zakat.md).

| # | Decision | Date | Where it lives |
| --- | --- | --- | --- |
| 1 | Zakat is opt-in. The madhhab (Hanafi, Maliki, Shafi'i, Hanbali) is chosen when the user turns it on. No country or regional profiles, no per-rule switches. | 2026-12-04 | `zakat_profiles` |
| 2 | Lunar (Hijri) year only, rate 2.5%. | 2026-12-04 | `rate`, `calendar` in every policy file |
| 3 | No fiqh assumptions: a ruling missing from the policy file, or marked unsupported, is UNSUPPORTED; the engine never invents a default. | 2026-12-04 | `Zakat::Madhhab::Policy#decision` |
| 4 | Paper-money nisab metal: gold for Maliki, Shafi'i and Hanbali; Hanafi users choose gold or silver. No classical text answers this for any madhhab ([matrix A5](en/04-madhhab-ruling-matrix.md)); the choice followed the team's mufti consultations. | 2026-12-04 | `nisab.paper_money_metal`, `zakat_profiles.hanafi_nisab_metal` |
| 5 | Prices (FX, gold `XAU`, silver `XAG`) come only from the server: stored rate, then the configured provider, then Frankfurter, otherwise held. Never from the client. | 2026-12-04 | `Zakat::PriceResolver` |
| 6 | The obligation is fixed on the due date and never rewritten. Later changes are pending arrears or overpayment corrections the user accepts or rejects. | 2026-12-04 | `Zakat::FinalizeObligation`, `Zakat::ProposeCorrection` |
| 7 | Payments go to the oldest due hawl first. A payment in another currency is converted at the payment-day rate; the obligation stays fixed. Payments before a hawl is due are advances. | 2026-12-04 | `Zakat::RecordPayment` |
| 8 | Mid-hawl madhhab change: the user chooses to continue the running hawl or restart it. Re-enrolling with another madhhab restarts. | 2026-12-04 | `Zakat::ChangeMadhhab`, `Zakat::Enrol` |
| 9 | Only data Sure stores is used. Missing facts are asked (share, category, nisab date) or documented as out of scope. Jewellery is out of scope. | 2026-12-04 | `docs/zakat.md`, Limits |
| 10 | Maliki: no cell stays unsupported. Where Maliki sources disagree or are silent, the prevailing Maliki view is adopted ([Maliki supplement](en/05-maliki-supplement.md)). | 2026-12-04 | `maliki.yml`, `status: adopted` |
| 11 | The same for Hanafi, Shafi'i and Hanbali: the prevailing view of the madhhab is adopted where its sources disagree or are silent. | 2026-12-05 | `status: adopted` in each policy file |
| 12 | Separate lots: when new money has its own hawl, spending reduces the oldest lot first. | 2026-12-05 | `Zakat::HawlEngine::LotWalk` |
| 13 | Users see citations only, never "adopted by the team", "cautious" or "needs mufti review". | 2026-12-05 | `Zakat::Decision#label` |
| 14 | An adopted entry whose citation names only the team, or reads oddly once the review clauses are removed, gets a `display_citation`: the nearest real source in these files (matrix row, Maliki supplement, IIFA, a fatwa body or the classical book). With none, "General rule of the <madhhab> school; see docs/zakat.md". The internal citation and note stay as they are. | 2026-12-05 | `display_citation` in the policy files |
| 15 | Schema: four tables (`zakat_profiles`, `zakat_account_settings`, `zakat_hawls`, `zakat_ledger_entries`); metal prices reuse `exchange_rates`. | 2026-12-04 | [zakat-architecture.md](../zakat-architecture.md), section 5 |

| 16 | Materiality: a line is material when its value is not zero. Any unanswered or unpriced line with a value blocks `final`; `partial` is only for such lines worth zero (and for an unsupported ruling, decision 3). | 2026-12-05 | `Zakat::Assessment#zero_value_unknowns`, `Zakat::DailyPool#build_day` |

Still open: the names and dates of the consulted muftis (a TODO in `docs/zakat.md` for the team to fill in).
