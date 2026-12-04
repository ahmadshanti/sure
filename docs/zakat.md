# Zakat

Sure estimates a user's zakat from the accounts and balances it already keeps.
The **Zakat** page (sidebar, or `/zakat`) shows:

- **Expected zakat**: 2.5% of today's net zakatable wealth, due on the
  anniversary of the current hawl (zakat year).
- **The current hawl**: when it started, when it ends (Gregorian and hijri
  dates), and how far through it the user is.
- **Zakat that has fallen due**: every hawl in the history checked that reached
  its anniversary with wealth at or above the nisab, and the zakat on it.
- **How it is calculated**: one row per account with its balance, the rule
  applied, the amount it adds or deducts, and the sources for that rule.
- **Month by month**: net zakatable wealth at the end of each month and the
  zakat it would carry if the year ended then (an estimate).
- **Hawl history**: each hawl found, its status, its lowest point and how it
  ended.
- **Rules used**: the nisab, rate, hawl ruling and calendar in force, with
  sources.

This is an estimate to help people prepare. It is not a fatwa; the page and
this document tell users to ask a scholar they trust about their own case.

## How a user sets it up

1. Open **Zakat → Settings** and choose:
   - **Nisab standard**: gold (85 g) or silver (595 g).
   - **Metal price per gram** in the family currency (only the chosen metal is
     required).
   - **Hawl ruling**: Hanafi, or Maliki/Shafi'i/Hanbali (see below).
   - **Zakat year**: lunar (2.5%) or Gregorian (2.5775%).
2. Review each account's **rule** on the Zakat page. Defaults are applied
   automatically; the ones that depend on the user's intent (a house to live
   in or to sell, shares to trade or to keep) are marked **Check this** until
   the user saves a rule.

## Rules implemented

### Nisab

| Standard | Weight | Basis |
| --- | --- | --- |
| Gold | 85 g (20 dinars × 4.25 g) | "When you possess twenty dinars and one year passes on them, half a dinar is payable." [Abu Dawud 1573][abu-dawud-1573]; weights from [Zakat Foundation of America][zfa-weights]; AAOIFI Shari'ah Standard No. 35 uses 85 g / 595 g ([AAOIFI SS 35][aaoifi-35]) |
| Silver | 595 g (200 dirhams × 2.975 g) | "No zakat on less than five awaq of silver" [Bukhari 1447][bukhari-1447] |

The nisab is converted to the family currency with the price the user enters.
If the user enters the price in another currency (for example after changing
the family currency), it is converted at the latest stored exchange rate; if
there is none, the page asks for a price in the family currency instead of
guessing.

### Rate and zakat year

- **Lunar year: 2.5%** (one fortieth) of net zakatable wealth on the
  anniversary ([Abu Dawud 1573][abu-dawud-1573]).
- **Gregorian year: 2.5775%**. A solar year is about 11 days longer, so AAOIFI
  raises the rate ([AAOIFI via Amal Invest][solar-rate]).

The anniversary of a lunar hawl is the same hijri day and month one year
later. Hijri dates use the **tabular (arithmetic) Islamic calendar**; it agrees
with Umm al-Qura for most dates (1 Ramadan 1447 = 18 February 2026) but can be
a day or two off a moon-sighting calendar. The page labels hijri dates
"approx.".

### Hawl (the zakat year)

A hawl starts on the first day **net zakatable wealth** reaches the nisab and
ends on its anniversary. Zakat is due if wealth is still at or above the nisab
that day, and the next hawl starts that same day. If it is below the nisab,
nothing is due and a new hawl starts the next time wealth reaches the nisab.

What happens when wealth dips below the nisab during the year depends on the
user's choice ([Zakat Foundation of America][zfa-hawl],
[NZF][nzf-fluctuations]):

| Ruling | A dip below the nisab inside the year | Ends the hawl when |
| --- | --- | --- |
| **Hanafi** (default) | Ignored; only the start and the end count | Net wealth falls to zero or below |
| **Maliki, Shafi'i, Hanbali** | Ends the hawl | Any day below the nisab |

Wealth is aggregated across all zakatable accounts (one hawl for the user's
pooled wealth, as in the NZF and AAOIFI calculators), rather than one hawl per
asset.

The hawl is traced over Sure's **daily** balance history, up to three lunar
years back. If wealth was already above the nisab on the first day checked,
the page says the hawl may have started earlier.

### Account rules (treatments)

Every account gets one rule. Defaults by account type, all changeable:

| Rule | Counts | Default for | Sources |
| --- | --- | --- | --- |
| Cash and bank balances | 100% | Cash, checking, savings, CDs, money market | [Abu Dawud 1573][abu-dawud-1573], [AAOIFI SS 35][aaoifi-35] |
| Cryptocurrency | 100% at market value | Crypto | [NZF][nzf-crypto] |
| Gold and silver | 100% | – | [AAOIFI SS 35][aaoifi-35], [NZF][nzf-jewellery] |
| Held for resale (trade goods) | 100% at market value | – | [Darul Ifta Birmingham][trade-goods] |
| Shares held to trade | 100% at market value | Brokerage-type investment accounts | [NZF][nzf-shares] |
| Long-term shares | Cash 100%, holdings 25% (or the user's %) | – | NZF's 25% proxy for the companies' zakatable assets ([NZF][nzf-shares]) |
| Retirement / pension | The user's % (default 100%) | Tax-deferred, tax-exempt and tax-advantaged investment subtypes (401k, IRA, ISA, pension…) | Withdrawable amount minus penalty and tax ([AMJA][amja-retirement]) |
| Custom share | The user's % | – | – |
| Personal use (exempt) | 0% | Property, vehicle, other asset | No zakat on a home lived in or a car used ([IslamQA 224770][islamqa-personal]) |
| Not mine / leave out | 0% | – | – |
| Debt due now | Deducted in full | Credit card, other liability | [NZF deductible liabilities][nzf-debts] |
| Long-term debt | Deducts up to 12 monthly instalments, never more than the balance | Loan (instalment from the loan's contracted payment, or the user's entry) | [NZF][nzf-debts], [SeekersGuidance][seekers-debt] |
| Not deducted | 0 | – | Abu Hanifah's own view that long-term debt does not reduce zakat ([Zakat Foundation of America][zfa-mortgage]) |

For investment accounts, "long-term shares" splits the balance into the
account's cash (counted in full) and holdings (counted at the percentage).

### Currencies

Each account's contribution is worked out in its own currency and converted
into the family currency **at that day's stored exchange rate**, using the
same rule as the net worth chart (`ExchangeRate.rate_sql`: the latest rate on
or before the day, else the earliest after it). An account with no stored rate
at all is left out and named in a warning; it is never counted at 1:1.

## Keeping results up to date

Nothing is cached or stored about the result. Every visit recomputes the
assessment from the `balances` table, which Sure rebuilds whenever entries
change. So adding, editing, deleting or **importing** a transaction or
valuation, including one from months ago, changes the zakat as soon as the
account's sync finishes. While a sync is running the page says so.
`test/models/zakat/assessment_test.rb` edits and deletes a 200-day-old entry
and checks the result each time.

## Who can see and change what

- Zakat is owed by a person, so the **profile** (nisab, prices, ruling,
  calendar) belongs to the signed-in user.
- The page counts only accounts that count in **that user's finances**: ones
  they own, or that are shared with them with "include in my finances"
  (`Account.included_in_finances_for`). Another member's private account is
  never read.
- An account's **rule** is stored on the account, so it is the same for every
  member who counts it. Only someone who can edit the account (owner, or a
  share with full control, `Account.writable_by`) can change it; anyone else
  gets a 404, and the page shows the rule read-only.

## Assumptions

- Account balances in Sure are the user's own, fully owned wealth.
- Investment and crypto balances are already at market value (Sure values
  holdings at market prices).
- The metal price entered today is used for the nisab on every past day of
  the history checked.
- Liability balances are the amount owed; a credit balance on a debt is not
  treated as money owed to the user.
- Wealth is pooled: one hawl for all zakatable wealth together.

## Not supported (known limits)

- **Zakat payments are not tracked.** The page lists zakat that fell due but
  cannot tell whether it was paid, and does not reduce later years by amounts
  paid.
- **Historical metal prices**: the nisab does not change with the gold or
  silver price over time.
- **Per-asset hawls** (the Shafi'i treatment of newly acquired wealth with its
  own year) and **fixed zakat dates** (for example always paying in Ramadan).
- **Look-through of company balance sheets** for long-term shares; only the
  proxy percentage is supported.
- **Agricultural produce, livestock, rikaz (buried treasure) and minerals**,
  which have different rates and nisabs.
- **Business zakat** (inventory, receivables, business debts) beyond marking an
  account as trade goods.
- **Money owed to the user** (receivables) other than through an account the
  user marks as cash.
- **Jewellery for personal use**: the user chooses gold/silver (Hanafi) or
  personal use (majority); the app does not decide.
- **Moon-sighting dates**: the tabular hijri calendar can be a day or two off.
- **Accounts that are disabled or pending deletion** are not counted.
- History older than three lunar years is not read.

## Architecture

```
ZakatController#show ─► Zakat::Assessment ─► Zakat::WealthSeries ─► balances + exchange_rates (one SQL query)
                                         └─► Zakat::HawlTracker  (pure Ruby, daily walk)
                                         └─► Zakat::Profile / Zakat::AccountSetting / Zakat::Treatment
```

- `app/models/zakat.rb`: constants (nisab weights, rates, rulings).
- `Zakat::Profile` (`zakat_profiles`, one per user): nisab standard, metal
  prices and their currency, hawl ruling, calendar.
- `Zakat::AccountSetting` (`zakat_account_settings`, one per account): rule,
  optional percentage, optional monthly instalment. Accounts without a row use
  `Zakat::AccountSetting.default_for`.
- `Zakat::Treatment`: the rule catalogue; turns a balance into a signed
  contribution and names its sources.
- `Zakat::WealthSeries`: one query that, for every day and account, takes the
  latest materialized balance and the day's exchange rate, then applies each
  account's treatment.
- `Zakat::HawlTracker`: walks the daily series and finds each hawl under the
  chosen ruling. It has no database dependency, which keeps the fiqh logic
  easy to test.
- `Zakat::HijriDate`: tabular hijri calendar conversion with no lookup tables.
- `Zakat::Source`: the references cited on the page and here.

Design choices:

- **Read from `balances`, store nothing derived.** Correctness after edits and
  imports comes from Sure's existing sync, not from a second cache that could
  go stale.
- **Daily resolution** so the hawl start and any dip below the nisab are found
  on the exact day.
- **Database constraints** check the profile's enumerations and the
  percentage range; Rails validations mirror them for form errors.
- **Foreign keys cascade** so deleting a user or an account removes its zakat
  rows without touching the core models.

## Tests

- `test/models/zakat/hijri_date_test.rb`: known dates, 40-year round trip,
  year length, 30th-of-month clamping.
- `test/models/zakat/hawl_tracker_test.rb`: start day, completion, Hanafi dip,
  Hanafi total loss, majority reset, below-nisab anniversary, in-progress hawl.
- `test/models/zakat/treatment_test.rb`: every rule's arithmetic and that every
  cited source exists.
- `test/models/zakat/assessment_test.rb`: end-to-end on real balances: 2.5%
  after a lunar year, below nisab, exempt home and deducted card, saved rules,
  currency conversion, missing rates, another member's private account, and
  editing/deleting an old entry.
- `test/controllers/zakat_controller_test.rb`,
  `test/controllers/zakat/*_test.rb`: setup prompt, rendering, settings,
  and that rules can only be changed on accounts the user may edit.

## Sources

- [Sunan Abi Dawud 1573][abu-dawud-1573]: 20 dinars / 200 dirhams, half a dinar / five dirhams, no zakat until a year passes.
- [Sahih al-Bukhari 1447][bukhari-1447]: no zakat on less than five awaq of silver.
- [Zakat Foundation of America: how zakat is calculated][zfa-weights]: dinar 4.25 g, dirham 2.975 g → 85 g and 595 g.
- [AAOIFI Shari'ah Standard No. 35 (Zakah)][aaoifi-35].
- [Amal Invest zakat calculator (AAOIFI 2.577% Gregorian rate)][solar-rate].
- [Zakat Foundation of America: what is nisab][zfa-hawl]: Hanafi vs. Maliki/Shafi'i/Hanbali on dips below the nisab.
- [National Zakat Foundation: fluctuations in wealth][nzf-fluctuations].
- [National Zakat Foundation: shares and the 25% proxy][nzf-shares].
- [AMJA: retirement funds and zakat][amja-retirement].
- [National Zakat Foundation: cryptocurrency][nzf-crypto].
- [National Zakat Foundation: gold and silver][nzf-jewellery].
- [IslamQA 224770: houses and cars for personal use][islamqa-personal].
- [Darul Ifta Birmingham: goods held for resale][trade-goods].
- [National Zakat Foundation: deductible liabilities][nzf-debts].
- [SeekersGuidance: long-term debts][seekers-debt].
- [Zakat Foundation of America: mortgages][zfa-mortgage].

[abu-dawud-1573]: https://sunnah.com/abudawud:1573
[bukhari-1447]: https://sunnah.com/bukhari:1447
[zfa-weights]: https://www.zakat.org/how-zakat-calculated-on-wealth
[aaoifi-35]: https://aaoifi.com/ss-35-zakah/?lang=en
[solar-rate]: https://amalinvest.com/zakat-calculator
[zfa-hawl]: https://www.zakat.org/what-is-ni-ab-in-islam
[nzf-fluctuations]: https://nzf.org.uk/knowledge/are-the-fluctuations-in-net-wealth-throughout-the-year-taken-into-consideration-for-zakat-payment/
[nzf-shares]: https://nzf.org.uk/knowledge/shares-unit-trusts-and-equity-investments/
[amja-retirement]: https://www.amjaonline.org/fatwa/en/82414/retirement-funds-and-zakat
[nzf-crypto]: https://nzf.org.uk/?p=7755
[nzf-jewellery]: https://nzf.org.uk/knowledge/zakat-on-diamonds/
[islamqa-personal]: https://islamqa.info/en/answers/224770
[trade-goods]: https://islamqa.org/hanafi/daruliftaa-birmingham/77184/zakat-on-goods-and-merchandise-2/
[nzf-debts]: https://nzf.org.uk/knowledge/payment-of-zakat-deductible-liabilities/
[seekers-debt]: https://seekersguidance.org/answers/hanafi-fiqh/calculating-zakat-with-long-term-debts/
[zfa-mortgage]: https://www.zakat.org/can-home-mortgages-be-deducted-from-zakat-as-debt
