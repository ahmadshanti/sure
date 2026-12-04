# Report 3 — A fixed obligations ledger protects zakat from recalculation

> Translated from the team's Arabic research report. Quotes from Arabic fatwas are translated into English; check the original page before showing a quote in the UI. The original notes were fetched through a summarising tool, so quotes should be matched against the source page. This calculator is an estimate that shows documented scholarly views. It is not a fatwa.

## Summary

- Zakat that has become due is a **fixed debt. It does not lapse with time, and repentance does not erase it.** All fetched sources agree: Ibn Uthaymin, the Permanent Committee, Ibn Baz, al-Nawawi, the Hanafis, Egypt's Dar al-Ifta and NZF.
- Every past hawl is calculated with **the wealth on the day it completed and that day's nisab** — not today's balance or today's price.
- Zakat is due **immediately** when the hawl completes. In the default profile it may not be delayed to Ramadan, except for a short time or with a valid excuse.
- **Paying early** is allowed by the majority once the user owns the nisab, even in monthly instalments. The total paid early is subtracted from the amount due on the completion day. Paying early **does not change** the hawl date.
- If too little was paid, the difference must be paid — even if the difference alone is below the nisab.
- If too much was paid, the extra is **charity** in the default profile (Ibn Uthaymin), unless it was intended as early payment. Al-Buhuti and Egypt's Dar al-Ifta count it towards next year.
- **Engineering consequence for Sure.** Sure recalculates balances when old records are edited, deleted or imported. So the calculator must **separate "the calculation" from "the obligation"**:
  - Balances change whenever the user wants.
  - The obligation is **frozen in a snapshot** for each hawl on the day it completes.
  - Any later change becomes a **difference entry** (arrears or overpayment). History is **never rewritten silently**.
- Everything else — the monthly split, the Hijri hawl date — is a planning tool and must be labelled as an estimate.

## 1. Missed zakat for several years: each hawl is calculated on its own day, and the debt does not lapse

**Staying owed is agreed upon.**
- IslamQA quotes Ibn Uthaymin: repentance removes God's right, "but the second right remains — the right of the zakat recipients, the poor and others", and "nothing of that zakat lapses". It refers to his Majmu' Fatawa 18/211 and 18/214 ([IslamQA 69940](https://islamqa.info/ar/answers/69940)).
- It quotes the Permanent Committee (Fatawa Islamiyya 2/95): whoever delays without excuse is sinful, must repent, and must pay it "even if he has delayed it for a number of years" ([IslamQA 21715](https://islamqa.info/en/answers/21715)).
- Al-Nawawi in al-Majmu' 5/302: "if years pass without him paying their zakat, he must pay zakat for all of them" ([IslamQA 99400](https://islamqa.info/ar/answers/99400)).
- Ibn Baz told someone repenting to "estimate the past and pay zakat for what has passed" from his present wealth ([binbaz 11692](https://binbaz.org.sa/fatwas/11692)).
- Hanafis: zakat is due "immediately when the hawl completes" (al-Fatawa al-Hindiyya 1/170); delaying without excuse is a sin, and the debt remains ([Darul Iftaa Zambia via islamqa.org 134555](https://islamqa.org/?p=134555); [Mufti Online 97392](https://islamqa.org/hanafi/muftionline/97392/discharging-the-zakaat-of-previous-years/)).
- Egypt's Dar al-Ifta, Ali Gomaa fatwa 6775 ([Dar al-Ifta 17423](https://www.dar-alifta.org/ar/fatwa/details/17423)).
- NZF (per the fetching tool's summary): past years' zakat "remains an outstanding debt". It is paid from the estate by the Malikis, Shafi'is and Hanbalis even without a will, and by the Hanafis from one third of the estate if there is a will ([NZF Missed Zakat Guide](https://nzf.org.uk/wp-content/uploads/2020/04/NZF_Missed-Zakat_Guide.pdf)).

**The only documented exception is narrow.** Ibn Baz on jewellery: "there is no zakat on it for the past years, if she did not know zakat was due on jewellery until now" ([binbaz 5760](https://binbaz.org.sa/fatwas/5760)). This is about jewellery when the ruling was unknown. Do not generalise it to cash. It can be an informational note in the jewellery module only.

**How each year is calculated.**
- Ibn Uthaymin: "he estimates his wealth each year and pays zakat at one quarter of a tenth". If the wealth was below the nisab in a year, "there is no zakat for that year" ([IslamQA 69940](https://islamqa.info/ar/answers/69940)).
- For shares and cash missed for more than ten years, IslamQA uses the value "at the end of the hawl", and says: "the capital with which the shares were bought does not matter" ([IslamQA 99400](https://islamqa.info/ar/answers/99400)).
- Zakat is due every year on all savings, "not only on that year's money" ([IslamQA 157638](https://islamqa.info/ar/answers/157638)).
- NZF's method (per the summary): find the first day the wealth reached the nisab, then value the wealth on each Hijri anniversary **at that day's historical prices and historical nisab** ([NZF](https://nzf.org.uk/wp-content/uploads/2020/04/NZF_Missed-Zakat_Guide.pdf)).
- This is exactly what Sure needs: a **historical silver price series** indexed by date and currency.
- Note: IslamQA itself gives the silver nisab as 597 g in 69940 and 595 g in 99400. The default profile chose 595 g.

**Are the first year's arrears deducted from the second year's base? This is a real disagreement.**
- **View 1: deduct.**
  - SeekersGuidance attributes it to Ibn Abidin (Radd al-Muhtar): someone with 500 g of gold who did not pay 12.5 g in year one calculates year two on about 487.5 g ([SeekersGuidance](https://seekersguidance.org/answers/hanafi-fiqh/how-do-i-pay-zakat-from-previous-years/)).
  - Darul Iftaa Mahmudiyya Zambia: "Unpaid Zakaat will not incur further Zakaat on it" ([islamqa.org 134555](https://islamqa.org/?p=134555)).
  - NZF in its wording — though the worked table in its case study does not show the deduction, per the summary ([NZF](https://nzf.org.uk/wp-content/uploads/2020/04/NZF_Missed-Zakat_Guide.pdf)).
  - Inside the Hanafi school, Mufti Online disagrees: "The previous years outstanding zakaat will not be included in one's debts and liabilities" ([islamqa.org 97392](https://islamqa.org/hanafi/muftionline/97392/discharging-the-zakaat-of-previous-years/)).
- **View 2: do not deduct.** This is what Ibn Uthaymin's flat examples imply: "let him pay two hundred and fifty for each of the past years" on ten thousand ([IslamQA 69940](https://islamqa.info/ar/answers/69940)). Al-Mushayqih agrees in his commentary on al-Zad: "debt has no effect in removing zakat" ([islamweb 347087](https://audio.islamweb.net/audio/lectures/fulltext/347087)).
- But **there is no explicit fatwa from IslamQA or the Permanent Committee saying "arrears are not deducted"**; it is inferred from the examples.
- The practical difference is small but real. By our own calculation, a fixed balance B over five years gives **0.125B** with the flat method and about **0.1189B** with arrears deducted (1 − 0.975⁵). Deducting can also push a balance close to the nisab below it in later years.

**Conflict with the default profile in 26119.** Ibn Uthaymin's fatwa in [IslamQA 26119](https://islamqa.info/ar/answers/26119) says, on missed zakat: "after deducting each year's debts". This **contradicts "no debt deduction"** in the default profile. It probably falls under Ibn Uthaymin's known exception for a debt due before the zakat date ([IslamQA 120371](https://islamqa.info/ar/answers/120371)), but 26119's text does not limit it that way. Proposed decision: no deduction by default, with a labelled option "deduct debts due in each year (Ibn Uthaymin, IslamQA 26119/120371)".

**When balances are unknown: estimate, leaning to caution.**
- Ibn Uthaymin: "let him estimate the amount of zakat as best he can … God does not burden a soul beyond its capacity" ([IslamQA 69940](https://islamqa.info/ar/answers/69940)), and "if you do not know the exact amount, estimate it" ([IslamQA 26119](https://islamqa.info/ar/answers/26119)).
- The Committee: he pays until he is fairly sure that what he paid covers the amount due ([IslamQA 21715](https://islamqa.info/en/answers/21715)).
- Ibn Baz on the number of years: "if you think it was five, pay for five" ([binbaz 11692](https://binbaz.org.sa/fatwas/11692)).
- Egypt's Dar al-Ifta adds an important balance: "the default is that one owes nothing … except with certainty that the wealth reached the nisab", and "it is better to round the wealth up" ([Dar al-Ifta 17423](https://www.dar-alifta.org/ar/fatwa/details/17423)).
- If the day is unknown, NZF's rule: choose the most likely day of the month, or the first of the month as a precaution. If the month is unknown, choose a Hijri date and keep it every year ([NZF](https://nzf.org.uk/wp-content/uploads/2020/04/NZF_Missed-Zakat_Guide.pdf)).

**At what value is it paid today?**
- For cash, the debt is fixed as an amount in the account's currency on the due date — as in Ibn Uthaymin's example "250 for each year" ([IslamQA 69940](https://islamqa.info/ar/answers/69940)).
- For gold, the obligation is a part of the gold itself; if paid in cash, it is valued **at the price on the day of payment**, not past years' prices ([IslamQA 643668](https://islamqa.info/ar/answers/643668)).
- The price on the due date still decides whether the nisab was reached that year.

## 2. Immediacy: the hawl creates the debt on its day; delay is labelled, never erased

**The default profile is strict.**
- IslamQA quotes the Permanent Committee: zakat is paid "as soon as it becomes due", and delaying it to Ramadan "is not permissible unless the period is very short" (Committee fatwas 9/392). If the hawl completes in the second half of Sha'ban, delaying to Ramadan is fine. Whoever delays without excuse "is sinning" ([IslamQA 13981](https://islamqa.info/en/answers/13981)).
- Valid excuses (Committee fatwas 9/398) are an open list: no poor people at the time, inability to reach them, money not available ([IslamQA 13981](https://islamqa.info/en/answers/13981)).
- Ibn Baz, Ibn Qa'ud and Ibn Ghudayyan in the Committee confirmed that delay after the hawl completes is not allowed. Ibn Uthaymin: if your hawl completes in Rajab or Muharram, pay in that month. Al-Nawawi attributes immediacy to Malik, Ahmad and the majority ([IslamQA 169899](https://islamqa.info/en/answers/169899)).
- Someone who did not know the ruling and delayed to Ramadan thinking it was allowed: no sin for the past and nothing to make up for the delay itself, but this year they pay in the month it falls due ([IslamQA 169899](https://islamqa.info/en/answers/169899)).

**Egypt's Dar al-Ifta agrees on immediacy, with a limited exception.**
- No delay is allowed "unless it is in the interest of the poor", not "out of procrastination or laziness by the rich".
- "It is not permitted to pay zakat in instalments after it falls due, except in the interest of its recipients or because the payer is in difficulty." Someone whose money arrives in stages pays each part when it is available.
- A monthly instalment plan after the due date without one of these two reasons was rejected ([Dar al-Ifta 15568](https://www.dar-alifta.org/ar/fatwa/details/15568/)).
- IslamQA 52852 separates the two: monthly instalments **before** the due date are allowed; instalments **after** it are a delay, which Ibn Qudamah reports Ahmad forbade ([IslamQA 52852](https://islamqa.info/en/answers/52852/can-you-pay-zakah-monthly)).

**Impact on the calculator.**
- The obligation is created on the day the Hijri hawl completes.
- Any unpaid part after a short grace period is labelled **"late"**, with an optional "excuse" field from the documented list.
- The amount is never reduced or cancelled by time passing.
- No source says how many days a "short period" is. The only concrete example is the second half of Sha'ban.

## 3. Early and monthly advance payments: a credit on the current hawl that does not move its date

**The condition is owning the nisab.**
- Ibn Qudamah (al-Mughni 2/495): "paying zakat early before owning the nisab is not allowed, without any disagreement we know of". Anything paid before then is charity.
- After owning the nisab, "the majority allow paying zakat early … before the year passes"; the Malikis and Zahiris disagree.
- Ibn Uthaymin (al-Sharh al-Mumti' 6/214–215): "but on condition that he has the nisab". Ibn Rajab's rule: "doing something before its cause is void; before its condition is allowed" ([IslamQA 156121](https://islamqa.info/ar/answers/156121)).
- The time elapsed does not matter: "the matter is not about the time period". He pays what he wants, then it is subtracted on the completion day and he pays the rest ([IslamQA 156121](https://islamqa.info/ar/answers/156121)).

**The maximum differs by school.**
- **Hanbalis:** up to two years — "not more than two years" (Sharh Muntaha al-Iradat 1/451), based on the hadith of al-Abbas paying early ([IslamQA 329348](https://islamqa.info/ar/answers/329348)).
- **Shafi'is:** one year. **Malikis:** a short time, about a month — per al-Mawsu'a al-Fiqhiyya as cited by IslamQA ([IslamQA 527619](https://islamqa.info/ar/answers/527619)).
- Dar al-Ifta cites al-Nawawi that most forbid more than a year, and al-Shirbini for a weak view allowing it ([Dar al-Ifta 18341](https://www.dar-alifta.org/ar/fatwa/details/18341/)).
- The Permanent Committee allows early payment "if there is a valid need" ([IslamQA 13981](https://islamqa.info/en/answers/13981)), and says explicitly: "one or two years in advance" (Committee fatwas 9/422) ([IslamQA 52852](https://islamqa.info/en/answers/52852/can-you-pay-zakah-monthly)).
- IslamQA says it is better not to pay early unless there is a benefit ([IslamQA 139580](https://islamqa.info/ar/answers/139580)).

**Monthly payment is explicitly allowed.**
- IslamQA: "If it is easier for you to pay zakat every month, fearing it will be hard to pay at the end of its year, you may do so", citing Committee fatwas 9/422, al-Mughni and Ibn Taymiyyah ([IslamQA 139580](https://islamqa.info/ar/answers/139580)).
- Egypt's Dar al-Ifta: "There is no objection … in monthly installments", provided "a final account at the end of each year" is done ([Dar al-Ifta 4585](https://dar-alifta.org/en/fatwa/details/4585/paying-zakat-on-wealth-in-monthly-installments)). Its fatwa 7503 allows early payment in one sum or instalments "on condition that the wealth is a full nisab when zakat becomes due at the end of the hawl" ([Dar al-Ifta 18351](https://www.dar-alifta.org/ar/fatwa/details/18351/)).
- AMJA: the amount "has to be accurately calculated in the Zakah due date"; if too little was paid, pay the difference; if too much, it "could be deducted from the Zakah of the next year" ([AMJA 85990](https://www.amjaonline.org/fatwa/en/85990/zakat-paid-monthly-in-advance)).
- Muslim Aid counts the extra as charity ([Muslim Aid](https://www.muslimaid.org/media-centre/blog/can-i-pay-zakat-monthly/)).

**One hawl makes new money early payment by nature.**
- Ibn Uthaymin: "when the year passes on the first salary, he pays zakat on all of it" ([IslamQA 139580](https://islamqa.info/ar/answers/139580)).
- Ibn Baz: "if you pay zakat on all of it when the year passes on the first savings, that is enough … because paying zakat before its year is complete is fine", and he advises: "you should record that in writing" ([binbaz 5789](https://binbaz.org.sa/fatwas/5789/)).
- This matches the earlier **one hawl** decision, which suits Sure's daily balances where growth and new income are mixed.

**Early payment does not move the hawl, and increases afterwards are zakatable.**
- IslamQA: "because paying zakat early does not affect the hawl date", while allowing the payer to adopt the new date permanently if they want ([IslamQA 215960](https://islamqa.info/ar/answers/215960)).
- Ibn Uthaymin: "If he pays zakat early and then the nisab increases, zakat is also due on the increase". IslamQA quotes the Committee: "whatever he paid beyond what completed its year counts as early zakat for what has not completed its year" ([IslamQA 527619](https://islamqa.info/ar/answers/527619)).
- If early zakat reached a poor person who then became rich or died, it still counts — "what matters is their state when it was given". But "if the wealth is destroyed before the due time, zakat lapses" ([Shamela 832/430](https://shamela.ws/book/832/430)).
- **No fetched source says what happens to early zakat if the hawl breaks**: is it refunded, counted for a new hawl, or does it become charity?

## 4. Overpaying and underpaying: a shortfall is a debt; an overpayment depends on intent

**A shortfall is paid without testing the difference against the nisab.**
- On crops, when the collectors estimated less than due: "the owner must pay zakat on the extra, whether or not that extra reaches the nisab" — Ibn Uthaymin, Majmu' al-Fatawa 18/64 ([IslamQA 105317](https://islamqa.info/ar/answers/105317)).
- Applying this to cash is **analogy**. The basis: the obligation is one quarter of a tenth of all the wealth, so the difference is part of it, not separate wealth to be tested on its own.

**Overpayment — three documented views.**
1. **Ibn Uthaymin:** someone who paid thinking more was due "does not count it towards next year's zakat" (Majmu' al-Fatawa 18/309); "it is charity" ([IslamQA 145087](https://islamqa.info/ar/answers/145087)). Sharh al-Muntaha agrees: "if what he paid was more than what he owed, he donated the extra" ([IslamQA 329348](https://islamqa.info/ar/answers/329348)).
2. **Al-Buhuti** (Daqa'iq Uli al-Nuha 1/452, Kashshaf al-Qina' 2/266): someone who paid early on a thousand he thought he had, which turned out to be five hundred, has paid for two years, because he intended early payment; "he does not owe zakat on what is not his". What matters is **the intention of early payment** ([IslamQA 145087](https://islamqa.info/ar/answers/145087)).
3. **Egypt's Dar al-Ifta**, fatwa 7490: "he may count the amount above what was due and subtract it from next year's zakat … on condition that his wealth is not below the nisab when the second hawl completes", on the same wealth. It cites Ibn Abidin's example — the clearest case of "wrong values" found: someone who paid zakat on five hundred that was actually four hundred has the extra counted for next year ([Dar al-Ifta 18341](https://www.dar-alifta.org/ar/fatwa/details/18341/)). Dar al-Ifta has a second fatwa (18429) on overpaying when paying on time; it was found but not read ([Dar al-Ifta 18429](https://dar-alifta.org/ar/fatwa/details/18429/)).

**A currency falling after payment creates no debt.**
- If the due amount was paid and then the currency fell, nothing more is owed, "because your liability was cleared by paying what was due" ([IslamQA 329348](https://islamqa.info/ar/answers/329348)).
- Paying in another currency counts: "zakat on money may be paid in the same currency or its equivalent in another currency", at **the highest available exchange rate** as a precaution for the poor ([IslamQA 337998](https://islamqa.info/ar/answers/337998)).
- Paying zakat on money in goods instead of money is not allowed in IslamQA's preferred view, except for need or clear benefit, as Ibn Taymiyyah, Ibn Baz and the Committee hold ([IslamQA 79337](https://islamqa.info/ar/answers/79337)).

## 5. Effect of paying zakat on next year's hawl: the breaking rule applies, but there is no text

**No fetched source discusses paying zakat itself and its effect on the next hawl.** The documented rule is general:
- Al-Nawawi: "if the nisab drops for a moment during the hawl, the hawl breaks", attributed to al-Shafi'i, Malik, Ahmad and the majority.
- Al-Buhuti: "whenever the nisab drops during part of the hawl, it breaks" ([IslamQA 99381](https://islamqa.info/ar/answers/99381)).
- But the page's examples are selling, spending and loss — not paying zakat.
- Supporting hint: Dar al-Ifta's condition "that his wealth is not below the nisab when the second hawl completes" assumes the wealth may drop below the nisab after payment and so the next hawl lapses ([Dar al-Ifta 18341](https://www.dar-alifta.org/ar/fatwa/details/18341/)).
- For the Hanafis, a drop does not break the hawl unless all wealth is lost; only the two ends count ([Shamela 9849/537](https://shamela.ws/book/9849/537)).

**Impact on the calculator.** A zakat payment is treated like any other outflow. If it takes the balance below the nisab in the default profile, the hawl breaks, and a new one starts when the balance returns to the nisab. This is a **labelled assumption**, already listed as a known limit in the nisab report.

The old Hanbali view that zakat "attaches to the wealth itself" — so it reduces the nisab, and a bare nisab with two years passed owes only one zakat — **was not verified** from al-Mughni or al-Rawd. Nor was the view that unpaid zakat is a debt that prevents zakat on hidden wealth. Nothing is built on either.

## 6. The monthly split is a savings estimate, not a debt due every month

**No source has a "monthly obligation".** Every fetched body says the amount is fixed on the day the hawl completes: AMJA ("calculated in the Zakah due date"), Dar al-Ifta ("when the hawl completes" and "final account at the end of each year") ([AMJA 85990](https://www.amjaonline.org/fatwa/en/85990/zakat-paid-monthly-in-advance); [Dar al-Ifta 18351](https://www.dar-alifta.org/ar/fatwa/details/18351/); [Dar al-Ifta 4585](https://dar-alifta.org/en/fatwa/details/4585/paying-zakat-on-wealth-in-monthly-installments)). No page from NZF, Zoya, Wahed or IFG offering a "monthly zakat estimate" was found. Musaffa and Islamic Relief only use a fixed yearly Hijri date and a yearly reminder ([Musaffa](https://academy.musaffa.com/zakat-due-date-lunar-vs-solar-year/); [Islamic Relief](https://islamic-relief.org/news/how-to-calculate-and-pay-zakat/)).

**Proposed wording.** No body has published naming guidance, so these labels are an engineering choice built from the fatwas' own words:
- **"Expected zakat when the hawl completes (estimate)"** = current zakat pool × 2.5%.
- **"Optional monthly savings amount"** = (expected − paid early) ÷ **remaining Hijri months** in the hawl.
- **"Early payments"** = the log of early payments.
- The phrase **"zakat due"** appears only on or after the completion day. Before that, avoid words like "owed", "accrued" or "due this month".
- Notice text: "Zakat is only due after a full lunar year with wealth at the nisab. Monthly figures are a planning tool; the final amount is calculated on the hawl day and may differ."
- If wealth drops below the nisab before completion, the earlier estimates were never due. Savings money not yet paid stays the owner's zakatable wealth — an undocumented inference.

## 7. Hijri dates in code, and the solar year at 2.577%

**Calendar types.** CLDR classifies Hijri calendars ([CLDR](https://cldr.unicode.org/development/development-process/design-proposals/islamic-calendar-types)):
- `islamic-civil`: tabular, a 30-year cycle, epoch on a Friday.
- `islamic-tbla`: the same but one day earlier.
- `islamic-umalqura`: deterministic Saudi administrative calendar.
- `islamic-rgsa`: Saudi sighting-based calendar; cannot be computed in advance.

ICU4J describes its algorithms as "only approximations", with civil as the default ([ICU4J](https://unicode-org.github.io/icu-docs/apidoc/dev/icu4j/com/ibm/icu/util/IslamicCalendar.html)). In an old snapshot of ICU's code, the Umm al-Qura table covers 1318–1480 AH (about 1900–2077), and silently falls back to the civil calculation outside it ([islamcal.cpp](https://fuchsia.googlesource.com/third_party/icu/+/upstream/chromium/m41/source/i18n/islamcal.cpp)). A third-party project reports that Umm al-Qura in `Intl` differed from the official tables by one day in 61 of 372 months, all between 1451 and 1465 AH; this is its own measurement, not verified ([ACCURACY.md](https://raw.githubusercontent.com/abutlb/multi-calendar-datepicker/HEAD/docs/ACCURACY.md)).

In Ruby (Sure's language), there is the gem `hijri_umm_alqura` 0.0.1 from 2013, unmaintained ([RubyGems](https://index.rubygems.org/gems/hijri_umm_alqura)), and the gem `hijri`, whose algorithm and maintenance were not checked ([rubydoc](https://www.rubydoc.info/gems/hijri/0.2.5)).

**Religious reference for the choice.**
- SeekersGuidance: "It is ideal to follow whichever method your local community follows"; it says nothing about a one- or two-day difference ([SeekersGuidance](https://seekersguidance.org/answers/zakat-shafii-fiqh/with-regards-to-calculating-the-zakat-which-app-or-website-should-we-follow-when-seeking-out-the-hijri-date/)).
- Musaffa: any Hijri date works for someone who does not know theirs, if they stick to it; the date "will not change" unless the wealth drops below the nisab ([Musaffa](https://academy.musaffa.com/zakat-due-date-lunar-vs-solar-year/)).
- Islamic Relief urges paying "on the same Islamic date every year" ([Islamic Relief](https://islamic-relief.org/news/how-to-calculate-and-pay-zakat/)).
- **No source says whether a one- or two-day difference affects the validity of zakat.**

**The solar year.**
- Egypt's Dar al-Ifta (fatwa 8124) allows the Gregorian year when needed, at "2.5 × 365 ÷ 354 = 2.577%" ([Dar al-Ifta 19862](https://www.dar-alifta.org/ar/Fatwa/Details/19862)).
- NZF attributes the permission to AAOIFI but recommends lunar ([NZF](https://nzf.org.uk/knowledge/can-a-solar-year-be-used-for-zakat-calculation/)).
- The previous report cited the IslamicMarkets summary of Standard 35: 2.577%, and 2.5775% in a leap year ([IslamicMarkets SS 35](https://islamicmarkets.com/publications/zakah-scope-of-standard)). The standard itself was not read in this round. Wahed also gives both figures ([Wahed](https://www.wahed.com/uk/guide/zakat)).
- Arithmetic: 2.5 × 365 ÷ 354 = 2.57768%, so 2.577% is **truncated**, not rounded. 2.5 × 366 ÷ 354 = 2.5847%, not 2.5775%. To match the standard, use the published numbers as they are.

## 8. What happens to a year whose zakat was paid, after its balances change?

This section links the rulings above to Sure's behaviour on edits, deletions and imports.

**Principle: every completed hawl is frozen in a snapshot.** The snapshot stores:
- start and completion dates (Hijri and Gregorian),
- the balance on the completion day,
- that day's nisab and metal price,
- the amount due,
- the payments linked to it.

The religious basis for a fixed obligation: it is a debt from the day it falls due ([IslamQA 69940](https://islamqa.info/ar/answers/69940)). The basis for keeping records: Ibn Baz's advice "you should record that in writing" ([binbaz 5789](https://binbaz.org.sa/fatwas/5789/)).

When an old record changes, the app recalculates in the background, compares with the snapshot, shows the user the difference to confirm, and then **creates a new entry without erasing the old one**. The comparison and confirmation mechanism is an engineering design, not a stated ruling.

| What recalculation reveals | Documented ruling | Proposed calculator behaviour |
|---|---|---|
| A paid hawl's amount went up (balance on the completion day is higher than recorded) | The difference is paid even if below the nisab (Ibn Uthaymin, [IslamQA 105317](https://islamqa.info/ar/answers/105317), by analogy) and does not lapse with time ([IslamQA 69940](https://islamqa.info/ar/answers/69940)) | A **"difference arrears"** entry dated to the original due date, labelled "late", with a fixed cash amount in the account's currency on the due date. The nisab is not tested on the difference |
| A paid hawl's amount went down (paid more than the new amount) | By default, charity that does not count ([IslamQA 145087](https://islamqa.info/ar/answers/145087), Ibn Uthaymin). Counts for the next hawl if the payment was labelled early payment (al-Buhuti), or in all cases provided the nisab remains (Dar al-Ifta, Ibn Abidin, [18341](https://www.dar-alifta.org/ar/fatwa/details/18341/)) | An **"overpayment"** entry, shown as charity by default; carried forward automatically if the payment was labelled early payment. Option: "count the overpayment towards next year (Egypt's Dar al-Ifta / Ibn Abidin)", conditional on next year's nisab and the two-year limit (Hanbalis) |
| The hawl turns out never to have reached the nisab, or it broke during the year | No zakat that year ([IslamQA 69940](https://islamqa.info/ar/answers/69940)). Payments for it are overpayment, as above. What happens to early payment after a break is **not documented** | The obligation is cancelled in a new snapshot (the old one is kept), and payments are treated as overpayment. Warn that early payment after a break is unsettled in the sources |
| Importing older records reveals the nisab was reached before the adopted date | All past years' zakat is due, each year on its own day and nisab ([IslamQA 99400](https://islamqa.info/ar/answers/99400); [NZF](https://nzf.org.uk/wp-content/uploads/2020/04/NZF_Missed-Zakat_Guide.pdf)) | Create earlier "missed" hawls using the flat method by default. **Do not move the adopted hawl date automatically** — suggest it to the user, because the date only changes when the nisab is broken ([Musaffa](https://academy.musaffa.com/zakat-due-date-lunar-vs-solar-year/)). With the Hanafi/NZF option, the deduction cascades to later years |
| Records deleted, or a gap in the history | Estimate with reasonable confidence ([IslamQA 26119](https://islamqa.info/ar/answers/26119); [IslamQA 21715](https://islamqa.info/en/answers/21715)). Caution is better; the default is owing nothing ([Dar al-Ifta 17423](https://www.dar-alifta.org/ar/fatwa/details/17423)) | Ask for a manual estimate of the missing years' balances, with a "cautious" mode that picks the higher value or the earlier date |
| A change that falls only inside the current hawl | Nothing is due before completion ([AMJA 85990](https://www.amjaonline.org/fatwa/en/85990/zakat-paid-monthly-in-advance)) | Estimates and the monthly amount change silently. Early payments stay as a credit |
| A recorded zakat payment is edited (amount or date) | The payment itself is an outflow and may break the hawl under the majority view (assumption, [IslamQA 99381](https://islamqa.info/ar/answers/99381)) | Re-link the payment to its obligation, and re-test whether the next hawl continues |
| Historical gold or silver prices are corrected | The nisab uses the price on the completion day ([NZF](https://nzf.org.uk/wp-content/uploads/2020/04/NZF_Missed-Zakat_Guide.pdf)) | Treated like a balance change: it may turn a hawl from "below nisab" to "due", or the reverse |

This design has an advantage in the default profile. With the flat method, **changing one year does not change another year's amount**, unless it changes the hawl start date or causes a break. The Hanafi/NZF deduction option makes every change cascade to later years, so it needs chained recalculation and a clearer display of differences.

## 9. Proposed decisions for the app

The default is the Saudi / IslamQA profile decided earlier: silver 595 g, hawl breaks under the majority view, no debt deduction, one hawl, lunar year at 2.5%. Every departure is labelled in the UI with its source.

| Issue | Default | Labelled options | Source |
|---|---|---|---|
| Missed zakat | A permanent debt per hawl, calculated on the completion day's wealth and historical nisab; it only clears through recorded payments | No alternative for lapsing. Informational note in the jewellery module: "no zakat for the past for someone who did not know it was due (Ibn Baz)" | [IslamQA 69940](https://islamqa.info/ar/answers/69940); [IslamQA 21715](https://islamqa.info/en/answers/21715); [binbaz 5760](https://binbaz.org.sa/fatwas/5760) |
| Deducting previous years' arrears | **No deduction (flat method)**; inferred from Ibn Uthaymin's examples | "Deduct unpaid zakat from later years (Ibn Abidin / NZF)" | [IslamQA 69940](https://islamqa.info/ar/answers/69940); [SeekersGuidance](https://seekersguidance.org/answers/hanafi-fiqh/how-do-i-pay-zakat-from-previous-years/); [NZF](https://nzf.org.uk/wp-content/uploads/2020/04/NZF_Missed-Zakat_Guide.pdf) |
| Each year's debts in missed zakat | **No deduction.** ⚠️ **Conflict:** Ibn Uthaymin in 26119 says "after deducting each year's debts" | "Deduct debts due in each year (Ibn Uthaymin 26119/120371)" | [IslamQA 26119](https://islamqa.info/ar/answers/26119); [IslamQA 120371](https://islamqa.info/ar/answers/120371) |
| Unknown balances | Manual estimate with reasonable confidence | "Cautious mode" (Ibn Baz, the Committee, Dar al-Ifta). If the date is unknown: first of the month or a fixed Hijri date (NZF) | [IslamQA 26119](https://islamqa.info/ar/answers/26119); [Dar al-Ifta 17423](https://www.dar-alifta.org/ar/fatwa/details/17423); [NZF](https://nzf.org.uk/wp-content/uploads/2020/04/NZF_Missed-Zakat_Guide.pdf) |
| Value of a missed debt | Cash: a fixed amount in the due-date currency. Gold tracked by weight: grams valued at the price on the payment day | No source on inflation adjustment | [IslamQA 643668](https://islamqa.info/ar/answers/643668) |
| Immediacy | The obligation is created on the completion day and labelled late after a short grace period. Grace until Ramadan if the hawl completes in the second half of Sha'ban | "Excuse" field (Committee 9/398). Instalments after the due date "in the interest of the recipient or the payer's difficulty (Egypt's Dar al-Ifta)" | [IslamQA 13981](https://islamqa.info/en/answers/13981); [Dar al-Ifta 15568](https://www.dar-alifta.org/ar/fatwa/details/15568/) |
| Early payment | Allowed only after owning the nisab; before that it is charity. Maximum two years | "One year (Shafi'is)". Warning: "Malikis: a short time, about a month" | [IslamQA 156121](https://islamqa.info/ar/answers/156121); [IslamQA 329348](https://islamqa.info/ar/answers/329348); [IslamQA 527619](https://islamqa.info/ar/answers/527619) |
| Monthly advance payment | Allowed; the total is subtracted on the completion day. Does not change the hawl | Button "adopt a new hawl date", by the user's choice ([IslamQA 215960](https://islamqa.info/ar/answers/215960)) | [IslamQA 139580](https://islamqa.info/ar/answers/139580); [IslamQA 215960](https://islamqa.info/ar/answers/215960) |
| Overpayment | Charity, except what was labelled early payment, which is carried forward | "Count the overpayment towards next year (Egypt's Dar al-Ifta / Ibn Abidin / AMJA)", provided the next hawl reaches the nisab | [IslamQA 145087](https://islamqa.info/ar/answers/145087); [Dar al-Ifta 18341](https://www.dar-alifta.org/ar/fatwa/details/18341/); [AMJA 85990](https://www.amjaonline.org/fatwa/en/85990/zakat-paid-monthly-in-advance) |
| Underpayment | Arrears entry, with no nisab test | None | [IslamQA 105317](https://islamqa.info/ar/answers/105317) |
| Effect of paying on the next hawl | A normal outflow; breaks the hawl if it takes the balance below the nisab (labelled assumption) | Hanafi profile: only losing everything breaks it | [IslamQA 99381](https://islamqa.info/ar/answers/99381); [Shamela 9849/537](https://shamela.ws/book/9849/537) |
| Monthly split | "Expected (estimate)" and "optional monthly savings", divided by the remaining Hijri months | Solar year: divide by 12 Gregorian months | [Dar al-Ifta 4585](https://dar-alifta.org/en/fatwa/details/4585/paying-zakat-on-wealth-in-monthly-installments); [AMJA 85990](https://www.amjaonline.org/fatwa/en/85990/zakat-paid-monthly-in-advance) |
| Calendar | Store the Hijri date (year/month/day) with the calculation method (`umalqura`) and the resolved Gregorian date. Allow ±1–2 day adjustment for local sighting | Tabular `civil`, with a warning outside the Umm al-Qura table range | [CLDR](https://cldr.unicode.org/development/development-process/design-proposals/islamic-calendar-types); [SeekersGuidance](https://seekersguidance.org/answers/zakat-shafii-fiqh/with-regards-to-calculating-the-zakat-which-app-or-website-should-we-follow-when-seeking-out-the-hijri-date/) |
| Year type | Lunar at 2.5% | "Solar 2.577% (Egypt's Dar al-Ifta / AAOIFI)", and 2.5775% in a leap year per AAOIFI's published numbers | [Dar al-Ifta 19862](https://www.dar-alifta.org/ar/Fatwa/Details/19862); [IslamicMarkets SS 35](https://islamicmarkets.com/publications/zakah-scope-of-standard) |
| Payment currency | Any circulating currency, at the highest available rate. Record amount, currency, rate and date | Paying in goods: labelled "allowed only for need or benefit" | [IslamQA 337998](https://islamqa.info/ar/answers/337998); [IslamQA 79337](https://islamqa.info/ar/answers/79337) |

**Conflicts that must be shown to the user:**
1. Ibn Uthaymin's fatwa 26119 on deducting each year's debts contradicts "no debt deduction" in the default profile.
2. Carrying an overpayment forward (Egypt's Dar al-Ifta, AMJA) is outside the default profile, so it is labelled with their names.
3. NZF's arrears deduction is paired with the silver nisab in its own profile, but it comes from the Hanafi method; combined with the Saudi profile it becomes *talfiq* (mixing views), so it is labelled as such.
4. One hawl is originally a Hanafi view, which IslamQA allows as early payment. So any part of the pool that has not completed its own year is shown as "early payment", not "due".

## 10. Explicit assumptions

None of these has a fetched source.

1. The end-of-day balance approximates "a moment during the hawl".
2. The nisab on each day of the hawl is tested at that day's price.
3. A family in Sure is treated as one owner unless the user picks their accounts (as decided in the previous report).
4. Liability accounts (cards and loans) are not included in the pool, because Sure's net worth subtracts them implicitly, which would be a debt deduction against the default profile.
5. Zakat payments are labelled in Sure with a special category that links them to a specific hawl's obligation, and the user is asked to label each as "early payment" or "for a completed hawl".
6. The "short" grace period after the hawl completes is a configurable number of days, because the sources do not set it.
7. Snapshots cannot be edited; every change creates a difference entry the user confirms.
8. Conversion to the payment currency uses the rate on the payment day; no source specifies this.
9. The hawl completes on the same day of the Hijri month the next year, not by adding 354 days.

## 11. Not supported

The hackathon version does not support:
1. A separate hawl for each piece of new wealth (FIFO).
2. A computed local moon-sighting calendar; only manual adjustment is available.
3. Refunding or redirecting early payment after a hawl breaks (no source).
4. Paying zakat in goods valued at market price.
5. Adjusting missed debts for inflation or currency falls.
6. Paying from a deceased person's estate, though NZF mentions the disagreement.
7. "Delay in the interest of the poor", except as a manual label.
8. Distinguishing types of wealth when carrying an overpayment forward; Dar al-Ifta's "same wealth" condition is applied only to the cash pool.
9. The Hanafi arrears deduction when combined with general debt deduction.

## 12. Gaps and unverified sources

**Primary texts not read.**
- From al-Mughni and al-Rawd al-Murbi': the Hanbali view that zakat attaches to the wealth itself and that a bare nisab is zakated only once for two years, and the question of "two years passing on a nisab whose zakat was not paid".
- From al-Mughni: what happens to early zakat if the hawl breaks; views attributed to Hanbalis and Shafi'is were not verified.
- The Permanent Committee's fatwa on missed zakat was not fetched by number from the Saudi Ifta site, only via IslamQA citing Fatawa Islamiyya 2/95.
- NZF's missed zakat guide could not be downloaded, so everything attributed to it comes from the fetching tool's summary — including the inconsistency between its wording and its case-study table.
- The claim that some Hanafis allow delay was not verified; what is documented from them is immediacy (al-Hindiyya 1/170).
- The Maliki limit of "about a month" for early payment is cited from al-Mawsu'a via IslamQA.
- The text of AAOIFI Standard 35 was not read in this round.

**Fatwas found by title only.**
- IslamQA: 8400 (Ramadan is better), 189499 (delaying until a poor person's rent is due), 128168 (small shortfall below the nisab), 145093 (recipient of early zakat becoming rich), 387428 (currency fall with delayed zakat — the likely answer to the exchange rate for a late debt), 225587 and 504080 (exchange rate), 462994, 596277 and 585436 (valuing missed gold).
- Others: Ibn Baz 17157 and 6517; Dar al-Ifta 18429 and 21995; Shafi'i SeekersGuidance, Mathabah, IslamWeb 14605 and MuftiOnline 130747 on monthly payment.

**Questions with no answer in the sources.**
- How many days is a "short period" of delay?
- Does a one- or two-day Hijri calendar difference matter?
- Which daily price: open, close or average?
- Exchange rate for a late debt: due date or payment date?
- Does paying zakat itself have a special ruling for breaking the next hawl?
- How should monthly estimates be named (no body publishes guidance)?
- Why does IslamQA give both 595 g and 597 g for the silver nisab?
- Not verified: the Umm al-Qura table range in recent ICU releases, the accuracy measured in ACCURACY.md, and ICU bindings in Ruby (`ffi-icu`).
- Wahed's 2.5775% for a leap year does not match any simple formula.

## 13. Conclusion

The research shows that the fiqh sources are ready for a **ledger** data model, not a **live calculation** model. The obligation is fixed on the hawl day, payments are credit entries against it, differences are new entries, and an overpayment is governed by **the payer's intent at the time of paying** — not by the balance alone. If Sure does not record the intent of early payment on the day it is paid, it can never later apply al-Buhuti's view or tell Ibn Uthaymin's charity apart from early zakat. So **the intent of each payment is a required field**, not a UI detail.

The real challenge in "editing old records" is less about fiqh and more about **keeping the hawl date stable**. Most rulings apply cleanly if the date stays fixed. The biggest risk is an old import silently moving the hawl start and reshuffling every year already paid. The sources themselves favour stability: early payment does not change the hawl, and the date only changes when the nisab is broken. So the safest design is to **suggest a change, never force it**. The questions left without a text — most importantly, what happens to early payment after a break, and the effect of paying zakat itself on the next hawl — are exactly where the calculator should refer the user to a fatwa authority instead of inventing a ruling.
