<!--
DRAFT (Baraa, 2026-12-05). Step 8 polishes this against the shipped code.
Before submission, check:
  - every feature described below exists in the final code (steps 2-7);
  - the "Consulted scholars" section has real names, dates and answers;
  - policy citations match config/zakat/policies/v1/*.yml exactly.
-->

# Zakat

Sure can estimate a user's zakat from the accounts and balances it already
keeps. The feature is **opt-in**: nobody sees madhhab questions or zakat
figures until they turn it on.

This is an aid for planning, not a fatwa. Every figure shows the rule it used
and where that rule comes from, and the page tells users to ask a scholar
they trust about their own case.

## What the user sees

The **Zakat** page shows five separate figures. They are never merged,
because each means something different:

| Figure | Meaning |
| --- | --- |
| **Expected** | An estimate for the hawl that is still running. It changes as the user's records change. |
| **Due** | The amount fixed on the due date of each completed hawl. It does not change after that day. |
| **Saved** | Money the user has set aside for zakat. This is planning only; saving is not paying. |
| **Paid** | Payments the user has recorded. |
| **Remaining** | Due + accepted corrections − Paid, for each hawl. |

Below the figures:

- **How it was calculated**: one line per account with its balance, the
  user's ownership share, the rule applied, and a citation for that rule.
- **The hawl**: start date and due date in Hijri and Gregorian, and how far
  through the year the user is.
- **Month by month**: the zakatable pool at the end of each month.
- **Questions**: anything the app needs the user to answer before it can
  count an account (see "Result status").

## Setting it up

1. Turn zakat on and choose a madhhab: **Hanafi, Maliki, Shafi'i or
   Hanbali**.
2. Hanafi users also choose the metal that sets the nisab for paper money:
   **gold or silver**. The other three madhhabs use gold (see the decisions
   below).
3. Answer the questions the app asks about specific accounts, for example
   your ownership share of an account someone shared with you, or whether
   a retirement fund can be withdrawn.

Changing madhhab later is allowed. Hawls that are already finalized keep the
madhhab they were calculated under. For a hawl that is still running, the
user chooses to **continue** it under the new madhhab or **restart** it from
the day of the change.

## Rules shared by all four madhhabs

| Rule | Value |
| --- | --- |
| Rate | 2.5% (one fortieth) |
| Year | Lunar (Hijri) only. The due date is the same Hijri day one year later. |
| Nisab | Gold 85 g or silver 595 g, pure metal (20 mithqal / 200 dirhams, 7:10 weight ratio) |
| Prices | Gold (XAU), silver (XAG) and exchange rates come from Sure's server-side rate providers, never from the user |

## Where the madhhabs differ

Each madhhab's rules live in a policy file,
`config/zakat/policies/v1/<madhhab>.yml`. Each rule in it has a citation
taken from the team's research (`docs/zakat-research/en/`). The app adds no
rule of its own.

| Question | Hanafi | Maliki | Shafi'i | Hanbali |
| --- | --- | --- | --- | --- |
| Must wealth stay above the nisab all year? | No. Only at the start and the end of the hawl. A dip in between does not matter; only losing everything breaks it (Radd al-Muhtar 2/302) | Yes, all year (al-Dhakhira 3/34; al-Sharh al-Kabir 1/462) | Yes, all year. Even a short dip breaks the hawl (al-Majmu' 6/8) | Yes, all year, but a shortfall of one or two grains is excused (Kashshaf 2/178; al-Insaf 3/11) |
| New money (salary, gift) | Joins the running hawl (Radd al-Muhtar 2/288) | Its own hawl from the day received (Dasuqi 1/459) | Its own hawl, but counted with existing wealth to reach the nisab (al-Majmu' 5/364) | Its own hawl, but counted with existing wealth to reach the nisab (Kashshaf 2/176) |
| Do the user's debts reduce zakat? | Yes, debts owed to people (Radd al-Muhtar 2/260) | Yes, against cash and trade goods, after other property the user owns is set against the debt (Dasuqi 1/480, 1/482–483) | No (Hashiyat Tuhfa 3/337) | Yes, on cash and trade goods (Kitab al-Zawa'id p. 209) |
| Paper-money nisab metal | User's choice: gold or silver | Gold | Gold | Gold |

When new money gets its own hawl, it becomes a separate **lot**. Spending
comes out of the oldest lot first.

### Where sources disagree or say nothing

Some questions have no clear answer in a madhhab's books, or its scholars
disagree. In those cases the team adopted the **prevailing view of that
madhhab**. The policy file marks these rules `status: adopted`, and the page
labels them "adopted by the team as the prevailing view". The rest of the
page treats them like any other rule, so they are visible and can be checked.

## Decisions the team made

1. Zakat is opt-in. The madhhab is chosen when the user turns it on.
2. Only the four madhhabs. No country or regional profiles.
3. Lunar year only, at 2.5%.
4. Paper money uses the gold nisab for Maliki, Shafi'i and Hanbali. Hanafi
   users choose gold or silver. No classical text answers this question for
   any madhhab, so it follows the team's consultations (below).
5. Every rule comes from the policy files, each with a citation.
6. Where a madhhab's sources disagree or are silent, its prevailing view is
   adopted and labelled.
7. The amount owed is fixed on the due date. Wealth gained after that waits
   for the next hawl.
8. A payment in another currency or in metal is converted at the rate of the
   day it was paid. The amount owed does not change.
9. Payments go to the oldest unpaid hawl first. A payment made before any
   hawl is due is an advance, applied when the next hawl is finalized.
10. Prices come only from the server: a stored rate from the last 24 hours,
    then the primary provider, then the fallback provider. If all fail, the
    result is held.
11. The owner of an account starts at a 100% share. A person an account is
    shared with must state their share. Shares in one account cannot add up
    to more than 100%, so the same money is never counted twice.

## Result status

| Status | What the user sees |
| --- | --- |
| Not enrolled | Only the opt-in screen |
| Needs input | Questions to answer. No final figure until they are answered. |
| Held | "Waiting for reliable prices." Balances are still shown, but no figure that depends on a missing price. |
| Partial | A figure labelled "partial, not final", with the lines that are missing |
| Final | Every input is known and every rule is cited |

The app prefers showing no number to showing a wrong one.

## Keeping results up to date

When the user adds, edits, deletes or imports a record, Sure rebuilds the
account's daily balances. When that finishes, the zakat result is
recalculated. This includes changes to records from earlier months.

- A **running** hawl simply updates: its figure is an estimate.
- A **finalized** hawl is never rewritten. If a later change means the
  amount should have been different, the app proposes a correction (an
  arrears or an overpayment) with the old and new figures. The user reviews
  it and accepts it before Remaining changes. The original record of the
  calculation is kept.

The recalculation runs for every enrolled user whose zakat counts the
account: its owner, and users it is shared with who include it in their
finances. It rechecks every finalized hawl that fell due in the last three
lunar years. Several syncs in a row lead to one recalculation per user, and a
failed sync leads to none. A zakat error is logged and never fails the sync.

A daily job finalizes hawls that reach their due date. If a price for the due
date is missing, or a question is unanswered, the hawl is not finalized and
the job tries again the next day.

## Payments and obligations

- **Fixing the amount.** On the due date the app works out the hawl again
  from current data and fixes the amount (2.5% of that lot's value after
  debts). It keeps a record of every account, share, price (with its source
  and time) and ruling used. If a price is missing or a question is
  unanswered, the hawl stays due and the app tries again the next day.
- **Zakat still owed from an earlier year.** Every madhhab's file says unpaid
  zakat from an earlier year is a debt that reduces the next year's base
  (`arrears.prior_zakat_reduces_later_base`). If that debt takes the
  holdings below the nisab, nothing is due that year (Maliki: oldest year
  first, stop when the nisab breaks). For Maliki, property that is not
  zakatable and that other debts have not already used absorbs this debt
  first. If the user later records a payment for the earlier year, dated
  before the later due date, the app proposes a correction to the later
  year.
- **Early payments.** A payment counts toward a hawl only within the
  madhhab's limit before the due date (`payment.early_payment_limit`):
  Hanafi, any time; Shafi'i and Hanbali, one lunar year; Maliki, one lunar
  month. Money paid earlier stays as unallocated credit and is shown as
  such.
- **Paying too much.** The leftover after every due hawl is paid moves on to
  the next hawl only where the madhhab allows it
  (`payment.overpayment_carry_forward`: Hanafi yes, others no). Otherwise it
  stays as unallocated credit.
- **When the history starts above the nisab.** The app asks when the user
  first reached the nisab and stores the date (`zakat_profiles.nisab_reached_on`).
  The hawl then runs from the latest lunar anniversary of that date.
- **Changing madhhab.** The user either continues the running hawl under the
  new madhhab (same start date) or restarts it from the day of the change.
  Earlier hawls keep their madhhab. A hawl that is due but not yet finalized
  must be finalized first.

## Limits

The app does not calculate the following. It shows these limits to the user
instead of guessing:

- **Jewellery.** Sure does not store jewellery items, weight, purity or use,
  which the madhhabs need to rule on it.
- **Data Sure does not store.** If a ruling needs a fact Sure does not have,
  the app asks the user. If it cannot ask, the case is left out of the
  calculation and listed on the page.
- **Livestock, crops, minerals and buried treasure.** These have other rates
  and nisabs.
- **Business zakat** beyond marking an account as trade goods.
- **Moon sighting.** Hijri dates are calculated, so they can be a day or two
  off a local moon-sighting calendar.
- **Gregorian (solar) year.** Not offered; the team chose the lunar year.
- **Shafi'i: profit sold and held as cash.** The azhar view gives profit
  that is sold and kept as cash its own hawl. Every gain joins its principal
  instead. Joining is the cautious choice, because zakat falls due sooner
  rather than later (team decision, 2026-12-05).
- **Rulings adopted for mufti review.** Nothing is left unsupported (team
  rule). Where the policy files were silent, the team adopted the madhhab's
  prevailing view from the research, or, where the research says nothing,
  the cautious option under which zakat is not missed. Each is in the
  policy file as `status: adopted` with the note "needs mufti review". That
  status, basis and note are for internal review only: the page shows each
  ruling's citation and nothing about who adopted it (team decision,
  2026-12-05). The adopted rulings are:
  - Maliki trade goods are a mudir's: valued and counted every year
    (cautious; Sure cannot tell a mudir from a muhtakir).
  - Maliki profit that completes holdings below the nisab dates the hawl
    from the earliest day they were held (cautious).
  - Maliki money moved in from a personal-use account (a car or home sold)
    starts its own hawl, as the price of sold qinya does (Dasuqi 1/462).
  - Shafi'i trade goods need the nisab at year end only, so a mid-year dip
    does not break the hawl while they are held (Rawda 2/267).
  - Shafi'i silver keeps its own hawl against its own 595 g nisab
    (Rawda 2/257); silver bought during that hawl joins it (cautious).
  - Shafi'i trade goods are valued in the account's currency, standing for
    the currency they were bought with (Tuhfa, matrix G4).
  - Shafi'i, Hanbali and Maliki: money moved in from another account that
    does not count (a pension, say) joins the open lots (cautious).
- **Lots and value changes.** Exchange-rate, metal-price and market moves
  are shared by all open lots in proportion to their value.
- **Duplicate background jobs elsewhere in Sure.** sidekiq-unique-jobs does
  not deduplicate ActiveJob jobs (their lock arguments include the random
  job id). Zakat::RecalculateJob coalesces its own runs; other jobs that rely
  on the gem are out of scope here.

## Consulted scholars

The team consulted contemporary muftis by phone on the questions the
classical texts leave open, mainly which metal sets the nisab for paper
money.

<!-- TODO (Baraa): fill in from the call notes. Do not publish without real entries. -->

| Mufti | Madhhab / institution | Date | Question | Answer |
| --- | --- | --- | --- | --- |
| _TBD_ | _TBD_ | _TBD_ | _TBD_ | _TBD_ |

## Research and sources

- `docs/zakat-research/en/04-madhhab-ruling-matrix.md`: all four madhhabs,
  rule by rule, with citations.
- `docs/zakat-research/en/05-maliki-supplement.md`: Maliki rules from
  Hashiyat al-Dasuqi, with the values used in `maliki.yml`.
- `docs/zakat-research/en/01-asset-types.md`,
  `02-nisab-and-hawl.md`, `03-obligations-ledger.md`: asset types, nisab and
  hawl, and how obligations and payments are recorded.
- `docs/zakat-architecture.md`: the technical design.
