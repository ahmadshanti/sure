# Maliki mu'tamad positions: the hawl (lunar year) and wealth acquired during the year

Scope: cells B1, B2, B3, B4, E (mal mustafad) and trade goods (mudir / muhtakir), Maliki column of `docs/zakat-research/en/04-madhhab-ruling-matrix.md`.

## Method, sources and page-number caveats

- Primary texts were read directly in OpenITI raw files (derived from Shamela) already on disk at `/tmp/oi/txt/`:
  - Hashiyat al-Dasuqi 'ala al-Sharh al-Kabir. This file carries Mukhtasar Khalil (matn), al-Dardir's al-Sharh al-Kabir and al-Dasuqi's hashiya. Dar al-Fikr edition. [Dasuqi][dasuqi]
  - Mawahib al-Jalil (al-Hattab). Dar al-Fikr edition. [Mawahib][mawahib]
  - al-Dhakhira (al-Qarafi). Dar al-Gharb edition. [Dhakhira][dhakhira]
  - Bidayat al-Mujtahid (Ibn Rushd al-Hafid). [Bidaya][bidaya]
- Page numbers ("1/460", "2/301", "3/33") come from the files' `PageVxxPyyy` markers. **They must be checked against a print edition before publication.**
- Where al-Qarafi writes "في الكتاب" ("in the Book"), he means al-Mudawwana. Al-Mudawwana itself was **not** read directly; its rulings below come through al-Qarafi and al-Dasuqi.
- Hosts that were blocked or failed:
  - dorar.net returned a client_error, so the Mawsu'a mirror there could not be fetched.
  - The GitHub API for OpenITI repos returned 403 (repo access not enabled for this session), so the Mudawwana file could not be located.
  - One shamela.ws page fetched successfully but was off-topic (a Shafi'i book).
- Label key: "matn" = Khalil; "Dardir" = al-Sharh al-Kabir; "Dasuqi" = his hashiya.
- "Mashhur", "rajih" and "mu'tamad" are recorded only where the text itself says so.

## B1. Nisab persistence: whole year or the two ends only?

### Takeaway
On the mu'tamad, the Maliki rule for cash is that the hawl only runs on a nisab owned for the whole year. Money that drops below nisab mid-year loses its own hawl. If new money (a fa'ida) later brings the total back to nisab, a new hawl starts on the completion date. There is one main exception: trade profit (ribh) joins the hawl of its principal even when the principal is below nisab. So a sub-nisab principal that grows back to nisab through trade by the hawl date is zakatable on that date. If the profit completes the nisab only after the hawl date, zakat falls due on the completion day, and that day becomes the new hawl date.

### Cited Findings
- **The hawl is a condition for cash.** Khalil makes completed ownership and a completed hawl conditions of zakat on cash (Dasuqi 1/455). [Dasuqi][dasuqi]

  > إن تم الملك ... وحول غير المعدن

  Gloss: "if ownership is complete ... and a hawl [has passed], except for mines."

- **Al-Hattab: the hawl completes the blessing of ownership.** He explains that the hawl completes that blessing "through the ability to grow [the wealth] in the whole hawl" (Mawahib 2/294). [Mawahib][mawahib]

  > بالتمكن من التنمية في جميع الحول

- **Al-Qarafi: the hawl is a branch of owning a nisab.** He states the principle that "considering the hawl is a branch of owning the nisab" (Dhakhira 3/34). [Dhakhira][dhakhira]

  > اعتبار الحول فرع ملك النصاب

  - He reports al-Mudawwana's ruling. A person first acquires less than a nisab, then before its hawl acquires money that completes the nisab. The hawl is then counted from the date of the second acquisition.
  - When holdings fall below nisab, they become "like a fa'ida with no zakat in it". If new money completes the nisab again, the hawl restarts from the day of the third acquisition (Dhakhira 3/34). [Dhakhira][dhakhira]

  > فإن نقصت عنه كانت كفائدة لا زكاة فيها

- **Khalil: a nisab that dips before its hawl joins the next inflow.** A first fa'ida that is now below nisab, "even if the shortfall came after it was complete", is joined to the second fa'ida. Their joint hawl is counted from the date of the second (Dardir with matn, Dasuqi 1/462). [Dasuqi][dasuqi]

  > وتضم ناقصة وإن بعد تمام لثانية

  Al-Dardir explains the clause:

  > بأن كانت نصابا ونقصت قبل أن حال عليها الحول

  Gloss: "i.e. it was a nisab and decreased before the hawl passed over it."

- **Two holdings that both drop below nisab.** If two fa'idas whose hawls were already established both fall below nisab, and the next hawl passes with them still short, "their hawl is void". They become one sum with no zakat in it (Dardir, Dasuqi 1/463). [Dasuqi][dasuqi]

  > بطل حولهما ورجعتا كمال واحد لا زكاة فيه

- **Exception for profit (ribh).** Khalil says "profit is joined to its principal". Al-Dardir adds: "to its principal's hawl, even if [the principal is] less than a nisab".
  - His example: one dinar held from Muharram, traded up to twenty, has its hawl in Muharram.
  - If profit completes the nisab after the hawl date, zakat is due then (Dasuqi 1/460). [Dasuqi][dasuqi]

  > وضم الربح لأصله ... ولو أقل من نصاب

  - Al-Dasuqi attributes this to Ibn al-Qasim, "like offspring (nitaj) on the mashhur".
  - Ibn 'Abd al-Hakam held that profit starts its own hawl (Dasuqi 1/460). [Dasuqi][dasuqi]
  - Al-Dasuqi adds that when profit completes the nisab after the hawl, the hawl in later years runs "from the day of completion" (1/460). [Dasuqi][dasuqi]

  > وصار حولها فيما يأتي من يوم التمام

- **Same rule in al-Dhakhira and al-Hattab.**
  - Al-Qarafi, citing al-Mudawwana: "the hawl of the profit of wealth is the hawl of its principal, whether the principal was a nisab or not". Abu Hanifa agrees only when the principal was a nisab, and al-Shafi'i rejects joining altogether (Dhakhira 3/32). [Dhakhira][dhakhira]

  > حول ربح المال حول أصله كان الأصل نصابا أم لا

  - Al-Hattab (al-tanbih al-rabi', citing Sama' Ibn al-Qasim) addresses a sub-nisab sum whose hawl has passed. If it is used to buy goods that are sold a day or months later, the owner "pays on the whole on the day he sells, and his hawl is from that day" (Mawahib 2/301). [Mawahib][mawahib]

- **Secondary: Ibn Rushd places the "two ends" view with Abu Hanifa.** He presents having a nisab "only at the two ends of the hawl" as Abu Hanifa's principle. He contrasts it with the view that the hawl relates to a specific sum that "does not increase or decrease, by profit or fa'ida". He treats Malik's livestock-exchange ruling as a partial two-ends case (Bidaya 2/33). [Bidaya][bidaya]

  > بل أن يوجد نصابا في طرفيه فقط

### Inferences
- For cash the Maliki rule is in practice "whole year". A dip below nisab ends that money's hawl unless trade profit on the remaining principal restores it.
  - Restored by a new inflow (salary, gift): the hawl moves to the date of the completing inflow.
  - Restored by ribh: the original hawl date is kept.
- This is an inference assembled from the fa'ida rules and the ribh rule. **No single Maliki sentence was found that says "a dip of one hour cuts the hawl"** in the Shafi'i style. This fits earlier secondary attributions (al-Nawawi on Malik; the Mawsu'a via IslamOnline) that the nisab is required throughout.
- The secondary claim the matrix already holds (al-Jaziri 1/539: profit that restores a dipped nisab makes zakat due) is consistent with the primary texts above.

### Gaps
- No explicit Maliki text gives a time tolerance (hours or days) for a momentary dip, as Kashshaf does for the Hanbalis. Status: NOT DOCUMENTED.
- Mukhtasar Khalil's wording "ولو أقل من نصاب" was read through al-Dardir's insertion, not from a standalone matn edition.

**Policy value:**
```yaml
nisab_persistence: whole_year
dip_restored_by: {ribh: keep_original_hawl, new_inflow: restart_from_completion_date}
ribh_completion_after_due: zakat_on_completion_date_and_new_hawl_from_then
```

## B2. What breaks (cuts) the hawl; loss before or after the due date

### Takeaway
- **Before the due date:** a fall below nisab from loss, spending or the like voids that money's hawl. Only what remains on the due date is considered.
- **After the due date:** loss of the nisab or part of it, without negligence and before payment was possible, cancels the zakat. Delaying payment by "days" when able to pay makes the owner liable; a day or two does not, unless he was careless in safekeeping.
- **Setting the zakat aside:** if it is set aside after the due date and lost without negligence, it is cancelled. If the main money is lost after the due date but the set-aside zakat survives, the zakat must still be paid.

### Cited Findings
- **Loss after the hawl, before payment was possible.** Khalil: "If part of a nisab perishes and payment was not possible, [the zakat] falls". Al-Dardir glosses: "without negligence, after the hawl, and a fortiori all of it". He names three causes that make payment impossible: no recipient, no access to one, or the money being absent. If payment was possible and the owner was negligent, he is liable (Dasuqi 1/502). [Dasuqi][dasuqi]

  > وإن تلف جزء نصاب ... ولم يمكن الأداء سقطت

- **Loss before the hawl.** Al-Dardir: "what perishes before the hawl, the remainder is considered without distinction". Al-Dasuqi: if the remainder is a nisab it is zakated, otherwise not, whether or not the owner was negligent (Dasuqi 1/502). [Dasuqi][dasuqi]

  > وأما ما تلف قبل الحول فيعتبر الباقي بلا تفصيل

- **Zakat set aside.**
  - Set aside after the hawl and then lost without negligence: the zakat falls. If found later, it must be paid.
  - Set aside before the hawl and lost: the remainder is considered.
  - "Not if its principal is lost": the zakat stays due when the money is lost after the hawl but the set-aside zakat remains (matn and Dardir, Dasuqi 1/502). [Dasuqi][dasuqi]

  > لا إن ضاع أصلها

- **Liability for delay.** Khalil: "He is liable if he delays it beyond the hawl". Al-Dardir qualifies this: delay of "days while able to pay", not "a day or two", unless the owner was careless in keeping the money (Dasuqi 1/502). [Dasuqi][dasuqi]

  > وضمن إن أخرها عن الحول

- **Spending mid-year cuts the joining.** Profit joins money spent after that money's hawl was complete. If spending happened before the hawl, there is no joining (by agreement, per Ibn 'Arafa), because "the hawl did not gather" the two (Dasuqi 1/461; Mawahib 2/301). [Dasuqi][dasuqi]; [Mawahib][mawahib]

  > لو كان الإنفاق قبل الحول لم يضم الربح للمنفق اتفاقا

- **A completed nisab that is spent after its due date.** When a completed fa'ida was spent or lost after its hawl, a second sub-nisab fa'ida owes nothing at its own date, "because it did not gather with the first for the whole hawl" (Dardir, Dasuqi 1/463). [Dasuqi][dasuqi]

- **Selling for non-zakatable goods.** Cash turned into personal-use (qinya) property leaves the zakat base. When such property is later sold for cash, the price is a fa'ida that starts a new hawl from receipt (Dardir, Dasuqi 1/462). [Dasuqi][dasuqi]

### Inferences
- Under Maliki rules, "break_on" for cash includes falling below nisab before the due date (by spending, loss or conversion to qinya goods). The exception is the ribh restoration in B1.
- Total loss after the due date cancels zakat only if there was no negligence and payment was not yet possible.

### Gaps
- The effect of a debt arising mid-year on the hawl (as distinct from debt reducing the zakat base, cell C1): NOT DOCUMENTED here.
- Apostasy as a hawl-breaker in Maliki texts: NOT DOCUMENTED (not searched in depth).

**Policy value:**
```yaml
break_on: [below_nisab_before_due (unless restored by ribh), total_loss_before_due, spend_before_due, convert_to_qinya]
post_due_loss: {no_negligence_and_unable_to_pay: zakat_drops, able_and_delayed_days: owner_liable, delay_1_2_days: not_liable_unless_careless}
set_aside_zakat_lost_post_due: drops
asset_lost_but_set_aside_zakat_survives: still_due
```

## B3. Exchanging one zakatable asset for another mid-year

### Takeaway
- **Gold for silver, or cash for cash:** the hawl continues, because the purpose and the amount due are the same. Al-Qarafi reports this from al-Mudawwana and argues for it against al-Shafi'i.
- **Cash into trade goods:** the goods take the hawl of the cash, and profit joins that hawl.
- **Trade goods into cash:** the muhtakir pays on sale for one year from the hawl of the principal; the mudir keeps his annual valuation.
- **Trade goods for trade goods (barter):** no zakat until cash is realised, unless done to evade zakat.
- **Personal-use (qinya) property sold for cash:** a new hawl from receipt.
- **Trade livestock exchanged for cash (Ibn al-Qasim):** builds on the hawl of the original price. Ashhab starts a new hawl.

### Cited Findings
- **Gold and silver are one zakat genus.** They are combined to reach nisab "by the part" (ten dirhams per dinar), not by market value (matn and Dardir, Dasuqi 1/454). [Dasuqi][dasuqi]

  > أو مجمع منهما ... بالجزء

- **Selling dinars for dirhams.** Al-Mudawwana as cited by al-Qarafi: whoever sells ten dinars for a hundred dirhams after the hawl pays zakat. The same holds for livestock exchanged before the collector arrives (Dhakhira 3/33). [Dhakhira][dhakhira]

  > من باع عشر دنانير بمائة درهم بعد الحول ... زكى

  - Al-Qarafi contrasts al-Shafi'i, who restarts the hawl even for gold for gold.
  - He gives the Maliki reasoning: "the purpose is one and the amount due is one, so the substitute is like the profit of principals: their hawl is one" (Dhakhira 3/33). [Dhakhira][dhakhira]

  > فيكون البدل كربح الأصول حولها واحد

- **Trade goods bought with cash.** Goods bought with cash in hand take the hawl of that cash ("even if it was little", provided they are sold for a nisab) (matn and Dardir, Dasuqi 1/472). [Dasuqi][dasuqi]

  > أو عينا بيده ... وإن قل

- **Profit on credit-bought trade goods.** When goods are bought on credit or with borrowed money, the profit's hawl runs from the day of the loan or purchase. Ibn Rushd distinguishes borrowed dinars (from the day of borrowing) from a borrowed commodity (from the day trading began) (Mawahib 2/300). [Mawahib][mawahib]

- **Trade livestock exchanged for cash or for its own kind.**
  - Exchanged for a cash nisab (even if the livestock was below nisab), the owner builds on the hawl of the original price. If zakat was already paid on the livestock itself, he builds on that zakat date instead.
  - Exchanged for its own kind (e.g. goats for sheep), he builds on the livestock's own hawl.
  - Sources: matn and Dardir, Dasuqi 1/437; Ibn al-Qasim vs Ashhab, Dasuqi 1/437. [Dasuqi][dasuqi]

  > كمبدل ماشية تجارة وإن دون نصاب بعين أو نوعها

- **Livestock returned after a sale.** If sold livestock comes back through a defect, the buyer's bankruptcy or an invalid sale, the seller builds on his original hawl (matn, Dasuqi 1/436–437). [Dasuqi][dasuqi]

- **Barter of trade goods for trade goods.** No zakat until cash is realised (nadd). Al-Jawahir: this does not take the mudir out of the managed-trade (idara) rule. Ashhab and Ibn Nafi' narrate that it does (Mawahib 2/320). [Mawahib][mawahib]

- **Personal-use (qinya) property sold for cash.** The price is a fa'ida, so a new hawl starts from receipt (Dasuqi 1/462). [Dasuqi][dasuqi]

  > كثمن عرض مقتنى ... فيستقبل به حولا

### Inferences
- The al-Mudawwana case as quoted is "after the hawl". Applying it mid-year (cash to gold, gold to silver, one currency to another) rests on al-Qarafi's stated reasoning that the hawl is one, plus the "by the part" combining rule. This is a strong inference but is labelled as one.
- Paper-money-to-paper-money or cash-to-gold-bullion exchange is not addressed in the classical texts. It is reached only by analogy to the two currencies.

### Gaps
- No direct, verbatim al-Mudawwana passage (only through al-Qarafi) for mid-year gold-for-silver exchange. NOT DOCUMENTED verbatim in al-Mudawwana; the Mudawwana file could not be reached.
- A Maliki statement on money-changers (sayarifa) whose holdings change constantly: NOT DOCUMENTED.

**Policy value:**
```yaml
exchange:
  cash_to_cash: continue        # incl. gold<->silver; Dhakhira 3/33 citing Mudawwana
  cash_to_trade_goods: continue # goods take the cash's hawl
  trade_goods_to_cash: continue # muhtakir pays 1 year on sale; mudir keeps valuation
  trade_goods_to_trade_goods: no_zakat_until_cash_realised  # unless firar
  qinya_to_cash: restart        # new hawl from receipt
  trade_livestock_to_cash: continue  # Ibn al-Qasim; Ashhab: restart
```

## B4. Selling or exchanging to evade zakat (firar)

### Takeaway
Firar does not drop zakat: the evader is "treated contrary to his intent" and charged on the original asset.
- **Livestock:** stated explicitly, including an exchange made a short time (about a month) before the hawl, on the arjah view of Ibn Yunus.
- **Trade goods:** bartering goods to avoid cash realisation is impermissible "by agreement of the madhhab", and the zakat is still taken.
- **Transfers:** giving wealth to one's child or slave before the hawl and taking it back after does not help.
- **A loan whose collection is delayed to evade:** zakat for every year.
- **One exception noted:** the price of personal-use property whose collection was delayed to evade still takes a hawl from receipt (rajih).

### Cited Findings
- **Livestock exchanged to evade.** Khalil: "whoever flees by exchanging livestock is charged its zakat". Al-Dardir explains this is "treating him contrary to his intent", whatever it was exchanged for, including cash (Dasuqi 1/436). [Dasuqi][dasuqi]

  > ومن هرب بإبدال ماشية أخذ بزكاتها

  - This applies "even before the hawl" when the exchange is close to it, on the arjah view (Ibn Yunus). Ibn al-Katib disagreed.
  - Al-Dasuqi: a close exchange (about a month) is itself evidence of flight. Al-Dasuqi's teacher holds that a distant exchange is not caught (Dasuqi 1/436). [Dasuqi][dasuqi]

- **Barter of trade goods as a device.** Al-Rajraji: a mudir who sells goods for goods as a device to drop zakat "is not permitted that, by agreement of the madhhab, and is charged the zakat on what he has". Ibn Juzayy says the same (Mawahib 2/320). [Mawahib][mawahib]

  > فلا يجوز له ذلك باتفاق المذهب

- **Ibn Juzayy's version.** A seller who trades goods for goods and never realises cash owes no zakat (Mawahib 2/320). [Mawahib][mawahib]

  > إلا أن يفعل ذلك فرارا من الزكاة فلا تسقط عنه

- **Al-Dasuqi on the trade-goods case, and transfers to dependants.** He repeats the rule from al-Hattab, al-Rajraji and Ibn Juzayy. He adds that giving wealth to a child or slave before the hawl and taking it back after "does not benefit him, and the zakat does not drop" (Dasuqi 1/472). [Dasuqi][dasuqi]

- **A loan collected late to evade.** Khalil and al-Dardir: a loan (qard) is zakated for one year on receipt, "unless he delays collecting it to flee zakat, then he pays for every year" (Dasuqi 1/474). [Dasuqi][dasuqi]

  > إلا أن يؤخر قبضه فرارا من الزكاة فيزكيه لكل سنة

- **Exception: the price of personal-use property.** The price of qinya property starts its hawl from receipt "even if he delayed collecting it in flight, on the rajih" (Dardir, Dasuqi 1/462). [Dasuqi][dasuqi]

  > ولو أخر قبضه فرارا على الراجح

### Inferences
- Firar keeps zakat due on the original asset for livestock, trade goods, loans and transfers to dependants. The cash case (converting cash to non-zakatable goods just before the due date) is reached through the general rule "treated contrary to his intent". **No cash-specific verbatim text was found.**
- A rule engine cannot see intent. Al-Dasuqi's livestock rule (an exchange about a month before the hawl is itself evidence of flight) is the only stated time proxy, and it is stated for livestock.

### Gaps
- Cash converted into personal-use goods or gifted away shortly before the due date with intent to evade: NOT DOCUMENTED in a cash-specific Maliki text.
- Whether firar is haram or makruh as a ruling on the act (rather than its effect) for cash: only "not permitted" (لا يجوز) for barter of trade goods is documented.

**Policy value:**
```yaml
firar_effect: zakat_still_due_on_original
firar_detection: {livestock: exchange_within_~1_month_before_due_is_presumptive}
firar_qard_delay: zakat_all_years
firar_qinya_price_delay: no_effect_hawl_from_receipt  # rajih
```

## E. Mal mustafad: wealth acquired during the hawl

### Takeaway
The Maliki rule sorts growth on cash into three types:
- **Ribh (trade profit):** joins the principal's hawl, even when the principal is below nisab.
- **Ghalla (yield of trade goods before sale, e.g. rent of property bought for trade):** starts a new hawl from receipt. Rent from property leased for trade is treated as ribh (Ibn al-Qasim, mashhur).
- **Fa'ida:** new money not arising from wealth (gift, inheritance, salary or stipend, mahr, compensation), or arising from wealth not subject to zakat (price of personal-use property). It starts its own hawl from receipt.

How fa'idas combine with each other:
- A sub-nisab fa'ida joins forward to later fa'idas until the nisab is reached. The joint hawl starts on the completing date.
- A nisab fa'ida is never joined to a later one. Later sums keep their own hawls but are zakated "with regard to" the earlier one, as long as the aggregate stays at nisab or above.
- Livestock is different: a fa'ida there joins an existing nisab.

### Cited Findings
- **The three types defined.** Al-Dasuqi (Dasuqi 1/460):
  - Ribh: added to the hawl of its principal.
  - Ghalla: what arises from trade goods before sale (a slave's earnings, fruit of trade palms); new hawl from receipt.
  - Fa'ida: "what arises not from wealth, or from un-zakated wealth, like a gift, inheritance, or price of qinya goods"; new hawl from acquisition.

  [Dasuqi][dasuqi]

  > ربح وغلة وفائدة

- **Fa'ida starts its own hawl.** Khalil: "a new hawl is started for a fa'ida that arose not from wealth, like a gift". Al-Dasuqi lists examples including "entitlement from a waqf, or an office (wazifa), or a stipend (jamakiyya)", plus compensation for injury, mahr received, and others (Dasuqi 1/461). [Dasuqi][dasuqi]

  > واستقبل بفائدة تجددت لا عن مال كعطية

  > أو وظيفة أو جامكية

  Gloss: "or an office or a stipend (salary)."

- **Rejecting Abu Hanifa's joining.** Al-Qarafi argues against Abu Hanifa's joining of a fa'ida to an existing nisab (which relied on Mu'awiya taking zakat from stipends). He answers by distinguishing: "profits and offspring are branches of a principal, so they took its ruling for the hawl, unlike fawa'id" (Dhakhira 3/34). [Dhakhira][dhakhira]

  > الأرباح والنسل فرعان عن أصل فأعطيا حكمه في الحول بخلاف الفوائد

- **Profit treated like livestock offspring.** Al-Qarafi grounds the ribh rule on 'Umar's instruction to count young lambs (sakhla): "profit is like the young lambs" (Dhakhira 3/32). [Dhakhira][dhakhira]

  > والربح كالسخال

- **Combining fa'idas.** Khalil and al-Dardir (Dasuqi 1/462):
  - A below-nisab fa'ida "is joined to a second", or to a third and so on, and their joint hawl is from the later date.
  - **The exception:** if the first was a nisab for its full hawl, it stays on its own hawl. Each is zakated on its own date while together they make a nisab.
  - Al-Dardir's example: 20 dinars in Muharram, 10 spent, then 10 acquired in Rajab. The first 10 are zakated in Muharram and the second 10 in Rajab.

  [Dasuqi][dasuqi]

  > إلا بعد حولها كاملة فعلى حولها

- **Summary rule: cash vs livestock.** Al-Dasuqi: in cash, a fa'ida is not joined to an earlier nisab but is joined to an earlier sub-nisab amount. In livestock, a fa'ida joins an earlier nisab (Dasuqi 1/462). [Dasuqi][dasuqi]

  > والحاصل أن الفائدة في العين لا تضم لما قبلها إذا كان نصابا

- **The first sum is lost before the second's date.** If the completed first fa'ida is spent or lost before the second (sub-nisab) one reaches its date, the second owes nothing (matn and Dardir, Dasuqi 1/463). [Dasuqi][dasuqi]

- **Growth on two sub-nisab fa'idas.** When profit completes the nisab, Khalil gives five cases by timing: at or before the first's date, a month after, at the second's date, timing unknown, or after the second's date. The hawl moves to the time of completion (Dasuqi 1/463). [Dasuqi][dasuqi]

- **Yield of trade goods (ghalla).**
  - Yield from goods bought for trade (rent of a trade house, a slave's earnings, fruit) starts a new hawl from receipt.
  - Yield from property leased for trade and sub-let joins the principal like ribh. This is Ibn al-Qasim's view and the mashhur; Ashhab calls it a fa'ida.
  - Sources: matn and Dardir and Dasuqi, Dasuqi 1/461 and 1/464. [Dasuqi][dasuqi]

  > كغلة مكترى للتجارة

- **Inheritance not known of.** Cash inherited without the heir's knowledge, or not placed in his hands until after its hawl, is not zakatable for past years (matn, Mawahib 2/297 header). [Mawahib][mawahib]

- **Gift set aside for years before acceptance.** Sahnun: if accepted, the recipient starts a new hawl. Ibn al-Qasim's narration adds that the donor still owes the past years (Mawahib 2/301–302). [Mawahib][mawahib]

### Inferences
- For the team's engine: under Maliki rules every salary deposit, gift or inheritance gets its own hawl from receipt.
  - Small deposits that arrive while the holder has less than nisab accumulate. The hawl starts on the date the running total first reaches nisab.
  - Once a nisab "lot" has completed a hawl, later lots are tracked separately but each is zakated at its own date, provided the total held at that date is at least nisab.
- This is per-lot tracking, unlike the Hanafi single rolling hawl.

### Gaps
- Modern salary specifically is reached only through "wazifa / jamakiyya" (classical stipends). No contemporary Maliki body was consulted.
- Al-Mudawwana's own wording on fawa'id was read only through al-Qarafi.

**Policy value:**
```yaml
mustafad:
  independent_income: own_hawl_from_receipt   # gift, inheritance, salary/stipend (wazifa, jamakiyya)
  ribh: join_principal_hawl_even_if_principal_below_nisab
  ghalla_of_purchased_trade_goods: own_hawl_from_receipt
  ghalla_of_leased_for_trade: join_principal_hawl   # Ibn al-Qasim, mashhur
  small_inflow_below_nisab: accumulate_forward; hawl_from_completion_date
  nisab_lot_after_full_hawl: keep_own_hawl; later_lots_own_hawl_zakated_if_aggregate_>=_nisab
  livestock_offspring_analogy: joins (livestock fa'ida joins existing nisab)
```

## Trade goods: mudir vs muhtakir, intention, and valuation day

### Takeaway
**Conditions for trade goods to be zakatable:**
- No zakat is due on the item itself.
- It was acquired by a financial exchange (not by gift or inheritance).
- It was bought with an intention to trade: alone, or with intention of yield or personal use (the mukhtar and murajjah view).
- Its origin was cash or similar exchanged goods.
- Something of it was sold for cash.

**The two kinds of trader:**
- **Muhtakir** (holds waiting for a price rise): pays once, for one year from the principal's hawl, when he sells for a nisab of cash, even if he held for years.
- **Mudir** (sells at the going price and restocks, like a shopkeeper): on a fixed annual date, values all stock and collectible receivables and adds his cash. This holds even if goods are unsold "for years", provided some cash (even one dirham) came in during the year.

**Valuation and the mudir's hawl date:**
- Any later increase in price over the valuation is disregarded.
- The mudir's hawl is that of his original capital. This is one of two interpretations, and al-Dardir says it "should be relied upon".

### Cited Findings
- **Conditions in the matn.** "Trade goods are zakated only if there is no zakat in the item itself, it was owned by exchange, with intention of trade" (matn and Dardir, Dasuqi 1/471). [Dasuqi][dasuqi]

  > لا زكاة في عينه ملك بمعاوضة بنية تجر

  - Trade intention combined with intention of yield or personal use counts, "on the mukhtar (al-Lakhmi) and the murajjah (Ibn Yunus)". This is Ashhab's narration from Malik, against Ibn al-Qasim.
  - Personal-use intention alone, or yield intention alone, does not count (Dasuqi 1/471). [Dasuqi][dasuqi]

  > على المختار والمرجح

- **Remaining conditions.** The item's origin must be such goods or cash, and it must be sold for cash. The muhtakir must sell a nisab (possibly in instalments). The mudir needs only to sell something, "even a dirham" (Dardir, Dasuqi 1/472). [Dasuqi][dasuqi]

  > والمدير لا يقوم حتى يبيع بشيء ولو قل كدرهم

- **Muhtakir pays one year only.** Ibn Bashir: goods held for several years owe "only one year's zakat", because growth happened once. Paying early, before sale, does not count on the mashhur (Dasuqi 1/472). [Dasuqi][dasuqi]

  > لم تجب عليه إلا زكاة سنة واحدة

- **Muhtakir defined.** The trader who "watches the market" (rasada al-suq), awaiting higher prices, is the muhtakir. He pays like on a debt: for one year from the principal, on receipt of a cash nisab. A nisab completed by later sales counts, and "the hawl of the completing amount is from completion" (matn and Dardir, Dasuqi 1/473). [Dasuqi][dasuqi]

  > إن رصد به السوق

- **Mudir defined.** The mudir "sells at the prevailing price and replaces it, like shop owners". He pays on his cash, his collectible cash receivables, and the valued price of other expected receivables and of his goods, "even if they lie unsold [for years]" (matn and Dardir, Dasuqi 1/473–474). [Dasuqi][dasuqi]

  > كسلعه ولو بارت

- **When no cash comes in during the year.** If cash comes in only after the hawl, he values at that point and his hawl runs from then (Dardir, Dasuqi 1/473). [Dasuqi][dasuqi]

- **The mudir's fixed annual date.** Al-Mudawwana, quoted by al-Dasuqi: a mudir whose wealth is never all in cash "sets for himself a month in which he values his trade goods". He pays on that together with his cash and expected receivables (Dasuqi 1/474). [Dasuqi][dasuqi]

  > يجعل لنفسه شهرا يقوم فيه عروضه

- **The mudir's hawl date, when he started trading after acquiring capital.** Khalil gives two interpretations: from the principal's date, or a midpoint between that date and the start of trading. Al-Dardir: the first "is more in line with the outward Shari'a and safer, so it should be relied upon" (Dasuqi 1/474). [Dasuqi][dasuqi]

  > فينبغي الاعتماد عليه

- **Increase after valuation.** Any amount by which the later sale price exceeds the valuation is disregarded ("its increase is cancelled"), because the market may have risen. A proven valuation error is not disregarded (matn and Dardir, Dasuqi 1/474). [Dasuqi][dasuqi]

  > وزيادته ملغاة

- **Changing status by intention.** Managed goods move to speculative holding by intention. Both move to personal use by intention. **Not the reverse:** personal-use goods do not become trade goods by intention alone (matn and Dardir, Dasuqi 1/475). [Dasuqi][dasuqi]

  > لا العكس

- **Receivables.**
  - A loan is not valued yearly; it is zakated once on receipt (mashhur).
  - Debts on insolvent or unjust debtors are not valued; they are zakated for one year on receipt (Dasuqi 1/474). [Dasuqi][dasuqi]

### Inferences
- The mudir model fits the team decision "amount fixed on the due date; later increases wait for the next hawl". Valuation happens on one fixed date each lunar year, and increases realised after that date are disregarded for that year.
- The muhtakir model is an exception to that decision: no annual valuation, and payment for one year only when the goods are sold.

### Gaps
- The price basis for valuing stock (retail, wholesale or forced-sale price): the matn's "بما يباع به" was read in the receivables clause. Whether the same phrase governs stock valuation was not confirmed verbatim. Partly NOT DOCUMENTED.
- Mixed mudir and muhtakir holdings: Khalil's clause "وإن اجتمع إدارة واحتكار وتساويا أو احتكر الأكثر..." was seen only in part (Dasuqi 1/475). The full ruling is NOT DOCUMENTED here.
- Valuation currency (gold or silver) for the mudir: NOT DOCUMENTED in this pass.

**Policy value:**
```yaml
trade_goods:
  conditions: [not_zakatable_in_itself, acquired_by_financial_exchange, trade_intention_at_acquisition (alone|+ghalla|+qinya), origin_cash_or_exchanged_goods, some_sale_for_cash]
  mudir: {valuation: yearly_on_fixed_date, include: [cash, collectible_cash_receivables, valued_expected_receivables, stock_even_if_unsold], requires_cash_inflow_in_year: true, post_valuation_increase: ignored, hawl: principal_date}
  muhtakir: {pay_on: sale_for_cash_nisab, years_due: 1, early_payment_valid: false}
  intention_transitions: {mudir_to_muhtakir: allowed, any_to_qinya: allowed, qinya_to_trade: not_by_intention_alone}
```

[dasuqi]: https://raw.githubusercontent.com/OpenITI/1250AH/master/data/1230IbnAhmadDasuqi/1230IbnAhmadDasuqi.HashiyatCalaSharhKabir/1230IbnAhmadDasuqi.HashiyatCalaSharhKabir.Shamela0021604-ara1
[mawahib]: https://raw.githubusercontent.com/OpenITI/0975AH/master/data/0954HattabRucayniMaghribi/0954HattabRucayniMaghribi.MawahibJalil/0954HattabRucayniMaghribi.MawahibJalil.Shamela0000569-ara1
[dhakhira]: https://raw.githubusercontent.com/OpenITI/0700AH/master/data/0684ShihabDinQarafi/0684ShihabDinQarafi.Dhakhira/0684ShihabDinQarafi.Dhakhira.Shamela0001717-ara1.completed
[bidaya]: https://raw.githubusercontent.com/OpenITI/0600AH/master/data/0595IbnRushdHafid/0595IbnRushdHafid.BidayatMujtahid/0595IbnRushdHafid.BidayatMujtahid.Shamela0021739-ara1
