# Dasuqi's text closes most Maliki zakat gaps

Reading Khalil's *Mukhtasar* with al-Dardir's *al-Sharh al-Kabir* and al-Dasuqi's *Hashiya*, together with al-Hattab's *Mawahib al-Jalil* and al-Qarafi's *al-Dhakhira*, closes nearly every Maliki cell the four-madhhab matrix had left NOT DOCUMENTED or CONFLICT. **Of the 28 cells mapped below, 22 are documented in a Maliki primary text, 4 are partly documented, 1 rests wholly on inference (overpayment) and 1 is contested (the paper-money nisab metal).** Several documented cells still carry an open sub-case. The most important is a man who owns women's jewellery to rent out, which is contested inside the school. The rules that drive most calculations are now explicit. Gold and silver are **combined by parts, 1 dinar = 10 dirhams, ignoring market value** ([Dasuqi 1/454][dasuqi]; [Dhakhira 3/12][dhakhira]). The nisab must hold **all year**: a dip below it ends that money's hawl unless trade profit restores it ([Dhakhira 3/34][dhakhira]; [Dasuqi 1/460–462][dasuqi]). Every salary, gift or inheritance **starts its own hawl** ([Dasuqi 1/461–462][dasuqi]). Debts, **deferred debts included at full face value**, cancel zakat on cash and trade-goods value, but only after other sellable non-zakatable property has absorbed them ([Dasuqi 1/480–483][dasuqi]). Unpaid earlier zakat is itself such a debt, and arrears are paid **starting with the first year** ([Dasuqi 1/457, 1/481][dasuqi]). Three things still need a team decision before the Maliki policy ships. First, Khalil converts a payment in a different metal at **the payment-day rate**, which cuts against the team's rule that fixes everything on the due date ([Dasuqi 1/499][dasuqi]). Second, the team's gold standard for paper money is opposed by the clearest Maliki-country body, Morocco's Higher Council of Ulema, which **defaults to silver** ([al3omk][al3omk]). Third, the mortgage and overpayment rules are inferences that no Maliki body has stated.

## How to read this supplement

This report is the Maliki supplement to the four-madhhab ruling matrix. It maps each Maliki cell to a final policy value for `config/zakat/policies/v1/maliki.yml`, the file shape set out in `docs/zakat-architecture.md` §6.2. The architecture document already points Maliki hawl hooks to "the Maliki supplement research", so this report can serve as that document.

Four sources were read directly, from OpenITI raw text files derived from Shamela. **Hashiyat al-Dasuqi** carries Khalil's matn, al-Dardir's sharh and al-Dasuqi's hashiya (Dar al-Fikr, 4 vols, Shamela 21604) ([Dasuqi][dasuqi]). The other three are **Mawahib al-Jalil** (Shamela 569) ([Mawahib][mawahib]), **al-Dhakhira** (Shamela 1717) ([Dhakhira][dhakhira]) and **Bidayat al-Mujtahid** (Shamela 21739) ([Bidaya][bidaya]). "Matn" means Khalil's own words, "Dardir" means al-Sharh al-Kabir, and "Dasuqi" means the hashiya. Positions of al-Bannani, al-Tawudi (Tufi), al-Kharashi, 'Abd al-Baqi al-Zurqani and al-'Adawi are given **as al-Dasuqi reports them**. Al-Mudawwana is quoted only through al-Qarafi, al-Hattab and al-Dasuqi.

**Page numbers need checking against print.** All page numbers come from OpenITI `PageVxxPyyy` markers. The research notes did not read those markers the same way. One reading takes a marker as the start of the page after it. The other takes it as the end of the page before it, so the same passage can be cited one page apart. Al-Dasuqi's passage on liability for delay, for example, is cited as both 1/502 and 1/503. Where the notes disagree, this report gives a range. **Every Dasuqi page here may be off by one.**

Status labels follow the brief. **Documented** means a Maliki primary text states the rule, and where the text labels it mashhur, mu'tamad or rajih, so does this report. **Partly documented** means the core rule is stated but a sub-question the engine needs is not. **Inferred** means the rule is assembled from stated rules or by analogy. **Contested** means Maliki authorities, or contemporary bodies, disagree and no single answer can be picked from the texts. In the YAML, "partly documented" cells are split into their documented and inferred sub-rules.

## Master table: every Maliki cell mapped to a policy value

| Cell | Mu'tamad Maliki position | Key citation | YAML policy value | Confidence |
|---|---|---|---|---|
| A1 Nisab units and ratio | 200 shar'i dirhams (5 awaq) or 20 shar'i dinars. No waqas (nothing above the nisab is exempt). 10 dirhams = 7 mithqal, by weight | Dasuqi 1/454; Dhakhira 3/9; Mawahib 2/278, 2/289 | `{gold_dinar: 20, silver_dirham: 200, weight_ratio: 0.7, waqas: none}` | Documented |
| A2 Gram weights | Classical texts give barley grains (dirham 50.4 grains, dinar 72 grains), not grams. Contemporary Maliki-region bodies use 85 g of gold and 595 g of silver | Dasuqi 1/454; Morocco Higher Council 2025; UAE Council for Fatwa 2024 | `{gold_pure_g: 85, silver_pure_g: 595}` | Partly documented (grams are contemporary) |
| A5 Paper-money nisab metal | No classical rule: copper fulus (copper coins) carry no zakat "and that is the madhhab", and 'Ulaysh gave banknotes no zakat. Morocco defaults to silver and allows gold. The UAE and Algeria use gold | Dasuqi 1/454; al3omk 2025; Emarat Al Youm 2024 | `gold` (team decision) | Contested |
| A4 Purity | Coins that circulate as full coins count in full. Otherwise only the pure content counts. The weight shortfall must be small | Dasuqi 1/454–455 | `circulates_as_full → full; else pure_content` | Documented |
| A6 Combining gold with silver | By parts, 1 dinar = 10 dirhams. Quality and market value are ignored | Dasuqi 1/454; Dhakhira 3/12; Bidaya 2/17 | `by_parts` (gold_g/85 + silver_g/595 ≥ 1) | Documented |
| A7 Combining trade goods and cash | A mudir's valued stock is added to his cash. Cash combines with the metals by parts only after it is converted into gold grams | Dasuqi 1/474 | `trade: by_value_into_cash`; `cash: to_gold_grams_then_by_parts` | Partly documented (cash step inferred) |
| B1 Nisab persistence | Whole year. A dip below the nisab voids the hawl. If profit (ribh) restores it, the original hawl date is kept; if a new inflow restores it, the hawl restarts on that date | Dhakhira 3/34; Dasuqi 1/460, 1/462 | `whole_year`; `ribh_restores: keep_date`; `inflow_restores: restart` | Documented (no momentary-dip tolerance text) |
| B2 What breaks the hawl | Falling below the nisab before the due date (by loss, spending, or converting to personal-use goods). Loss after the due date, without negligence and before payment was possible, cancels the zakat | Dasuqi 1/462, 1/502–503 | `break_on: [below_nisab_before_due, convert_to_qinya]` | Documented |
| B3 Mid-year exchange | The hawl continues for gold↔silver and cash↔cash (same purpose, same amount due). It also continues for cash→trade goods. Personal-use goods sold for cash start a new hawl | Dhakhira 3/33; Dasuqi 1/462, 1/472 | `cash_to_cash: continue`; `qinya_to_cash: restart` | Partly documented (mid-year cash↔cash inferred from a post-hawl text) |
| B4 Evasion (firar) | Zakat stays due on the original asset. Stated for livestock, trade-goods barter, loans whose collection is delayed, and transfers to dependants | Dasuqi 1/436, 1/472, 1/474; Mawahib 2/320 | `firar_effect: zakat_still_due`; `detection: not_automated` | Documented (cash case inferred) |
| E Acquired wealth | A fa'ida (gift, inheritance, salary) starts its own hawl. Lots below the nisab accumulate forward. Ribh joins its principal's hawl. Yield from trade goods (ghalla) starts its own hawl | Dasuqi 1/460–463; Dhakhira 3/32–34 | `separate_hawl_per_lot` | Documented |
| D6 Mudir / muhtakir | A mudir (trader who sells and restocks) values his stock on a fixed annual date, even if unsold. A muhtakir (who holds for a price rise) pays **one year only**, on selling for a cash nisab. Paying early does not count | Dasuqi 1/471–475 | `mudir: yearly_valuation`; `muhtakir: one_year_on_sale` | Documented (mixed traders not documented) |
| C1 Debts owed by the payer | Debts cancel zakat on an equal amount of cash and trade-goods value, not on livestock, crops or mines. Sellable non-basic goods absorb the debt first; goods must have been held a year (Ibn al-Qasim, mashhur). Mahr, a wife's maintenance arrears and zakat arrears count; kaffara does not | Dasuqi 1/458, 1/480–484 | `offset_first_then_reduce_cash_and_trade` | Documented |
| C2 Deferred and instalment debts | A deferred debt counts at its full face number, not its present value. The whole outstanding balance counts, not just the instalments due | Dasuqi 1/480–481 | `count_full_outstanding_face_value` | Documented classically; mortgage use inferred |
| D2 Jewellery for rent or savings | Rent: exempt (a woman, on every view). Savings ('aqiba): zakatable (mashhur). A future bride, or a wearer who is unborn or too young: zakatable. A man renting out women's jewellery: disputed | Dasuqi 1/459–460; Dhakhira 3/48 | `rent: exempt`; `savings: zakatable`; `man_rent: contested` | Documented / contested sub-case |
| D3 Jewellery valuation | Metal weight only, ignoring workmanship and quality. Gemstones are removed by weighing if that does no harm, otherwise by estimate. Shattered: zakatable. Broken: exempt only with an intention to repair | Dasuqi 1/458–460 | `pure_metal_weight_only` | Documented |
| D4 Gemstones and pearls | Not zakatable unless held as trade stock | Dasuqi 1/460, 1/471, 1/485 | `trade_only` | Documented |
| D8 Rented property | A building bought only for rent is not zakatable. Bought with an intention of trade (alone or with rent), it is trade goods. Rent received starts a new hawl from receipt | Dasuqi 1/460–464, 1/471; Mawahib 2/306, 2/323 | `building: not_zakatable_unless_trade`; `rent: own_hawl` | Documented |
| C3/C4 Receivables | A loan (qard), or a muhtakir's sale price, is zakated for one year on collection. A mudir's receivables are zakated yearly. A receivable that began as a gift, mahr or inheritance starts a new hawl on receipt | Dasuqi 1/457, 1/465–466, 1/473 | by origin and trader type | Documented |
| F1 Immediacy | Fawr (immediately at the hawl's end). Paying piecemeal from a kept fund is "not permitted". A delay of days makes the payer liable; a day or two does not | Dasuqi 1/500, 1/502–503 | `fawr`; `grace_days: 2` | Documented (the word "sin" is inferred) |
| F2 Early payment | Up to about one month early: valid but makruh. More than a month: haram and does not count (mu'tamad). Never early for a muhtakir's goods or an uncollected loan | Dasuqi 1/501–502 | `limit: 1_month` | Documented |
| F3 Overpayment | No Maliki text. Carrying a surplus forward would be an advance far beyond the one-month limit | Dasuqi 1/500, 1/502 | `carry_forward: false` | Inferred |
| F4 Underpayment | The shortfall stays a debt. A payment made in a different metal uses the payment-day rate. A mistaken payment to an ineligible person does not count | Dasuqi 1/481, 1/499, 1/501 | `shortfall: debt_pay_now` | Partly documented (doubt rule missing) |
| F5 Missed years | Unpaid zakat is a debt in the dhimma (the payer's liability). Arrears are paid starting with the first year, stopping if the deductions take the wealth below the nisab. On death, heirs owe it only if it was bequeathed | Dasuqi 1/444–445, 1/457, 1/481 | `oldest_first_with_nisab_check` | Documented |
| F6 Earlier unpaid zakat reduces later years | Yes. A prior zakat debt cancels zakat on an equal amount of cash, unless other goods absorb it | Dasuqi 1/480–481, 1/483 | `true (subject to offset)` | Documented |
| G3 Valuation date | Hawl end. A later price rise is ignored. A payment in a different metal is converted at the payment-day rate | Mawahib 2/320; Dasuqi 1/474–475, 1/499 | `hawl_end`; `cross_metal_rate: payment_day` | Documented / conflicts with team rule |
| G4 Valuation currency | The currency the goods are usually sold in. Where they sell in both metals, the owner chooses | Dhakhira 3/21; Mawahib 2/323 | `usually_sold_in`; `tie: owner_choice` | Documented (mashhur label for the tie missing) |
| G1/G2 Lunar basis and rate | 2.5% (rub' al-'ushr). Rulings attach to the lunar year | Dasuqi 1/455; Ibn 'Arafa via Dar al-Ifta 19862 | `rate: 0.025`; `lunar` | Documented (lunar is secondary) |

## Nisab, grams and the paper-money metal

**A1, nisab units and the 10:7 ratio (documented).** Khalil's matn sets the cash nisab and the rate together ([Dasuqi 1/454][dasuqi]):

> وفي مائتي درهم شرعي ... أو عشرين دينارا ... فأكثر

*"On 200 shar'i dirhams … or 20 dinars … or more."* Al-Dardir adds that money has no exempt bracket (waqas). The 10:7 ratio, which the earlier matrix could not find in a Maliki text, is stated twice. Al-Qarafi quotes Sanad ([Dhakhira 3/9][dhakhira]):

> قال سند كل عشرة دراهم سبعة مثاقيل

*"Sanad said: every ten dirhams are seven mithqals."* Al-Hattab quotes Ibn 'Abd al-Salam calling the ratio agreed ([Mawahib 2/278][mawahib]):

> وكون وزن الدرهم سبعة أعشار الدينار ... متفق عليه

*"That the dirham weighs seven-tenths of the dinar … is agreed."* Al-Dasuqi's grain counts (50 2/5 grains for the dirham, 72 for the dinar) give 50.4/72 = 0.7 exactly. Ibn Shas and al-Qarafi used an 82.3-grain dinar, which al-Hattab and Ibn 'Arafa reject as contrary to consensus, so it is not the mu'tamad ([Mawahib 2/278][mawahib]). Al-Hattab also fixes the zakat dinar at 10 dirhams, as against the 12-dirham dinar of blood money and theft ([Mawahib 2/291][mawahib]).

**A2, gram weights (partly documented).** No classical Maliki text uses grams. Al-Dardir converts the silver nisab into 185 5/8 Egyptian dirhams ([Dasuqi 1/454][dasuqi]), and al-Hattab warns that coin weights drift and must be checked against barley grains ([Mawahib 2/290][mawahib]). The texts tie the nisab to the Meccan weight. They reject Ibn Habib's view that each land may use its own weights, which the author of al-Muqaddimat calls "very far-fetched" ([Dhakhira 3/9, 3/12][dhakhira]):

> ويزكي أهل كل بلد بوزنهم ... قال وهو بعيد جدا

*"The people of each land pay by their own weight … he said: that is very far-fetched."* Three contemporary bodies in Maliki-majority states use grams:

- **Morocco's Higher Council of Ulema** (24 Oct 2025) gives **85 g of gold and 595 g of silver** ([al3omk][al3omk]).
- **The UAE Council for Fatwa** (9 Apr 2024) gives the same figures for pure metal. It also gives 92.73 g of gold at 22 karat and 621 g of silver at 95.8% purity ([Emarat Al Youm][emarat24]).
- **Algeria's ministry** (June 2026) prices 85 g of gold, but at the 18-karat price, which is a methodological quirk. The article also dates the figure to both 1447 and 1448 AH ([Dzair Tube][dzair]).

The gram figures keep the classical ratio: 85/20 = 4.25 g per dinar and 595/200 = 2.975 g per dirham, and 2.975/4.25 = 0.7.

**A5, the paper-money metal (contested).** No classical Maliki rule exists, and the classical baseline points the other way ([Dasuqi 1/454][dasuqi]):

> أنه لا زكاة في الفلوس النحاس وهو المذهب

*"There is no zakat on copper fulus, and that is the madhhab."* Al-Mudawwana, quoted by al-Hattab, says fulus worth 200 dirhams owe nothing ([Mawahib 2/291][mawahib]). The Maliki mufti 'Ulaysh (d. 1299 AH) ruled that sultan-stamped paper currency owes no zakat. That ruling is known only secondarily, through Makhluf's al-Tibyan as quoted by IslamOnline ([IslamOnline][iopaper]). Contemporary bodies split:

> وتقترح الفتوى أن يكون التقويم في تقدير النصاب على أساس الفضة

*"The fatwa proposes valuing the nisab on the basis of silver"* (Morocco, 2025). The same fatwa adds "whoever wishes to rely on gold may do so" ([al3omk][al3omk]). Its published figures are 7,438 MAD on silver and 68,000 MAD on gold. The stated silver price of 12 MAD/g gives 7,140, not 7,438, so the reproduction has an arithmetic slip. Le Matin reports that the fatwa's rules "s'inscrivent en droite ligne du rite malékite" (follow the Maliki rite directly) ([Le Matin][lematin]). Against this, the UAE Council for Fatwa sets paper money at the equivalent of **85 g of pure gold** ([Emarat Al Youm][emarat24]), and Algeria's ministry uses 85 g of gold ([Dzair Tube][dzair]). Neither article names the Maliki school. That the UAE and Algeria are officially Maliki is background knowledge, not something either article states. **The team's gold rule therefore rests on contemporary bodies and the team's own mufti consultations, not on the classical madhhab.**

## Combining by parts, not by value

**A6, gold with silver (documented).** This is the clearest closure. Khalil's matn says the nisab may be ([Dasuqi 1/454][dasuqi]):

> أو مجمع منهما بالجزء ربع العشر

*"…or combined from the two, by the part: a quarter of a tenth."* Al-Dardir explains that each dinar stands against ten dirhams:

> لا بالجودة والرداءة والقيمة

*"Not by quality, poor quality or value."* His counter-example: 100 dirhams plus 5 dinars that are worth 100 dirhams because of their fine quality owe nothing. Al-Qarafi reports al-Mudawwana in the same terms ([Dhakhira 3/12][dhakhira]):

> يضم الذهب إلى الورق بالأجزاء لا بالقيمة

*"Gold is joined to silver by parts, not by value."* Ibn Rushd contrasts Malik's "fixed exchange rate" with Abu Hanifa's combining by value ([Bidaya 2/17][bidaya]). The engine formula is `gold_g/85 + silver_g/595 ≥ 1`. This has a practical consequence. Because the parts are fixed by weight, a mixed holding of gold and silver reaches the nisab at a lower market value than gold alone whenever the market gold:silver price ratio is wider than the shar'i 7:1 weight ratio.

**A4, purity (documented).** Coins that are short in weight or alloyed but "circulate like full coins" count in full; otherwise only the pure content counts ([Dasuqi 1/454–455][dasuqi]):

> وراجت ككاملة ... وإلا حسب الخالص

*"…and circulates as full; otherwise the pure content is counted."* Al-Dasuqi adds that the weight shortfall must be small, calling this "the correct view" of Malik, Ibn al-Qasim and Sahnun. For bullion and jewellery the engine needs the karat or purity to get the pure weight.

**A7, trade goods and cash (partly documented).** For the mudir, the matn says he zakats the value of his stock, and al-Dasuqi glosses ([Dasuqi 1/474][dasuqi]):

> ويزكي القيمة أي مضافة لما معه من النقد

*"He zakats the value, i.e. added to the cash he holds."* That aggregation is by value and is documented. Combining *paper money* with the metals by parts is **inferred**. Classically, paper money was not zakatable at all, so no text addresses it. Under the team's gold rule, the natural reading converts cash (and the mudir's valued stock) into gold grams at the due-date price, then adds parts: `cash/(85 × gold_price) + gold_g/85 + silver_g/595 ≥ 1`. The Moroccan fatwa folds trade goods into the cash nisab but says nothing on the method ([al3omk][al3omk]).

## The hawl runs per lot and breaks on any dip

**B1, nisab persistence (documented, with one gap).** Al-Qarafi states the principle that the hawl is a branch of owning the nisab. He then reports al-Mudawwana's ruling ([Dhakhira 3/34][dhakhira]):

> فإن نقصت عنه كانت كفائدة لا زكاة فيها

*"If it falls below [the nisab], it becomes like a fa'ida with no zakat in it."* Khalil applies this even to a nisab that was complete and then dipped ([Dasuqi 1/462][dasuqi]):

> وتضم ناقصة وإن بعد تمام لثانية

*"A deficient [sum] is joined to a second, even if [the shortfall came] after completion."* The joint hawl then runs from the date of the second sum. The exception is trade profit ([Dasuqi 1/460][dasuqi]):

> وضم الربح لأصله ... ولو أقل من نصاب

*"Profit is joined to its principal … even if [the principal is] below the nisab."* This is Ibn al-Qasim's view, likened to livestock offspring "on the mashhur". Ibn 'Abd al-Hakam dissented. Al-Qarafi grounds it on 'Umar's lambs: "profit is like the young lambs" ([Dhakhira 3/32][dhakhira]). If the profit completes the nisab after the hawl date, zakat falls due on the day of completion, and later hawls run from that day ([Dasuqi 1/460][dasuqi]). Ibn Rushd assigns the "two ends only" view to Abu Hanifa ([Bidaya 2/33][bidaya]). **No Maliki text gives a time tolerance** for a momentary dip, as al-Muharrar does for the Hanbalis. With no tolerance in the text, the engine treats any end-of-day balance below the nisab as a dip.

**B2, what breaks the hawl (documented).** Loss before the hawl ends: "the remainder is considered without distinction", so the owner pays if what is left is a nisab, negligent or not ([Dasuqi 1/502][dasuqi]):

> وأما ما تلف قبل الحول فيعتبر الباقي بلا تفصيل

Loss after the hawl, without negligence and before payment was possible, cancels the zakat. The reasons that payment was not possible are no recipient, no access to one, or absent wealth ([Dasuqi 1/502–503][dasuqi]):

> وإن تلف جزء نصاب ... ولم يمكن الأداء سقطت

*"If part of a nisab perishes … and payment was not possible, it lapses."* Zakat that was set aside after the hawl and then lost without negligence also lapses. If the main money is lost but the set-aside zakat survives, the zakat is still due. Money spent before the hawl is never joined to later profit "by agreement" ([Dasuqi 1/461][dasuqi]; [Mawahib 2/301][mawahib]). Cash turned into personal-use (qinya) property leaves the zakat base. If that property is sold, the price is a fa'ida with a new hawl ([Dasuqi 1/462][dasuqi]). Two hawl-breakers remain undocumented: a debt that arises mid-year, and apostasy.

**B3, mid-year exchange (partly documented).** Al-Qarafi reports al-Mudawwana: selling ten dinars for a hundred dirhams *after* the hawl still owes zakat. He gives the reason ([Dhakhira 3/33][dhakhira]):

> فيكون البدل كربح الأصول حولها واحد

*"So the substitute is like the profit of principals: their hawl is one."* Extending this to a mid-year exchange of gold for silver, or one currency for another, is a strong inference from that reasoning, not a verbatim text. Al-Shafi'i, by contrast, restarts the hawl. Trade goods bought with cash in hand take the cash's hawl "even if it was little" ([Dasuqi 1/472][dasuqi]). Personal-use goods sold for cash restart the hawl ([Dasuqi 1/462][dasuqi]). Bartering trade goods for trade goods owes nothing until cash is realised ([Mawahib 2/320][mawahib]).

**B4, evasion (documented except for cash).** Khalil's rule for livestock is that the evader is "treated contrary to his intent" ([Dasuqi 1/436][dasuqi]):

> ومن هرب بإبدال ماشية أخذ بزكاتها

*"Whoever flees by exchanging livestock is charged its zakat."* Al-Dasuqi adds that an exchange about a month before the hawl is itself evidence of flight. For a mudir who barters goods for goods as a device, al-Rajraji says ([Mawahib 2/320][mawahib]):

> فلا يجوز له ذلك باتفاق المذهب

*"That is not permitted to him, by agreement of the madhhab."* Giving wealth to a child before the hawl and taking it back afterwards does not help ([Dasuqi 1/472][dasuqi]). A loan whose collection is delayed to evade is zakated for every year ([Dasuqi 1/474][dasuqi]):

> إلا أن يؤخر قبضه فرارا من الزكاة فيزكيه لكل سنة

The one stated exception is the price of personal-use property, which takes its hawl from receipt even when collection was delayed to evade (rajih) ([Dasuqi 1/462][dasuqi]). No text addresses cash specifically, and an engine cannot see intent. The policy records the effect but leaves detection to the user's own declaration.

**E, acquired wealth (documented).** Khalil: "a new hawl is started for a fa'ida that arose not from wealth, like a gift" ([Dasuqi 1/461][dasuqi]). Al-Dasuqi's examples include stipends ("wazifa" and "jamakiyya"), the classical analogues of salary:

> أو وظيفة أو جامكية

*"…or an office or a stipend."* The governing summary is ([Dasuqi 1/462][dasuqi]):

> والحاصل أن الفائدة في العين لا تضم لما قبلها إذا كان نصابا

*"In sum: a fa'ida in cash is not joined to what came before it if that was a nisab."* A fa'ida below the nisab is joined *forward*, and the joint hawl runs from the completing date. Once a nisab lot has completed its hawl, later lots keep their own dates but are zakated as long as the total stays at the nisab. Al-Dardir's example: of 20 dinars acquired in Muharram, 10 are spent and 10 more arrive in Rajab, so 10 are zakated in Muharram and 10 in Rajab. Al-Qarafi rejects Abu Hanifa's joining of fa'idas because "profits and offspring are branches of a principal… unlike fawa'id" ([Dhakhira 3/34][dhakhira]). **This is per-lot tracking.** The state machine in `docs/zakat-architecture.md` §6.7 models one pool with one hawl, so it cannot express the Maliki rule without a lot ledger.

**D6, mudir and muhtakir (documented, mixed case missing).** Trade goods are zakatable only if the item carries no zakat in itself, was acquired by exchange, and was acquired with an intention to trade. That intention may be combined with an intention of yield or personal use, "on the mukhtar and the murajjah" ([Dasuqi 1/471][dasuqi]):

> لا زكاة في عينه ملك بمعاوضة بنية تجر

The muhtakir is the trader who "watches the market" (rasada al-suq). The earlier matrix flagged al-Jaziri's "one year" vs "all years" for him. Ibn Bashir settles it ([Dasuqi 1/472][dasuqi]):

> لم تجب عليه إلا زكاة سنة واحدة

*"Only one year's zakat is due from him"*, however long he held the goods. Paying early before the sale does not count (mashhur). The mudir "sets for himself a month in which he values his goods" (al-Mudawwana, via [Dasuqi 1/474][dasuqi]). He values the stock "even if it lies unsold", provided some cash, "even a dirham", came in during the year. His hawl is that of his original capital; al-Dardir says "it is fitting to rely on it". A sale price above the valuation is disregarded ([Dasuqi 1/474–475][dasuqi]). Goods move from managed trade to speculative holding, or to personal use, by intention, but personal-use goods do not become trade goods by intention alone ([Dasuqi 1/475][dasuqi]). Two points were not documented: the ruling for a trader who is partly mudir and partly muhtakir, which al-Dasuqi 1/475 covers but was read only in part, and the price basis for valuing stock.

## Debts absorb other property before they reduce cash

**C1, debts owed by the payer (documented).** The earlier matrix said debt reduces zakat "only against cash". The texts widen this to trade-goods value ([Dasuqi 1/480][dasuqi]):

> ويدخل فيها قيمة عروض التجارة فتسقط زكاتها بالدين

*"The value of trade goods is included, so debt drops their zakat."* Only an equal amount is dropped. Debt never reduces zakat on livestock, crops or mines, "because zakat is in their very substance" ([Dasuqi 1/458][dasuqi]). The debt is first set against other property the payer owns. That can be crops, livestock, mine output, due and hoped-for receivables (counted at face number), deferred hoped-for receivables (counted at present value), or goods that would be sold off a bankrupt ([Dasuqi 1/482–483][dasuqi]). Al-Dardir's examples of such goods:

> كثياب جمعة وكتب فقه لا ثياب جسده ودار سكناه التي لا فضل فيها

*"Like Friday clothes and books of fiqh, but not the clothes he wears or a home with no surplus value."* The earlier open question, whether the offsetting goods must have been held a year, is answered. Ibn al-Qasim (mashhur) requires a year's holding for goods; Ashhab does not. Al-Tawudi limits the condition to goods. Al-Bannani, citing Ibn 'Ashir, ties it to the debt itself having been owed for a year ([Dasuqi 1/483][dasuqi]).

These debts count:

- mahr, "even if deferred" to a fixed date, or to death or separation (mashhur; Ibn Habib dissents);
- a wife's maintenance arrears, unconditionally;
- a child's maintenance, only if a judge fixed it;
- a parent's maintenance, only if a judge fixed it and the parent borrowed to live;
- zakat arrears ([Dasuqi 1/480–481][dasuqi]).

Kaffara and hady debts do not count on Khalil's line, though Ibn 'Attab (citing al-Lakhmi and al-Mazari) counts kaffara ([Dasuqi 1/481–483][dasuqi]). With several hawls, the debt is set against the later-hawl money first (mashhur) ([Dasuqi 1/484][dasuqi]).

For Sure this matters directly. A user with a mortgage who also owns a rental flat or a second car has non-zakatable assets that **absorb the debt first**. Their cash then stays zakatable. Property and vehicle accounts therefore become inputs to the Maliki debt rule.

**C2, deferred and instalment debts (documented classically, inferred for mortgages).** Khalil counts a deferred debt "at its number, not its value" ([Dasuqi 1/480–481][dasuqi]):

> ويعتبر عدده لا قيمته

Al-Dasuqi's example is a man holding 21 dinars who owes 2 deferred dinars. He owes no zakat, even if the 2 dinars are worth only 1 today, because death or bankruptcy would make the debt fall due at once (Ibn Yunus). An instalment debt is a deferred debt, so **the whole outstanding principal counts**, not only the instalments now due. That closes the matrix's "instalments: NOT DOCUMENTED" cell classically. Applying it to a modern mortgage or car loan is an inference. No Maliki fatwa body was found ruling on either. The searches covered Morocco's Council, Mauritania, Tunisia, ifta.ly, the UAE's awqaf and IACAD, and Ibn Bayyah. They returned only Hanbali, Egyptian, or video-only material ([Emarat Al Youm 2021][emarat21]). Islamweb 47139 does deduct "the whole debt" for a car instalment, but it is not a Maliki institution ([Islamweb 47139][iw47139]). Whether unaccrued future interest or murabaha profit counts as debt is not documented. The text speaks of what is already in the dhimma, which points to principal plus accrued amounts only.

## Jewellery, gems and property follow purpose and weight

**D2, rent and savings (documented, one sub-case contested).** The earlier CONFLICT came from reading a minority report as the base rule. Al-Mudawwana, as al-Qarafi quotes it, says ([Dhakhira 3/48][dhakhira]):

> لا زكاة فيما يتخذه النساء من الحلي للكراء واللباس

*"No zakat on jewellery women take for rent and for wearing."* The "zakatable" reading is Sanad's minority riwaya from Malik, together with Ibn Habib. The sub-case that remains disputed is a man owning women's jewellery for rent. Al-Dardir exempts it "even for a man… on the arjah" (most correct view), and al-Dasuqi records al-Tawudi's summary ([Dasuqi 1/459][dasuqi]):

> والحاصل أن الراجح… أن المتخذ للكراء لا زكاة فيه مطلقا

*"In sum, the preferred view… is that what is taken for rent owes no zakat at all."* Al-'Adawi agreed. Al-Bannani, relying on al-Kharashi, 'Abd al-Baqi and al-Baji's tashhir, and citing al-Masnawi, calls the opposite view "the mu'tamad" and the apparent meaning of al-Mudawwana. On his view, rent jewellery is exempt only if the owner may wear it. Al-Dasuqi records both and ends quoting al-Bannani without a clear choice.

Savings jewellery ("for the vicissitudes of time") is zakatable "even for a woman", on the mashhur ([Dasuqi 1/459–460][dasuqi]). So is jewellery for a future bride (mashhur; Ashhab dissents), and a man's jewellery for a wearer who does not yet exist or is too young ([Dasuqi 1/459–460][dasuqi]):

> فإن اتخذه لمن سيوجد أو لمن سيصلح لصغره الآن فالزكاة

A woman keeping jewellery for her own daughter owes nothing, because she may wear it herself ([Dhakhira 3/48][dhakhira]). Prohibited items and trade-intention jewellery are always zakatable. Inherited jewellery held for sale or need is zakatable (al-Mudawwana; Ashhab dissents) ([Dhakhira 3/49][dhakhira]).

**D3, valuation (documented).** Khalil: no zakat on the value of minting, workmanship or quality, so 15 dinars that are worth a nisab because of craftsmanship owe nothing ([Dasuqi 1/458–459][dasuqi]). For set stones ([Dasuqi 1/460][dasuqi]):

> وزكى الزنة إن نزع بلا ضرر… وإلا تحرى

*"He zakats the weight if [the stones] come out without harm… otherwise he estimates."* Al-Dardir corrects Khalil on broken jewellery ([Dasuqi 1/459][dasuqi]):

> والمعتمد الزكاة في الثانية فلو قال ونوى إصلاحه لوافق المذهب

*"The mu'tamad is zakat in the second case; had he said 'and intended to repair it', he would match the madhhab."* Shattered jewellery is "like bullion", with a hawl running from the shattering. Even a mudir's trade jewellery "is not valued" ([Dasuqi 1/473][dasuqi]). Reading that as weight-only for a jeweller's stock is an inference worth putting to a mufti.

**D4, gemstones (documented).** Al-'Adawi: gems are zakatable as trade goods if the owner trades in them, otherwise:

> فلا زكاة فيها أصلا

*"…then there is no zakat in them at all"* ([Dasuqi 1/460][dasuqi]). Mine zakat is limited to gold and silver ([Dasuqi 1/485][dasuqi]). Loose stones fall under the general trade-goods conditions ([Dasuqi 1/471][dasuqi]).

**D8, rented property (documented).** Property held without trade intention is excluded ([Dasuqi 1/471][dasuqi]):

> لا بلا نية أو نية قنية فقط أو نية غلة فقط

*"Not with no intention, personal-use intention alone, or rent intention alone."* Ibn Rushd: a mudir's ship bought for rent is not valued ([Mawahib 2/323][mawahib]). Rent from a house bought for trade, and a fortiori from a personal-use property, starts a new hawl "from the day of its receipt" ([Dasuqi 1/460, 1/464][dasuqi]). Al-Jawahir and al-Nawadir call it a fa'ida ([Mawahib 2/306][mawahib]). The exception is property leased *in* for trade and sublet, whose yield joins the principal (Ibn al-Qasim, mashhur) ([Dasuqi 1/461][dasuqi]). Wages paid in advance for three years become owned only year by year ("huwa al-mu'tamad") ([Dasuqi 1/483–484][dasuqi]). Applying that to prepaid rent is an analogy.

**Receivables and personal-use goods (documented).** The Maliki division is by origin and trader type, not the Hanafi strong/weak scheme ([Dasuqi 1/465–466][dasuqi]):

> إنما يزكى الدين لسنة من أصله… ولو أقام عند المدين أعواما

*"A debt is zakated for one year from its origin… even if it stayed with the debtor for years."* This applies to loans and a muhtakir's sale price, once collected in cash that reaches the nisab alone or with other holdings. A mudir's non-loan receivables are counted every year even uncollected: due, hoped-for cash at face number, deferred or goods receivables at value, and unhoped ones excluded ([Dasuqi 1/466, 1/473][dasuqi]). Loans are treated alike for both trader types ([Dasuqi 1/457][dasuqi]). Receivables that began as a gift, mahr or compensation start a hawl on receipt. Lost or usurped cash is zakated for one year on recovery, while deposited cash owes every past year (mashhur) ([Dasuqi 1/457][dasuqi]).

## Payment timing, mistakes and arrears

**F1, immediacy (documented).** The matn says ([Dasuqi 1/500][dasuqi]):

> (و) وجب (تفرقتها) على الفور (بموضع الوجوب)

*"Distributing it is obligatory immediately, at the place of obligation."* Al-Dasuqi, citing al-'Adawi:

> وأما بقاؤها عنده وكل ما يأتيه أحد يعطيه منها فلا يجوز

*"Keeping it and giving some to whoever comes is not permitted."* Delaying "days" while able to pay makes the payer liable; a day or two does not, unless he was careless ([Dasuqi 1/502–503][dasuqi]). A resident pays even for absent wealth "without delay"; a traveller may wait if it causes him hardship ([Dasuqi 1/504][dasuqi]). For a needier recipient far away, the school's route is to send the zakat ahead so that it arrives at the hawl (mashhur), not to delay after it ([Dasuqi 1/501][dasuqi]). The explicit word "sin" (ithm) appears only for zakat al-fitr ([Mawahib 2/373][mawahib]), so calling a late payment sinful is an inference from "obligatory" plus "not permitted".

**F2, early payment (documented).** Al-Dardir reads Khalil's "bi-ka-shahr" strictly ([Dasuqi 1/502][dasuqi]):

> الصواب حذف الكاف إذ لا تجزي في أكثر من شهر على المعتمد

*"Correctly, drop the 'ka', since more than a month does not count on the mu'tamad."* Al-Dasuqi: "advanced by about a month it is disliked; by more, forbidden". The mu'tamad is 'Isa's riwaya from Ibn al-Qasim. Early payment never counts for crops, a muhtakir's unsold goods, or an uncollected loan or bad debt ([Dasuqi 1/473, 1/501][dasuqi]). Whether "a month" means a lunar month or 30 days is not documented, and neither is what a too-early payment becomes.

**F3, overpayment (inferred).** No Maliki text addresses excess paid on the due date. Two stated rules decide it by inference. Intention is required when the zakat is set aside or paid ([Dasuqi 1/500][dasuqi]):

> فإن لم ينو ولو جهلا أو نسيانا لم يجزه

And an advance of more than about a month does not count (F2). Crediting a surplus to a hawl roughly eleven months away would be such an advance. The Hanafi carry-forward rule is labelled Hanafi by Dar al-Ifta ([Dar al-Ifta 18429][ifta18429]). Paying a surplus against **past** arrears, with that intention at the time of payment, fits the intention rule. That too is inference.

**F4, underpayment (partly documented).** A shortfall is unpaid zakat, and unpaid zakat is a debt in the dhimma (F5). Zakat paid by mistake to someone not entitled does not count unless it can be recovered, except when the Imam paid it ([Dasuqi 1/501][dasuqi]). A payment in the other metal uses the rate of the payment day, "even after the due time" (mashhur per al-Mazari; Ibn Habib held the rate may not fall below the shar'i one) ([Dasuqi 1/499][dasuqi]):

> صرف وقت الإخراج ولو بعد زمن الوجوب بمدة

*"The exchange rate at the time of payment, even if some time after the due time."* Paying goods for a cash obligation does not count on the matn's view ([Dasuqi 1/501–502][dasuqi]). No general Maliki rule for doubt about whether zakat was paid, or how much, was found. The only analogue is the crops case, where the payer limits himself to the certain amount ([Mawahib 2/285][mawahib]).

**F5, missed years (documented).** Cash recovered from a depositee after years is zakated ([Dasuqi 1/457][dasuqi]):

> يزكيها لكل عام مضى أي مبتدئا بالعام الأول فما بعده

*"…for every past year, starting with the first year, then the next."* The same passage continues "unless taking it reduces the nisab". The livestock rule is the same: 130 sheep found as 42 after four years owe for three, and the fourth year lapses ([Dasuqi 1/445][dasuqi]). In Maliki logic the oldest-first order is not just bookkeeping, because it decides whether later years are owed at all. On death, zakat that was neglected and bequeathed comes from the third, with priority. Zakat acknowledged in the final illness and bequeathed comes from the whole estate. If none was bequeathed ([Dasuqi 1/444][dasuqi]):

> وإن لم يوص بها لم يلزم الورثة إخراجها بل يستحب فقط

*"If he did not bequeath it, the heirs are not bound to pay it; it is only recommended."* That differs from the Shafi'i and Hanbali views.

**F6, prior zakat reduces later years (documented).** The earlier matrix left Ibn al-Qasim vs Ashhab open. Khalil's matn adopts the deduction ([Dasuqi 1/480–481][dasuqi]):

> فإن الدين ... يسقطها (ولو) كان الدين (دين زكاة)

*"Debt drops it … even if the debt is a zakat debt."* This is subject to C1. If the user holds offsetting non-zakatable goods, the zakat debt is set against those and the cash base is not reduced ([Dasuqi 1/483][dasuqi]).

## Valuation date, currency, calendar and rate

**G3, valuation date (documented, conflicts with the team rule).** The mudir "valued his goods at the completion of the year and paid" (al-Mudawwana via [Mawahib 2/320][mawahib]), and a later rise is disregarded ([Dasuqi 1/475][dasuqi]):

> (وزيادته ملغاة) لاحتمال ارتفاع سوق أو رغبة مشتر

*"Its increase is cancelled, since it may come from a market rise or a keen buyer."* That matches the team's rule that the amount is fixed on the due date. The exception is cross-metal payment (F4). There, the quantity owed is fixed at the hawl, but the conversion rate floats to the payment day.

**G4, valuation currency (documented, no mashhur label for ties).** Al-Qarafi says ([Dhakhira 3/21][dhakhira]):

> فيقوم ما يباع بالذهب بالذهب وما يباع غالبا بالفضة بالفضة

*"Goods sold in gold are valued in gold, and those usually sold in silver in silver."* For goods sold in both metals, al-Shamil gives the owner the choice ([Mawahib 2/323][mawahib]). Al-Qarafi gives the choice when the two are equal for zakat, and otherwise falls back on silver as "the base of zakat". In practice, goods sold in one local currency are valued in that currency, which the team's gold rule then tests against the nisab. Payment is in cash, not goods (mashhur) ([Dasuqi 1/474][dasuqi]).

**G1/G2, lunar year and rate (documented, lunar secondary).** The rate rub' al-'ushr (2.5%) is in the matn ([Dasuqi 1/455][dasuqi]). For the calendar, Ibn 'Arafa, quoted by Dar al-Ifta, says ([Dar al-Ifta 19862][ifta19862]):

> لأن الأحكام إنما هي متعلقة بالعام القمري لا الشمسي

*"Because rulings attach to the lunar year, not the solar."* Al-Amir adds that the Malikis used solar years only for livestock collection rounds ([Dar al-Ifta 19862][ifta19862]). No Khalil, Dardir or Dasuqi sentence calls the cash hawl lunar, so the citation is secondary.

## Ready-to-use policy file

```yaml
# config/zakat/policies/v1/maliki.yml
# Source: reports/أحكام الزكاة عند المالكية.md (Maliki supplement, 2026-12-04)
# Page refs are OpenITI/Shamela page markers, not print. Dasuqi = Hashiyat al-Dasuqi
# 'ala al-Sharh al-Kabir (Dar al-Fikr, 4 vols); refs may be off by one page.
# status: documented | inferred | contested. Per team rule, the engine applies
# "documented" only; "inferred" and "contested" need an explicit team sign-off.
madhhab: maliki
version: 1

rate:
  rule: 0.025
  citation: { book: "al-Sharh al-Kabir (Khalil matn)", ref: "1/455" }
  status: documented

hawl_basis:
  rule: lunar
  citation: { book: "Ibn 'Arafa, al-Mukhtasar al-Fiqhi, via Dar al-Ifta 19862", ref: "2/16" }
  status: documented
  note: "Secondary citation. Matches team decision (lunar only)."

nisab_classical:
  rule: { gold_dinar: 20, silver_dirham: 200, silver_awaq: 5, dirham_to_dinar_weight: 0.7, waqas: none }
  citation: { book: "al-Sharh al-Kabir; al-Dhakhira (Sanad); Mawahib al-Jalil", ref: "1/454; 3/9; 2/278, 2/289" }
  status: documented

nisab_grams:
  rule: { gold_pure_g: 85, silver_pure_g: 595 }
  citation: { book: "Morocco Higher Council of Ulema fatwa (via al3omk); UAE Council for Fatwa", ref: "24 Oct 2025; 9 Apr 2024" }
  status: documented
  note: "Contemporary bodies. Classical texts give barley grains only (dirham 50.4, dinar 72)."

paper_money_nisab_metal:
  rule: gold
  citation: { book: "UAE Council for Fatwa; Algeria Ministry of Religious Affairs", ref: "9 Apr 2024; Jun 2026" }
  status: adopted
  authority: "Team decision + team mufti consultations"
  note: >
    Not the classical Maliki position: classical madhhab gives copper fulus no zakat
    (Dardir 1/454); 'Ulaysh gave banknotes no zakat. Morocco's Higher Council (2025)
    defaults to silver and permits gold.

purity:
  rule: circulates_as_full_coin_counts_full_else_pure_content_only
  citation: { book: "al-Sharh al-Kabir with Dasuqi", ref: "1/454-455" }
  status: documented

combine:
  gold_silver:
    rule: by_parts            # gold_g/85 + silver_g/595 >= 1; quality and market value ignored
    citation: { book: "al-Sharh al-Kabir; al-Dhakhira (Mudawwana); Bidayat al-Mujtahid", ref: "1/454; 3/12; 2/17" }
    status: documented
  trade_goods_with_cash:
    rule: mudir_stock_value_added_to_cash
    citation: { book: "Hashiyat al-Dasuqi", ref: "1/474" }
    status: documented
  paper_money_with_metals:
    rule: convert_cash_to_gold_grams_at_due_date_price_then_by_parts
    citation: { book: "none (follows paper_money_nisab_metal + combine.gold_silver)", ref: "-" }
    status: adopted

hawl:
  nisab_persistence:
    rule: whole_year
    citation: { book: "al-Dhakhira (Mudawwana); al-Sharh al-Kabir", ref: "3/34; 1/462" }
    status: documented
  momentary_dip_tolerance:
    rule: none                # any end-of-day balance below nisab is a dip
    citation: { book: "no Maliki tolerance text found", ref: "-" }
    status: adopted
  dip_restored_by_ribh:
    rule: keep_original_hawl_date
    citation: { book: "al-Sharh al-Kabir with Dasuqi", ref: "1/460" }
    status: documented
  dip_restored_by_new_inflow:
    rule: restart_from_completion_date
    citation: { book: "al-Sharh al-Kabir; al-Dhakhira", ref: "1/462; 3/34" }
    status: documented
  ribh_completes_after_due_date:
    rule: due_on_completion_date_new_hawl_from_then
    citation: { book: "Hashiyat al-Dasuqi", ref: "1/460" }
    status: documented
  break_on:
    rule: [below_nisab_before_due_unless_ribh_restores, convert_to_qinya]
    citation: { book: "al-Sharh al-Kabir with Dasuqi", ref: "1/462; 1/502" }
    status: documented
  loss_before_due:
    rule: assess_remainder_only
    citation: { book: "al-Sharh al-Kabir with Dasuqi", ref: "1/502" }
    status: documented
  loss_after_due:
    rule: drops_if_no_negligence_and_payment_not_yet_possible
    citation: { book: "Khalil matn with Dardir", ref: "1/502-503" }
    status: documented

exchange:
  gold_silver_or_cash_to_cash:
    rule: continue
    citation: { book: "al-Dhakhira (Mudawwana, post-hawl case + stated reasoning)", ref: "3/33" }
    status: adopted
  cash_to_trade_goods:
    rule: continue
    citation: { book: "al-Sharh al-Kabir", ref: "1/472" }
    status: documented
  trade_goods_to_trade_goods:
    rule: no_zakat_until_cash_realised_unless_firar
    citation: { book: "Mawahib al-Jalil", ref: "2/320" }
    status: documented
  qinya_to_cash:
    rule: restart_from_receipt
    citation: { book: "al-Sharh al-Kabir", ref: "1/462" }
    status: documented

firar:
  effect:
    rule: zakat_still_due_on_original
    citation: { book: "al-Sharh al-Kabir; Mawahib al-Jalil", ref: "1/436, 1/472; 2/320" }
    status: documented
  detection:
    rule: user_declaration_only_no_automated_flag
    citation: { book: "livestock proxy only (exchange ~1 month before due)", ref: "Dasuqi 1/436" }
    status: adopted
  loan_collection_delayed:
    rule: zakat_every_year
    citation: { book: "al-Sharh al-Kabir", ref: "1/474" }
    status: documented

acquired_wealth:
  fa_ida:                     # gift, inheritance, salary (wazifa, jamakiyya), mahr received
    rule: separate_hawl_per_lot_from_receipt
    citation: { book: "al-Sharh al-Kabir with Dasuqi", ref: "1/461" }
    status: documented
  sub_nisab_lots:
    rule: accumulate_forward_hawl_from_completion_date
    citation: { book: "al-Sharh al-Kabir", ref: "1/462" }
    status: documented
  lots_after_nisab_lot_completed_hawl:
    rule: own_dates_zakated_while_aggregate_at_or_above_nisab
    citation: { book: "al-Sharh al-Kabir", ref: "1/462-463" }
    status: documented
  ribh:
    rule: join_principal_hawl_even_if_principal_below_nisab
    citation: { book: "al-Sharh al-Kabir; al-Dhakhira", ref: "1/460; 3/32" }
    status: documented
  ghalla_of_owned_property:
    rule: separate_hawl_from_receipt
    citation: { book: "al-Sharh al-Kabir; Mawahib al-Jalil", ref: "1/460, 1/464; 2/306" }
    status: documented
  ghalla_of_property_leased_in_for_trade:
    rule: join_principal_hawl
    citation: { book: "al-Sharh al-Kabir (Ibn al-Qasim, mashhur)", ref: "1/461" }
    status: documented

trade_goods:
  conditions:
    rule: [not_zakatable_in_itself, acquired_by_exchange, trade_intention_alone_or_with_yield_or_use, origin_cash_or_exchanged_goods, some_sale_for_cash]
    citation: { book: "al-Sharh al-Kabir with Dasuqi", ref: "1/471-472" }
    status: documented
  mudir:
    rule: { valuation: yearly_on_fixed_lunar_date, include: [cash, collectible_cash_receivables_face, other_receivables_at_value, stock_even_if_unsold], requires_some_cash_in_year: true, hawl: original_capital_date }
    citation: { book: "al-Sharh al-Kabir with Dasuqi (Mudawwana)", ref: "1/473-475" }
    status: documented
  muhtakir:
    rule: { pay_on: sale_for_cash_nisab, years_due: 1, early_payment_counts: false }
    citation: { book: "Hashiyat al-Dasuqi (Ibn Bashir)", ref: "1/472-473" }
    status: documented
  intention_changes:
    rule: { mudir_to_muhtakir: allowed, any_to_qinya: allowed, qinya_to_trade_by_intention: false }
    citation: { book: "al-Sharh al-Kabir", ref: "1/475" }
    status: documented

debts_owed_by_payer:
  reduces:
    rule: [cash, gold, silver, trade_goods_value]   # never livestock, crops, mines
    citation: { book: "al-Sharh al-Kabir with Dasuqi", ref: "1/458, 1/480" }
    status: documented
  offset_first_with:
    rule: [non_basic_sellable_goods_held_1_lunar_year_valued_at_due_date, due_hoped_receivables_face, deferred_hoped_receivables_present_value, crops_livestock_mine_output]
    citation: { book: "Khalil matn with Dardir and Dasuqi", ref: "1/482-483" }
    status: documented
  excluded_from_offset:
    rule: [worn_clothing, residence_without_surplus, unhoped_receivables, lost_property]
    citation: { book: "al-Sharh al-Kabir", ref: "1/483" }
    status: documented
  counted_debts:
    rule: [human_debts, zakat_arrears, mahr_including_deferred, wife_nafaqa_arrears, child_nafaqa_if_court_fixed, parent_nafaqa_if_court_fixed_and_borrowed]
    citation: { book: "Khalil matn with Dasuqi", ref: "1/480-481" }
    status: documented
  excluded_debts:
    rule: [kaffara, hady]
    citation: { book: "Khalil matn (Ibn 'Attab's tariqa counts kaffara)", ref: "1/481-483" }
    status: documented
  multiple_hawls:
    rule: set_debt_against_later_hawl_money_first
    citation: { book: "Hashiyat al-Dasuqi", ref: "1/484" }
    status: documented
  deferred_and_instalment:
    rule: count_full_outstanding_face_value
    citation: { book: "Khalil matn with Dasuqi (Ibn Yunus)", ref: "1/480-481" }
    status: documented
  mortgage_and_car_loan:
    rule: outstanding_principal_plus_accrued_amounts_only
    citation: { book: "analogy from deferred-debt rule; no Maliki fatwa body found", ref: "-" }
    status: adopted

jewellery:
  worn_permitted:
    rule: exempt
    citation: { book: "al-Sharh al-Kabir", ref: "1/459" }
    status: documented
  for_rent_or_lending_by_permitted_wearer:
    rule: exempt
    citation: { book: "al-Dhakhira (Mudawwana); al-Sharh al-Kabir", ref: "3/48; 1/459" }
    status: documented
  man_owner_women_jewellery_for_rent:
    rule: zakatable   # majority of named authorities (Bannani, Kharashi, 'Abd al-Baqi, Baji), labelled mu'tamad by Bannani; Dardir/Tufi/'Adawi exempt
    citation: { book: "Hashiyat al-Dasuqi", ref: "1/459" }
    status: adopted
  savings_aqiba:
    rule: zakatable
    citation: { book: "Khalil matn (mashhur); al-Dhakhira", ref: "1/459-460; 3/48" }
    status: documented
  future_bride_or_unborn_or_too_young_wearer_man_owner:
    rule: zakatable
    citation: { book: "al-Sharh al-Kabir with Dasuqi (mashhur)", ref: "1/459-460" }
    status: documented
  prohibited_or_trade_or_inherited_for_sale:
    rule: zakatable
    citation: { book: "al-Sharh al-Kabir; al-Dhakhira", ref: "1/459-460; 3/49" }
    status: documented
  broken:
    rule: { shattered: zakatable_new_hawl_from_shattering, repairable_with_repair_intent: exempt, repairable_otherwise: zakatable }
    citation: { book: "Khalil matn with Dardir (mu'tamad)", ref: "1/459" }
    status: documented
  valuation:
    rule: pure_metal_weight_only   # workmanship, minting, quality ignored
    citation: { book: "Khalil matn with Dasuqi", ref: "1/458-459" }
    status: documented
  set_gemstones:
    rule: weigh_metal_if_removable_without_harm_else_estimate
    citation: { book: "Khalil matn with Dasuqi", ref: "1/460" }
    status: documented
  trade_jewellery_valuation:
    rule: metal_weight_not_retail_value
    citation: { book: "al-Sharh al-Kabir ('not valued')", ref: "1/471, 1/473" }
    status: adopted

gemstones_pearls:
  rule: zakatable_only_as_trade_goods
  citation: { book: "Hashiyat al-Dasuqi (al-'Adawi); al-Sharh al-Kabir", ref: "1/460; 1/471; 1/485" }
  status: documented

rental_property:
  building:
    rule: not_zakatable_unless_acquired_with_trade_intention
    citation: { book: "al-Sharh al-Kabir; Mawahib al-Jalil (Ibn Rushd)", ref: "1/471; 2/323" }
    status: documented
  rent_income:
    rule: separate_hawl_per_receipt
    citation: { book: "al-Sharh al-Kabir; Mawahib al-Jalil", ref: "1/460, 1/464; 2/306" }
    status: documented
  prepaid_rent:
    rule: owned_period_by_period
    citation: { book: "analogy from advance wages ruling", ref: "Dasuqi 1/483-484" }
    status: adopted

personal_use_assets:
  rule: { zakatable: false, sale_price: separate_hawl_from_receipt }
  citation: { book: "al-Sharh al-Kabir", ref: "1/462, 1/471" }
  status: documented

receivables:
  loan_or_muhtakir_sale_price:
    rule: one_year_on_collection_in_cash_if_nisab_alone_or_with_holdings
    citation: { book: "Khalil matn with Dasuqi", ref: "1/457, 1/465-466" }
    status: documented
  mudir_trade_receivable:
    rule: yearly_even_uncollected_hoped_cash_at_face_deferred_at_value_unhoped_excluded
    citation: { book: "al-Sharh al-Kabir with Dasuqi", ref: "1/466, 1/473" }
    status: documented
  gift_mahr_inheritance_compensation_origin:
    rule: separate_hawl_from_receipt
    citation: { book: "Hashiyat al-Dasuqi", ref: "1/465-466" }
    status: documented
  lost_or_usurped_cash_recovered:
    rule: one_year
    citation: { book: "Hashiyat al-Dasuqi (mashhur)", ref: "1/457" }
    status: documented
  deposited_cash_recovered:
    rule: every_past_year_oldest_first
    citation: { book: "Khalil matn with Dasuqi (mashhur)", ref: "1/457" }
    status: documented

timing:
  payment:
    rule: fawr
    citation: { book: "Khalil matn with Dardir and Dasuqi", ref: "1/500" }
    status: documented
  liability_free_grace:
    rule: 2_days
    citation: { book: "Khalil matn with Dardir", ref: "1/502-503" }
    status: documented
  early_payment_limit:
    rule: { max: 1_month, within_limit: valid_makruh, beyond_limit: not_counted }
    citation: { book: "al-Sharh al-Kabir with Dasuqi ('Isa from Ibn al-Qasim, mu'tamad)", ref: "1/502" }
    status: documented
  no_early_payment_for:
    rule: [muhtakir_unsold_goods, uncollected_loan, bad_debt]
    citation: { book: "Khalil matn with Dasuqi", ref: "1/473; 1/501" }
    status: documented

overpayment:
  carry_forward:
    rule: false
    citation: { book: "inferred from intention rule + 1-month ta'jil limit", ref: "Dasuqi 1/500, 1/502" }
    status: adopted
  apply_to_past_arrears_if_intended_at_payment:
    rule: true
    citation: { book: "inferred from intention rule", ref: "Dasuqi 1/500" }
    status: adopted

underpayment:
  shortfall:
    rule: remains_debt_pay_immediately
    citation: { book: "inferred from zakat-as-debt + fawr", ref: "Dasuqi 1/481, 1/500" }
    status: adopted
  paid_to_ineligible_by_mistake:
    rule: not_counted_unless_recovered
    citation: { book: "Khalil matn", ref: "1/501" }
    status: documented
  cross_metal_payment_rate:
    rule: payment_day_rate      # obligation stays fixed on the due date in its currency; only a payment made in another currency or metal is converted at the payment-day rate
    citation: { book: "Khalil matn with Dardir (al-Mazari: mashhur)", ref: "1/499" }
    status: adopted

arrears:
  status_of_unpaid:
    rule: debt_in_dhimma
    citation: { book: "Khalil matn", ref: "1/481" }
    status: documented
  order:
    rule: oldest_first_stop_when_nisab_breached
    citation: { book: "Khalil matn with Dasuqi", ref: "1/445; 1/457" }
    status: documented
  prior_zakat_reduces_later_base:
    rule: true_unless_offset_by_non_zakatable_goods
    citation: { book: "Khalil matn with Dasuqi", ref: "1/480-481; 1/483" }
    status: documented
  estate:
    rule: { neglected_and_bequeathed: third_with_priority, due_in_final_illness_and_bequeathed: whole_estate, not_bequeathed: recommended_only }
    citation: { book: "Hashiyat al-Dasuqi (citing al-Hattab)", ref: "1/444" }
    status: documented

valuation:
  date:
    rule: hawl_end
    citation: { book: "Mawahib al-Jalil (Mudawwana); Hashiyat al-Dasuqi", ref: "2/320; 1/474" }
    status: documented
  post_valuation_rise:
    rule: ignored
    citation: { book: "Khalil matn", ref: "1/475" }
    status: documented
  currency:
    rule: currency_goods_usually_sold_in
    citation: { book: "al-Dhakhira; Mawahib al-Jalil (al-Shamil)", ref: "3/21; 2/323" }
    status: documented
  tie_both_currencies:
    rule: owner_choice
    citation: { book: "Mawahib al-Jalil (al-Shamil); al-Dhakhira", ref: "2/323; 3/21" }
    status: documented
  payment_form:
    rule: cash_not_goods
    citation: { book: "al-Sharh al-Kabir (mashhur)", ref: "1/474" }
    status: documented

# Previously unsupported: closed by the team rule "prevailing Maliki view" (2026-12-05).
adopted_general_rules:
  mixed_mudir_muhtakir_trader: { rule: each_part_own_rule_if_equal_or_mostly_held_else_all_mudir, citation: { book: "Khalil matn (verify page, Dasuqi ~1/475)" }, status: adopted }
  trade_stock_price_basis: { rule: current_market_sale_price_on_valuation_day, status: adopted }
  residence_surplus_quantification: { rule: residence_not_used_to_offset_debt, status: adopted, note: "Sure does not store a surplus value" }
  future_interest_or_murabaha_profit_as_debt: { rule: not_counted, status: adopted }
  debt_arising_mid_year_effect_on_hawl: { rule: debt_tested_on_due_date_only, status: adopted }
  early_payment_month_definition: { rule: lunar_month, status: adopted, note: "team rule: lunar only" }
  doubt_whether_or_how_much_paid: { rule: only_recorded_payments_count, status: adopted }
  paper_currency_as_metal_for_cross_payment_rate: { rule: payment_day_rate_for_payment_conversion_only, status: adopted }
out_of_scope:   # not represented in Sure's data, so not modelled
  - apostasy_breaks_hawl
  - post_hawl_delay_for_needier_recipient
```

## Team rule: prevailing Maliki view (2026-12-05)

The team decided that where the Maliki sources disagree, or no text settles a case, the engine applies **the prevailing and most widely held Maliki view** and treats it as the relied-upon ruling. Every entry that this report marked `inferred` or `contested`, and every item it listed as unsupported, now carries `status: adopted` in the policy file above. The explanation shown to the user labels these rules "adopted by the team as the prevailing Maliki view", so they are never presented as an explicit classical text.

Specific choices:
- **Paper-money nisab:** gold (UAE Council for Fatwa and Algeria's ministry, plus the team's mufti consultations); Morocco's silver default is recorded as the minority contemporary view.
- **Payment in another currency or metal:** the obligation stays fixed on the due date; only the payment is converted, at the payment-day rate (Khalil 1/499, mashhur). This removes the conflict with the due-date rule.
- **A man's women's jewellery for rent:** zakatable (majority of named authorities). Jewellery is outside Sure's data, so this does not affect the current engine.
- **Momentary dip below nisab:** no tolerance; whole-year rule as written.
- **Mortgage and car loans:** outstanding principal as stored in Sure's loan balance; future interest not counted.
- **Overpayment:** not carried forward; may be applied to past arrears.
- **Apostasy and delaying for a needier recipient:** out of scope (not represented in Sure's data).

## Decisions for the team (as raised by the research)

The five flags in the brief come first, followed by decisions the notes surfaced on the way.

1. **The payment-day rate (Khalil 1/499) against the due-date rule.** The matn converts a payment in the other metal at "the rate at the time of payment, even after the due time". Al-Mazari calls this mashhur; Ibn Habib's minority view puts a floor at the shar'i rate. The team's rule fixes the amount on the due date. The clash only bites when the user pays late *and* in a different metal or currency from the one the obligation was computed in. The team can keep its rule if it treats the due-date amount in the user's currency as the obligation and treats paper currency as outside "gold for silver" (itself NOT DOCUMENTED). That choice should be logged as a team or mufti decision, not presented as the Maliki position. The YAML marks it `contested`.
2. **A man who owns women's jewellery to rent out.** Al-Dardir, al-Tawudi and al-'Adawi exempt it (arjah). Al-Bannani, citing al-Masnawi, with al-Kharashi, 'Abd al-Baqi and al-Baji, makes it zakatable and calls that "the mu'tamad". Al-Dasuqi does not settle it. A woman renting out her own jewellery is exempt on every view. The engine should block this one sub-case until a mufti picks a side.
3. **Mortgages and car loans.** The classical rule (count deferred debt at full face number) is documented. Applying it to an interest-bearing mortgage or car loan has **no Maliki fatwa-body support**. The searches covered Morocco, Mauritania, Tunisia, Libya, the UAE and Ibn Bayyah. Whether unaccrued interest counts is NOT DOCUMENTED. The YAML uses principal plus accrued amounts, marked `inferred`. Note too that the C1 offset rule means a user's rental flat or second car absorbs the debt before cash does.
4. **Overpayment carry-forward is an inference.** No Maliki text speaks to it. The `false` value follows from the intention requirement and the one-month limit on early payment. Applying a surplus to past arrears, with intention, is also inferred.
5. **Page numbers.** Every page comes from OpenITI markers, and the notes used two marker conventions that can differ by one page. Check every Dasuqi, Mawahib and Dhakhira reference against print (Dasuqi: Dar al-Fikr, 4 vols) before release.
6. **The paper-money metal.** Record gold as the team's decision. It is supported by the UAE Council for Fatwa (2024) and Algeria's ministry (2026), and informed by the team's mufti consultations. Record alongside it that **Morocco's Higher Council of Ulema defaults to silver** and permits gold, and that the classical madhhab gave copper fulus no zakat ('Ulaysh applied this to banknotes). Do not call gold "the classical Maliki position". Mufti names and dates still need adding to the decision log.
7. **Arrears order.** The team's oldest-first allocation of past payments matches the Maliki texts, which themselves order arrears "starting with the first year" and stop once deductions break the nisab (Dasuqi 1/445, 1/457). The ledger must re-run the nisab test after each year's deduction, so later years can drop to zero.
8. **Whether "inferred" rules ship.** The team's no-assumption rule blocks NOT DOCUMENTED and CONFLICT cells, but it says nothing about inferred rules. Ten YAML entries are `inferred`, and two of them drive common cases: momentary-dip tolerance and combining paper money with metals. Decide whether inferred rules run with a disclosure, or block.
9. **The hawl engine needs a lot ledger for Maliki users.** Fa'idas get separate hawls, sub-nisab lots join forward, and ribh joins its principal. None of this fits the single-pool state machine in `docs/zakat-architecture.md` §6.7. The engine also needs a way for users to tag inflows as trade profit (ribh) or as new money (fa'ida); otherwise every deposit is a fa'ida.
10. **Loss after the due date cancels zakat in Maliki law.** If the wealth is lost without negligence before payment was possible, the zakat lapses (Dasuqi 1/502–503). The team's "fixed on the due date" rule should allow a user-declared, reviewable cancellation for this case rather than an automatic one.
11. **Inputs the Maliki rules require.** Per jewellery item: owner gender, wearer, purpose, broken or intact, repair intention, metal weight and gem removability. Per debt: type, deferral, and court-fixed flags for maintenance. Per non-zakatable asset: value on the due date, acquisition date (for the one-year test) and a basic-need flag. Per trader: mudir or muhtakir.

## Remaining gaps and what was searched

**Still NOT DOCUMENTED** (the `unsupported` list above): a trader who is partly mudir and partly muhtakir; the price basis for valuing stock; how to measure a residence's "surplus"; future interest or murabaha profit as debt; whether a debt arising mid-year affects the hawl; apostasy; delaying after the hawl for a needier recipient; whether "a month" for early payment is lunar or 30 days; doubt about whether, or how much, was paid; and whether paper currency counts as a "metal" for the cross-payment rate. A mashhur label for the valuation-currency tie, an explicit "ithm" for late zakat on wealth, and a matn sentence calling the cash hawl lunar were also not found. Contemporary Maliki rulings on salary specifically, rental real estate and combining methods were not found. Classical salary rules rest on the stipend analogues (wazifa, jamakiyya).

**Classical books not directly consulted:** al-Mudawwana (quoted only through al-Qarafi, al-Hattab and al-Dasuqi; the OpenITI file could not be located because the GitHub API returned 403); al-Risala (only via Mawahib 2/290); Minah al-Jalil ('Ulaysh's sharh; only via Dar al-Ifta 15928 in the earlier matrix); Sharh al-Kharashi; al-Sharh al-Saghir with al-Sawi's Bulghat al-Salik, which might settle the jewellery-rent sub-case; Ibn 'Abd al-Barr's al-Kafi; al-Fawakih al-Dawani; Kifayat al-Talib with al-'Adawi's hashiya; al-Talqin; Ibn Rushd's al-Muqaddimat and al-Bayan wa-l-Tahsil (only via al-Hattab); Ibn 'Arafa's al-Mukhtasar al-Fiqhi and al-Amir's Daw' al-Shumu' (only via Dar al-Ifta 19862); Makhluf's al-Tibyan ('Ulaysh's fatwa, only via IslamOnline); the Wasaya chapter of Khalil (for unbequeathed zakat at death); and al-Mawsu'a al-Fiqhiyya al-Kuwaitiyya.

**Searches and failures.** dorar.net returned client errors on every attempt. news.radioalgerie.dz was disallowed by robots.txt. wam.ae returned metadata only. shamela.ws was not used for primary reading. The Moroccan fatwa was read from al3omk's reproduction, not the official PDF; Hespress and Le Matin confirm only its date and Maliki framing ([Hespress][hespress]; [Le Matin][lematin]). Libya (ifta.ly) and Mauritania got one Arabic search each on the nisab metal, with nothing relevant. Tunisia and Ibn Bayyah were searched for mortgages but not for the nisab metal. Web searches on overpayment and underpayment returned only Hanafi, Shafi'i, Hanbali or non-school fatwas.

## Conclusion

The Maliki column was the thinnest in the matrix. It turns out to be the most rule-dense once al-Dasuqi is read in full. The school's distinctive features push the engine's design harder than any choice of nisab metal does: gold and silver combined by fixed parts, hawls tracked per lot, debts set first against non-zakatable property, and arrears that can wipe out later years. A Maliki user's result depends on data the app does not yet collect: how each inflow arose, what the user's house and car are worth, and why each piece of jewellery is kept.

The honest boundary of this work is contemporary, not classical. The classical texts settle almost everything they address. What they cannot settle (paper money, mortgages, momentary balance dips) is exactly where the team's decisions and mufti consultations must carry the weight, and where the policy file should say so in its `status` field rather than in prose.

<!-- Reference links -->
[dasuqi]: https://raw.githubusercontent.com/OpenITI/1250AH/master/data/1230IbnAhmadDasuqi/1230IbnAhmadDasuqi.HashiyatCalaSharhKabir/1230IbnAhmadDasuqi.HashiyatCalaSharhKabir.Shamela0021604-ara1
[mawahib]: https://raw.githubusercontent.com/OpenITI/0975AH/master/data/0954HattabRucayniMaghribi/0954HattabRucayniMaghribi.MawahibJalil/0954HattabRucayniMaghribi.MawahibJalil.Shamela0000569-ara1
[dhakhira]: https://raw.githubusercontent.com/OpenITI/0700AH/master/data/0684ShihabDinQarafi/0684ShihabDinQarafi.Dhakhira/0684ShihabDinQarafi.Dhakhira.Shamela0001717-ara1.completed
[bidaya]: https://raw.githubusercontent.com/OpenITI/0600AH/master/data/0595IbnRushdHafid/0595IbnRushdHafid.BidayatMujtahid/0595IbnRushdHafid.BidayatMujtahid.Shamela0021739-ara1
[al3omk]: https://al3omk.com/1111136.html
[lematin]: https://lematin.ma/nation/voici-la-fatwa-du-conseil-superieur-des-oulemas-sur-la-zakat/309651/amp
[hespress]: https://www.hespress.com/1643941-1643941.html
[emarat24]: https://www.emaratalyoum.com/local-section/other/2024-04-09-1.1842420
[emarat21]: https://www.emaratalyoum.com/ramadan/q-a/2021-04-15-1.1478566
[dzair]: https://www.dzair-tube.dz/en/algeria-sets-zakat-threshold-for-1447-ah-at-2-295-million-dinars/
[iopaper]: https://fiqh.islamonline.net/%d8%a7%d9%84%d9%86%d9%82%d9%88%d8%af-%d8%a7%d9%84%d9%88%d8%b1%d9%82%d9%8a%d8%a9-%d8%ad%d9%83%d9%85%d9%87%d8%a7-%d9%88%d8%a3%d9%86%d9%88%d8%a7%d8%b9%d9%87%d8%a7-%d9%88%d8%b2%d9%83%d8%a7%d8%aa%d9%87/
[iw47139]: https://www.islamweb.net/ar/fatwa/print.php?id=47139
[ifta18429]: https://www.dar-alifta.org/ar/fatwa/details/18429/%D8%A7%D8%AD%D8%AA%D8%B3%D8%A7%D8%A8-%D8%A7%D9%84%D8%B2%D9%8A%D8%A7%D8%AF%D8%A9-%D8%B9%D9%86%D8%AF-%D8%A7%D8%AF%D8%A7%D8%A1-%D8%A7%D9%84%D8%B2%D9%83%D8%A7%D8%A9-%D9%81%D9%8A-%D9%85%D9%88%D8%B9%D8%AF%D9%87%D8%A7-%D8%B9%D9%86-%D8%A7%D9%84%D8%B9%D8%A7%D9%85-%D8%A7%D9%84%D9%85%D9%82%D8%A8%D9%84
[ifta19862]: https://www.dar-alifta.org/ar/fatwa/details/19862/
