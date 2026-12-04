# Report 1 — Zakat by asset type: intent decides, not the balance

> Translated from the team's Arabic research report. Quotes from Arabic fatwas are translated into English; check the original page before showing a quote in the UI. This calculator is an estimate that shows documented scholarly views. It is not a fatwa.

## Summary

Sure knows the balance and market value of every account. It does **not** know the **owner's intent**, and intent is what decides the ruling for most kinds of wealth.

- **Cash, bank accounts, term deposits and cryptocurrency** are zakatable at their full value (2.5%). They are all added into **one pool** that is compared with the nisab. Sources: IslamQA and the International Islamic Fiqh Academy (IIFA) for cash; IslamQA, FCNA and NZF for crypto.
- **No zakat** is due on a home, car or furniture kept for use. On **rented property**, zakat is due on the rent only, not on the property itself. **Pensions and end-of-service benefits** are not zakatable before they are received. Sources: IIFA, Ibn Baz, IslamQA.
- A personal-use asset only becomes a **trade good** (zakatable at market value) if it was acquired with a **firm intention to sell**.
- **Shares:** the question is *trading or holding?* The answer changes the zakatable amount from 100% of market value to the share's portion of the company's zakatable assets. NZF estimates that portion at 25%.
- The **default profile** chosen in the nisab report (IslamQA / Saudi Permanent Committee: silver nisab, hawl broken by a dip below nisab as the majority hold, no debt deduction) **covers most asset types without needing to leave it**.
- The default profile is **stricter** in two places: worn jewellery is zakatable (Ibn Baz), and credit cards and loans are not deducted.
- We must **leave the default profile, with a clear label**, where our notes have no documented IslamQA fatwa: bank interest, funds, bonds, sukuk, and the estimate percentage for long-term shares.
- **The most dangerous engineering mistake** would be to build the zakat pool on Sure's **net worth**. Net worth subtracts liabilities automatically. That would be a hidden debt deduction, which contradicts the default profile.

## 1. Cash and deposits are fully zakatable; interest and pensions are taken out of the pool

This section covers **Depository** accounts, and some savings recorded in other account types.

### Cash, current accounts and savings accounts

**Ruling:** cash, current accounts and savings accounts are zakatable at their full value once they reach the nisab and a year (hawl) passes.

- The basis is IIFA resolution **21 (9/3)** (Amman, 1986): paper money follows the rulings of gold and silver "with regard to ribā (usury), Zakāh, salam" ([IIFA Res. 21](https://iifa-aifi.org/en/32270.html)).
- IslamQA, citing the Academy, classifies a current account as a **loan to the bank** in fiqh terms. The bank guarantees it and must return it on demand, so the money stays owned and controlled by the account holder ([IslamQA 356323](https://islamqa.info/ar/answers/356323)).
- AMJA holds the same view ([AMJA 2759](https://www.amjaonline.org/fatwa/en/2759/zakat-on-money-deposited-in-the-bank)).
- Egypt's Dar al-Ifta says the due amount is "2.5% of the original deposit". It also mentions a less common view: someone who lives off the returns of a deposit pays zakat on the return only (10%, no hawl) ([Dar al-Ifta 6431](https://dar-alifta.org/en/fatwa/details/6431/zakat-on-bank-deposits)).

**Ask the user:** do you own this account alone, or is it shared with someone? (See assumptions.)

### Term deposits and blocked money

**Ruling:** a term deposit is zakatable **every year**, principal and profit, even if the owner cannot withdraw it.

- IslamQA: "Zakat is due on a bank deposit even if you are not allowed to withdraw the money." It cites IIFA resolution **143 (1/16)** (Dubai, 2005): zakat is due on investment accounts and their profits "whether long-term or short-term" ([IslamQA 375344](https://islamqa.info/ar/answers/375344)).
- The same resolution treats **cash security deposits** differently (tender guarantees, service deposits): these are **zakatable for one year only, when received back** ([IIFA Res. 143](https://iifa-aifi.org/en/32897.html)).
- **Money blocked against the owner's will** (court order, frozen account): IslamQA says "money that the owner has been prevented from using is not zakatable", because full ownership is a condition. It cites Ibn Taymiyyah, Abu Hanifa and Ibn Uthaymin, and recommends, as a precaution, paying one year's zakat when the money is received ([IslamQA 143816](https://islamqa.info/ar/answers/143816)).

**Ask the user:** was the money locked by your own choice (like a term deposit) or against your will? Is this account a held security deposit?

### Bank interest (riba)

**Ruling:** the main view in our notes is that interest is **not owned wealth** of the account holder. So it is not added to the zakat pool. All of it must be given away to charity, and it does not count as zakat.

- NZF: interest "is not subject to Zakat" and should be given to general charity ([NZF](https://nzf.org.uk/knowledge/do-i-pay-zakat-on-the-interest-i-have-accrued-in-my-bank-account)).
- AMJA: depositing money for interest is not allowed in the first place ([AMJA 2759](https://www.amjaonline.org/fatwa/en/2759/zakat-on-money-deposited-in-the-bank)).
- Kuwait Zakat House (on bonds): interest is spent "on charitable causes" and does not count as zakat. This is a secondary citation ([Kantakji](https://kantakji.com/files/baitalzakat.com-L100083.pdf)).
- **Egypt's Dar al-Ifta** is the exception: it calls the bank return a "dividend", and the zakat base is the original deposit ([Dar al-Ifta 6431](https://dar-alifta.org/en/fatwa/details/6431/zakat-on-bank-deposits)).
- **IslamQA's position on this was not verified** in our notes (answer 45691 was not fetched).

**Ask the user:** which transaction category in Sure holds interest? If interest is not separated, the whole balance is zakatable, and the user is reminded to purify (give away) the interest. Including it in the pool does not make it lawful.

### Pensions, end-of-service benefits and savings funds

**Ruling: there are two groups.**

**Group 1 — no zakat before the money is received.**
- IIFA 143 (1/16): it is "not obligatory for the worker or employee to pay Zakāh on such an amount throughout his service duration". The same applies to pensions, retirement benefits and savings funds. In private companies, the provisions are the employer's zakat ([IIFA Res. 143](https://iifa-aifi.org/en/32897.html)).
- IslamQA cites the **5th Symposium on Contemporary Zakat Issues**: no zakat "for the whole service period". Once received, the money counts as newly acquired wealth and is added to the person's other wealth for nisab and hawl. "The employee does not pay zakat on it, because his ownership of it is not complete" ([IslamQA 252545](https://islamqa.info/ar/answers/252545)).
- Egypt's Dar al-Ifta: "Zakat does not attach to it until it is received" ([Dar al-Ifta 9025](https://www.dar-alifta.org/ar/Fatwa/Details/24319/كيفية-إخراج-الزكاة-في-مكافأة-نهاية-الخدمة)).
- Zakat Foundation of America calls this the "strongest opinion" when the account has withdrawal restrictions and penalties. It then gives the **FCNA method** for those who require zakat: balance minus penalties, fees and taxes; pay 2.5% on what is left ([zakat.org](https://www.zakat.org/is-zakat-owed-on-401k-plans-and-individual-retirement-accounts-ira)).
- **AMJA** ties the ruling to the ability to withdraw: if you can withdraw, zakat is due; if not, it is not ([AMJA 21964](https://www.amjaonline.org/fatwa/en/21964/zakat-on-401k-or-retirement-plan)).

**Group 2 — NZF.**
- **Defined contribution (DC)** pensions are zakatable every year on their zakatable assets, even though they are locked, because they are registered in the member's name and the member carries the risk: "the inability to withdraw funds earlier than the date of maturity does not impact the ruling of Zakat" ([NZF](https://nzf.org.uk/knowledge/why-are-defined-contributions-zakatable-during-the-contribution-period/)).
- NZF agrees with everyone that **defined benefit (DB)** pensions and the state pension are not zakatable ([NZF](https://nzf.org.uk/zakat-on-pension)).

**Ask the user:** is this a pension account? Which type (DB, state pension, DC, savings fund)? Can you withdraw from it now, and with what penalty or tax?

### E-wallets and foreign currency

- Our notes found **no specific fatwa on PayPal balances or e-wallets**. The IslamQA answer we found describes what a PayPal balance *is*, not its zakat ([IslamQA 356323](https://islamqa.info/ar/answers/356323)). Treating it as cash is an **assumption by analogy** with a current account (a loan repayable on demand).
- **Foreign currency** is zakatable like local currency, valued at the rate on the due date. IslamQA: "the rise or fall of a currency has no effect on whether zakat is due". You may pay in that currency or its equivalent on the day of payment ([IslamQA 225587](https://islamqa.info/ar/answers/225587)).
- **Which exchange rate** (buy, sell or mid) is not specified by any source.

## 2. Shares and funds: trading at full value, holding at the share of zakatable assets

This section covers **Investment** accounts.

All bodies agree that **trading shares are trade goods**: 2.5% of their full market value on the due date.

For **held (long-term) shares**, the IIFA position changed:
- Resolution **28 (3/4)** (1988): zakat is on the return only — "there is no zakat on the share itself; zakat is due on the return" ([IIFA Res. 28](https://iifa-aifi.org/en/32294.html); [Arabic text](https://fiqh.islamonline.net/%D8%B2%D9%83%D8%A7%D8%A9-%D8%A7%D9%84%D8%A3%D8%B3%D9%87%D9%85-%D9%81%D9%8A-%D8%A7%D9%84%D8%B4%D8%B1%D9%83%D8%A7%D8%AA/)).
- Resolution **121 (3/13)** (Kuwait, 2001): zakat is on **the share's portion of the company's zakatable assets** (cash, inventory, and debts owed by solvent debtors). The shareholder must try to find this portion as best they can. Zakat falls back to the return only if the company has no zakatable assets ([IIFA Res. 121](https://iifa-aifi.org/en/32840.html)).
- Kuwait Zakat House (11th symposium) and AAOIFI Standard 35 follow resolution 121 (secondary citation) ([Kantakji](https://kantakji.com/files/baitalzakat.com-L100083.pdf)).

**IslamQA's position (the default profile):**
- Held shares are zakatable on the return **and** on the share's portion of zakatable assets, excluding "equipment, machinery, furniture and buildings". If the amount cannot be known, estimate it.
- The intent to trade must be "firm, with no doubt". Intending to sell "if the price doubles" does **not** make a share a trade good ([IslamQA 499930](https://islamqa.info/ar/answers/499930)).
- IslamQA quotes Ibn Uthaymin: "Zakah is due on commercial shares every year". It also quotes a less common view (Abu Zahra, Khallaf, Abd al-Rahman Hasan) that **all** shares are trade goods ([IslamQA 69912](https://islamqa.info/en/answers/69912/do-we-pay-zakah-on-shares)).
- IslamQA gives **no fixed estimate percentage**.

**Documented estimate percentages:**
- **25% (NZF)** — based on a study of the FTSE 100; it replaced NZF's older 40%. The effective rate is 0.625% of the portfolio value ([NZF proxy](https://nzf.org.uk/knowledge/zakat-on-share-investments-determining-a-proxy-for-calculation/)).
- **30% (Zoya)**, citing Joe Bradford ([Zoya](https://help.zoya.finance/en/articles/7244507-which-zakat-calculation-methodology-do-you-use)).
- No source was found for 33%.
- NZF says its percentage does not suit private companies or start-ups whose assets are mostly cash.

**Who pays?** The shareholder. The company pays on the shareholder's behalf if its articles say so, the general assembly decides it, the law requires it, or the shareholder authorises it ([IIFA Res. 28](https://iifa-aifi.org/en/32294.html)). If the company pays correctly, the shareholder owes nothing. If it pays less than due, the shareholder pays "the difference between the company's zakat and the correct zakat" ([IslamQA 499930](https://islamqa.info/ar/answers/499930)).

**Funds, bonds and sukuk:**
- Kuwait Zakat House (21st symposium, 2012), and AAOIFI by secondary citation: the unit holder pays. Trading units → market value. Investment units → net zakatable assets behind them.
- **Interest-bearing bonds:** zakat on the principal, not the interest.
- **Sukuk:** holders pay "according to the assets they represent" ([Kantakji](https://kantakji.com/files/baitalzakat.com-L100083.pdf)).
- NZF agrees on bonds: "only on the original investment… subtracting any interest received" ([NZF](https://nzf.org.uk/knowledge/shares-unit-trusts-and-equity-investments/)).
- Our notes have no estimate percentage for sukuk or bond funds.

**Other points:**
- **Cash in a brokerage account** is cash, fully zakatable. IslamQA cites the Permanent Committee: zakat is due on capital and profit if they are cash ([IslamQA 69912](https://islamqa.info/en/answers/69912/do-we-pay-zakah-on-shares)).
- **Cash dividends** count as cash if they are still held on the due date ([NZF](https://nzf.org.uk/knowledge/shares-unit-trusts-and-equity-investments/); [Musaffa](https://academy.musaffa.com/how-to-calculate-zakat-on-stocks/)). Do not add them to the pool twice.
- **Valuation** is at the price on the due date: "what counts is its price on the due date" ([Kantakji](https://kantakji.com/files/baitalzakat.com-L100083.pdf)).

**Ask the user:** do you hold this share or unit to trade or to keep? Is your intent firm? Does the company or fund pay zakat for you? Do you know the zakatable-assets percentage? Is it an interest bond or a sukuk? What was the bond's original amount?

## 3. Cryptocurrency is treated as cash by everyone who ruled on its zakat

This section covers **Crypto** accounts.

Every body in our notes that gave explicit guidance on crypto zakat treats it **like cash**: 2.5% of full market value, added to cash for the nisab.

- IslamQA: "Digital currencies have the ruling of paper money, and both are attached to gold and silver". Its nisab is measured "by silver, not gold" ([IslamQA 505892](https://islamqa.info/ar/answers/505892)). It is zakatable "if it reaches the nisab by itself or together with other currencies, gold or silver" ([IslamQA 452920](https://islamqa.info/ar/answers/452920)).
- **FCNA** (2019): "Bitcoins shall be treated with the same Islamic rulings that apply to all fiat currencies" ([FCNA](https://fiqhcouncil.org/regarding-the-islamic-ruling-on-bitcoins/)).
- **NZF** (Mufti Faraz Adam): "in the ruling of a currency (Thamaniyyah)" ([NZF](https://nzf.org.uk/news/is-there-a-zakat-levy-on-ones-bitcoin-holdings/)).
- **Zakat Foundation of America** agrees, but uses the gold nisab ([zakat.org](https://www.zakat.org/calculate-zakat-cryptocurrency)).

**Bodies that prohibited dealing in crypto** (the texts we fetched say nothing about zakat):
- **Egypt's Dar al-Ifta**, fatwa 4205 (2017) ([Dar al-Ifta](https://www.dar-alifta.org/ar/Fatwa/Details/14139/)).
- **Turkey's Diyanet** (2017) ([CNN Türk](https://www.cnnturk.com/turkiye/diyanetten-sanal-para-fetvasi-caiz-degildir)).
- **Darul Uloom Karachi** (2026): crypto is "not considered 'maal'" (not wealth) ([Dawn](https://www.dawn.com/news/2014534)).
- **IIFA** did not decide. Resolution 237 (8/24) says it is "still under consideration" ([IIFA Res. 237](https://iifa-aifi.org/en/33163.html)).
- We must **not** say these bodies hold that crypto has no zakat. They did not say that, even though Karachi's "not wealth" logically implies it.

**Tokens:** IFG distinguishes by intent: platform and governance tokens are zakatable if held to sell, not if held to use. Security tokens follow their underlying assets. IFG says its research on stablecoins is "not complete" ([IFG](https://www.islamicfinanceguru.com/articles/cryptocurrency-haram-or-halal-definitive-guide)).

**Ask the user:** is this balance a currency, or a token you hold to use? Do you want to exclude crypto, following those who say it is not wealth?

## 4. Property and vehicles: no zakat unless held for sale

This section covers **Property** and **Vehicle** accounts, and trade goods or personal-use items recorded as **OtherAsset**.

**Personal-use items.**
- Basis: the hadith "A Muslim owes no charity on his slave or his horse" ([Bukhari 1464](https://sunnah.com/bukhari:1464)).
- Ibn Baz: "A private car for use, and taxis, have no zakat" ([binbaz 10526](https://binbaz.org.sa/fatwas/10526/حكم-زكاة-السيارات-المتخذة-للاستعمال-وللاجرة)).
- Land bought to build one's own home has no zakat ([IslamQA 249774](https://islamqa.info/en/answers/249774)).

**Rented property.**
- IIFA resolution **2 (2/2)** (Jeddah, 1985): "zakat is not due on rented real estate and land themselves"; it "is due on the income, at one quarter of a tenth (2.5%), after a year passes from the day it is received" ([IIFA Res. 2](https://iifa-aifi.org/en/32196.html)).
- AAOIFI Standard 35, clause 4/2/1, agrees (per a summary) ([IslamicMarkets](https://islamicmarkets.com/publications/zakah-scope-of-standard)).
- Ibn Baz: "if a year passes on the rent and it reaches the nisab, it is zakatable" ([binbaz 10526](https://binbaz.org.sa/fatwas/10526/حكم-زكاة-السيارات-المتخذة-للاستعمال-وللاجرة)).
- IslamQA differs from IIFA on **when the rent's hawl starts**: from the date of the lease contract, not the day of receipt ([IslamQA 495747](https://islamqa.info/ar/answers/495747)).
- Less common view: Zakat Foundation of America says 10% or 5% on rent, citing an unnamed modern conference ([zakat.org](https://www.zakat.org/is-zakat-owed-on-rental-property)). Its attribution to Qaradawi and the 1984 Kuwait conference was not verified.

**Trade goods.**
- Anything bought with a firm intention to sell is valued every hawl at its **selling price, not its cost**, and zakat is 2.5%.
- Permanent Committee (9/324): trade goods "are valued at the end of the hawl at the price they are worth". Ibn Uthaymin: "what counts is their value when zakat is due" ([IslamQA 65515](https://islamqa.info/ar/answers/65515)).
- Ibn Qudamah sets two conditions: the item was acquired by an act such as purchase, and the intent to trade existed **at the time of acquiring it**. If the intent changes to keeping it, zakat stops ([IslamQA 249774](https://islamqa.info/en/answers/249774)).
- A good bought with cash that had reached the nisab takes **the hawl of that cash**. Al-Nawawi: "its hawl starts from when he owned the cash" ([IslamQA 161816](https://islamqa.info/ar/ref/161816)).
- **Land whose owner has not decided:** Ibn Uthaymin: "if one is hesitant even one percent, no zakaah is due on it" ([IslamQA 117711](https://islamqa.info/en/answers/117711)). Egypt's Dar al-Ifta says it is better to treat it as a trade good ([Dar al-Ifta 7736](https://www.dar-alifta.org/en/fatwa/details/7736/paying-zakat-on-a-piece-of-land)). AAOIFI is satisfied with the "mere intention to offer them for sale" ([IslamicMarkets](https://islamicmarkets.com/publications/zakah-scope-of-standard)).
- **Property under construction** intended for sale: "zakatable at its value on the due date, in its current state". If for living in, no zakat. If for renting, no zakat until it is rented. Money paid to a contractor under a valid istisna' contract has left the payer's ownership ([IslamQA 495747](https://islamqa.info/ar/answers/495747)).

**Ask the user:** what is each asset for (use, renting, selling, undecided)? Did you intend to sell it when you bought it? What is its current market value (not the amount you paid)?

## 5. Worn jewellery is where the default profile is strictest

This section covers gold and silver recorded as **OtherAsset**.

- **Bullion and gold coins** are zakatable — no disagreement in any source. So is jewellery kept as savings, by all sides. Even Egypt's Dar al-Ifta requires zakat on gold owned "purely to save, preserve wealth or invest" ([Dar al-Ifta 8848](https://www.dar-alifta.org/ar/fatwa/details/22484)).
- The nisab is measured by **weight of pure metal**:
  - 85 g of 24-karat gold (IslamQA) ([IslamQA 193553](https://islamqa.info/en/answers/193553/the-minimum-threshold-for-gold-and-silver-is-based-on-pure-gold-and-silver)).
  - 85 g of 21-karat gold (Egypt's Dar al-Ifta) ([Dar al-Ifta 8848](https://www.dar-alifta.org/ar/fatwa/details/22484)).
  - 92 g (Ibn Baz) ([binbaz 6654](https://binbaz.org.sa/fatwas/6654/حكم-زكاة-الحلي-المعد-للاستعمال-ومقدارها)).
- **Gemstones** in jewellery are not zakatable; only the gold in it is counted (Ibn Uthaymin) ([IslamQA 42238](https://islamqa.info/en/answers/42238/how-should-one-pay-zakaah-on-gold-that-is-mixed-with-diamonds)). Qaradawi reports consensus that pearls and diamonds are "exempt from zakat" ([IslamOnline](https://fiqh.islamonline.net/حكم-زكاة-الحلي/)).

**Jewellery worn for adornment — two views:**
- **Zakatable:** **Ibn Baz**: "the stronger view is that it is zakatable — jewellery in general, worn or not worn". He cites the hadith of the two bracelets and the hadith of Umm Salamah ([binbaz 31768](https://binbaz.org.sa/fatwas/31768/ما-الراجح-في-زكاة-الحلي-المستعمل)).
- **Not zakatable:** **Egypt's Dar al-Ifta** (2025): "a woman owes no zakat on gold she owns in order to wear it for adornment", even if she plans to sell some when needed. It attributes this to the Malikis, the relied-upon Shafi'i view and the Hanbali school ([Dar al-Ifta 8848](https://www.dar-alifta.org/ar/fatwa/details/22484)). **Qaradawi** agrees: "the view of those who deny zakat on jewellery is stronger and more fitting", adding that **forbidden** jewellery is zakatable "by consensus" ([IslamOnline](https://fiqh.islamonline.net/حكم-زكاة-الحلي/)).
- **The irony:** the default profile is built on Ibn Baz and the Permanent Committee, so here it takes the **stricter view** and differs from what Dar al-Ifta attributes to the majority.

**Ask the user:** weight in grams, karat, purpose (bullion, savings, adornment), and the weight of any stones. Sure stores the asset's value, not its weight.

## 6. Money owed to you is zakatable if the debtor can pay

Sure has no account type for money owed to the user, so it is recorded as **OtherAsset**.

- A debt owed by **someone who is able and willing to pay** is zakatable **every year**, as if the money were in the owner's hand.
- A debt owed by someone **in hardship or who delays** is not zakatable until received. When received, a new hawl starts.
- Source: IIFA resolution **1 (1/2)** "Zakāh on Debts" (Jeddah, 1985), known in Arabic numbering as 1 (2/1) ([IIFA Res. 1](https://iifa-aifi.org/en/32192.html)).
- Same view: Permanent Committee (9/191). On a debtor in hardship: "the creditor owes no zakat until he receives the debt and starts a new hawl". On an able debtor: "zakat is due from the creditor every time a year passes" ([IslamQA 1346](https://islamqa.info/ar/ref/1346)).
- **NZF** agrees in principle but differs in two ways: (1) it allows paying zakat for past years when a doubtful debt is finally received; (2) it excludes unpaid wages, mahr (dowry), inheritance, and debts not due within the zakat year. It also says you may not cancel a debt and count it as zakat ([NZF](https://nzf.org.uk/knowledge/debts-owed-to-you/)).

**Ask the user:** is the debtor able, acknowledging and willing to pay — or in hardship, delaying or denying? Is the debt unpaid wages, mahr, or a rental deposit?

## 7. Liabilities are not subtracted in the default profile — and Sure's net worth subtracts them by mistake

This section covers **CreditCard**, **Loan** and **OtherLiability** accounts.

There are **three positions** on deducting debts from the zakat pool:

1. **Debt does not prevent zakat.**
   - Permanent Committee: "the correct view among scholars is that debt does not prevent zakat". Ibn Baz calls it "the more correct of the two views".
   - Ibn Uthaymin makes one exception: a debt that is **already due and being demanded** is paid first, then zakat is paid on what remains ([IslamQA 22426](https://islamqa.info/ar/ref/22426)).
   - IslamQA: "there is no difference between a deferred debt and one that is currently due" ([IslamQA 120371](https://islamqa.info/en/answers/120371)).
2. **Deduct only what is due now.**
   - **AMJA**: "only the debt due", i.e. one month's instalment ([AMJA 76458](https://www.amjaonline.org/fatwa/en/76458/zakat-mortgage-deduction)).
   - **Zakat Foundation of America**: only payments due immediately on the zakat day ([zakat.org](https://www.zakat.org/can-student-loans-be-deducted-from-zakat-as-debt)).
3. **Deduct debts due in the next 12 months.**
   - **NZF**: the principal due in the coming lunar year; interest is not deductible. NZF advises using this deduction only if paying zakat would hurt your ability to repay ([NZF](https://nzf.org.uk/knowledge/which-debts-can-be-deducted-from-my-zakat-calculation/)).

**Credit cards:**
- NZF deducts the outstanding amount that will be paid within 12 months, not the unused limit ([NZF credit card](https://nzf.org.uk/knowledge/credit-card-liability-for-zakat-purpose)).
- Hanafi Mufti Zakariyya Makada also allows deducting it: "Yes" ([MuftiOnline](https://islamqa.org/hanafi/muftionline/96103/deducting-credit-card-bills-from-zakaat/)).

**No source** in our notes allows deducting the **whole principal of a loan**.

**Ask the user:** do you have a debt that is due, demanded by the lender, and that you will pay before paying zakat? (That is Ibn Uthaymin's exception inside the default profile.) If you choose another profile: how much is the instalment due now? How much principal is due in the next 12 months? How much of the balance is interest?

## 8. Mapping table for Sure

**Engineering rule #1: the zakat pool = the sum of zakatable assets according to this table — NOT net worth.** Liabilities are subtracted only in the options that say so.

| Sure account type | Default (IslamQA / Permanent Committee profile) | Labelled options | Source |
|---|---|---|---|
| Depository: current, savings, cash | 100% of balance on the hawl day, added to the cash pool | Advanced, not default: zakat on the return only for someone who lives off it (Egypt's Dar al-Ifta; it calls this a less common view) | [IIFA 21](https://iifa-aifi.org/en/32270.html); [IslamQA 356323](https://islamqa.info/ar/answers/356323) |
| Depository: term deposit | 100% of principal and profit every year | None | [IslamQA 375344](https://islamqa.info/ar/answers/375344); [IIFA 143](https://iifa-aifi.org/en/32897.html) |
| Depository: money blocked against the owner's will | Excluded, with a note: as a precaution, pay one year's zakat when received | None | [IslamQA 143816](https://islamqa.info/ar/answers/143816) |
| Depository: held security deposit | Excluded; one year's zakat when received | None | [IIFA 143](https://iifa-aifi.org/en/32897.html) |
| Depository: bank interest | **Whole balance is zakatable** (Sure has no reliable interest category, and separating it retroactively changes the daily balances), with a permanent reminder to purify the interest outside zakat. *Assumption:* IslamQA's position on interest was not verified (45691) | Labelled exit (NZF / Kuwait Zakat House): exclude interest manually and show it as "purification, not zakat". Egypt's Dar al-Ifta: the base is the original deposit | [NZF](https://nzf.org.uk/knowledge/do-i-pay-zakat-on-the-interest-i-have-accrued-in-my-bank-account); [Kantakji](https://kantakji.com/files/baitalzakat.com-L100083.pdf); [Dar al-Ifta 6431](https://dar-alifta.org/en/fatwa/details/6431/zakat-on-bank-deposits) |
| Depository/Investment: pension, end-of-service, savings fund | Excluded until received, then added as newly acquired wealth. **Technically:** identified by an explicit list of subtypes in `investment.rb` (401k, 403b, 457b, tsp, ira, roth_ira, sep_ira, simple_ira, sipp, workplace_pension_uk, rrsp, lira, super…), **not** by `tax_treatment`, because isa and tfsa (withdrawable) are marked tax_exempt, and 529_plan and hsa are marked tax_advantaged. Any other pension account needs a flag from the user, otherwise it is counted in full | FCNA: balance minus penalties and taxes. NZF: DC fund on its zakatable assets. AMJA: zakatable if withdrawal is possible | [IslamQA 252545](https://islamqa.info/ar/answers/252545); [zakat.org](https://www.zakat.org/is-zakat-owed-on-401k-plans-and-individual-retirement-accounts-ira); [NZF](https://nzf.org.uk/zakat-on-pension); [AMJA 21964](https://www.amjaonline.org/fatwa/en/21964/zakat-on-401k-or-retirement-plan) |
| Depository: e-wallet | 100% (**assumption by analogy**) | A "cannot be collected" flag excludes it | [IslamQA 356323](https://islamqa.info/ar/answers/356323) (classification only) |
| Depository: foreign currency | Converted at the exchange rate on the hawl day | None | [IslamQA 225587](https://islamqa.info/ar/answers/225587) |
| Investment: share or unit held to trade (firm intent) | 100% of market value on the hawl day | None | [IslamQA 499930](https://islamqa.info/ar/answers/499930); [IIFA 28](https://iifa-aifi.org/en/32294.html) |
| Investment: share or unit held long-term | **The zakatable-assets percentage the user enters** (best estimate; IIFA 121, IslamQA 499930). If not entered: counted temporarily at full value and labelled "**temporary — following the view that all shares are trade goods** (Abu Zahra and Khallaf, cited by IslamQA 69912)", and the result shows as incomplete until the percentage is entered. This figure must **not** be attributed to the default profile | **Labelled exit:** 25% (NZF) or 30% (Bradford/Zoya). IIFA 28: return only (not supported) | [IIFA 121](https://iifa-aifi.org/en/32840.html); [IslamQA 69912](https://islamqa.info/en/answers/69912/do-we-pay-zakah-on-shares); [NZF proxy](https://nzf.org.uk/knowledge/zakat-on-share-investments-determining-a-proxy-for-calculation/); [Zoya](https://help.zoya.finance/en/articles/7244507-which-zakat-calculation-methodology-do-you-use) |
| Investment: company or fund pays zakat itself | 0, or the difference the user enters | None | [IslamQA 499930](https://islamqa.info/ar/answers/499930); [IIFA 28](https://iifa-aifi.org/en/32294.html) |
| Investment: interest bonds, funds, ETFs | **Not supported in the hackathon version:** Sure's `securities.asset_class` is never written ("nothing writes these columns yet"), so bonds, sukuk and shares cannot be told apart automatically. The account uses the trading/holding rule above, and the user is warned | Kuwait Zakat House / NZF: bond on its principal; interest is for purification | [Kantakji](https://kantakji.com/files/baitalzakat.com-L100083.pdf); [NZF](https://nzf.org.uk/knowledge/shares-unit-trusts-and-equity-investments/) |
| Investment: sukuk, and sgb (interest-paying government gold bond) | Not supported automatically (same reason), with a warning | Kuwait Zakat House: according to the underlying assets | [Kantakji](https://kantakji.com/files/baitalzakat.com-L100083.pdf) |
| Investment: brokerage cash | 100% of `balances.end_cash_balance` | None | [IslamQA 69912](https://islamqa.info/en/answers/69912/do-we-pay-zakah-on-shares) |
| Investment: gold (gold, gold_etf, gold_mf) | Added by value to the pool, like OtherAsset gold | None | [IslamQA 452920](https://islamqa.info/ar/answers/452920); [IslamQA 201807](https://islamqa.info/ar/answers/201807) |
| Crypto: currencies (and stablecoins, **by assumption**) | 100% of market value on the hawl day, added to cash; silver nisab. *Assumption:* treating stablecoins as cash is our inference (IFG: "not complete") | Optional exclusion, labelled "some scholars do not consider it wealth (Darul Uloom Karachi)" | [IslamQA 505892](https://islamqa.info/ar/answers/505892); [IslamQA 452920](https://islamqa.info/ar/answers/452920); [Dawn](https://www.dawn.com/news/2014534) |
| Crypto: token held for use | Sure cannot tell a token from a currency, so it is treated as a currency | Labelled exit (IFG): excluded — **not built in the hackathon version** | [IFG](https://www.islamicfinanceguru.com/articles/cryptocurrency-haram-or-halal-definitive-guide) |
| Property / Vehicle: personal use (also the default when the user does not answer) | Excluded | None | [Bukhari 1464](https://sunnah.com/bukhari:1464); [binbaz 10526](https://binbaz.org.sa/fatwas/10526/حكم-زكاة-السيارات-المتخذة-للاستعمال-وللاجرة) |
| Property / Vehicle: rented out | Asset value excluded; rent counts as cash if still held | zakat.org: 10% or 5% of rent (needs income transactions) | [IIFA 2](https://iifa-aifi.org/en/32196.html); [IslamQA 495747](https://islamqa.info/ar/answers/495747); [zakat.org](https://www.zakat.org/is-zakat-owed-on-rental-property) |
| Property / Vehicle / OtherAsset: bought with firm intent to sell | 100% of the recorded market value on the hawl day, added to the pool. **The purpose has an effective date:** changing the intent to keeping stops zakat from that date; deciding to sell *after* buying does not make it a trade good (Ibn Qudamah). Do **not** automatically treat `investment_property` as "for sale" | None | [IslamQA 65515](https://islamqa.info/ar/answers/65515); [IslamQA 249774](https://islamqa.info/en/answers/249774) |
| Property: land with undecided intent | Excluded | Egypt's Dar al-Ifta 7736 / AAOIFI: zakatable | [IslamQA 117711](https://islamqa.info/en/answers/117711); [Dar al-Ifta 7736](https://www.dar-alifta.org/en/fatwa/details/7736/paying-zakat-on-a-piece-of-land) |
| Property: under construction for sale | Its value in its current state on the hawl day | None | [IslamQA 495747](https://islamqa.info/ar/answers/495747) |
| OtherAsset: gold or silver (bullion, savings) | **By the value recorded in Sure**, added to the pool and compared with the silver nisab — so weight and karat are not needed in the default profile | "Do not combine gold with silver" mode (Ibn Uthaymin, 144734) needs weight: not supported | [IslamQA 452920](https://islamqa.info/ar/answers/452920); [IslamQA 201807](https://islamqa.info/ar/answers/201807); [IslamQA 144734](https://islamqa.info/ar/answers/144734) |
| OtherAsset: jewellery worn for adornment | **Zakatable, labelled "Ibn Baz"** (the Permanent Committee's fatwa on jewellery and Ibn Uthaymin's view were not verified) | Egypt's Dar al-Ifta / Qaradawi / attributed to the majority: excluded | [binbaz 31768](https://binbaz.org.sa/fatwas/31768/ما-الراجح-في-زكاة-الحلي-المستعمل); [Dar al-Ifta 8848](https://www.dar-alifta.org/ar/fatwa/details/22484) |
| OtherAsset: money owed to the user by an able debtor | 100% every year | NZF: exclude unpaid wages, mahr, and debts not due within the year | [IslamQA 1346](https://islamqa.info/ar/ref/1346); [IIFA 1](https://iifa-aifi.org/en/32192.html); [NZF](https://nzf.org.uk/knowledge/debts-owed-to-you/) |
| OtherAsset: money owed by a debtor in hardship or who delays | Excluded; a new hawl starts when received | NZF: pay past years' zakat when received | [IslamQA 1346](https://islamqa.info/ar/ref/1346); [NZF](https://nzf.org.uk/knowledge/debts-owed-to-you/) |
| CreditCard | **Not deducted.** (A card balance falls due every month, so a default "deduct what is due" would equal deducting all of it — which is NZF's view and contradicts "no deduction" in the nisab report.) Anything paid before the hawl day already shows in the daily balance | Manual button labelled "Ibn Uthaymin: a debt that is due, demanded, and paid before zakat". Due amount only (AMJA / Zakat Foundation of America). Full outstanding balance (NZF, Makada) | [IslamQA 22426](https://islamqa.info/ar/ref/22426); [NZF](https://nzf.org.uk/knowledge/credit-card-liability-for-zakat-purpose); [MuftiOnline](https://islamqa.org/hanafi/muftionline/96103/deducting-credit-card-bills-from-zakaat/) |
| Loan | Not deducted | Manual button (Ibn Uthaymin). Instalment due now (AMJA). 12 months of principal without interest (NZF). No option to deduct the whole principal | [IslamQA 120371](https://islamqa.info/en/answers/120371); [AMJA 76458](https://www.amjaonline.org/fatwa/en/76458/zakat-mortgage-deduction); [NZF](https://nzf.org.uk/knowledge/which-debts-can-be-deducted-from-my-zakat-calculation/) |
| OtherLiability (including BNPL) | Not deducted | Same options as Loan (**assumption** — no specific fatwa on BNPL) | [IslamQA 120371](https://islamqa.info/en/answers/120371) |

## 9. Consistency with the nisab report: where we stay and where we leave

**Where it is consistent.** Most rulings here come from IslamQA, the Permanent Committee or Ibn Baz — the same base as the default profile: cash, deposits, blocked money, pensions before receipt, foreign currency at the hawl-day rate, trading shares, the firm-intent rule, crypto as cash with a silver nisab, personal-use items, rented property, trade goods at hawl-day value, undecided land excluded, debts owed by able and unable debtors, and no deduction of liabilities.

**Combining asset types** is also consistent with the earlier decision. The Permanent Committee (13/399) requires zakat on money if it "completes the nisab together with other currencies and goods prepared for trade" ([IslamQA 201807](https://islamqa.info/ar/answers/201807)). IslamQA adds crypto, gold and silver to cash ([IslamQA 452920](https://islamqa.info/ar/answers/452920)). So **one pool** compared with the silver nisab includes cash, crypto, gold, trade goods and collectable debts.

**One hawl** is also consistent: IslamQA adds end-of-service money, once received, to the person's wealth for nisab and hawl ([IslamQA 252545](https://islamqa.info/ar/answers/252545)), and a good's hawl is the hawl of the cash used to buy it ([IslamQA 161816](https://islamqa.info/ar/ref/161816)).

**Where the profile is stricter but still consistent.** Worn jewellery is zakatable (Ibn Baz), even though Egypt's Dar al-Ifta attributes the exemption to three schools. Debts that are due are not deducted except under Ibn Uthaymin's exception. Every option that differs is labelled with its source.

**Where we must leave the profile** (because our notes have no documented IslamQA view):
1. **Interest:** IslamQA's position was not verified; use NZF and Kuwait Zakat House, labelled with their names.
2. **Funds, bonds and sukuk:** use Kuwait Zakat House and AAOIFI (secondary citation).
3. **Estimate percentage for long-term shares:** IslamQA requires a best estimate but gives no number; 25% is labelled NZF, 30% Bradford/Zoya.
4. **Tokens held for use:** labelled IFG.
5. **Unpaid wages and mahr:** the exclusion is labelled NZF.

**One open tension in the hawl.** The nisab report decided that one day below the nisab breaks the hawl (majority view), and warned against applying daily breaking to trade goods, because the Malikis and (in the stronger Shafi'i view) the Shafi'is do not break the hawl of trade goods. The Hanbalis — the base of the default profile — do break it. So applying daily breaking to the **combined pool** remains an **assumption** until verified.

## 10. Explicit assumptions

These have no direct source and must be labelled as assumptions in the UI.

1. An asset whose purpose the user did not state is treated as a **personal-use item** and excluded. This follows the firm-intent condition (Ibn Qudamah, Ibn Uthaymin), but it is an engineering application of the rule, not a text.
2. A share whose intent and zakatable-assets percentage the user did not give is counted **100% as a precaution**. This matches the view that all shares are trade goods (cited by IslamQA 69912), but it is not IslamQA's own view.
3. E-wallets and agent-held cash are treated as cash, by analogy with a current account.
4. Stablecoins are cash, and staking rewards are added to their asset.
5. Sukuk are 100% zakatable unless their assets are known; money-market funds are fully zakatable because their assets are cash and debts.
6. A bond whose original amount is unknown is valued at its value recorded in Sure.
7. Gold is entered manually by weight and karat, because Sure stores only value. Men's gold worn for adornment is always zakatable — inferred from Qaradawi's statement on forbidden jewellery; our notes do not document the prohibition itself.
8. BNPL is treated as an instalment loan.
9. The price used for shares, crypto and currencies is the last available closing price on or before the hawl day; the price source is a product decision.
10. (Inherited from the nisab report.) A family in Sure is treated as **one owner** unless the user picks the accounts they own, and the daily below-nisab test applies to the whole combined pool at that day's prices.

## 11. Not supported

The hackathon version does not support cases where our notes are not enough to build a rule. The user sees a note to ask their local fatwa authority.

1. **Business zakat** based on company balance sheets (our AAOIFI notes cover individuals only).
2. **Full per-share zakatable-asset calculation** (needs third-party balance-sheet data such as Musaffa or Zoya).
3. **Return-only method** (IIFA 28) and the **10%-of-net-profit method** attributed to Qaradawi for factories (both need company profit data).
4. **NFTs**, **liquidity tokens** and **locked tokens** (no fatwa found).
5. **Platinum** and metals other than gold and silver.
6. **Crypto acquired through a forbidden transaction**, which must be disposed of rather than zakated.
7. **Off-plan property** when its market value differs a lot from the instalments paid.
8. **The Hanafi split of debts** into strong, medium and weak, and the **Maliki rule for the hoarding trader** who pays once on sale.
9. **Refundable rental deposits.**
10. **Livestock and crops** (outside Sure's account types).

## 12. Gaps and unverified sources

**Primary texts not read.**
- AAOIFI Standard 35 itself was not read. All its clause numbers (4/1, 4/2/1, 5/2/2, 5/2/6/3, 4/2/4, 3/4/1/5) come from the IslamicMarkets summary or the Kantakji compilation.
- The Arabic text of IIFA 143 was not found; its paragraph on restricted accounts is cited via IslamQA 375344.
- The IIFA debts resolution was read in a cut-off English page; the Arabic text was not read.
- IIFA 120 (3/13) was not fetched.
- Kuwait Zakat House symposium texts (5th, 11th, 21st, 23rd) are all secondary citations. No resolution of the 29th symposium on digital assets was found.
- **Qaradawi's Fiqh al-Zakah** was not checked on rental property, shares, or the 10% distributions method.
- The 1984 Kuwait conference resolution on rent was not verified.

**Positions not verified.**
- IslamQA on interest (answer 45691); Egypt's Dar al-Ifta fatwas 24104 and 5870 on bank returns.
- The Permanent Committee's fatwa on jewellery; an explicit Ibn Uthaymin fatwa on worn jewellery; a primary Hanafi text on jewellery.
- The "customary amount" limit on jewellery in the Shafi'i and Hanbali schools.
- Not read: Ibn Baz fatwas 22453 (built a house, then decided to sell) and 8946 (debt owed by someone in hardship); IslamQA answers 211149, 145095, 540184, 146692, 152090 and 462994.
- Not verified: Jordan's Ifta on Bitcoin; Islamweb and AMJA on crypto; whether an AAOIFI digital-asset standard exists; any IIFA crypto resolution after 2019.
- Not read: final ZATCA rules for funds, and whether a shareholder is cleared when the company pays zakat.
- Not read: SeekersGuidance on DC pensions; other AMJA fatwas on pensions.

**Open contradictions.**
- The Hijri month of IIFA 2 (2/2) is Rabi' al-Awwal on the English page and Rabi' al-Akhir on the Arabic page.
- The rent's hawl starts on the day of receipt (IIFA) vs. the contract date (IslamQA 495747).
- The gold nisab is 85 g of 24-karat (IslamQA) vs. 85 g of 21-karat (Egypt's Dar al-Ifta).
- NZF allows paying past years on a doubtful debt once received; IIFA and the Permanent Committee start a new hawl.
- No source says which exchange rate to use (buy, sell or mid), which platform's crypto price to use, or whether to subtract liquidation fees.

## 13. Conclusion

The real difference between a careful zakat calculator and a misleading one is **not** the fiqh of the nisab. It is **two fields that Sure does not know**: the **purpose of the asset** and the **nature of the liability**. The same house has a zakat base of zero or its full value depending on why the owner holds it. The same share is zakatable at full value if held to trade, or at its share of zakatable assets if held long-term.

So the account screen should be a short series of questions for every non-cash asset: purpose, whether the intent is firm, and whether zakat is already paid on it. When the user says nothing, the default must be backed by a source: personal use for property and vehicles. For shares, the app must **ask for an answer and not invent a silent number**.

This research also shows that the Saudi profile is not always "the easiest", as its silver nisab might suggest. It is stricter on jewellery and debts, and more lenient on undecided land and pensions. Mixing profiles — for example, taking Dar al-Ifta's jewellery exemption while keeping the Saudi "no debt deduction" — produces a combination that **no single authority holds**. Labelling every departure from the profile with its source is therefore not cosmetic: it is what keeps the calculator honest. This calculator is an estimating tool that shows documented views. It is not a fatwa.

## 14. Advisory board review (changes and decisions)

Five advisers reviewed this report from the fiqh, technical, user-experience and presentation angles, then reviewed each other's comments and checked Sure's code. The table above was updated accordingly. Other decisions:

**Calculation decisions**
- **Daily hawl-breaking applies to fiat cash only** (Depository and brokerage cash). Other wealth (crypto, shares, gold, trade goods) is added at its value **on the hawl day only**. Reason: IslamQA 452920 and 201807 allow combining for the **nisab**, but no source breaks the hawl because of daily price swings, and the nisab report itself found no source for a daily test price. *Labelled assumption.* This also corrects the nisab report's wording "daily breaking must not be applied to trade goods": the Hanbalis do break their hawl, so the accurate wording is "not applied in the hackathon version because there is no source for the daily price".
- **No silent number:** every figure in the result shows the rule name and its source next to it, and every assumption carries an "assumption" label.
- **Missing exchange rate:** in `account_totals.rb` a balance in a currency with no rate silently becomes zero, and in `chart_series_builder.rb` a later day's rate may be borrowed. Decision: if a rate is missing for any day of the hawl, the calculator **stops and shows a message**; it never computes with zero.
- **Start of data:** if the balance history is shorter than one full hawl, or the first day above the nisab is the first recorded day, the calculator shows "the first hawl cannot be verified" and asks the user for a date (IslamQA.org 164824).
- **Disabled and closed accounts** (disabled is in `HISTORICAL_STATUSES`): their historical balances count on the days they existed. *Assumption.*
- **Property and Vehicle values** are entered manually and are not updated daily, so a property trade good's value is the last value recorded before the hawl day. Declared as a limit.

**Reference test cases (for the submission and the demo)**
Tests with hand-calculated numbers, each linked to its source:
- Cash above the nisab for a full hawl → 2.5% (IIFA 21).
- One day below the nisab → a new hawl starts (IslamQA 99381).
- Home lived in → zero (Bukhari 1464).
- Land bought to sell → its value × 2.5% (IslamQA 65515).
- Credit card → not subtracted (IslamQA 120371).
- 401k → excluded (IslamQA 252545).
- Editing an old transaction → the result changes.

**To build tomorrow:** Depository (including cd) and foreign currencies; crypto; Investment with a trading/holding question and a user-entered percentage; excluding pensions by the subtype list; Property/Vehicle/OtherAsset with a purpose field (use, rent, bought to sell, undecided) and an effective date; gold by value; liabilities at zero with Ibn Uthaymin's manual button; showing the zakat pool next to net worth with two lines explaining the difference; and a "not a fatwa" notice.

**Declared unsupported (in addition to the list above):** bonds, sukuk and funds automatically; sgb; tokens, NFTs and staking; gold by weight and the "do not combine" mode; pension accounts not in the subtype list unless flagged; automatic interest separation; money owed to the user unless recorded as OtherAsset with the debtor's status.

**UI wording** (plain language instead of fiqh terms):
- "able and willing debtor" instead of *malī' bādhil*
- "items for personal use" instead of *'urūḍ al-qunya*
- "zakat year (Hijri year)" instead of *ḥawl*
