# Four madhhabs split on Sure's zakat engine

Of the zakat rulings a personal-finance app needs, **only a few have documented agreement across all four Sunni schools. Those are the 2.5% rate, the 200-dirham silver nisab, the requirement of a hawl, zakat on trade goods, and the ban on paying before a nisab is owned. Most of the rules that actually drive a calculation differ by madhhab.** Here is how the schools differ on the rules the app will use most:

- **Combining gold and silver:** Hanafis combine them by value, Hanbalis by parts (ajza'), and Shafi'is not at all.
- **A balance dipping mid-year:** Hanafis require the nisab only at the two ends of the hawl. Shafi'is and Hanbalis require it all year, and Hanbalis forgive a shortfall of a grain or two.
- **A salary deposit:** Hanafis add it to the running hawl. Malikis, Shafi'is and Hanbalis give it its own hawl.
- **The user's debts:** Shafi'is (azhar view) deduct no debts. Hanafis, Malikis and Hanbalis do, each on different terms.
- **Women's jewellery:** Hanafis require zakat on it. The other three exempt permitted jewellery that is worn.

Ibn al-Mundhir's *al-Ijma'* backs far less than is usually claimed. His gold-nisab entry is tied to 20 mithqal "whose value is 200 dirhams", and the book has no consensus entry exempting personal-use property. **Of the 152 matrix cells, 64 are wholly or partly NOT DOCUMENTED and 3 are CONFLICT. Maliki is the thinnest column.** Under the team's no-assumption rule, those cells cannot run until a source closes them. Every contemporary rule (paper money, bank accounts, shares, pensions, crypto) comes from post-classical bodies or individual scholars and is labelled that way below. None of it is presented as the school's classical position.

## Source access limits every citation in this report

Direct access to shamela.ws was blocked (proxy 403), and dorar.net never loaded. That means al-Mawsu'a al-Fiqhiyya al-Kuwaitiyya, al-Zuhayli, Ibn Hazm's *Maratib al-Ijma'* and *al-Muhalla*, Ibn 'Abd al-Barr and AAOIFI Shari'ah Standard 35 were **not read at all**.

Sources were reached in three ways, and each needs different checking:

- **Pages fetched through a summarising web tool.** These were Shamela pages that search happened to surface, including Radd al-Muhtar, Rawdat al-Talibin, al-Mughni 3/35 and 3/41, al-Insaf 3/186 and al-Jaziri. The tool returned short verbatim snippets plus a summary. Several notes warn that the summary and the snippet disagreed, so those points need a second reading.
- **Digitized OpenITI full texts, searched and read directly.** These were Kashshaf al-Qina', Sharh Muntaha al-Iradat, al-Insaf, Mughni al-Muhtaj, al-Majmu', Hashiyat al-Dasuqi (which carries Khalil and al-Dardir), Bidayat al-Mujtahid, Radd al-Muhtar and Ibn al-Mundhir's *al-Ijma'*. These raw files are derived from Shamela.
  - Page numbers come from the files' `PageVxxPyyy` markers and **must be checked against a print edition**. For example, the passage IslamQA cites as al-Majmu' 5/490 appears at 6/7 in the OpenITI file.
- **Contemporary fatwa sites and collective resolutions.** These include IIFA, Dar al-Ifta Egypt, binbaz.org.sa, IslamQA and islamqa.org.

Radd al-Muhtar appears under **two incompatible page schemes** in this report:

- "Radd 2/NNN" is the Halabi edition. The research team derived these numbers from Shamela page indices using a formula (vol. 2 page = Shamela page − 656) and checked the formula on 10 pages.
- "Radd (OpenITI) 2/NNN" uses OpenITI markers. The same "nisab at both ends" rule appears as 2/302 in the first scheme and 2/266 in the second.

Both need a print check.

The **"Mukhtasar Tuhfa"** cited in the Shafi'i column is Mustafa Sumait's modern abridgement of Ibn Hajar's Tuhfat al-Muhtaj, not the Tuhfa itself. Several "classical" positions reach us only through secondary works, for example al-Jaziri, a Dar al-Ifta fatwa quoting Minah al-Jalil, or IslamOnline paraphrasing the Mawsu'a. Those cells carry a *(secondary)* tag. **NOT DOCUMENTED means no source read in this project states the position. It never means the school has none.**

## Master matrix: classical positions by ruling and madhhab

Each cell gives a short position and a citation. Quotes are paraphrased or kept under 15 words. "Re-verify" marks findings the note-takers themselves asked to have re-read.

### A. Nisab and combining

| Ruling | Hanafi | Maliki | Shafi'i | Hanbali |
|---|---|---|---|---|
| A1. Nisab in classical units | Gold 20 mithqal, silver 200 dirhams; 10 dirhams = 7 mithqal ([Radd 2/295][r951]) | Gold 20 mithqal (= dinar), silver 200 dirhams ([al-Jaziri 1/546][j544], *secondary*). The 10:7 ratio in a Maliki text: NOT DOCUMENTED | Gold 20 mithqal, silver 200 dirhams ([al-Jaziri 1/546][j544], *secondary*); 10 dirhams = 7 mithqal ([Rawda 2/257][rw656]) | Silver 200 dirhams, gold 20 mithqal, 10 dirhams = 7 mithqal ([al-Mughni 3/35][mg994]). Al-Jaziri footnote: the Hanbali dinar is smaller than the mithqal, so the nisab is ≈25 dinars ([1/546][j544], *secondary*) |
| A2. Gram weights | Classical: NOT DOCUMENTED (see Contemporary table) | NOT DOCUMENTED | Classical: NOT DOCUMENTED (see Contemporary table) | Classical: NOT DOCUMENTED (see Contemporary table) |
| A3. Exactness / small shortfall | Any shortfall, even within scale variance, means no zakat ([Radd 2/295][r951]) | Coins short by a grain or two, or debased, still owe zakat if they circulate like full coins ([Dasuqi 1/455–456][dasuqi]) | Exact (tahdid): short by a grain means no zakat, even if the coins circulate as full ([Rawda 2/257][rw656]; [al-Majmu' 6/7][majmu]) | Approximate (taqrib): a shortfall of one or two grains is excused. "This is the madhhab" ([al-Insaf 3/11–12][insaf]; [Kashshaf 2/169][kashshaf]). A clear shortfall (e.g. two daniq) prevents zakat |
| A4. Purity / alloy | Gold-dominant coins count as gold. Silver-dominant coins are valued if they circulate or are held for trade; otherwise their metal is counted by weight ([Radd 2/302][r958]) | Debased coins that circulate as full coins count; otherwise only the pure metal counts ([Dasuqi 1/455–456][dasuqi]) | Pure content only (Dar al-Ifta Egypt's attribution, [fatwa 21692][ifta21692], *secondary*); primary text NOT DOCUMENTED | Alloy owes nothing until its pure content reaches nisab ([al-Jaziri 1/555][j553], *secondary*; [Dar al-Ifta 21692][ifta21692]) |
| A5. Metal that sets the nisab for paper money | Classical: NOT DOCUMENTED | Classical: NOT DOCUMENTED | Classical: NOT DOCUMENTED | Classical: NOT DOCUMENTED |
| A6. Combining gold with silver | Combined. Abu Hanifa (the matn's view) combines by value; the Sahibayn combine by parts. Example: 100 dirhams + 10 dinars worth 140 gives 6 due vs 5 due. No combining needed if each metal reaches nisab alone ([Radd 2/303][r959]) | Combined (al-Mawsu'a 23/268–269 via [IslamQA 220039][iq220039], *secondary*). Method (by parts, or 1 dinar = 10 dirhams): NOT DOCUMENTED | **Not combined**: neither metal completes the other ([Rawda 2/257][rw656]) | Combined **by parts, not value** ([al-Qu'aymi p. 206][quaymi]); gold and silver are one genus for combining ([Kashshaf 2/177–178][kashshaf]). Al-Kafi reports two riwayat ([IslamQA 144734][iq144734]); al-Insaf's "al-madhhab" label: NOT DOCUMENTED |
| A7. Combining trade goods / money with the metals | Trade-goods value is added to the two currencies; gold, silver and trade goods are one genus ([Radd 2/293][r949], [2/303][r959]). Valued in the currency that circulates best for the poor ([2/303][r959]) | Muhtakir: sale proceeds are combined with cash already held ([al-Jaziri 1/552][j550]). Mudir: valued stock is added to his gold and silver ([same][j550]) (*secondary*) | NOT DOCUMENTED | Trade-goods value is added to gold, silver and paper money ([al-Qu'aymi p. 206][quaymi]); Ibn Qudama "knows no disagreement" ([IslamQA 220039][iq220039], *secondary*) |

### B. Hawl and newly acquired wealth

| Ruling | Hanafi | Maliki | Shafi'i | Hanbali |
|---|---|---|---|---|
| B1. Nisab persistence | Nisab needed **only at the two ends**; a partial dip mid-year does no harm ([Radd 2/302][r958]; [Radd (OpenITI) 2/266][raddo]; [Bidaya 2/33][bidaya]) | Primary Maliki text: NOT DOCUMENTED. Two secondary attributions say the nisab is required throughout (al-Nawawi on Malik; the Mawsu'a via [IslamOnline][ionisab]). Profit that restores a dipped nisab by year-end makes zakat due ([al-Jaziri 1/539][j537]) | Nisab required **all year**. A slight dip, even for an hour, cuts the hawl, and a new hawl starts when the nisab is restored ([al-Majmu' 6/8][majmu]; [Rawda 2/257][rw656]) | Nisab required **all year**; a dip at any point cuts the hawl ([Kashshaf 2/178][kashshaf]). A one-to-two-grain shortfall is excused (A3). A gap in time shorter than a day has no effect (Kashshaf 2/177, citing al-Muharrar) |
| B2. What breaks the hawl | Total loss of the nisab voids it ([Radd 2/302][r958]). Debt arising mid-year does not cut it (majority), with Zufar dissenting ([Radd 2/264][r920]). Radd 2/263 records Muhammad treating an intervening debt like destruction: **intra-school dispute, re-verify** ([2/263][r919]) | NOT DOCUMENTED for cash | Sale, gift or loss of the nisab cuts it; restarts on return "bila khilaf" ([al-Majmu' 5/359][majmu], a livestock passage applying the same principle). Lending a cash nisab does not cut it ([Mukhtasar Tuhfa 1/433][mt413]) | Dip below nisab cuts it, as does apostasy of the owner ([Kashshaf 2/178][kashshaf]) |
| B3. Exchanging assets mid-year | Cash→gold or cash→trade goods mid-year: NOT DOCUMENTED. After the hawl, exchanging trade property for trade property is not consumption ([Radd (OpenITI) 2/276, 2/284][raddo]) | Cash↔cash or cash↔gold: NOT DOCUMENTED. Trade livestock exchanged for a cash nisab keeps the original hawl (Ibn al-Qasim; Ashhab dissents). Cash→livestock starts a new hawl ([Dasuqi 1/438–439][dasuqi]) | **Any valid exchange restarts the hawl**, including money-changers' cash-for-cash ([Mughni al-Muhtaj 2/78][mm]). Trade goods bought with a cash nisab keep the cash's hawl; bought on credit, the hawl starts at purchase ([≈2/107][mm]) | Exchanging for a different genus cuts the hawl, **except gold↔silver, trade goods↔cash/trade goods, and money-changers' holdings** ([Kashshaf 2/178][kashshaf]) |
| B4. Selling to evade zakat (firar) | Mentioned as a "hila"; the ruling was cut off in the passage read: NOT DOCUMENTED ([Radd (OpenITI) 2/284][raddo]) | Livestock exchanged to evade: zakat still taken ([Dasuqi 1/437][dasuqi]). Cash: NOT DOCUMENTED | Makruh (tanzih) and effective. Al-Wajiz calls it haram ([Mughni al-Muhtaj 2/78][mm]) | Haram, and zakat is not dropped; the owner's word is accepted absent an indication ([Kashshaf 2/179–180][kashshaf]) |
| B5. Independent income (salary, gift, inheritance) | **Joins the existing nisab's hawl** if of the same genus, even if from gift or inheritance ([Radd (OpenITI) 2/288][raddo]; [al-Jaziri 1/554][j552]) | **Own hawl** from receipt; inheritance is a fa'ida ("mu'tamad") ([Dasuqi 1/459, 1/462, 1/432][dasuqi]) | **Own hawl** "bila khilaf", but **joined to existing holdings to reach the nisab** ("on the madhhab") ([al-Majmu' 5/364–365][majmu]) | **Own hawl**, but joined to a nisab of the same genus already held to count toward the nisab. Each portion is zakated when its own hawl ends. The heir does not build on the deceased's hawl ([Kashshaf 2/176–177][kashshaf]) |
| B6. Trade profit | Joins its principal ([Radd (OpenITI) 2/288][raddo]) | Joins its principal's hawl **even if the principal is below nisab** (mashhur) ([Dasuqi 1/461–462][dasuqi]) | Joins the principal's hawl unless it was converted to cash (nadd) and held; then it has its own hawl (azhar) ([Mughni al-Muhtaj ≈2/107–108][mm]; [Rawda 2/273][rw672]) | Joins the principal's hawl **only if the principal is a nisab**; otherwise the hawl starts when the nisab is complete ([Kashshaf 2/177][kashshaf]) |

### C. Debts owed by the user, and receivables

| Ruling | Hanafi | Maliki | Shafi'i | Hanbali |
|---|---|---|---|---|
| C1. Do the user's debts reduce zakat? | Yes, if the debt has a human claimant (zakat debts and kharaj included). Debts to God (vows, kaffara) do not ([Radd 2/260–261][r916]). Only the surplus is zakatable ([2/263][r919]). Debt is charged first to cash, then trade goods, then livestock, never to the home or clothing ([2/264][r920]) | Yes, **only against cash ('ayn)**, and only if the user has no other goods ('urud) to set it against ([Minah al-Jalil 2/45 via Dar al-Ifta 15928][ifta15928], *secondary*; [al-Dhakhira][dhakhira]). Debts to God do not count. Whether receivables count as offsetting goods is disputed between Ibn al-Qasim and the Dhakhira report | **No: debt prevents nothing** (azhar) ([Hashiyat Tuhfa 3/337 via Dar al-Ifta 15928][ifta15928], *secondary*). Primary wording: NOT DOCUMENTED | Yes, on hidden wealth (cash, trade goods), "one riwaya", due or deferred ([Kitab al-Zawa'id p. 209][zawaid]). Apparent wealth: NOT DOCUMENTED in a Hanbali text |
| C2. Deferred, long-term and instalment debts | Deferred mahr counts as preventing. Deferred debt in general: **intra-school dispute**, mu'tamad NOT DOCUMENTED ([Radd 2/261][r917]). Instalment-only deduction: classical NOT DOCUMENTED | Due and deferred both count ([Dar al-Ifta 15928][ifta15928]). Instalments: NOT DOCUMENTED | Moot (no debt is deducted) | Due or deferred both count ([Zawa'id p. 209][zawaid]). Instalments: NOT DOCUMENTED |
| C3. Receivable from a solvent debtor | Abu Hanifa's three types. Strong (loans, trade price): past years due, paid per 40 dirhams collected. Medium: due at 200 collected, with past years disputed (Bada'i' prefers a hawl after receipt). Weak (mahr, diya): hawl starts after receipt. The Sahibayn treat all debts alike ([Radd 2/305–306][r961]) | Loan, or a muhtakir's sale price: **one year** on receipt. Mudir's expected receivables: **valued yearly** ([al-Jaziri 1/552][j550]; [IslamOnline/Mawsu'a][iod], *secondary*) | Due yearly as if in hand (preferred view) ([IslamOnline/Mawsu'a][iod], *secondary*) | Due yearly, **paid on receipt for all past years** ([IslamOnline/Mawsu'a][iod], *secondary*) |
| C4. Receivable from an insolvent / denying debtor, or deferred | Lost, unlocatable money (dimar): no zakat for past years ([Radd 2/260][r916]). Insolvent debtor specifically: NOT DOCUMENTED | Treated like lost property: **one year** on receipt ([al-Dhakhira][dhakhira]; [al-Jaziri 1/553][j551]) | Past years paid on receipt (preferred view) ([IslamOnline/Mawsu'a][iod], *secondary*) | **Past years on receipt** ("al-sahih min al-madhhab" per al-Insaf, quoted in [Zawa'id p. 209][zawaid]; [Kashshaf 2/172–173][kashshaf]) |

### D. Asset classes

| Ruling | Hanafi | Maliki | Shafi'i | Hanbali |
|---|---|---|---|---|
| D1. Women's worn jewellery | **Zakatable** whatever its use, even adornment, because gold and silver were created as currency ([Radd 2/298][r954]) | **Exempt** if permitted and worn ([al-Dhakhira][dhakhira]). Zakatable if held for trade, broken beyond repair ([al-Jaziri 1/546][j544]), or inherited and kept for sale or need (Malik; Ashhab exempts it) | **Exempt** if permissible (azhar). Prohibited items are zakatable "by agreement", e.g. men's bracelets and vessels ([Mukhtasar Tuhfa 1/445][mt425]) | **Exempt** if worn or lent: "zahir al-madhhab" ([al-Mughni 3/41][mg1000]) |
| D2. Jewellery kept for rent / savings | NOT DOCUMENTED separately (D1 covers all use) | Rent: **CONFLICT**. The quoted text says exempt, but the tool's summary said zakatable ([al-Dhakhira][dhakhira]). Savings: NOT DOCUMENTED | Rent to a lawful wearer: exempt (asahh). Made with no intention: exempt (asahh). Broken but intended for repair: exempt. Owner's knowledge as a condition: Tuhfa differs from Nihaya ([Mukhtasar Tuhfa 1/445][mt425]). Israf and hoarding: NOT DOCUMENTED | NOT DOCUMENTED |
| D3. Jewellery valuation | By metal weight; craftsmanship has no value ([Radd 2/303][r959]) | NOT DOCUMENTED | NOT DOCUMENTED | NOT DOCUMENTED |
| D4. Gemstones, pearls (not for trade) | NOT DOCUMENTED | NOT DOCUMENTED | NOT DOCUMENTED | NOT DOCUMENTED |
| D5. Trade goods: intention | Intention must accompany a purchase or ijara contract. Intention alone cannot start trade status but can end it ([Radd 2/272][r928]) | Trade intention required at purchase ([al-Jaziri 1/552][j550], *secondary*) | Acquired by exchange (mu'awada) with trade intention; gifts and inheritance never qualify ([Rawda 2/266][rw665]) | NOT DOCUMENTED |
| D6. Trade goods: nisab timing and model | Nisab at both ends ([Radd 2/302][r958]) | Mudir values stock yearly, even in a slump. Muhtakir pays once, for one year, on sale ([al-Jaziri 1/552][j550]). **Flag:** a tool summary of the same page also said "all years"; the verbatim snippet says one year | Nisab checked **at year-end only** (asahh, mansus) ([Rawda 2/267][rw666]). Paid from the value ([2/273][rw672]) | General rule: nisab all year, with the one-to-two-grain tolerance stated for trade goods ([Kashshaf 2/178][kashshaf]) |
| D7. Personal-use assets | Home, clothing and servants are outside zakat, and debt is not charged to them ([Radd 2/264][r920]) | Goods for personal use or rent are not trade goods ([al-Jaziri 1/552][j550]) | Personal-use goods (qinya) do not become trade goods by intention alone ([Rawda 2/266][rw665]) | NOT DOCUMENTED |
| D8. Rented property (building and rent) | Renting out ends trade status like personal use ([Radd 2/272][r928]). Building vs rent income: NOT DOCUMENTED | Bought for rent, not trade: not zakatable ([al-Jaziri 1/552][j550]). Rent income: NOT DOCUMENTED | NOT DOCUMENTED | NOT DOCUMENTED |

### E. Full ownership

| Ruling | Hanafi | Maliki | Shafi'i | Hanbali |
|---|---|---|---|---|
| E1. Full-ownership condition | Complete ownership (milk tamm) **plus possession**. No zakat on pledged property (on either party), or on trade goods bought but not yet received ([Radd 2/260][r916], [2/263][r919]) | Required ("in tamma al-milk"): no zakat for the usurper, the finder or the debtor ([Dasuqi 1/456][dasuqi]) | NOT DOCUMENTED as a definition | Required: in hand, unencumbered, freely disposable ([Kashshaf 2/170][kashshaf]) |
| E2. Lost, usurped, buried or denied money (mal dimar) | No zakat for past years on dimar or confiscated money ([Radd (OpenITI) 2/266][raddo]; [Radd 2/260][r916]). Usurpation: **CONFLICT**. Radd 2/260 says no zakat on usurped property; OpenITI 2/266 says past years are owed if the usurpation is provable by bayyina, with a narration from Muhammad against | **One year** after recovery. Money on deposit: all past years (mashhur) ([Dasuqi 1/457][dasuqi]) | **All past years**, paid once it returns (azhar jadid; the qadim view says none) ([Mughni al-Muhtaj 2/122–123][mm]) | **All past years** on recovery, including stolen, buried or forgotten money; no payment due until it is reachable ([Kashshaf 2/172–173][kashshaf]) |
| E3. Joint ownership (khulta) in cash | NOT DOCUMENTED | Livestock only; in other property each partner's own share counts ([Dasuqi 1/439][dasuqi]) | **Applies to cash and trade goods** (azhar), if held all year, of one genus, by people liable to zakat, and reaching nisab combined ([Mughni al-Muhtaj 2/74–76][mm]) | Grazing livestock only ([Kashshaf 2/196, 2/201][kashshaf]) |

### F. Timing, overpayment, missed zakat

| Ruling | Hanafi | Maliki | Shafi'i | Hanbali |
|---|---|---|---|---|
| F1. Immediacy (fawr) | **Fawr**; unexcused delay is sinful ([Radd 2/272][r928]) | NOT DOCUMENTED | Explicit fawr: NOT DOCUMENTED. Liability is tied to the ability to pay ([Rawda 2/273][rw672]) | **Fawr** where possible ("al-madhhab"). Delay is allowed until the money is reachable ([al-Insaf 3/186][insaf1249]) |
| F2. Early payment (ta'jil) and limits | Valid **for several years or several nisabs** once a nisab is owned, if the nisab is complete at hawl-end. Al-Bahr: better not to ([Radd 2/293][r949]) | Only about a month early: makruh but valid ([IslamOnline][iot], *secondary*) | Permitted (sahih) ([Rawda 2/212][rw611]); **not beyond one year** (asahh). Trade goods: judged by the value at year-end | Permitted without dislike ([IslamOnline][iot], *secondary*). Maximum period: NOT DOCUMENTED |
| F3. Overpayment | Excess may count toward the next year ([Radd 2/293][r949]) | NOT DOCUMENTED | NOT DOCUMENTED | NOT DOCUMENTED |
| F4. Underpayment / doubt | When unsure whether zakat was paid, follow the dominant estimate; with none, pay in full ([Radd 2/295][r951]). Shortfall handling: NOT DOCUMENTED | NOT DOCUMENTED | NOT DOCUMENTED | NOT DOCUMENTED |
| F5. Missed zakat stays owed | Stays in the liability (dhimma). Discharged only on delivery; setting it aside is not enough ([Radd 2/260][r916], [2/270][r926]) | Treated as a debt ([al-Dhakhira][dhakhira]); explicit make-up rule: NOT DOCUMENTED | Delay after the ability to pay makes the payer liable for any loss ([Tuhfa 3/298–302][tuhfa], tool summary) | NOT DOCUMENTED (see the contemporary Ibn 'Uthaymin entry) |
| F6. Does unpaid zakat reduce later years? | **Yes**: a nisab unpaid for two years owes nothing in the second year ([Radd 2/260][r916]) | Ibn al-Qasim: yes, prior zakat is a debt that cancels zakat on the cash it covers. Ashhab: treat it as an ordinary debt ([al-Dhakhira][dhakhira]). Which is mashhur: NOT DOCUMENTED | General rule: NOT DOCUMENTED. In the dimar case only, past years are paid "provided the zakat does not reduce the nisab" ([Mughni al-Muhtaj 2/122–123][mm]) | NOT DOCUMENTED |

### G. Rate, calendar and valuation

| Ruling | Hanafi | Maliki | Shafi'i | Hanbali |
|---|---|---|---|---|
| G1. Rate | 2.5% ([Radd 2/298][r954]). Abu Hanifa: no zakat on the excess above nisab until it reaches 40 dirhams (awqas) ([2/305][r961]); contemporary use of this rule: NOT DOCUMENTED | 2.5% ([al-Jaziri 1/546][j544]) | 2.5% ([al-Jaziri 1/546][j544]) | 2.5%, i.e. divide by 40 ([al-Qu'aymi p. 206][quaymi]) |
| G2. Lunar hawl | Lunar, about 354 days ([Radd 2/294–295][r950]) | Lunar per al-Kharashi 2/162, cited by [Dar al-Ifta 8124][ifta8124] (*secondary*) | Lunar per Fatawa al-Subki 1/207, cited by [Dar al-Ifta 8124][ifta8124] (*secondary*) | Lunar per Ibn 'Adil, al-Lubab 3/334, cited by [Dar al-Ifta 8124][ifta8124] (*secondary*) |
| G3. Valuation date | NOT DOCUMENTED (Abu Hanifa vs Sahibayn on the day of value not read) | Mudir: yearly valuation ([al-Jaziri 1/552][j550]). Exact day: NOT DOCUMENTED | **End of hawl** ([Tuhfa][tuhfa]; [Rawda 2/212, 2/267][rw611]) | **End of hawl** (al-Mughni 4/249 via [IslamQA 65515][iq65515], *secondary*) |
| G4. Valuation currency | **CONFLICT**: owner's choice of gold or silver ([Radd 2/298][r954]) vs the most beneficial to the poor ([2/303][r959]) | NOT DOCUMENTED. Mudir's deferred receivables are converted through goods into gold or silver ([al-Jaziri 1/552][j550]) | The currency the goods were bought with. Bought with goods or an unknown currency: the dominant local currency. Bought with both metals: whichever is better for the poor ([Tuhfa][tuhfa]) | NOT DOCUMENTED |

## Contemporary applications stay separate from the schools

None of these rows is a classical madhhab position. School affiliation is given only where the source declares it, and individual scholars are labelled as individuals.

| Topic | Documented contemporary positions |
|---|---|
| **Gram weights** | 85 g gold / 595 g silver from a 4.25 g mithqal and 2.975 g dirham ([Islamweb][iw]; Shafi'i-oriented [SeekersGuidance, Badhib][sgb]). 87.48 g / 612.36 g (7.5 / 52.5 tola) from Hanafi-affiliated Sh. Ilyas Patel, who cites no classical source ([Qibla][qibla]). **92 g gold** is Ibn Baz's **individual** figure ([binbaz 18047][bb18047]). Dar al-Ifta Egypt: 85 g of **21-karat** gold, following the Hanafi alloy rule, vs ≈97.14 g of 21-karat on the Shafi'i/Hanbali pure-metal rule ([fatwa 21692][ifta21692]). The 96 g figure in al-Fiqh al-Manhaji: NOT DOCUMENTED |
| **Paper money's status and nisab metal** | IIFA Res. 21 (9/3), 1986: paper money takes the rulings of gold and silver, with no metal named ([IIFA][iifa21]). MWL Fiqh Council Res. 6 and the Saudi Council of Senior Scholars: "the lower of the two nisabs" ([MWL via Shamela 968][mwl]; [IslamQA 220039][iq220039], *secondary*). Saudi Permanent Committee: paper money and trade-goods value must be combined with gold ([same][iq220039]). Ibn Baz (**individual**, 1400 AH): lower of the two, specified as 56 silver riyals ([binbaz 5774][bb5774]). Hanafi-affiliated Patel uses silver ([Qibla][qibla]). The Shafi'i-oriented SeekersGuidance lists gold, silver and "lower of the two" without binding any ([SeekersGuidance][sgb]). Jordan Iftaa: paper money takes the rulings of gold and silver, with no metal named ([islamqa.org/shafii][jordan]). Maliki bodies: NOT DOCUMENTED |
| **Bank accounts** | IIFA Res. 143 (1/16), 2005: current accounts are zakatable even if earmarked for a future need, except debt repayment; investment and restricted accounts are zakatable on balance and profit ([IIFA 143][iifa143]). Hanafi view on combining cash with gold by value, from a contemporary source: NOT DOCUMENTED |
| **Long-term / instalment debts** | Hanafi-affiliated Mufti Zakaria Makada: **all** debts are deducted, immediate or deferred. He calls Mufti Muhammad Shafi's current-instalment limit business advice, not the Hanafi ruling ([Muftionline][mfo]). SeekersGuidance Hanafi: deducting either the next payment or a year's payments is valid; the next payment is "better for the poor" ([SG Hanafi][sgh]). Mufti Taqi Usmani's text and the Kuwait zakat symposia: NOT DOCUMENTED |
| **Receivables** | IIFA Res. 1 (1/2): solvent, willing debtor, pay every year. Insolvent or delaying debtor, pay one year after receipt (that clause is truncated on the page) ([IIFA][iifa1]) |
| **Shares** | IIFA Res. 28 (3/4): the company pays on shareholders' behalf where required, using khulta reasoning. Otherwise trading holders pay 2.5% of market value; income holders pay on dividends ([IIFA 28][iifa28]). IIFA Res. 121 (3/13): an income holder pays on his share of zakatable company assets if known, otherwise 2.5% of income a lunar year after receipt ([IIFA 121][iifa121]). Hanafi-affiliated Darul Iftaa Leicester: similar split, with full market value if company data are missing ([Darul Iftaa][dil]) |
| **Pensions and end-of-service pay** | IIFA 143: not zakatable during service (incomplete ownership); zakatable once calculated and paid. Saving awards under the employee's control: ordinary zakat; otherwise one year on receipt ([IIFA 143][iifa143]). Darul Uloom Deoband (Hanafi): no zakat on an unwithdrawn provident fund or gratuity until withdrawn ([Deoband][deo]). Other schools' bodies: NOT DOCUMENTED |
| **Blocked funds and deposits** | IIFA 143: restricted accounts are zakatable whoever imposed the restriction. Security and tender deposits owe one year on refund ([IIFA 143][iifa143]). Treating frozen accounts as classical mal dimar is an analogy **no source read makes** |
| **Rented property** | IIFA Res. 2 (2/2), 1985: no zakat on the leased building; 2.5% on rent after a year from **actual receipt**; no nisab stated ([IIFA 2][iifa2]) |
| **Crypto** | IIFA Res. 237 (8/24), 2019: ruling **postponed** ([IIFA 237][iifa237]). Every school: NOT DOCUMENTED |
| **Jewellery (individual view)** | Ibn Baz (**individual**, contrary to the Hanbali zahir al-madhhab): worn gold jewellery is zakatable at nisab after a lunar year ([binbaz 837][bb837]) |
| **Missed zakat (individual view)** | Ibn 'Uthaymin (**individual**, no madhhab named): pay every past year at 2.5%; a year below nisab owes nothing and restarts the hawl ([IslamQA 69940][iq69940]) |

## What al-Ijma' actually fixes, and what only looks fixed

Ibn al-Mundhir's *al-Ijma'* was read in full for Kitab al-Zakat. The edition is Fu'ad 'Abd al-Mun'im Ahmad (Dar al-Muslim, 2004), via [OpenITI][ijma]; page numbers come from the file's markers. It reports these consensus points:

| No. | Page | Consensus reported |
|---|---|---|
| 97 | 46 | No zakat below five awaq |
| 98 | 46 | **5 dirhams are due on 200 dirhams**: the 2.5% rate, stated for silver only |
| 99 | 46 | Gold of 20 mithqal **"whose value is 200 dirhams"** is zakatable; al-Hasan al-Basri alone held 40 dinars |
| 100 | 46 | Nothing is due below 20 mithqal and below 200 dirhams in value |
| 103 | 47 | Zakat is due once a hawl passes over the wealth |
| 104 | 47 | Payment after the hawl is valid |
| 115 | 48 | Goods turned over for trade owe zakat once a hawl passes; no dissenter named |

Dar al-Ifta Egypt cites the hawl consensus at the same p. 47 ([fatwa 8124][ifta8124]). Al-Qahtani cites the gold items at pp. 53–54, probably another edition ([Zakat al-Athman][qahtani]).

Three cautions follow from the text itself.

- **The gold entry is conditional.** It ties 20 mithqal to a value of 200 dirhams, so it does not report consensus on 20 mithqal independent of silver value. Ibn Qudama is quoted (al-Mughni 4/212–213, secondary via [al-Qahtani][qahtani]) as saying "most jurists" fix gold at 20 mithqal regardless of value. He records Ata', Tawus and al-Zuhri as tying it to 200 dirhams.
- **No entry gives 2.5% for gold specifically.**
- **No consensus entry exempts the personal-use home, mount or clothing.** *Al-Ishraf* was not read.

Two other consensus reports were documented:

- **Ibn Rushd** reports consensus that when a below-nisab holding is completed by a gain that is not profit, the hawl starts **from the day it was completed** ([Bidaya 2/33][bidaya]).
- **Ibn Qudama** is quoted as knowing no disagreement on two points: no early payment before owning a nisab ([IslamOnline][iot]), and adding trade-goods value to the metals ([IslamQA 220039][iq220039]). Both quotations are secondary.

A further set of rules has **documented agreement among the four schools, shown school by school, but no ijma' citation behind it**:

- **The 2.5% rate.** Shown in each column of G1.
- **A hawl is required.** Shown in each column of B1. The schools differ on how it is measured.
- **The lunar calendar.** Hanafi directly. The other three only through Dar al-Ifta's secondary citations; no classical ijma' text on the calendar was found.
- **Trade goods are zakatable.** Hanafi, Maliki and Shafi'i texts on intention; Hanbali on value.
- **No ta'jil before a nisab is owned.** Hanafi and Shafi'i texts, plus the secondary Ibn Qudama report.

**Purity is a real split, not consensus.** The Hanafis count gold-dominant alloy as gold. Shafi'is and Hanbalis count only pure metal ([Dar al-Ifta 21692][ifta21692]). The Malikis accept debased coins that circulate as full ([Dasuqi][dasuqi]).

Several claims often made about consensus are **NOT DOCUMENTED** here: Ibn Hazm's *Maratib al-Ijma'* (including his reported dissent on the gold nisab and the Zahiri dissent on trade goods), Ibn 'Abd al-Barr, and al-Nawawi's cross-school ijma' statements. Al-Majmu''s "bila khilaf" refers to agreement inside the Shafi'i school only.

## NOT DOCUMENTED / CONFLICT list by madhhab

Each item names the source most likely to close it.

**Hanafi:**

- CONFLICT G4, valuation currency: Radd 2/298 (owner's choice) vs 2/303 (anfa' lil-fuqara'). Re-read both pages in print.
- CONFLICT E2, usurped money: Radd 2/260 vs OpenITI 2/266 (bayyina clause).
- Re-verify B2: does a debt arising mid-year cut the hawl? Radd 2/263 vs 2/264 and 2/302.
- NOT DOCUMENTED:
  - gram weights in a classical text; the metal that sets the paper-money nisab, classically and in an official Deoband or Darul Iftaa fatwa
  - a mid-year exchange of cash for gold or trade goods, which needs an explicit istibdal text
  - the firar ruling (cut off at OpenITI 2/284)
  - the mu'tamad on deferred debts generally; instalment deduction in Taqi Usmani's own text; nafaqa debts
  - gemstones; rental income; tools and furniture
  - insolvent or denying debtors
  - khulta in cash; frozen accounts; crypto
  - shortfall handling; the valuation day (Abu Hanifa vs Sahibayn on the paying-value page); the exchange rate used
  - whether contemporary muftis apply the 40-dirham awqas rule
- The page-scheme mismatch between the Halabi-mapped and OpenITI Radd numbers needs a print reconciliation.

**Maliki** (the thinnest column):

- CONFLICT D2, jewellery for rent (al-Dhakhira text vs tool summary).
- Flag D6: muhtakir "one year" vs "all years" on al-Jaziri 1/552.
- NOT DOCUMENTED:
  - from a primary text: the 10:7 ratio, gram weights and the paper-money metal; combining method (parts vs 1 dinar = 10 dirhams); a pure mid-year dip in cash; exchanging cash for cash or gold
  - cash firar; joining two below-nisab cash gains
  - instalment debts; whether the offsetting goods must have been held a year
  - jewellery kept as savings or dowry; jewellery valuation; gemstones; rent income
  - qard vs thaman receivables in Khalil
  - pensions and blocked funds
  - fawr; ta'jil in a primary text (Khalil's "bi-ka-shahr"); over- and underpayment
  - which of Ibn al-Qasim or Ashhab is mashhur on prior zakat as a debt
  - valuation day, metal and price
  - every contemporary Maliki body (Morocco, Mauritania, UAE, Bin Bayyah)
- Fastest closure: the Dasuqi OpenITI file (zakat chapter, vol. 1), al-Jaziri 1/547, Mawahib or Minah al-Jalil.

**Shafi'i:**

- NOT DOCUMENTED:
  - a primary text on purity (maghshush) and on combining trade goods with cash
  - the verified Mukhtasar Tuhfa wording on exchange "to evade" (superseded in practice by Mughni al-Muhtaj 2/78, but unreconciled)
  - the debt-does-not-prevent rule read directly in the Minhaj, Tuhfa or Nihaya
  - salary deposits specifically, as distinct from gifts and purchases
  - jewellery israf and hoarding; gemstones; rented property
  - receivables in a primary text
  - full ownership as a definition
  - explicit fawr; ta'jil reclaim conditions; over- and underpayment
  - the general rule on whether unpaid zakat reduces later years (ta'alluq bil-'ayn)
  - an explicit lunar text
  - currency conversion for paper money
  - JAKIM, MUI, Hadramawt and Jordan positions on the nisab metal
  - the al-Fiqh al-Manhaji gram figure

**Hanbali:**

- NOT DOCUMENTED:
  - the 85/595 g figures in a Hanbali or official source
  - al-Insaf's "al-madhhab" label on combining gold and silver
  - debt on apparent wealth; the human-claimant condition
  - jewellery for rent or savings; prohibited jewellery; gemstones
  - trade-goods intention conditions and the al-ahazz valuation currency
  - personal-use and rented property
  - the solvent-debtor rule in the Kashshaf or Muntaha text itself
  - pensions and blocked accounts
  - the ta'jil maximum (one vs two years); over- and underpayment
  - missed zakat and its effect on later years (the Mughni passage on someone who owns a nisab and did not pay it for years)
  - a classical lunar text
  - the valuation currency
  - Permanent Committee rulings on bank balances, shares and pensions
- Fastest closure: the Kashshaf and Sharh al-Muntaha OpenITI files already downloaded.

**Cross-school:**

- Gemstones and pearls (all four).
- Instalment debts (all four, classically).
- The Kuwait Zakat House symposia, AAOIFI SS35, IIFA 120 (3/13), and the year of the MWL resolution.
- Ibn Hazm and Ibn 'Abd al-Barr ijma' statements.
- Who established the 4.25 g vs 4.374 g mithqal.

## App data inputs per ruling

The engine needs these inputs whatever madhhab the user chooses: the **user's madhhab**, the hijri calendar, and the server-sourced price and rate snapshot on each due date.

| Ruling | Data inputs | Madhhab-dependent behaviour |
|---|---|---|
| A1–A4 Nisab | Gold and silver weight in grams and **karat/purity** per holding; nisab gram constants (once the team fixes a sourced figure); gold and silver price on the due date | Hanafi: gold-dominant alloy counts as gold; Shafi'i/Hanbali: pure content only; Maliki: circulation test. Exact (Shafi'i, Hanafi) vs one-to-two-grain tolerance (Hanbali) |
| A5 Paper-money metal | Gold and silver price on the due date; the team-chosen contemporary authority per madhhab | No classical answer in any school. Must be a recorded team or mufti decision, not inferred |
| A6–A7 Combining | Per-asset values on the due date, by asset class (cash, gold, silver, trade stock) | Hanafi by value; Hanbali by parts; Shafi'i none; Maliki blocked (method NOT DOCUMENTED) |
| B1–B2 Persistence | **Daily (or every-transaction) balance history**; the nisab threshold per day | Hanafi checks the two ends only; Shafi'i/Hanbali check every point (Hanbali ignores dips shorter than a day) |
| B3–B4 Exchange | Transaction type for each conversion (currency exchange, gold purchase, trade-stock purchase); whether the purchase was paid from cash on hand or on credit | Shafi'i restarts the hawl on currency exchange; Hanbali keeps it for gold↔silver and trade; Hanafi and Maliki blocked for cash |
| B5–B6 Income and profit | **Acquisition date and source type of each inflow** (salary, gift, inheritance, trade profit, business capital); whether profit was converted to cash mid-year | Hanafi uses one rolling hawl; Maliki, Shafi'i and Hanbali track a hawl per deposit, with Shafi'i and Hanbali joining deposits for the nisab |
| C1–C2 User debts | Debt amount; creditor type (human vs vow or kaffara); **due amounts and instalment schedule**; deferred-mahr flag; non-zakatable goods available to offset (Maliki) | Shafi'i ignores debts; Maliki offsets against cash only after other goods; Hanafi deducts claimant debts; Hanbali deducts due or deferred debts. Instalment rule blocked classically |
| C3–C4 Receivables | Amount, debtor solvency and acknowledgement, loan vs sale price vs mahr type, due date, **collection dates and amounts** | Hanafi strong, medium and weak categories; Maliki one year on receipt or yearly (mudir); Shafi'i and Hanbali past years |
| D1–D4 Jewellery | Item weight, karat, wearer, use (worn, rent, savings, trade), broken or intact, permitted or prohibited | Hanafi zakatable; others exempt when worn and permitted; Maliki rent CONFLICT; gemstones blocked |
| D5–D8 Trade and property | Acquisition method (purchase, gift, inheritance), **trade intention at acquisition**, mudir vs muhtakir flag (Maliki), market value on the due date, rental vs personal-use flag | Shafi'i year-end-only nisab; Maliki muhtakir pays on sale; rented building blocked classically (IIFA 2/2 is contemporary only) |
| E1–E3 Ownership | **Ownership share** for joint accounts; account restrictions or freezes; pension withdrawal status; recovered-funds date | Shafi'i khulta combines partners; Maliki and Hanbali count each share separately; Hanafi blocked. Dimar: Hanafi none, Maliki one year, Shafi'i and Hanbali all past years |
| F1–F4 Timing | Due date; payment records with dates and amounts; advance payments and the hawl they apply to | Shafi'i rejects ta'jil beyond one year; Hanafi allows several years and credits overpayment forward; Maliki allows about a month; other over- and underpayment rules blocked |
| F5–F6 Missed zakat | Unpaid zakat per past hawl | Hanafi deducts prior unpaid zakat from later bases; Maliki is split; Shafi'i and Hanbali blocked |
| G1–G4 Rate and valuation | Lunar due dates; **metal price and exchange rate on the hawl due date**; the original purchase currency of trade goods (Shafi'i) | Rate fixed at 2.5%; Hanafi awqas application blocked; valuation currency CONFLICT (Hanafi) or blocked (Maliki, Hanbali) |

## Team decisions recorded

These are the team's own product decisions. They are not research findings.

- The **madhhab is selected only when a user opts into the zakat service**, because not all Sure users are Muslim.
- The app offers **the four madhhabs only, with no country profiles**.
- The hawl is computed on the **lunar (hijri) year only**.
- The **zakat amount is fixed on the due date**. Any increase after that date waits for the next lunar hawl.
- **No fiqh assumptions are made.** Rules marked NOT DOCUMENTED or CONFLICT above are **not applied**. The engine blocks or defers those cases instead of guessing.
- **Exchange rates and gold and silver prices come only from a trusted server-side external service, never from the client.** The fallback order is:
  1. the primary service;
  2. the last valid cached state, within its TTL and invalidation rules;
  3. a fallback service;
  4. otherwise, **hold the process** and do not compute.
- The team **consulted contemporary muftis by phone**, and those consultations informed these decisions. *Mufti names and consultation dates are to be added by the team.*

## Conclusion

The matrix shows the work is mostly about wiring documented rules correctly rather than settling fiqh. Even the most common user action, receiving a salary, runs through three different hawl models. A Hanafi user and a Shafi'i user with identical bank histories can owe different amounts in the same year because of how a single mid-year dip and a car-loan balance are treated.

The no-assumption rule has a concrete cost. Under current documentation a **Maliki user cannot be served end to end**, because gold-silver combining and cash exchange rules are missing for that school. The **paper-money nisab metal has no classical answer in any school**, so it must rest on a named contemporary authority recorded alongside the mufti consultations. The quickest route to a shippable engine is targeted reading of the OpenITI files already downloaded (Dasuqi for the Maliki gaps, Kashshaf for the Hanbali ones), plus a print check of every Radd page number, before any of these cells are switched on.

<!-- Reference links -->
[r916]: https://shamela.ws/book/21613/916
[r917]: https://shamela.ws/book/21613/917
[r919]: https://shamela.ws/book/21613/919
[r920]: https://shamela.ws/book/21613/920
[r926]: https://shamela.ws/book/21613/926
[r928]: https://shamela.ws/book/21613/928
[r949]: https://shamela.ws/book/21613/949
[r950]: https://shamela.ws/book/21613/950
[r951]: https://shamela.ws/book/21613/951
[r954]: https://shamela.ws/book/21613/954
[r958]: https://shamela.ws/book/21613/958
[r959]: https://shamela.ws/book/21613/959
[r961]: https://shamela.ws/book/21613/961
[raddo]: https://raw.githubusercontent.com/OpenITI/1275AH/master/data/1252IbnCabidinDimashqi/1252IbnCabidinDimashqi.RaddMukhtar/1252IbnCabidinDimashqi.RaddMukhtar.Shamela0021613-ara1
[j537]: https://shamela.ws/book/9849/537
[j544]: https://shamela.ws/book/9849/544
[j550]: https://shamela.ws/book/9849/550
[j551]: https://shamela.ws/book/9849/551
[j552]: https://shamela.ws/book/9849/552
[j553]: https://shamela.ws/book/9849/553
[dhakhira]: https://islamweb.net/ar/library/content/92/302/النظر-الثالث-في-الموانع
[dasuqi]: https://raw.githubusercontent.com/OpenITI/1250AH/master/data/1230IbnAhmadDasuqi/1230IbnAhmadDasuqi.HashiyatCalaSharhKabir/1230IbnAhmadDasuqi.HashiyatCalaSharhKabir.Shamela0021604-ara1
[ifta15928]: https://www.dar-alifta.org/ar/fatwa/details/15928/
[rw611]: https://shamela.ws/book/499/611
[rw656]: https://shamela.ws/book/499/656
[rw665]: https://shamela.ws/book/499/665
[rw666]: https://shamela.ws/book/499/666
[rw672]: https://shamela.ws/book/499/672
[mt413]: https://shamela.ws/book/20/413
[mt425]: https://shamela.ws/book/20/425
[mm]: https://raw.githubusercontent.com/OpenITI/1000AH/master/data/0977KhatibShirbini/0977KhatibShirbini.MughniMuhtaj/0977KhatibShirbini.MughniMuhtaj.Shamela0011444BK2-ara1
[majmu]: https://raw.githubusercontent.com/OpenITI/0700AH/master/data/0676Nawawi/0676Nawawi.Majmuc/0676Nawawi.Majmuc.Shamela0002186-ara1
[tuhfa]: https://islamweb.net/ar/library/content/20/2510/فصل-في-زكاة-التجارة
[mg994]: https://shamela.ws/book/8463/994
[mg1000]: https://shamela.ws/book/8463/1000
[insaf]: https://raw.githubusercontent.com/OpenITI/0900AH/master/data/0885CalaDinMardawi/0885CalaDinMardawi.Insaf/0885CalaDinMardawi.Insaf.Shamela0021609-ara1
[insaf1249]: https://shamela.ws/book/21609/1249
[kashshaf]: https://raw.githubusercontent.com/OpenITI/1075AH/master/data/1051IbnYunusBuhutiHanbali/1051IbnYunusBuhutiHanbali.KashshafQinac/1051IbnYunusBuhutiHanbali.KashshafQinac.Shamela0021642-ara1
[quaymi]: https://shamela.ws/book/139/200
[zawaid]: https://shamela.ws/book/808/213
[bidaya]: https://raw.githubusercontent.com/OpenITI/0600AH/master/data/0595IbnRushdHafid/0595IbnRushdHafid.BidayatMujtahid/0595IbnRushdHafid.BidayatMujtahid.Shamela0021739-ara1
[ijma]: https://raw.githubusercontent.com/OpenITI/0325AH/master/data/0319IbnMundhirNaysaburi/0319IbnMundhirNaysaburi.Ijmac/0319IbnMundhirNaysaburi.Ijmac.Shamela0012445-ara1
[qahtani]: https://usul.ai/t/zakat-al-athman/12
[iq144734]: https://islamqa.info/ar/answers/144734
[iq220039]: https://islamqa.info/ar/ref/220039
[iq65515]: https://islamqa.info/ar/answers/65515
[iq69940]: https://islamqa.info/ar/answers/69940
[iod]: https://fiqh.islamonline.net/%D8%A7%D9%84%D8%B2%D9%83%D8%A7%D8%A9-%D9%81%D9%8A-%D8%A7%D9%84%D8%AF%D9%8A%D9%86/
[iot]: https://fiqh.islamonline.net/%D8%A7%D9%84%D8%B2%D9%83%D8%A7%D8%A9-%D8%AC%D9%88%D8%A7%D8%B2-%D8%AA%D8%B9%D8%AC%D9%8A%D9%84%D9%87%D8%A7-%D9%82%D8%A8%D9%84-%D8%AA%D9%85%D8%A7%D9%85-%D8%AD%D9%88%D9%84%D9%87%D8%A7/
[ionisab]: https://fiqh.islamonline.net/%D8%A7%D9%84%D9%86%D8%B5%D8%A7%D8%A8-%D8%A3%D8%AB%D9%86%D8%A7%D8%A1-%D8%A7%D9%84%D8%AD%D9%88%D9%84/
[ifta21692]: https://dar-alifta.org/ar/fatwa/details/21692/
[ifta8124]: https://www.dar-alifta.org/ar/Fatwa/Details/19862
[iw]: https://islamweb.net/ar/print.php?id=245155
[sgb]: https://seekersguidance.org/answers/shafii-fiqh/how-is-zakat-on-wealth-calculated-shaykh-dr-muhammad-abu-bakr-badhib/
[jordan]: https://islamqa.org/shafii/darul-iftaa-jordan/228780/paper-currency-takes-the-rulings-of-gold-and-silver/
[qibla]: https://islamqa.org/hanafi/qibla-hanafi/34746/the-minimum-zakatable-amount-nisab/
[mfo]: https://islamqa.org/hanafi/muftionline/114380/which-type-of-debts-will-be-deducted-when-calculating-zakaat/
[sgh]: https://seekersguidance.org/answers/hanafi-fiqh/can-i-deduct-up-to-a-year-worth-of-long-term-debt-payments-when-calculating-zakat/
[dil]: https://islamqa.org/hanafi/daruliftaa/8498/zakat-on-shares/
[deo]: https://islamqa.org/hanafi/darulifta-deoband/110433/zakah-on-unwithdrawn-provident-fund/
[bb18047]: https://binbaz.org.sa/fatwas/18047/نصاب-الذهب-والفضة
[bb5774]: https://binbaz.org.sa/fatwas/5774/مقدار-نصاب-العملة-الورقية
[bb837]: https://binbaz.org.sa/fatwas/837/حكم-زكاة-الحلي-الملبوس
[mwl]: https://shamela.ws/book/968/1830
[iifa1]: https://iifa-aifi.org/en/32192.html
[iifa2]: https://iifa-aifi.org/en/32196.html
[iifa21]: https://iifa-aifi.org/en/32270.html
[iifa28]: https://iifa-aifi.org/en/32294.html
[iifa121]: https://iifa-aifi.org/en/32840.html
[iifa143]: https://iifa-aifi.org/en/32897.html
[iifa237]: https://iifa-aifi.org/en/33163.html
