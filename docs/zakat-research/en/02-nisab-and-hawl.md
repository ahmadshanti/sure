# Report 2 — Nisab, hawl and debts: choosing silver or gold decides who pays zakat

> Translated from the team's Arabic research report. Quotes from Arabic fatwas are translated into English; check the original page before showing a quote in the UI. This calculator is an estimate that shows documented scholarly views. It is not a fatwa.

## Summary

- The most important setting in a zakat calculator for money is **which metal measures the nisab**. The difference between the 85/595 g weights and the 87.48/612.36 g weights is only about 3%.
- Contemporary scholars split into two clear groups on paper money:
  - **The lower of the two nisabs, because it is "better for the poor"** — today that is silver (595 g). Held by the Saudi Permanent Committee, Ibn Baz, the Muslim World League's Fiqh Academy, IslamQA and NZF (UK).
  - **Gold (85 g).** Held by Egypt's Dar al-Ifta, the UAE Fatwa Council, AMJA, Zakat Foundation of America, Islamweb and the IslamOnline school.
  - The **International Islamic Fiqh Academy (IIFA)** gave paper money the rulings of gold and silver without choosing between them.
- **Timing:** the majority (Shafi'i, Maliki, Hanbali) require the nisab to be held **for the whole hawl** — if it drops for a moment, the hawl breaks. The Hanafis only require it **at the start and end of the hawl**; the hawl breaks only if all the wealth is lost. Sure's daily balances are enough to apply both views.
- **Debts — three directions:** Hanafis and Hanbalis deduct them; Malikis deduct them from cash only; Shafi'is and Ibn Baz do not deduct them. Ibn Uthaymin also does not, except a debt that falls due before the zakat date, which is paid first (IslamQA 120371).
- So the calculator should be built on **explicit school-based settings**, not one hidden opinion.
- **Proposed default:** silver 595 g, one hawl per user, lunar year at 2.5%, the price on the day the hawl completes, and no debt deduction by default (after the advisory board review — see the decisions table).

## 1. The two nisabs are fixed by text; the disagreement is only about grams

There is no disagreement about the nisabs themselves.

- **Gold: twenty mithqals (dinars).** Evidence: the hadith of Ali in Abu Dawud — "You owe nothing, meaning on gold, until you have twenty dinars" — and the hadith of Ibn Umar and Aisha in Ibn Majah that the Prophet ﷺ took half a dinar from every twenty dinars. Ibn al-Mundhir reported **consensus** on the twenty-dinar nisab ([Jordan's Iftaa Department](https://islamqa.org/shafii/darul-iftaa-jordan/226525/sharia-basis-for-nissab-of-gold-and-its-assessment-in-modern-weights/)).
- The Permanent Committee expresses the nisab as "twenty mithqals of gold, or one hundred and forty mithqals of silver", i.e. 200 dirhams at seven mithqals per ten dirhams ([IslamQA 370380](https://islamqa.info/ar/answers/370380)).
- The same base is used by the UAE Fatwa Council ("twenty legal dinars" and "two hundred legal dirhams") ([Al-Ittihad](https://www.aletihad.ae/news/الإمارات/4477821/-الإفتاء--يصدر-بيانا-حول-زكاة-النقود-وعروض-التجارة)) and by Egypt's Dar al-Ifta since its 1984 fatwa ([Dar al-Ifta 17117](https://dar-alifta.org/ar/fatwa/details/17117/%D8%A7%D9%84%D9%86%D8%B5%D8%A7%D8%A8-%D8%A7%D9%84%D8%B4%D8%B1%D8%B9%D9%8A-%D8%A7%D9%84%D8%B0%D9%8A-%D8%AA%D8%AC%D8%A8-%D9%81%D9%8A%D9%87-%D8%B2%D9%83%D8%A7%D8%A9-%D8%A7%D9%84%D9%85%D8%A7%D9%84)).
- Islamweb explains that scholars agree on the weight of the mithqal but **differ on the weight of the dirham** ([Islamweb](https://islamweb.net/en/article/138743/assessing-the-nisaab-of-bank-notes)).

### Why 85/595 and 87.48/612.36 differ

The two pairs come from **two modern estimates of the dinar's weight**. They are not two schools on the nisab itself.

**Estimate 1 — mithqal = 4.25 g**
- Gold: 20 × 4.25 = **85 g**.
- Dirham: 0.7 × 4.25 = 2.975 g → silver: 200 × 2.975 = **595 g**.
- "The view of most contemporary scholars", according to Jordan's Iftaa ([Jordan's Iftaa](https://islamqa.org/shafii/darul-iftaa-jordan/226525/sharia-basis-for-nissab-of-gold-and-its-assessment-in-modern-weights/)).
- Used by Egypt's Dar al-Ifta (fatwa 8426, 2024) ([Dar al-Ifta 21692](https://www.dar-alifta.org/ar/Fatwa/Details/21692/)) and Islamweb.
- IslamOnline traces the 4.25 g average to the dinars of Abd al-Malik ibn Marwan ([IslamOnline](https://fiqh.islamonline.net/%d8%a8%d9%85%d8%a7%d8%b0%d8%a7-%d9%8a%d9%82%d8%af%d8%b1-%d9%86%d8%b5%d8%a7%d8%a8-%d8%a7%d9%84%d9%86%d9%82%d9%88%d8%af-%d9%81%d9%8a-%d8%a7%d9%84%d8%b2%d9%83%d8%a7%d8%a9-%d8%9f/)).

**Estimate 2 — the well-known Hanafi estimate** (South Asia and the UK)
- Dinar = **4.374 g** → gold **87.48 g**.
- Dirham = 3.0618 g → silver **612.36 g**.
- NZF explains the difference by "multiple conversions and juristic differences in understanding some weights and measures" ([NZF](https://nzf.org.uk/?p=7530)).
- NZF uses 87.48/612.36 as its standard and lists 85/595 as "another opinion" ([NZF nisab](https://www.nzf.org.uk/nisab)). Islamic Relief Australia also uses 87.48/612.36 ([Islamic Relief Australia](https://islamicrelief.org.au/nisab-explained-gold-vs-silver-and-how-to-know-if-zakat-applies-to-you/)).

Both estimates keep the **1:7 ratio** between the gold and silver nisab weights.

**Less common figures**
- **Ibn Baz** put the gold nisab at "ninety-two grams, i.e. twenty mithqals", and said someone with 85 g should pay zakat "as a precaution" ([binbaz.org.sa 18409](https://binbaz.org.sa/fatwas/18409/%D8%AD%D9%83%D9%85-%D8%A7%D9%84%D8%B2%D9%83%D8%A7%D8%A9-%D9%81%D9%8A-%D8%AE%D9%85%D8%B3%D8%A9-%D9%88%D8%AB%D9%85%D8%A7%D9%86%D9%8A%D9%86-%D8%AC%D8%B1%D8%A7%D9%85%D8%A7-%D9%85%D9%86-%D8%A7%D9%84%D8%B0%D9%87%D8%A8-%D9%88%D9%85%D9%82%D8%AF%D8%A7%D8%B1%D9%87%D8%A7)).
- The Shafi'i book **al-Fiqh al-Manhaji** uses a 4.8 g dinar → **96 g**. Jordan's Iftaa says mithqal weights are estimated today **by modern ijtihad** ([Jordan's Iftaa](https://islamqa.org/shafii/darul-iftaa-jordan/226525/sharia-basis-for-nissab-of-gold-and-its-assessment-in-modern-weights/)).
- Figures like 97.14 g, 113.33 g and 643 g seen in some apps are **not separate views**. They are the same nisab adjusted for karat. The UAE council says 595 g of 999 silver equals 621 g of 958, 643 g of 925, and 661 g of 900 ([Al-Ittihad](https://www.aletihad.ae/news/الإمارات/4477821/-الإفتاء--يصدر-بيانا-حول-زكاة-النقود-وعروض-التجارة)).

## 2. Gold or silver for paper money: a clear modern split

Researchers do not quote the four schools on paper money, because it is a new issue. But the rule **"better for the poor"** when valuing trade goods is an established Hanbali rule, and the first view is built on it.

- In al-Qu'aymi's gloss (al-Hawashi al-Sabighat), trade goods are valued by what is better for the poor, and "the better one is silver" in our time ([Shamela 139/204](https://shamela.ws/book/139/204)).
- IslamQA relies on al-Rawd al-Murbi' for valuing goods by what makes them reach the nisab ([IslamQA 370380](https://islamqa.info/ar/answers/370380)).
- **IIFA** resolution 21 (9/3), Amman 1986: paper money takes the rulings of gold and silver for riba, zakat and salam, **without saying which one sets the nisab** ([IIFA 32270](https://iifa-aifi.org/en/32270.html)).

**View 1: the lower nisab — silver today.**
- IslamQA: "The correct way to set the nisab of paper money is to measure it by silver, not gold, because that is better for the poor."
- It cites the **Muslim World League's Fiqh Academy**: zakat is due on paper money "if its value reaches the lower of the two nisabs of gold or silver", and mentions the agreement of the **Council of Senior Scholars**.
- It cites the **Permanent Committee** (9/257, signed by Ibn Baz) on valuing dollars and the like "by what is better for the poor" ([IslamQA 370380](https://islamqa.info/ar/answers/370380); [IslamQA 2795](https://islamqa.info/en/answers/2795)).
- Charities with this view: **NZF** says silver is "more cautious and more beneficial for recipients". It applies the silver nisab to mixed wealth and uses the gold nisab only when gold is the only wealth ([NZF](https://www.nzf.org.uk/nisab)). Also **Islamic Relief Australia** ([Islamic Relief Australia](https://islamicrelief.org.au/nisab-explained-gold-vs-silver-and-how-to-know-if-zakat-applies-to-you/)).

**View 2: gold, 85 g.**
- **Egypt's Dar al-Ifta** has held this since 1984 and confirmed it in 2024 ([Dar al-Ifta 17117](https://dar-alifta.org/ar/fatwa/details/17117/%D8%A7%D9%84%D9%86%D8%B5%D8%A7%D8%A8-%D8%A7%D9%84%D8%B4%D8%B1%D8%B9%D9%8A-%D8%A7%D9%84%D8%B0%D9%8A-%D8%AA%D8%AC%D8%A8-%D9%81%D9%8A%D9%87-%D8%B2%D9%83%D8%A7%D8%A9-%D8%A7%D9%84%D9%85%D8%A7%D9%84); [Dar al-Ifta 21692](https://www.dar-alifta.org/ar/Fatwa/Details/21692/)).
- **UAE Fatwa Council** (2024): the nisab for money, including the UAE dirham, is the value of "85 grams of pure gold or more" ([Al-Ittihad](https://www.aletihad.ae/news/الإمارات/4477821/-الإفتاء--يصدر-بيانا-حول-زكاة-النقود-وعروض-التجارة)).
- **AMJA**: retail price of a gram of gold on the zakat day × 85 ([AMJA 79050](https://www.amjaonline.org/fatwa/en/79050/how-much-is-the-nisab-for-zakat-now)).
- **Zakat Foundation of America** does not mention the silver nisab at all ([zakat.org](https://www.zakat.org/resource-center/conditions-and-calculations)).
- **Islamweb** mentions both, then prefers gold because the mithqal's weight is agreed while the dirham's is disputed ([Islamweb](https://islamweb.net/en/article/138743/assessing-the-nisaab-of-bank-notes)).
- **IslamOnline** (Qaradawi's school; the article is unsigned) argues that silver has lost its value, so its nisab no longer signals wealth, and that the gold nisab is closer in value to the nisab of five camels or forty sheep: "what the heart is at ease with is the gold nisab" ([IslamOnline](https://fiqh.islamonline.net/%d8%a8%d9%85%d8%a7%d8%b0%d8%a7-%d9%8a%d9%82%d8%af%d8%b1-%d9%86%d8%b5%d8%a7%d8%a8-%d8%a7%d9%84%d9%86%d9%82%d9%88%d8%af-%d9%81%d9%8a-%d8%a7%d9%84%d8%b2%d9%83%d8%a7%d8%a9-%d8%9f/)).

**Practical impact.** Today 595 g of silver is worth much less than 85 g of gold (the exact ratio changes with prices and is not sourced here). So the same user may owe zakat under one view and not the other. The app must therefore **show both values together** so the user can see the difference.

### Karat and which day's price

**Karat.** Most bodies set the nisab at 85 g of **pure gold (24 karat)**. Lower karats need more grams: the UAE council gives 92.73 g of 22 k, 97.15 g of 21 k, and 113.4 g of 18 k ([Al-Ittihad](https://www.aletihad.ae/news/الإمارات/4477821/-الإفتاء--يصدر-بيانا-حول-زكاة-النقود-وعروض-التجارة)). Zakat Foundation of America says "PURE GOLD" ([zakat.org](https://www.zakat.org/resource-center/conditions-and-calculations)).

**Egypt's Dar al-Ifta** uses **85 g of 21 karat**. (The same fatwa also gives the 21-karat equivalent of pure gold, 97.14 g, so its position is less clear-cut than it looks.) Its reasons:
- The Hanafi and some Maliki view that something mostly gold takes the ruling of gold.
- The earliest dinars were close to 21 karat (an Umayyad dinar was measured at 87.9% gold).
- 21 karat is a middle ground between the interests of the rich and the poor.
- Custom: "the measure is always the nisab weight of 85 grams of 21-karat gold" ([Dar al-Ifta 21692](https://www.dar-alifta.org/ar/Fatwa/Details/21692/)).
- The 1984 fatwa started with 23.5 karat and then said: "we decided to move to 21 karat, out of concern for the poor" ([Dar al-Ifta 17117](https://dar-alifta.org/ar/fatwa/details/17117/%D8%A7%D9%84%D9%86%D8%B5%D8%A7%D8%A8-%D8%A7%D9%84%D8%B4%D8%B1%D8%B9%D9%8A-%D8%A7%D9%84%D8%B0%D9%8A-%D8%AA%D8%AC%D8%A8-%D9%81%D9%8A%D9%87-%D8%B2%D9%83%D8%A7%D8%A9-%D8%A7%D9%84%D9%85%D8%A7%D9%84)).

**Which day's price.** All fetched sources agree: **the price on the day zakat becomes due, i.e. the day the hawl completes.**
- Egypt's Dar al-Ifta values the nisab at the gold price at the end of the hawl.
- The UAE council: the nisab has no fixed value; it is set by the price at the due time ([Al-Ittihad](https://www.aletihad.ae/news/الإمارات/4477821/-الإفتاء--يصدر-بيانا-حول-زكاة-النقود-وعروض-التجارة)).
- AMJA: "the retail price on the zakat day" ([AMJA 79050](https://www.amjaonline.org/fatwa/en/79050/how-much-is-the-nisab-for-zakat-now)).
- Permanent Committee: the value "when zakah is due" ([IslamQA 2795](https://islamqa.info/en/answers/2795)).
- **NZF** updates its nisab daily using MetalPriceAPI, with a markup that brings it closer to the dealer price rather than the spot price, and offers historical prices back to 2000 ([NZF](https://www.nzf.org.uk/nisab)).

## 3. The hawl on daily balances: the whole year for the majority, the two ends for the Hanafis

**The majority view.**
- Al-Nawawi in al-Majmu' (5/506): "our school and the school of Malik, Ahmad and the majority" require the nisab for the whole hawl, and "if the nisab drops for a moment during the hawl, the hawl breaks".
- Al-Buhuti in Kashshaf al-Qina' (2/179): "whenever the nisab drops during part of the hawl, it breaks".
- When the wealth reaches the nisab again, a new hawl starts from that day.
- Evidence: the hadith "No zakat on wealth until a year passes over it" (Ibn Majah 1792, graded authentic by al-Albani) ([IslamQA 99381](https://islamqa.info/ar/answers/99381)).

**The Hanafi view.**
- What counts is "having the nisab at the start and the end of the hawl"; a drop in between does not matter. If **all** the wealth is lost during the year, the hawl breaks in every school ([IslamOnline](https://fiqh.islamonline.net/%D8%A7%D9%84%D9%86%D8%B5%D8%A7%D8%A8-%D8%A3%D8%AB%D9%86%D8%A7%D8%A1-%D8%A7%D9%84%D8%AD%D9%88%D9%84/)).
- Qadi Khan: "a drop in the nisab during the hawl does not prevent zakat; the nisab ceasing to exist does". The same source refers to al-Mabsut, Tuhfat al-Fuqaha and Bada'i' al-Sana'i'.
- It gives three working rules ([IslamQA.org 175831](https://islamqa.org/hanafi/islamicportal/175831/wealth-decreases-to-less-than-nisab-during-the-year/)):
  1. If the balance becomes **zero**, the hawl is cancelled; a new one starts when the user owns a nisab again.
  2. If the balance drops below the nisab without reaching zero, and is at the nisab on the day the hawl completes, zakat is due.
  3. If the balance is below the nisab on the day the hawl completes, that hawl is dropped.

**Trade goods** are an exception: the Hanbalis break the hawl when the nisab drops during it; the Malikis and (in the stronger view) the Shafi'is do not. Zufar holds that only the end of the hawl counts, because valuing goods at every moment is a hardship ([IslamOnline](https://fiqh.islamonline.net/%D8%A7%D9%84%D9%86%D8%B5%D8%A7%D8%A8-%D8%A3%D8%AB%D9%86%D8%A7%D8%A1-%D8%A7%D9%84%D8%AD%D9%88%D9%84/)). AAOIFI Standard 35 does not say when the nisab is tested ([IslamicMarkets](https://islamicmarkets.com/publications/zakah-scope-of-standard)).

**Impact on the app.** A daily balance is enough for the Hanafi view. The majority's "for a moment" means a drop **within** a day also breaks the hawl. So the end-of-day balance is an approximation; more accurate would be **the lowest balance during the day**, if it can be computed from transactions.

### Newly acquired wealth and combining

**Growth of the original wealth** (trade profit, offspring of livestock) "is zakatable with the hawl of the original, by agreement of the jurists" ([IslamOnline](https://fiqh.islamonline.net/%D9%83%D9%8A%D9%81-%D9%8A%D8%B2%D9%83%D9%89-%D8%A7%D9%84%D9%85%D8%A7%D9%84-%D8%A7%D9%84%D9%85%D8%B3%D8%AA%D9%81%D8%A7%D8%AF%D8%9F/)).

**Separately acquired wealth** (salary, gift, inheritance) — three views ([IslamOnline](https://fiqh.islamonline.net/%D9%83%D9%8A%D9%81-%D9%8A%D8%B2%D9%83%D9%89-%D8%A7%D9%84%D9%85%D8%A7%D9%84-%D8%A7%D9%84%D9%85%D8%B3%D8%AA%D9%81%D8%A7%D8%AF%D8%9F/)):
- **Hanafis** add it to what the person already has, "paying zakat with the hawl of the original, whether money or livestock".
- **Malikis** do not add it if it is cash, but add it for livestock.
- **Shafi'is and Hanbalis**: "the second is not added to the first; it starts its own hawl".

**The practical solution.** Even IslamQA, which holds a separate hawl for each amount, allows "paying zakat on all of it on the hawl of the first thousand", because tracking every addition "involves hardship", and it counts this as permitted early payment ([IslamQA 93414](https://islamqa.info/ar/answers/93414)). IslamOnline's method: record the date the nisab was reached, total all wealth after one Hijri year, subtract debts, pay 2.5%. NZF also works with **one hawl** ([NZF](https://nzf.org.uk/knowledge/when-to-pay-zakat/)).

**Combining gold with silver** (to complete the nisab):
- The Shafi'is do not combine them, "without disagreement" in the school (al-Majmu' 5/504).
- Ahmad has two narrations. Combining is the view of Malik, Abu Hanifa, al-Thawri and al-Awza'i.
- Ibn Uthaymin preferred not combining, except for money-changers. Example: someone with 70 g of gold and 400 g of silver owes no zakat ([IslamQA 144734](https://islamqa.info/ar/answers/144734)).
- The two sources disagree on which view the majority holds. IslamQA 201807 attributes combining to the majority, and al-Shinqiti there prefers not combining, calling it "the happier of the two views with the evidence" ([IslamQA 201807](https://islamqa.info/ar/answers/201807)). 144734 attributes *not* combining to the majority. The likely reason: the first counts schools, the second counts individual early scholars.

**Combining paper money** — here the contemporary scholars quoted agree: "the correct view is to add it to gold or silver to complete the nisab". The Permanent Committee (13/399) requires zakat on money "if its value reaches the lower of the two nisabs" or if it "completes the nisab together with other currencies and goods prepared for trade". Ibn Uthaymin, on someone with half a nisab in cash and half in gold: "he combines them" ([IslamQA 201807](https://islamqa.info/ar/answers/201807)). So **adding up all cash accounts and investment holdings and comparing the total with one nisab** is supported by contemporary scholars.

## 4. Debts decide whether the nisab is tested on gross or net wealth

**The four schools,** as presented by Egypt's Dar al-Ifta ([Dar al-Ifta 15928](https://www.dar-alifta.org/ar/fatwa/details/15928)):

| School | When debt prevents zakat | Text |
|---|---|---|
| Hanafi | Debt prevents zakat if it covers all the wealth and is owed to a person (or has a human claimant). Debts purely owed to God (vows, expiations) do not prevent it. Zakat is due on the surplus if it reaches the nisab | "Whoever has a debt that covers all his wealth owes no zakat" (al-Hidaya 1/95) |
| Maliki | Debt prevents zakat on **cash only**, if the debtor has no goods to cover it — whether the debt is due now or deferred | "No zakat on a debtor's wealth if the wealth is cash" (Minah al-Jalil 2/45) |
| Shafi'i | Debt **does not** prevent zakat, due or deferred, in the stronger view | "Because the texts requiring it are unrestricted" (Tuhfat al-Muhtaj 3/337) |
| Hanbali | A debt that covers or reduces the nisab prevents zakat, on both hidden and visible wealth | Pay the debt first, then pay zakat on the rest if it reaches the nisab |

**What this means for the calculation.** For Hanafis and Hanbalis, the nisab is tested on the **net amount after debt**. Qaradawi's examples: someone with 20 dinars who owes 1 dinar owes no zakat; someone with 30 who owes 10 pays on 20 ([IslamOnline](https://fiqh.islamonline.net/%D8%B6%D9%88%D8%A7%D8%A8%D8%B7-%D8%AE%D8%B5%D9%85-%D8%A7%D9%84%D8%AF%D9%8A%D9%86-%D9%85%D9%86-%D8%A7%D9%84%D8%B2%D9%83%D8%A7%D8%A9/)). Islamic Relief does the same: subtract debts from assets, then compare the net with the nisab ([Islamic Relief](https://islamic-relief.org/news/how-to-calculate-and-pay-zakat/)).

**The majority's condition for deducting debt.** The payer must not have "other wealth to pay the debt from besides the zakatable wealth" — i.e. no extra wealth beyond basic needs (such as a car or a second house) that could pay the debt (al-Mawsu'a al-Fiqhiyya 23/247) ([IslamQA 120371](https://islamqa.info/ar/answers/120371); [IslamQA 387257](https://islamqa.info/ar/answers/387257)).

**Saudi scholars.** Ibn Baz: debt does not prevent zakat "in the more correct view of the scholars". Ibn Uthaymin requires zakat "absolutely", even if the debt takes the wealth below the nisab — except a debt that falls due before the zakat date, which is paid first ([IslamQA 120371](https://islamqa.info/ar/answers/120371)). Egypt's Dar al-Ifta: "we choose the Hanafi view".

**Long-term instalments** (mortgages, instalment loans) — three modern directions. No fetched source allows deducting the whole balance.
- **Deduct the yearly instalment.** The 1st Symposium on Contemporary Zakat Issues decided: "only the amount equal to the yearly instalment due is removed from the zakat base, if he has no other wealth to pay it from", for debts "that finance a fixed asset" ([Al-Eqtisadiah](https://www.aleqt.com/2009/05/01/article_102441.html)). Also held by al-Ghufayli, Hanafi SeekersGuidance ([SeekersGuidance](https://seekersguidance.org/answers/hanafi-fiqh/calculating-zakat-with-long-term-debts/)) and NZF. NZF says interest is not deductible, and makes the deduction conditional on zakat affecting the ability to repay ([NZF](https://nzf.org.uk/knowledge/which-debts-can-be-deducted-from-my-zakat-calculation/)).
- **Deduct only the instalment due now** (about one month). AMJA ([AMJA 76458](https://www.amjaonline.org/fatwa/en/76458/zakat-mortgage-deduction)) and Zakat Foundation of America, which calls deducting a year of instalments a "weak interpretation" ([zakat.org](https://www.zakat.org/can-home-mortgages-be-deducted-from-zakat-as-debt)).
- **No deduction at all.** IslamQA, Ibn Baz and followers of the Shafi'i school.

**Basic needs.** The Hanafis require "that the nisab be beyond his basic needs", and count debt itself as a "basic need" ([Hanafi Fiqh al-Ibadat, Shamela](https://shamela.ws/book/650/390)). Modern charities apply this by deducting bills that are due or overdue, but not expenses that are not yet due ([Islamic Relief](https://islamic-relief.org/news/how-to-calculate-and-pay-zakat/)).

**Money owed to the user.** IIFA (Jeddah, 1985): "zakat on a debt is due from the creditor every year if the debtor is able and willing to pay". If the debtor is in hardship or delays, zakat is due "after a year passes from the day it is received" ([IslamOnline](https://fiqh.islamonline.net/%D8%B2%D9%83%D8%A7%D8%A9-%D8%A7%D9%84%D8%AF%D9%8A%D9%86-%D9%81%D9%8A-%D8%A7%D9%84%D9%81%D9%82%D9%87-%D8%A7%D9%84%D8%A5%D8%B3%D9%84%D8%A7%D9%85%D9%8A/)).

## 5. The lunar year is the default; the solar year is allowed at 2.577%

- **AAOIFI Standard 35**, clause 3/2/4: the hawl for cash and trade assets is a **lunar year (354 days)**; "In case of adopting the solar year … the Zakah rate becomes 2.577%", and **2.5775%** in a leap year ([IslamicMarkets SS 35](https://islamicmarkets.com/publications/zakah-scope-of-standard)).
- **Egypt's Dar al-Ifta**, fatwa 8124: the Gregorian year may be used when the lunar calculation is hard, with the rate raised to "2.577% instead of 2.5%". Formula: 2.5 × 365 ÷ 354 ([Dar al-Ifta 19862](https://www.dar-alifta.org/ar/fatwa/details/19862/)).
- **NZF** acknowledges AAOIFI's permission but recommends the lunar calendar ([NZF](https://nzf.org.uk/knowledge/can-a-solar-year-be-used-for-zakat-calculation/)).
- **Arithmetic note:** 2.5 × 366 ÷ 354 = 2.5847%, not 2.5775%. AAOIFI's leap-year figure seems to assume a 355-day lunar year. To match the standard, use the published numbers as they are.

**If the user does not know when their hawl started:** estimate as best they can. If that is impossible, choose a fixed Hijri date (e.g. 1 Ramadan) and keep it every year ([IslamQA.org 164824](https://islamqa.org/hanafi/darulifta-azaadville/164824/zakaat-calculation-date-unknown/)). NZF says the payment date then becomes the hawl date ([NZF](https://nzf.org.uk/knowledge/when-to-pay-zakat/)).

**Paying early** is allowed after owning the nisab for the Hanafis, Shafi'is and Hanbalis. Ibn Qudamah: "paying zakat early before owning the nisab is not allowed, without any disagreement we know of". The stronger Shafi'i view: not more than one year early. The Malikis forbid early payment except a little ([Dar al-Ifta 13922](https://www.dar-alifta.org/ar/fatwa/details/13922)).

## 6. Conclusion

The weights disagreement is smaller than the many numbers suggest. There are really two estimates of the dinar (4.25 g and 4.374 g). The rest are either individual views (92 g, Ibn Baz; 96 g, al-Fiqh al-Manhaji) or karat adjustments.

What actually changes the result is **three settings**:
1. **Nisab metal** (silver or gold).
2. **How the hawl breaks** (any moment, majority; the two ends, Hanafi).
3. **Debt deduction** (all, a year's instalments, the instalment due now, or none).

These three settings are independent of each other, and each value has a published source. An honest calculator therefore shows its result **together with the view it is based on**, and never presents one number as a final ruling.

Sure has an advantage over traditional calculators: it keeps **daily balances**, so it can **suggest** the hawl start and detect a break under either view. But this is an **engineering assumption, not a stated ruling**. All fetched sources talk about valuing the nisab at the price on the day the hawl completes. No source says which price to use to test the nisab on each day of the hawl (IslamQA 442349, on nisab value changing with prices, was only read by title). Also, Sure's balance history starts when an account was added, so "the first day above the nisab" may just be the first recorded day. So the inferred date is shown as a **suggestion the user confirms or edits**, following [IslamQA.org 164824](https://islamqa.org/hanafi/darulifta-azaadville/164824/zakaat-calculation-date-unknown/) (estimate; if impossible, use a fixed Hijri date).

## 7. Proposed decisions for the app

| Issue | Proposed default | Editable options | Source |
|---|---|---|---|
| Nisab metal for money | **Silver (the lower nisab)**, always showing the gold nisab value next to it | Gold: Egypt, UAE, AMJA, Zakat Foundation of America, Islamweb, IslamOnline | [IslamQA 370380](https://islamqa.info/ar/answers/370380); [NZF](https://www.nzf.org.uk/nisab); [Dar al-Ifta 21692](https://www.dar-alifta.org/ar/Fatwa/Details/21692/); [Al-Ittihad](https://www.aletihad.ae/news/الإمارات/4477821/-الإفتاء--يصدر-بيانا-حول-زكاة-النقود-وعروض-التجارة) |
| Nisab weights | **85 g gold / 595 g silver** | 87.48 / 612.36 (Hanafi, South Asia, NZF); 92 g gold (Ibn Baz); 96 g gold (al-Fiqh al-Manhaji) | [Jordan's Iftaa](https://islamqa.org/shafii/darul-iftaa-jordan/226525/sharia-basis-for-nissab-of-gold-and-its-assessment-in-modern-weights/); [NZF](https://nzf.org.uk/?p=7530); [binbaz 18409](https://binbaz.org.sa/fatwas/18409/%D8%AD%D9%83%D9%85-%D8%A7%D9%84%D8%B2%D9%83%D8%A7%D8%A9-%D9%81%D9%8A-%D8%AE%D9%85%D8%B3%D8%A9-%D9%88%D8%AB%D9%85%D8%A7%D9%86%D9%8A%D9%86-%D8%AC%D8%B1%D8%A7%D9%85%D8%A7-%D9%85%D9%86-%D8%A7%D9%84%D8%B0%D9%87%D8%A8-%D9%88%D9%85%D9%82%D8%AF%D8%A7%D8%B1%D9%87%D8%A7) |
| Gold karat for the nisab | **Price per gram of 24 karat (pure)**, and 999 silver | 21 karat (Egypt's Dar al-Ifta). For the user's own gold: pure grams = grams × karat ÷ 24 | [Al-Ittihad](https://www.aletihad.ae/news/الإمارات/4477821/-الإفتاء--يصدر-بيانا-حول-زكاة-النقود-وعروض-التجارة); [Dar al-Ifta 21692](https://www.dar-alifta.org/ar/Fatwa/Details/21692/) |
| Which day's price | **The price on the day the hawl completes**; prefer the local retail price over spot. Store historical prices | No documented religious alternative. The only technical choice is the price source | [AMJA 79050](https://www.amjaonline.org/fatwa/en/79050/how-much-is-the-nisab-for-zakat-now); [NZF](https://www.nzf.org.uk/nisab); [Dar al-Ifta 17117](https://dar-alifta.org/ar/fatwa/details/17117/%D8%A7%D9%84%D9%86%D8%B5%D8%A7%D8%A8-%D8%A7%D9%84%D8%B4%D8%B1%D8%B9%D9%8A-%D8%A7%D9%84%D8%B0%D9%8A-%D8%AA%D8%AC%D8%A8-%D9%81%D9%8A%D9%87-%D8%B2%D9%83%D8%A7%D8%A9-%D8%A7%D9%84%D9%85%D8%A7%D9%84) |
| Combining wealth | **Add up cash balances (bank and cash) by value** and compare the total with one nisab. Shares, crypto, property and physical gold are outside this report's scope, so they are added only by a documented decision from the asset-types research | Strict Shafi'i mode: gold and silver are not combined, each has its own nisab by weight (also Ibn Uthaymin's preference) | [IslamQA 201807](https://islamqa.info/ar/answers/201807); [IslamQA 144734](https://islamqa.info/ar/answers/144734) |
| Nisab during the hawl | **Majority:** any day whose end-of-day balance is below the nisab restarts the hawl. *Assumption:* end-of-day balance approximates "a moment", because Sure's transactions have a date but no time. *Assumption:* each day is tested at that day's price | Hanafi: test the nisab only at the start and on the completion day. *Assumption:* the hawl breaks when all wealth is lost, applied to the total cash pool (al-Sarakhsi: "as long as the original wealth is not destroyed") | [IslamQA 99381](https://islamqa.info/ar/answers/99381); [IslamQA.org 175831](https://islamqa.org/hanafi/islamicportal/175831/wealth-decreases-to-less-than-nisab-during-the-year/) |
| Newly acquired wealth | **One hawl per user**; the whole balance is zakatable on the completion day. This is the Hanafi view, and IslamQA allows it as early payment. UI label: "for the majority, zakat on new wealth whose own year has not passed is permitted early payment, not yet obligatory" | No option in the hackathon version. FIFO mode postponed | [IslamOnline](https://fiqh.islamonline.net/%D9%83%D9%8A%D9%81-%D9%8A%D8%B2%D9%83%D9%89-%D8%A7%D9%84%D9%85%D8%A7%D9%84-%D8%A7%D9%84%D9%85%D8%B3%D8%AA%D9%81%D8%A7%D8%AF%D8%9F/); [IslamQA 93414](https://islamqa.info/ar/answers/93414) |
| Debts | **No deduction** (consistent with the Saudi / IslamQA profile from which the silver nisab was chosen). Warning: liability accounts (cards, loans) must not be combined with assets, because Sure's net worth subtracts them automatically, creating a hidden deduction | Manual deduction of "debt due now" (AMJA 76458, Zakat Foundation of America, and Ibn Uthaymin's exception for a debt due before the zakat date); deduction of 12 months of instalments (1st Symposium via Al-Eqtisadiah, NZF), noting that the symposium text is unverified and conditional on having no other wealth to pay it | [Al-Eqtisadiah](https://www.aleqt.com/2009/05/01/article_102441.html); [NZF](https://nzf.org.uk/knowledge/which-debts-can-be-deducted-from-my-zakat-calculation/); [AMJA 76458](https://www.amjaonline.org/fatwa/en/76458/zakat-mortgage-deduction); [IslamQA 120371](https://islamqa.info/ar/answers/120371); [Dar al-Ifta 15928](https://www.dar-alifta.org/ar/fatwa/details/15928) |
| Money owed to the user | **Added if the debtor is able and willing to pay**; doubtful debts excluded | Reminder after a doubtful debt is received | [IslamOnline / IIFA resolution](https://fiqh.islamonline.net/%D8%B2%D9%83%D8%A7%D8%A9-%D8%A7%D9%84%D8%AF%D9%8A%D9%86-%D9%81%D9%8A-%D8%A7%D9%84%D9%81%D9%82%D9%87-%D8%A7%D9%84%D8%A5%D8%B3%D9%84%D8%A7%D9%85%D9%8A/) |
| Year type and rate | **Lunar at 2.5%**; the hawl completes on the same Hijri day and month the next year — not by adding 354 days, because a Hijri year is 354 or 355 days | Solar at 2.577% (2.5775% for a leap year, per AAOIFI's published numbers) | [AAOIFI SS 35](https://islamicmarkets.com/publications/zakah-scope-of-standard); [Dar al-Ifta 19862](https://www.dar-alifta.org/ar/fatwa/details/19862/); [NZF](https://nzf.org.uk/knowledge/can-a-solar-year-be-used-for-zakat-calculation/) |
| Hawl start | **Suggested** from the first day the balance reached the nisab; the user confirms. Warn if the first recorded balance in Sure is itself the first day above the nisab, or if the history is shorter than one hawl | Enter a date manually, or choose a fixed Hijri date such as 1 Ramadan | [NZF](https://nzf.org.uk/knowledge/when-to-pay-zakat/); [IslamQA.org 164824](https://islamqa.org/hanafi/darulifta-azaadville/164824/zakaat-calculation-date-unknown/) |
| Early payment | **Allowed only after reaching the nisab**; recorded as a credit against the next amount due | Shafi'i setting: no more than one year early. Maliki setting: warning that they allow only a little | [Dar al-Ifta 13922](https://www.dar-alifta.org/ar/fatwa/details/13922) |

**Technical suggestion: preset profiles** the user picks in one click:
- **Saudi / IslamQA profile:** silver, hawl breaks on any dip (majority), no debt deduction, lunar year.
- **Egyptian profile:** gold 85 g of 21 karat, Hanafi debt deduction.
- **UAE profile:** gold 85 g of 24 karat.
- **Hanafi profile:** 87.48 / 612.36 (NZF), nisab at the two ends of the hawl (IslamQA.org 175831), deduction of 12 months of instalments (NZF). *Correction:* NZF does not state a ruling on dips during the hawl, so "two ends of the hawl" here is attributed to the Hanafis, not NZF.

A profile only sets the options its sources actually state. Every field the source does not mention takes the general default and is labelled "default" in the UI — for example, the hawl method in the Egyptian and UAE profiles.

## 8. Gaps and unverified sources

**The silver-nisab hadith** ("No charity on less than five awaq", Bukhari 1447 and Muslim 979) is well known, but no primary text was fetched (dorar.net could not be reached). No explicit report of consensus on the silver nisab was found, though no source contradicts it. The question of whether Ali's hadith is the Prophet's words or Ali's own (marfu' vs mawquf) was not researched.

**Sources whose original text was not read:**
- **Qaradawi's Fiqh al-Zakah.** It is cited for preferring the 85 g gold nisab, and for salaries being zakatable on receipt with no hawl; neither was verified.
- **The 1st Symposium on Contemporary Zakat Issues** and **Kuwait Zakat House**: their decisions were cited only via Al-Eqtisadiah; whether they use 85 g gold or 2.577% was not verified.
- **The text of AAOIFI Standard 35** on the gram figures and liability deduction; we relied on the IslamicMarkets summary and a secondary FundingSouq citation.
- **Ibn Uthaymin's view on the nisab metal for paper money**: no text fetched.
- **Ibn Baz fatwas** 1079 and 10347 on combining, and IslamQA 562574 (changing the nisab basis during the hawl), 442349 (nisab value changing with prices), 537539 (combining for the nisab, not the hawl) and 128168 (a small shortfall). Only their titles were seen.

**Undocumented fiqh details:**
- Combining gold and silver: **by value or by proportion**? Abu Hanifa is said to combine by value, his two companions and the Malikis by proportion; not verified. Al-Tayyar's paper (Qassim University journal) on combining wealth was not fetched.
- A **primary Maliki text** on cash dropping below the nisab during the hawl: only al-Nawawi's attribution to them exists.
- The Hanafi "all wealth becomes zero" rule: applying it to the **whole zakat pool** rather than one account is an inference that needs confirming.
- **What happens to early-paid zakat** if the hawl breaks afterwards.
- **How much is "a little"** for Maliki early payment.
- **The old Shafi'i view** on debts.
- **Primary Hanbali texts** on debts, directly from Kashshaf al-Qina' and al-Mughni.
- **The IIFA resolution number on debts** — commonly given as 1 (2/1).

**Technical issues not settled by the sources:** buy or sell price, local or global price — apart from NZF's "dealer price" and AMJA's "retail". The tola weight (11.664 g) used in South Asian conversions was not verified from a fetched source. The commonly quoted **91.4 g** has no source. The "979.16 per thousand" for 24 karat in the summary of Egypt's 1984 fatwa may be a summarising error, since real 24 karat is 999 per thousand.

**Views with no representative found.** No source was found for a **third view** on the nisab for money, such as valuing it by five camels or forty sheep, or by a "sufficiency" nisab. Zakat Foundation of America rejected defining the nisab as a year's expenses ([zakat.org](https://www.zakat.org/resource-center/conditions-and-calculations)). No IIFA resolution on deducting consumer or mortgage debt was found.

**Most important caveat.** This calculator is an estimating tool that shows documented views. It is not a fatwa. The UI should mention that the user can ask their local fatwa authority.

## 9. Advisory board review (changes and new limits)

Five independent advisers reviewed this report, then reviewed each other's opinions. The changes above are based on their comments. These limits were added because they were missing from the report:

- **Individual ownership:** zakat is owed by the individual owner, but Sure's data is tied to the family. No fetched source allows combining family members' wealth. **Explicit assumption:** a family in Sure is treated as one owner — written as the first line of the limits — or the user selects the accounts they own.
- **Consistency:** the default is the full Saudi / IslamQA profile (silver, hawl breaks on any dip per the majority, no debt deduction). Every option that leaves it is labelled in the UI with its source, to avoid *talfiq* (mixing views no single authority holds). Labelled exception: one hawl per user (IslamQA 93414, as early payment).
- **Daily price during the hawl:** no fetched source says which price to test the nisab with during the hawl. Explicit assumption.
- **Start of history:** if the balance history begins after the real hawl start, the start cannot be inferred; the user is asked to estimate or choose a fixed Hijri date (IslamQA.org 164824).
- **Paying zakat and transfers:** paying zakat itself, or a transfer between two accounts recorded on different days, may show a drop that breaks the hawl under the majority view. There is no documented rule for this; it is documented as a known limit.
- **Investment accounts:** trade goods' hawl does not break with a drop below the nisab for the Malikis and (stronger view) the Shafi'is; the Hanbalis do break it. So daily breaking is **not applied** to them in the hackathon version, because there is no source for the daily test price (correction from the asset-types review). This report covers cash only.
- **Not a fatwa:** this notice appears in the UI.
