# Zakat for Sure — High-Level Design

Team QalTech · Foothill hackathon · 2026-12-04

This document turns the team's nine decisions (`zakat-decisions.md`) and the four-madhhab research (`docs/zakat-research/en/04-madhhab-ruling-matrix.md`) into a system design that fits Sure's existing Rails architecture. It covers components, design patterns, data model, result states and every end-to-end flow.

> This is a design, not a description of tested code. Fiqh rules come only from the ruling matrix; a rule marked NOT DOCUMENTED is never applied. The calculator is not a fatwa.

---

## 1. Goals and hard constraints

| # | Constraint | Source |
|---|---|---|
| C1 | Zakat is **opt-in**. A user chooses a madhhab only when they enable the zakat service; non-Muslim users never see madhhab questions. | Team decision |
| C2 | Exactly four profiles: **Hanafi, Maliki, Shafi'i, Hanbali**. No country profiles, no per-rule toggles. | D1 |
| C3 | **Lunar (Hijri) year only.** Rate 2.5%. | Team decision |
| C4 | **No fiqh assumptions.** A rule that is NOT DOCUMENTED for the chosen madhhab yields `UNSUPPORTED`, never a guessed value. | Team decision |
| C5 | Zakat is **fixed on the due date**. Wealth gained after it waits for the next lunar hawl. | Team decision |
| C6 | Debts follow the madhhab automatically. | D2 |
| C7 | Retirement/investment inclusion depends on real ownership and ability to withdraw; unknown → ask. | D3 |
| C8 | Only the user's real ownership share counts; access ≠ ownership. | D4 |
| C9 | Hawl rules per madhhab; the pool is all combinable zakatable wealth, not cash only. | D5 |
| C10 | Prices (FX, gold, silver) come **only from server-side services**: primary → last valid cached state (TTL) → fallback → **hold**. Never from the client. | D6 + team |
| C11 | Completed hawls are **immutable snapshots**; payments and corrections are ledger entries; no silent rewrites. | D7 |
| C12 | Every number is explained with its rule and source; expected ≠ due ≠ saved ≠ paid ≠ remaining. | D8 |
| C13 | Native to Sure: reuse its models, providers, jobs and sync; don't break existing features. | D9 |

---

## 2. What Sure already gives us (reuse first)

| Need | Existing Sure piece | How we use it |
|---|---|---|
| Daily balances per account | `Balance` (materialized by `Balance::Materializer` during sync) | Source of the daily zakat pool |
| Back-dated edits / imports | `Account#sync_later` → `Account::Syncer#perform_post_sync` | Hook to trigger zakat recalculation |
| FX rates + cache table | `ExchangeRate`, `ExchangeRate::Provided`, `Provider::Registry.for_concept(:exchange_rates)` (Twelve Data primary, Frankfurter fallback, `FALLBACK_DOWN_KEY`) | Primary/fallback FX; we add TTL + hold semantics |
| Provider abstraction | `Provider::Registry` (concepts: exchange_rates, securities, …) | Register a new `:metal_prices` concept |
| Account ownership & sharing | `Account.owner_id`, `AccountShare` (permission, include_in_finances) | Ownership resolution, authorization |
| Account kinds | `Depository`, `Investment` (subtypes incl. 401k, ira, gold…), `Crypto`, `Property`, `Vehicle`, `OtherAsset`, `CreditCard` (due_day, minimum_payment), `Loan` (term_months, interest_rate, start_date) | Classification and debt data |
| Transaction kinds | `Transaction.kind` (`standard`, `funds_movement`, `cc_payment`, `loan_payment`, `investment_contribution`, `one_time`) | Distinguish internal transfers from new money |
| Background jobs & cron | Sidekiq, sidekiq-cron (`config/schedule.yml`), sidekiq-unique-jobs | Due-date job, recalculation, retries |
| UI kit | `DS::*` ViewComponents, Hotwire | Dashboard, wizard, explanations |

---

## 3. Architecture overview

```mermaid
flowchart TD
  subgraph Sure["Sure (existing)"]
    ACC[Accounts / Balances / Entries]
    SYNC[Account::Syncer post-sync hook]
    FXP[ExchangeRate providers]
  end

  subgraph Zakat["Zakat module"]
    ENR[Enrollment<br/>opt-in + madhhab]
    ADP[SureAdapter<br/>anti-corruption layer]
    CLS[Classification chain]
    OWN[Ownership resolver]
    PRC[Price resolver<br/>FX + metals]
    POL[Madhhab policy engine<br/>Strategy + rule matrix]
    POOL[Daily pool builder]
    HAWL[Hawl engine<br/>state machine]
    CALC[Assessment pipeline<br/>facade]
    LED[Ledger<br/>obligations, snapshots, payments, adjustments]
    EXP[Explanation builder]
    PLAN[Planner]
    UI[Zakat dashboard + wizard]
  end

  ACC --> ADP --> CLS --> OWN --> POOL
  FXP --> PRC --> POOL
  ENR --> POL
  POL --> CLS
  POL --> HAWL
  POOL --> HAWL --> CALC
  POL --> CALC
  CALC --> LED
  CALC --> EXP
  LED --> EXP
  LED --> PLAN
  EXP --> UI
  PLAN --> UI
  SYNC -->|enqueue recalculation| CALC
```

**Layers**

1. **Integration** — `SureAdapter` is the only code that reads Sure models. Everything else works on Zakat value objects.
2. **Domain** — classification, ownership, policy, pool, hawl, assessment. Pure Ruby where possible (testable without the DB).
3. **Ledger** — persistent, append-only records of obligations, snapshots, payments, adjustments.
4. **Application** — controllers, jobs, ViewComponents.

---

## 4. Design patterns

| Pattern | Where | Why | Decision |
|---|---|---|---|
| **Strategy** | `Zakat::Madhhab::Hanafi/Maliki/Shafii/Hanbali` behind one `Zakat::Madhhab::Policy` interface | One calculation engine, four interchangeable rule sets | D1, D2, D5 |
| **Data-driven policy + Registry** | `config/zakat/policies/<version>/<madhhab>.yml` loaded into frozen rule objects; `Zakat::Madhhab.for(:hanafi)` | Rules and citations live in data, reviewable by non-developers; versioned | D1, C4 |
| **Template Method / cascading policy** | `Zakat::Madhhab::Base` implements the shared steps (lunar year, 2.5%, purity rounding); subclasses override only madhhab-specific hooks | "Cascaded policies": shared technical rules stay uniform | D1 |
| **Null-safe "Undocumented" rule** | `Zakat::Rule::Undocumented` returns `Decision(status: :unsupported, citation: nil)` | Makes C4 explicit: no silent fallback | C4, D9 |
| **Chain of Responsibility** | Account classification: `UserOverride → SubtypeMap → AccountTypeDefault → NeedsInput` | First classifier that knows wins; unknown never becomes "exempt" | D3 |
| **Chain of Responsibility + Circuit Breaker** | Price resolution: `Primary → LastValidCache(TTL) → Fallback → Hold`, each provider wrapped in a breaker | Resilient prices, never invented | D6, C10 |
| **Adapter / Anti-corruption layer** | `Zakat::SureAdapter`, `Zakat::Pricing::FxAdapter` (wraps `ExchangeRate::Provided`), `Zakat::Pricing::MetalProvider` (new registry concept) | Isolate Sure's models and provider APIs from domain logic | D9 |
| **Specification** | `IncludedSpec`, `ZakatableSpec`, `MaterialitySpec`, inflow classifiers (`InternalTransferSpec`, `DerivedProfitSpec`) | Composable, testable yes/no rules | D3, D5 |
| **Value Objects** | `Money`, `HijriDate`, `Holding`, `PoolDay`, `PriceQuote`, `Decision`, `Citation` | Immutable inputs/outputs; easy snapshots | all |
| **State machine** | `Zakat::Hawl` (`idle → running → completed/broken`) and `Zakat::Obligation` (`due → partially_paid → paid`, `→ under_review`) | Explicit legal transitions, auditable | D5, D7 |
| **Pipeline (Pipes & Filters) behind a Facade** | `Zakat::Assessment.call(user, as_of:)` runs Gather → Classify → Own → Price → Pool → Hawl → Obligation → Explain | Each stage testable; one entry point for controllers/jobs | all |
| **Memento / Snapshot** | `Zakat::Snapshot` stores the full input + output of a completed hawl (pool lines, prices with source, policy version) | Past obligations never change silently | D7 |
| **Append-only ledger (event-sourcing-lite)** | `zakat_payments`, `zakat_adjustments` never updated in place; corrections are new rows | Audit trail; remaining = due − Σpayments ± Σadjustments | D7 |
| **Idempotency key** | Unique `(user_id, idempotency_key)` on payments; job uniqueness via sidekiq-unique-jobs | No duplicate payments or duplicate finalizations | D7 |
| **Observer (hook)** | `Account::Syncer#perform_post_sync` → `Zakat::RecalculateJob` (debounced per user) | Back-dated edits/imports flow into zakat automatically | requirement |
| **Composite** | `Zakat::Explanation` tree: result → pool → lines → rule decisions → citations | One source for UI text and docs | D8 |
| **Command** | `Zakat::RecordPayment`, `Zakat::FinalizeObligation`, `Zakat::ApplyCorrection`, `Zakat::ChangeMadhhab` | Each state change is one object with validation + audit | D7 |

---

## 5. Domain model

```mermaid
erDiagram
  USER ||--o| ZAKAT_ENROLLMENT : "opts in"
  ZAKAT_ENROLLMENT ||--o{ ZAKAT_HAWL : tracks
  ZAKAT_HAWL ||--o| ZAKAT_OBLIGATION : "produces on due date"
  ZAKAT_OBLIGATION ||--|| ZAKAT_SNAPSHOT : "frozen inputs"
  ZAKAT_OBLIGATION ||--o{ ZAKAT_PAYMENT_ALLOCATION : "paid by"
  ZAKAT_PAYMENT ||--o{ ZAKAT_PAYMENT_ALLOCATION : allocates
  ZAKAT_PAYMENT }o--o| ENTRY : "optional link to Sure transaction"
  ZAKAT_OBLIGATION ||--o{ ZAKAT_ADJUSTMENT : "corrected by"
  ACCOUNT ||--o{ ZAKAT_ACCOUNT_CLASSIFICATION : "classified as"
  ACCOUNT ||--o{ ZAKAT_OWNERSHIP_SHARE : "owned in share"
  USER ||--o{ ZAKAT_OWNERSHIP_SHARE : holds
  ZAKAT_PRICE_QUOTE }o--|| ZAKAT_SNAPSHOT : "referenced by"
  ZAKAT_SAVING_PLAN }o--|| ZAKAT_HAWL : plans
```

| Table | Key columns | Notes |
|---|---|---|
| `zakat_enrollments` | user_id (unique), madhhab (`hanafi/maliki/shafii/hanbali`), policy_version, enrolled_at, disabled_at | Replaces `zakat_profiles`. **No price columns** (C10). |
| `zakat_account_classifications` | account_id, user_id, category (`cash`, `trade_goods`, `gold`, `silver`, `jewellery_worn`, `jewellery_saved`, `investment_trading`, `investment_holding`, `retirement_withdrawable`, `retirement_locked`, `personal_use`, `debt`, …), source (`user`, `subtype_map`, `default`), confirmed_at | Output of the classification chain; user answers stored here |
| `zakat_ownership_shares` | account_id, user_id, share_percent (0–100), confirmed_at | Sure has no ownership %. Owner defaults to 100%; a member an account is shared with starts at NEEDS_INPUT. Σ per account ≤ 100 (DB check + validation). |
| `zakat_hawls` | enrollment_id, started_on (Gregorian + Hijri), due_on, state, broken_on, break_reason, policy_version | One row per hawl (and per lot where the madhhab needs separate hawls) |
| `zakat_obligations` | hawl_id, due_on, amount, currency, madhhab, policy_version, state, snapshot_id | **Immutable amount** after finalization (C5, C11) |
| `zakat_snapshots` | obligation_id, inputs (jsonb: pool lines, ownership %, classifications, debts), prices (jsonb: pair, value, as_of, source, fetched_at), nisab, result, checksum | Memento |
| `zakat_payments` | user_id, amount, currency, paid_on, fx_quote_id, entry_id (nullable), intent (`for_due_obligation`/`advance`), idempotency_key (unique per user) | Recording only, no money movement |
| `zakat_payment_allocations` | payment_id, obligation_id, amount | One payment can cover several obligations |
| `zakat_adjustments` | obligation_id, kind (`arrears`, `overpayment`, `cancellation`), amount, reason, new_snapshot_id, created_by, accepted_at | Correction records; never edit an obligation in place |
| `zakat_price_quotes` | kind (`fx`/`gold`/`silver`), base, quote, as_of (date), value, source, fetched_at, expires_at | FX can reuse `exchange_rates`; metals are new |
| `zakat_saving_plans` | hawl_id, saved_amount (user-entered, not zakat), updated_at | Planning only (D8) |

---

## 6. Core components

### 6.1 Enrollment (opt-in)
- `Zakat::Enrollment` — created by a short wizard: explain → choose madhhab → confirm. Until enrolled, the dashboard shows only the opt-in screen.
- Nav item can be hidden by a user preference for non-Muslim users (C1).

### 6.2 Madhhab policy engine
```ruby
module Zakat::Madhhab
  class Policy                      # interface
    def nisab(as_of:, prices:)      ; end  # => Decision(value: Money, citation:)
    def combine?(holdings)          ; end  # gold/silver/cash/trade combining rule
    def hawl_rule                   ; end  # :ends_only | :whole_year | :whole_year_tolerant
    def acquired_wealth_rule        ; end  # :join_current_hawl | :separate_hawl
    def debt_deduction(debts, pool) ; end  # => Decision(amount:, reason:, citation:)
    def jewellery_worn              ; end  # :zakatable | :exempt
    def early_payment_limit         ; end  # Duration or :undocumented
  end
end
```
- Each method returns a `Decision` value object: `status` (`applied`/`not_applicable`/`unsupported`), `value`, `citation` (book, vol/page, URL from the ruling matrix), `rule_key`.
- Rules are loaded from versioned YAML:

```yaml
# config/zakat/policies/v1/shafii.yml
madhhab: shafii
hawl:
  rule: whole_year              # nisab must persist all year
  citation: { book: "al-Majmu'", ref: "6/7-8" }
combine_gold_silver:
  rule: none
  citation: { book: "Rawdat al-Talibin", ref: "2/257" }
debts_owed_by_payer:
  rule: no_deduction
  citation: { book: "Tuhfat al-Muhtaj", ref: "3/337 (via Dar al-Ifta 15928)" }
jewellery_worn:
  rule: exempt
  citation: { book: "Mukhtasar Tuhfat al-Muhtaj", ref: "1/445" }
paper_money_nisab_metal:
  rule: undocumented            # -> UNSUPPORTED until the team records an authority
```

- `Zakat::Madhhab::Base` (Template Method) owns shared rules: lunar year, 2.5%, pure-metal basis where the madhhab requires it, rounding with `BigDecimal`.

### 6.3 Classification chain (D3)
`UserOverride → SubtypeMap → AccountTypeDefault → NeedsInput`
- `SubtypeMap` uses `Investment::SUBTYPES` (e.g. `401k`, `ira`) to propose `retirement_*`, but **ability to withdraw is asked**, never inferred from `tax_treatment`.
- Output per account: `INCLUDED`, `EXCLUDED` (with rule), `UNSUPPORTED` (deferred asset kind), or `NEEDS_INPUT` (question for the user).

### 6.4 Ownership resolver (D4)
- Owner of the account: 100% unless they set a lower share.
- Shared member: `NEEDS_INPUT` until a share is confirmed.
- Validation: Σ shares per account ≤ 100%. The same balance cannot be fully counted by two users.

### 6.5 Price resolver (D6, C10)

```mermaid
flowchart LR
  REQ[need price: pair + date] --> P{Primary provider<br/>breaker closed?}
  P -- ok --> SAVE[store quote + source + fetched_at + expires_at] --> OUT[PriceQuote]
  P -- fail/timeout --> C{Last cached quote<br/>for same date valid by TTL<br/>and not invalidated?}
  C -- yes --> OUT
  C -- no --> F{Fallback provider}
  F -- ok --> SAVE
  F -- fail --> HOLD[HOLD: no final result<br/>schedule retry]
```

- FX: wraps Sure's `ExchangeRate::Provided` (primary = configured provider, fallback = Frankfurter). Metals: new `:metal_prices` concept in `Provider::Registry` with a primary and an independent fallback.
- Historical dates use the **historical price for that date**; today's price is never substituted (C10, D9).
- All prices are fetched server-side; controllers never accept price params.
- Breaker state in Redis (pattern already used by `FALLBACK_DOWN_KEY`).

### 6.6 Daily pool builder
- Builds `PoolDay(date, lines[])` from materialized balances × ownership share × classification × FX for that date (one SQL query, as in the current `Zakat::WealthSeries`).
- Liabilities enter only through `policy.debt_deduction`, never through net worth.
- If any material line is `UNSUPPORTED`/`NEEDS_INPUT`/priced `HOLD`, the day is flagged.

### 6.7 Hawl engine (D5)

```mermaid
stateDiagram-v2
  [*] --> Idle
  Idle --> Running: pool >= nisab (start date recorded)
  Running --> Running: day passes, rule satisfied
  Running --> Broken: rule violated (per madhhab)
  Broken --> Idle
  Running --> DueReached: Hijri anniversary
  DueReached --> Completed: pool >= nisab on due date
  DueReached --> Idle: pool < nisab on due date
  Completed --> Running: next hawl starts on due date
```

Per-madhhab hooks (from the matrix): Hanafi `ends_only` (breaks only on total loss); Shafi'i `whole_year`; Hanbali `whole_year_tolerant` (1–2 grain tolerance); Maliki rules marked undocumented → `UNSUPPORTED`.

**Acquired wealth.** Inflows are classified by Specifications using Sure data: `funds_movement`/`cc_payment`/`investment_contribution` → internal transfer (not new money); valuation changes on investments → derived profit; other inflows → independent income; unclear → `NEEDS_INPUT`. Hanafi joins independent income to the running hawl; Maliki/Shafi'i/Hanbali open a separate **lot** with its own hawl.

**Team rule C5.** On the due date the obligation amount is computed once and frozen. Anything gained after it belongs to the next hawl.

### 6.8 Assessment pipeline (Facade)
```ruby
result = Zakat::Assessment.call(user:, as_of: Date.current)
result.status       # :final | :partial | :held | :needs_input | :not_enrolled
result.expected     # Money (estimate for the running hawl)
result.obligations  # finalized, with remaining amounts
result.explanation  # Zakat::Explanation tree
result.blockers     # [{kind: :unsupported/:needs_input/:price_hold, account:, rule:}]
```

### 6.9 Ledger (D7)
- `FinalizeObligation` (Command): on the due date, build snapshot → compute amount → create obligation (`due`) inside a transaction, unique per hawl.
- `RecordPayment` (Command): validates idempotency key, converts currency with a server quote on `paid_on`, allocates to obligations (oldest due first, or user-chosen), updates obligation state.
- `remaining = obligation.amount − Σ allocations ± Σ accepted adjustments`.
- Early or extra payments follow the madhhab's documented rule; if undocumented, they stay unallocated credit and are shown as such (no automatic carry-over).

### 6.10 Explanation and planning (D8)
- `ExplanationBuilder` walks the pipeline's `Decision`s into a tree; UI and docs render from it (no duplicated rule text).
- `Planner`: `monthly_saving = max(0, (expected − saved) / remaining_hijri_months)`; zero months → show "due now", never divide by zero; savings are never treated as payments.
- Five separate figures on screen: **Expected · Due · Saved · Paid · Remaining**.

---

## 7. Result states

| Status | Meaning | UI |
|---|---|---|
| `not_enrolled` | User has not opted in | Opt-in screen only |
| `needs_input` | A material account needs classification or ownership share | Question cards; no final number |
| `held` | A required price (FX/metal) could not be resolved | "Waiting for reliable prices", retry time; data still visible |
| `partial` | Some lines are `UNSUPPORTED` but not material | Figures labelled "partial — not final" |
| `final` | Every material input resolved and documented | Full result with explanation |

*Material* = the line could change whether zakat is due or its amount (pool crossing nisab, or line value > 0 under the madhhab rule). Defined by `MaterialitySpec`.

---

## 8. End-to-end flows

### 8.1 Opt-in and madhhab selection
```mermaid
sequenceDiagram
  actor U as User
  participant UI as Zakat UI
  participant E as Enrollment
  participant C as Classification chain
  U->>UI: open Zakat
  UI-->>U: explain feature (optional, opt-in)
  U->>UI: enable + choose madhhab
  UI->>E: create(madhhab, policy_version)
  E->>C: classify user's owned/shared accounts
  C-->>UI: INCLUDED / EXCLUDED / NEEDS_INPUT list
  UI-->>U: question cards (ownership %, withdrawable?, jewellery worn?)
```

### 8.2 Assessment (page load or job)
```mermaid
sequenceDiagram
  participant A as Assessment facade
  participant S as SureAdapter
  participant C as Classification + Ownership
  participant P as Price resolver
  participant M as Madhhab policy
  participant H as Hawl engine
  participant L as Ledger
  A->>S: accounts, daily balances, inflows, debts
  A->>C: classify + apply ownership shares
  A->>P: FX + metal quotes for each needed date
  P-->>A: quotes or HOLD
  A->>M: nisab, combine, debt rules (Decisions + citations)
  A->>H: daily pool -> hawl states, lots
  H-->>A: running hawl, due dates reached
  A->>L: existing obligations, payments, adjustments
  A-->>A: build Explanation + status
```

### 8.3 Due date reached (daily cron)
```mermaid
sequenceDiagram
  participant CR as Cron (daily, Hijri-aware)
  participant J as FinalizeDueHawlsJob (unique per user)
  participant A as Assessment
  participant L as Ledger
  CR->>J: run for users with hawl due today
  J->>A: assess(as_of: due_on)
  alt status final
    J->>L: FinalizeObligation(snapshot, amount)
    L-->>J: obligation (immutable amount)
  else held / needs_input
    J-->>J: keep hawl at DueReached, retry with backoff, notify user
  end
```

### 8.4 Recording a payment
```mermaid
sequenceDiagram
  actor U as User
  participant UI as UI
  participant RP as RecordPayment
  participant P as Price resolver
  participant L as Ledger
  U->>UI: record 1,000 ILS paid (optionally link a Sure transaction)
  UI->>RP: amount, currency, paid_on, idempotency_key
  RP->>L: key already used?
  alt duplicate
    RP-->>UI: return existing payment
  else new
    RP->>P: FX for paid_on (server-side)
    RP->>L: payment + allocations
    L-->>UI: remaining per obligation
  end
```

### 8.5 Back-dated edit or import (Observer)
```mermaid
sequenceDiagram
  actor U as User
  participant SY as Account sync
  participant J as RecalculateJob (debounced)
  participant A as Assessment
  participant L as Ledger
  U->>SY: edit/import entry dated 8 months ago
  SY->>SY: rematerialize balances
  SY->>J: perform_post_sync -> enqueue
  J->>A: re-run for running hawl and finalized hawls in range
  A-->>J: running hawl: new expected (silently updated, it is an estimate)
  A-->>J: finalized hawl: recomputed amount differs from snapshot
  J->>L: create Adjustment(pending, arrears/overpayment, new snapshot)
  L-->>U: "A past obligation may need correction" -> user reviews and accepts
```

Finalized obligations are **never** overwritten. Only an accepted adjustment changes the remaining amount, and the old snapshot stays.

### 8.6 Changing madhhab
- Allowed from settings with a confirmation.
- Finalized obligations keep their original madhhab and snapshot.
- The running hawl is re-evaluated under the new policy from the change date (policy for mid-hawl switches to be confirmed by the team).

### 8.7 Price outage during demo
- Primary down → last valid cached quote used (within TTL), source shown.
- Cache expired and fallback down → `held`; the page still shows balances and the explanation of what is missing.

---

## 9. Security and tenancy

- All queries scoped through `Current.family` and the user's ownership shares; zakat records belong to a user, not the family.
- Classification and ownership edits require `Account.writable_by(user)` for the account owner; members can only set their own share.
- No price, rate, nisab or amount is accepted from the client; only user facts (madhhab, ownership %, withdrawability, jewellery use, payments).
- Payments: idempotency key + DB unique index; finalization guarded by unique index on `zakat_obligations.hawl_id` and sidekiq-unique-jobs.
- All money math in `BigDecimal`; amounts stored as `decimal(19,4)`.

---

## 10. Failure modes

| Failure | Behaviour |
|---|---|
| Rule undocumented for the madhhab | `UNSUPPORTED`; if material → no final result; listed in blockers with the missing rule |
| Unknown classification / ownership share | `NEEDS_INPUT` question; not treated as exempt |
| FX or metal price unavailable | `HOLD` after primary → cache → fallback; retry job |
| Balance history shorter than a hawl / starts above nisab | Ask the user for the date the nisab was first reached; never assume the first recorded day |
| Sync still running | Show "data as of <time>" and recalculate after post-sync |
| Duplicate payment request | Return the existing payment |
| Back-dated change after finalization | Pending adjustment for review |
| Zero months left in plan | Show "due now"; no division by zero |

---

## 11. Mapping from the current branch

| Current code | Plan |
|---|---|
| `Zakat::HijriDate` | Keep (shared policy). |
| `Zakat::HawlTracker` | Refactor into the hawl engine with per-madhhab rule hooks and lots. |
| `Zakat::WealthSeries` (SQL daily series) | Keep as the pool builder core; add ownership share and classification inputs. |
| `Zakat::Treatment` | Replace with classification categories + madhhab rule decisions. |
| `Zakat::Profile` (with user-entered metal prices) | Replace with `Zakat::Enrollment`; **remove price fields** (C10). |
| `Zakat::AccountSetting` | Becomes `zakat_account_classifications`. |
| `Zakat::Assessment` | Becomes the pipeline facade with result statuses. |
| `Zakat::Source` | Fed from the ruling-matrix citations in the policy YAML. |
| Page partials | Keep structure; add status banners, blockers, ledger and planner views. |

---

## 12. Build order (hackathon)

Ordered so a working, honest version exists at every step.

1. **Boot and green tests** on the current branch.
2. **Enrollment + madhhab policies (YAML) + Decision/UNSUPPORTED** — replaces profile; Hanafi, Shafi'i and Hanbali rules from the matrix; Maliki cells mostly `UNSUPPORTED`.
3. **Price resolver** — FX via existing providers with TTL/hold; metal provider + cache; remove client prices.
4. **Classification chain + ownership shares + NEEDS_INPUT cards.**
5. **Hawl engine per madhhab** on the existing daily pool (lots for separate hawls).
6. **Ledger** — finalize obligation with snapshot, record payment with idempotency, remaining.
7. **Back-dated correction flow** (post-sync → pending adjustment).
8. **Explanation tree + planner + five figures.**
9. Docs, demo seed, full test run.

Demo-critical path: steps 1–3, 5, 6 and the explanation in 8.

---

## 13. Open decisions for the team

1. **Metal for the paper-money nisab** per madhhab — no classical text; record the authority (e.g., MWL Fiqh Academy "lower of two nisabs") or keep `UNSUPPORTED`.
2. **Metal price provider** (primary and fallback) and **TTL** values.
3. **Materiality threshold** definition for `partial` vs blocked.
4. **Mid-hawl madhhab change** policy.
5. **Payment allocation order** (oldest-first vs user choice) and handling of unallocated credit per madhhab.
6. **Mufti consultations** — names and dates to record in `docs/zakat.md`.
