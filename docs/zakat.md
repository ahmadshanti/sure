# Zakat

Sure can estimate a user's zakat from the accounts and daily balances it
already keeps. The feature is **opt-in**: nobody sees madhhab questions or
zakat figures until they turn it on.

This is an aid for planning, not a fatwa. Every figure shows the ruling it
used and where that ruling comes from, and the page tells users to ask a
scholar they trust about their own case.

The technical design is in [zakat-architecture.md](zakat-architecture.md).
The research behind every ruling is in [zakat-research/en/](zakat-research/en/)
(see [Research and sources](#research-and-sources)).

## Setting it up

1. Turn zakat on (**Zakat** page) and choose a madhhab: **Hanafi, Maliki,
   Shafi'i or Hanbali**. There are no country or regional profiles and no
   per-rule switches.
2. Hanafi users also choose the metal that sets the nisab for paper money:
   **gold or silver** (`zakat_profiles.hanafi_nisab_metal`). The other three
   madhhabs use gold.
3. Answer the questions the page asks (see [Questions](#questions)).

Zakat can be turned off in the settings. The profile, hawls and ledger are
kept, so opting in again with the same madhhab picks up where the user left
off. Opting in again with a **different** madhhab (or Hanafi metal) is a
madhhab change and goes through `Zakat::ChangeMadhhab` in restart mode: the
running hawl ends and a new one starts that day. It is refused while a hawl
is due and not yet finalized (`Zakat::Enrol`).

### Changing madhhab

From the settings, the user chooses what happens to the running hawl:

- **continue**: a new hawl under the new madhhab with the same start date,
  linked to the old one (`continued_from`);
- **restart**: a new hawl from the day of the change.

Finalized hawls keep the madhhab, policy version and snapshot they were
fixed under. A hawl that is due but not finalized belongs to the old
madhhab, so the change waits until it is finalized.

## What the user sees

The page shows five separate figures. They are never merged, because each
means something different:

| Figure | Meaning |
| --- | --- |
| **Expected** | 2.5% of today's zakatable wealth while a hawl is running. An estimate that moves as records change. Not shown while today's price is missing. |
| **Due** | The amounts fixed on the due dates of finalized hawls. They never change after that day. |
| **Saved** | What the user set aside for the running hawl. Planning only; saving is not paying. |
| **Paid** | Accepted payments allocated to finalized hawls. |
| **Remaining** | Due + accepted arrears − accepted overpayments and cancellations − payments, per hawl, never below zero. |

Below the figures:

- **Status** banner (see [Result status](#result-status)).
- **Questions** the user must answer before an account can count.
- **Optional monthly saving**: `max(0, (expected − saved) / Hijri months
  left)`. With no month left the page says the year ends this month; it
  never divides by zero. Saving is never recorded as a payment.
- **Month by month**: for the running hawl and for the last finalized one,
  the zakatable wealth on the last day of each Hijri month (or the latest
  day, for the month in progress), that day's nisab, and whether it was
  met. Built from the days the assessment already loaded
  (`Zakat::MonthlyBreakdown`).
- **Your zakat years (hawl)**: every hawl with its Hijri and Gregorian
  dates, madhhab and state (running, broken, due, finalized, or "due,
  waiting for a price"), and for finalized ones what was due, paid and
  remains.
- **Payments**: pending corrections to accept or reject, the payment form
  and the ledger.
- **How it is worked out**: the zakatable wealth and nisab of the day, one
  line per account (amount and status), and the rulings used, each with its
  citation.

### Citations only

The page shows each ruling's **citation and nothing about who adopted it**
(team decision, 2026-12-05). The policy file's `status`, `basis` and `note`
fields are for internal review. `Zakat::Decision#label` shows, in order:

1. `display_citation`, where the entry has one: the nearest real source from
   the research for an adopted ruling whose citation only names the team or
   reads oddly. With no source at all it reads "General rule of the
   <madhhab> school; see docs/zakat.md".
2. Otherwise the citation, without the clauses that name the team, the
   cautious option, adoption or mufti review.

A test (`test/models/zakat/policy_files_test.rb`) fails if an adopted ruling
would show users the team, a policy key, the app or "no text found".

## Rules shared by all four madhhabs

| Rule | Value |
| --- | --- |
| Rate | 2.5% (one fortieth) |
| Year | Lunar (Hijri) only. The due date is the same Hijri day one year later (the 30th falls on the 29th in a 29-day month). |
| Nisab | Gold 85 g or silver 595 g of pure metal |
| Prices | Gold (`XAU`), silver (`XAG`) and exchange rates come only from the server (see [Prices](#prices)) |
| Money | `BigDecimal` throughout; amounts stored as `decimal(19,4)` |

## Where the madhhabs differ

Each madhhab's rulings live in a policy file,
`config/zakat/policies/v1/<madhhab>.yml`, copied from the
[ruling matrix](zakat-research/en/04-madhhab-ruling-matrix.md) and the
[Maliki supplement](zakat-research/en/05-maliki-supplement.md). Every entry
has a `rule`, a `citation` and a `status` (`documented` or `adopted`). A
ruling that is missing or has any other status is **unsupported**: the
engine never applies a default.

| Question | Hanafi | Maliki | Shafi'i | Hanbali |
| --- | --- | --- | --- | --- |
| Must wealth stay above the nisab all year? | No: only at both ends of the hawl; only losing everything breaks it (Radd al-Muhtar 2/302) | Yes, all year (al-Dhakhira 3/34; al-Sharh al-Kabir 1/462) | Yes, all year; any end-of-day dip breaks it (al-Majmu' 6/8; Rawda 2/257) | Yes, all year, but a shortfall of one or two grains is excused (Kashshaf al-Qina' 2/177–178) |
| New money (salary, gift) | Joins the running hawl (Radd al-Muhtar 2/288) | Its own hawl from the day received (al-Sharh al-Kabir with Dasuqi 1/461–463) | Its own hawl, counted with existing wealth to reach the nisab (al-Majmu' 5/364–365) | Its own hawl, counted with existing wealth to reach the nisab (Kashshaf al-Qina' 2/176–177) |
| Do the user's debts reduce zakat? | Yes, debts owed to people (Radd al-Muhtar 2/260–261) | Yes, against cash and trade goods, after non-zakatable property absorbs them (Dasuqi 1/458, 1/480, 1/482–483) | No (Hashiyat Tuhfat al-Muhtaj 3/337) | Yes (Kitab al-Zawa'id p. 209) |
| Early payment counts if made | Any time (Radd al-Muhtar 2/293) | Up to one lunar month before (Dasuqi 1/502) | Up to one lunar year before (Rawda 2/212) | Up to one lunar year before |
| Overpayment carries to the next hawl | Yes (Radd al-Muhtar 2/293) | No | No | No |
| Paper-money nisab metal | The user's choice: gold or silver | Gold | Gold | Gold |

When new money gets its own hawl it becomes a separate **lot**. Spending
reduces the **oldest lot first**. Exchange-rate, metal-price and market
moves are shared by the open lots in proportion to their value.

Where a madhhab's sources disagree or say nothing, the team adopted that
madhhab's **prevailing view** (`status: adopted`, with the basis in the
citation). Users see only the citation (above).

## Questions

Nothing the user owns is typed in; it all comes from their accounts in Sure:

- **Share of an account.** An account shared with nobody who counts it is
  wholly its owner's. Otherwise the owner and every user who includes it in
  their finances hold equal parts (`Zakat::AccountSetting#share_fraction`),
  so the parts add up to the whole account and money is never counted twice.
- **Start of the hawl.** When the balance history starts above the nisab,
  the hawl starts on the first day Sure holds a balance for any of the
  user's accounts, and zakat falls due a full lunar year later. The page
  says so under the timeline. A madhhab change sets
  `zakat_profiles.nisab_reached_on`, which takes its place.
- **Payments.** The user picks an outgoing transaction from their accounts;
  its amount, currency and date are the payment. A transaction is recorded
  once.

The page asks instead of guessing (`needs_input`). An unanswered account
counts as nothing until it is answered, and only blocks the result when it
holds money that day.

| Question | When |
| --- | --- |
| **What the account holds** (category) | The category depends on intent: trading or holding investments, withdrawable or locked pensions, personal-use or rental property, trade goods. Pension wrappers are never classified by their tax type. Each user answers for their own zakat only (their own `zakat_account_settings` row), so a view-only user can answer too; nobody else's answer or the account changes. |

Account questions are answered on one review page (`/zakat/review`,
`Zakat::ReviewsController`), not one form per account:

- `Zakat::Review` lists the accounts from the assessment's blockers: those
  holding money (`needs_input`, they block the result) first, then those
  worth zero today (`unknown`, they keep it partial). Each shows Sure's
  proposal (`Zakat::AccountSetting.propose`) already selected, in plain
  words. Answers already given are listed below so they can be changed.
- `Zakat::AnswerAccounts` saves every row in one transaction or none: one
  invalid row (a category on the wrong side) saves nothing, and an account
  outside the user's finances saves nothing. An unchanged, confirmed
  answer is not touched.
- New users land on the review right after opting in; the dashboard shows
  one link to it while anything is pending; settings link to it.

## Result status

`Zakat::Assessment` gives one status; the first that applies wins.

| Status | Meaning | What the user sees |
| --- | --- | --- |
| `not_enrolled` | Zakat is off | The opt-in screen only |
| `needs_input` | A question above is unanswered for an account holding money, or the nisab date is needed | The questions; no final figure |
| `held` | A price for today, or for a due date, could not be found (gold or silver, or the exchange rate of an account holding money) | "Waiting for a price"; Expected is not shown; a hawl past its due date shows as "due, waiting for a price" |
| `partial` | An unanswered or unpriced account is worth zero that day, so it cannot change the figure; or a ruling is unsupported (only a policy key missing by mistake can cause this; no current policy file does) | The full figures, labelled as partial |
| `final` | Everything answered and priced | The full result |

## Prices

Prices are never accepted from the browser. No controller accepts a price,
rate, nisab or amount owed; tests check the parameters are not permitted.

`Zakat::PriceResolver`, for one pair on one day:

1. A stored rate in `exchange_rates`. One for a past date is valid forever;
   one for today is valid for 24 hours after it was written.
2. Sure's configured exchange-rate provider, then Frankfurter, which also
   quotes `XAU` and `XAG` (per troy ounce; one gram is the ounce price /
   31.1034768). An unreachable provider is skipped for one minute (circuit
   breaker).
3. Otherwise **held**: no price, never parity and never a guess.

For a whole period (`Zakat::RateTable`), stored rates are read in bulk. A
day without its own rate takes the nearest earlier one within 5 days, as
the providers do for weekends. A pair with nothing stored for a day is
asked for **once for the rest of the period**, through the providers'
range request. The quote used for a finalized hawl is copied into its
snapshot with its source and time.

## Payments and obligations

- **Fixing the amount.** On or after the due date `Zakat::FinalizeObligation`
  works the hawl out again from current data (`Zakat::HawlFigures`) and fixes
  `amount_due` (2.5% of the lot's value on the due date after debts), the
  currency, a snapshot of every account, share, price and ruling used, and a
  checksum. The row is then read-only. A held price or an unanswered question
  leaves the hawl `due`, to be retried the next day.
- **Recording a payment.** `Zakat::RecordPayment` allocates a payment to the
  finalized hawls with something left to pay, **oldest due date first**, one
  ledger row per hawl under one `group_key`. A payment in another currency
  is converted at the **payment-day** rate; the obligation does not change.
  With no rate for that day nothing is recorded. The idempotency key makes a
  repeated request return the rows it first wrote. A payment made before the
  madhhab's early-payment limit stays an **advance** and is applied, oldest
  hawl first, when a hawl is finalized.
- **Zakat still owed from an earlier year** reduces the next year's base in
  every madhhab (`arrears.prior_zakat_reduces_later_base`). If that takes the
  holdings below the nisab nothing is due that year (Maliki: oldest year
  first, stop when the nisab breaks). Paying an earlier year before a later
  due date proposes a correction to the later year.

### Corrections

A finalized hawl is never rewritten. When a back-dated change means its
amount should have been different, `Zakat::ProposeCorrection` adds a
**pending** `arrears` or `overpayment` row with the recorded and recomputed
figures in its reason. Proposing the same figure again returns the same row.
The user **accepts** it (Remaining changes) or **rejects** it
(`rejected_at`; the row stays in the ledger and never counts). The snapshot
is kept either way.

## Recalculation

| Trigger | What runs |
| --- | --- |
| Opening the page | `Zakat::Assessment` reruns the hawl engine, which writes the running, broken and due hawls. Finalized hawls are never touched. |
| An account sync finishes (entries added, edited, deleted or imported, including back-dated ones) | `Account::Syncer#perform_post_sync` queues `Zakat::RecalculateJob` for every enrolled user whose zakat counts the account (its owner, and users it is shared with who include it in their finances). The job reruns the assessment and proposes corrections for each finalized hawl due in the last three lunar years. A zakat error is logged and never fails the sync. |
| Opting in, re-enrolling, changing madhhab | `Zakat::RecalculateJob` is queued. |
| Every day | `Zakat::FinalizeDueHawlsJob` (`config/schedule.yml`) assesses every enrolled user and finalizes their due hawls, oldest first. |

Runs for one user are serialized with an advisory lock
(`Zakat::UserLock`), and a recalculation queued before the last run began is
skipped as already covered.

## Query budget

The zakat code reads in bulk, so its cost does not grow with the number of
days, hawls or accounts. Tests fail when a change adds a per-row query:

| Path | Budget (measured) |
| --- | --- |
| Zakat page, one account and two hawls | ≤ 60 queries (51), including session and layout |
| Zakat page with no gold or silver price stored | ≤ 60 queries (each missing pair is looked up once per period; before this it ran 1,114) |
| Daily pool, three years, three accounts | ≤ 12 queries |

## Demo data

```sh
bin/rails zakat:demo        # idempotent; prints the login
bin/rails zakat:demo:held   # the same, with the gold price missing for the latest due date
```

Logs in as `zakat-demo@example.com` / `Password1!`, enrolled Maliki in a
family of its own. The demo writes daily balances and prices straight into
`balances` and `exchange_rates` (no provider calls) and then runs the real
engine, finalization, two payments and a correction:

- a **broken** hawl (cash fell below the nisab);
- a **finalized** hawl with two payments on two dates (the second in euros,
  converted at that day's rate) and a **pending correction** after a
  back-dated balance change;
- a **running** hawl;
- status **needs input**: a joint account owned by the partner needs a
  share, and a brokerage account needs a category.

With `zakat:demo:held` the finalized hawl is instead "due, waiting for a
price" (status `held`). Syncing the demo accounts would rebuild their
balances from their entries, so do not sync them.

## Limits

- **Jewellery.** Sure does not store jewellery items, weight, purity or use,
  which the madhhabs need to rule on it.
- **Data Sure does not store.** If a ruling needs a fact Sure does not have,
  the page asks the user; otherwise it is out of scope. The policy files
  record such cases (for example Maliki mudir or muhtakir trader: Sure cannot
  tell them apart, so stock is treated as a mudir's and valued every year).
- **Livestock, crops, minerals and buried treasure**, and business zakat
  beyond marking an account as trade goods.
- **Moon sighting.** Hijri dates are calculated (tabular calendar), so they
  can be a day or two off a local moon-sighting calendar. No Gregorian year.
- **One balance per day.** Sure stores end-of-day balances, so a dip inside a
  day is not seen.
- **Shafi'i: profit sold and held as cash.** The azhar view gives it its own
  hawl; the engine joins every gain to its principal, under which zakat
  falls due sooner rather than later.
- **sidekiq-unique-jobs** does not deduplicate ActiveJob jobs (their lock
  arguments include the random job id). `Zakat::RecalculateJob` coalesces
  its own runs instead; finalization is guarded by a row lock.
- **Citations only.** The page does not say which rulings are documented
  texts and which are the prevailing view the team adopted; that is in the
  policy files for review.
- **Materiality.** A line is material when its value is not zero (team
  decision). Any unanswered or unpriced line with a value blocks the final
  result; there is no smaller threshold.

## Consulted scholars

The team consulted contemporary muftis on the questions the classical texts
leave open, mainly which metal sets the nisab for paper money (decision 4
below). Their names, dates and answers are to be recorded here by the team.

> **TODO (team):** add each consulted mufti's name, the date of the
> consultation and the question answered, from the call notes.

## Decisions

The team's decisions, with the research behind them, are listed in
[zakat-research/README.md](zakat-research/README.md#decisions).

## Research and sources

- [01-asset-types.md](zakat-research/en/01-asset-types.md): which asset
  types are zakatable and how Sure's account types map to them.
- [02-nisab-and-hawl.md](zakat-research/en/02-nisab-and-hawl.md): nisab
  weights, the paper-money metal and how the hawl runs.
- [03-obligations-ledger.md](zakat-research/en/03-obligations-ledger.md):
  how obligations, payments and corrections are recorded.
- [04-madhhab-ruling-matrix.md](zakat-research/en/04-madhhab-ruling-matrix.md):
  all four madhhabs, ruling by ruling, with citations.
- [05-maliki-supplement.md](zakat-research/en/05-maliki-supplement.md): the
  Maliki rulings from Hashiyat al-Dasuqi, with the values used in
  `maliki.yml`.
- [zakat-architecture.md](zakat-architecture.md): the technical design.
