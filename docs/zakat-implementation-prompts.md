# Zakat implementation prompts for Claude Code

One prompt per part. Run them **in order**, one Claude Code session (or `/clear`) per prompt. Paste the **shared rules** block first, then the step prompt.

Each step must end with:

1. the new tests passing,
2. the regression set still green (full `bin/rails test` runs once, in step 8),
3. `bin/rubocop` clean on the files it touched,
4. one commit.

If a step cannot finish green, Claude Code stops and reports. It does not continue to the next step.

---

## Shared rules (paste before every step)

```text
You are implementing the Zakat feature in Sure (Rails 8, PostgreSQL, Minitest + fixtures + Mocha + VCR) on branch feature/zakat.

Read first, every time:
- AGENTS.md and docs/llm-guides/testing.md (project conventions)
- docs/zakat-architecture.md (design: patterns, 4 tables in section 5, flows in section 8, team decisions in section 13)
- The files listed under "Read" in the step below

Non-negotiable product rules (team decisions):
- Opt-in only. The madhhab (hanafi, maliki, shafii, hanbali) is chosen at opt-in. No country or region profiles.
- Lunar (Hijri) year only. Rate 2.5%.
- Paper-money nisab metal: gold for Maliki, Shafi'i, Hanbali; Hanafi users choose gold or silver (zakat_profiles.hanafi_nisab_metal).
- No fiqh assumptions. Every ruling comes from config/zakat/policies/v1/<madhhab>.yml, which is copied from docs/zakat-research/en/04-madhhab-ruling-matrix.md and docs/zakat-research/en/05-maliki-supplement.md. A rule that is missing or marked unsupported produces an UNSUPPORTED decision; never invent a default.
- In every madhhab, where the sources disagree or a cell is not documented, the prevailing view of that madhhab is adopted (status: adopted, with the basis written in citation) and the UI labels it "adopted by the team as the prevailing <madhhab> view".
- New money that gets its own hawl (separate lots): spending reduces the OLDEST lot first.
- Prices (FX, gold XAU, silver XAG) come only from the server. Controllers never accept a price, rate, nisab or amount from the client.
- The obligation is fixed on the due date and never rewritten. Later changes become ledger corrections (arrears / overpayment) that the user accepts.
- Payments are allocated to the oldest due hawl first. A payment in another currency is converted at the payment-day rate; the obligation stays fixed.
- Only use data Sure actually stores. If a ruling needs data Sure does not have, the feature asks the user (NEEDS_INPUT) or documents it as out of scope. Jewellery is out of scope.
- Money math in BigDecimal; amounts decimal(19,4).

How to work:
1. Read the listed files. Summarize in 5 lines what you will change before editing.
2. Strict TDD, one test case at a time (red -> green -> refactor):
   a. RED: write ONE test from the step's list. Run it. Paste the failure line in your notes. It must fail because the behaviour is missing (NameError/NoMethodError/assertion), not because of a typo or fixture error.
   b. GREEN: write the smallest code that makes that test pass. Run it.
   c. REFACTOR: clean up with all tests of the step still green.
   d. Repeat for the next test case. Do not write production code that no failing test asked for.
3. Keep business logic in models/POROs under app/models/zakat/; thin controllers.
4. Run the step's tests: bin/rails test <files>
5. Run the regression set (the full suite has ~20,000 tests and takes over an hour on this laptop, so it runs once in step 8):
   PARALLEL_WORKERS=4 bin/rails test test/models/zakat test/controllers/zakat_controller_test.rb test/controllers/zakat test/models/exchange_rate_test.rb test/models/exchange_rate test/models/account/syncer_test.rb test/models/account_test.rb test/models/balance test/jobs
   plus every test file for code you touched outside app/models/zakat (find them with: git diff --name-only | grep -v zakat, then the matching test/ path).
   Every test in that set that passed before this step must still pass. If an older zakat test fails only because this step deliberately replaces the code it tests, delete or rewrite that test and say so in the report. Never weaken or skip an unrelated test.
6. Run bin/rubocop on touched Ruby files (and bundle exec erb_lint on touched ERB). Fix offenses.
7. Do not run migrations automatically, start the server or touch credentials (AGENTS.md). If a migration is needed, write it and tell me the command.
8. Commit with an imperative subject <= 72 chars.
9. Report: the red->green log (test name, failure seen, then pass), files changed, tests added (names), full-suite result (counts), anything left UNSUPPORTED, and any question for the team. If a ruling you need is not in the policy files, STOP and ask instead of choosing one.
```

---

## Step 1: Verify the schema and models

Code for this step already exists (commit "Zakat step 1: four-table schema and models").

```text
STEP 1 - Verify the four-table schema and models.

Read: db/migrate/20261204120000_create_zakat_tables.rb, db/schema.rb (zakat_ tables), app/models/zakat.rb, app/models/zakat/{profile,account_setting,hawl,ledger_entry}.rb, test/models/zakat/{profile,account_setting,hawl,ledger_entry}_test.rb, docs/zakat-architecture.md section 5.

Do:
- Load the schema into the test database: bin/rails db:test:prepare
- Run: bin/rails test test/models/zakat/profile_test.rb test/models/zakat/account_setting_test.rb test/models/zakat/hawl_test.rb test/models/zakat/ledger_entry_test.rb
- Fix any failure inside these four models or their tests only. Check fixture names (users, accounts, account_shares) match test/fixtures.
- Confirm db/schema.rb matches the migration exactly (column names, defaults, check constraints, the nulls_not_distinct idempotency index). If you can, run bin/rails db:migrate:redo in development and diff schema.rb; tell me before running it.

Add these tests if missing:
1. Profile: Hanafi requires hanafi_nisab_metal; non-Hanafi rejects it; gold nisab = 85 g, silver = 595 g.
2. AccountSetting: owner proposed at 100%; shared member gets nil share and needs_input?; shares per account cannot exceed 100; an asset account cannot be "debt"; a liability can only be "debt" or "excluded".
3. Hawl: due_on = one Hijri year after started_on; finalize! sets amount, snapshot, checksum, finalized_at once; a second finalize! raises; amount_due cannot change after finalization; saved_amount can.
4. Remaining: 2,500 due, payments 1,000 + 500 -> remaining 1,000; a pending arrears row does not count; after accept! it does.
5. LedgerEntry: payment needs a finalized hawl; advance may have no hawl; corrections need a reason; rows are append-only except accepted_at; duplicate (user, idempotency_key, hawl) raises RecordNotUnique.

Expected full-suite note: the OLD zakat code (Zakat::Assessment, Zakat::Treatment, Zakat::WealthSeries, ProfilesController, AccountSettingsController and their tests/views) still references removed columns. List exactly which tests fail because of that. Do NOT fix them in this step; steps 5 and 8 replace that code. Every non-zakat test must pass.
```

---

## Step 2: Madhhab policy files and the policy engine

```text
STEP 2 - Policy YAML files and Zakat::Madhhab::Policy (Strategy + Template Method + Decision value object).

Read: docs/zakat-architecture.md sections 4 and 6.2; docs/zakat-research/en/04-madhhab-ruling-matrix.md (all four columns, the "Paper money" row and the engine-inputs table near the end); docs/zakat-research/en/05-maliki-supplement.md (the "Ready-to-use policy file" YAML block and "Team rule: prevailing Maliki view").

Create:
- config/zakat/policies/v1/{hanafi,maliki,shafii,hanbali}.yml
  * maliki.yml: copy the YAML block from 05-maliki-supplement.md as is.
  * The other three: one entry per ruling the engine needs, copied from the matrix cell for that madhhab, each with rule, citation {book, ref, url if any} and status (documented | adopted). A matrix cell marked NOT DOCUMENTED or CONFLICT gets the prevailing view of that madhhab (team rule): take it from the matrix's own text for that cell (secondary compendia, contemporary bodies of that madhhab, or the majority position it reports), set status: adopted and write the basis in citation. If the matrix gives nothing at all to base it on, STOP and list the cell for the team instead of choosing.
  * Required keys in every file (same names in all four): rate, calendar, nisab.gold_grams, nisab.silver_grams, nisab.paper_money_metal, combine.gold_silver, combine.cash_with_metals, combine.trade_goods_with_cash, hawl.nisab_persistence, hawl.break_on, hawl.acquired_wealth, hawl.profit_joins_principal, debts.owed_by_payer, debts.deferred, debts.offset_with_non_zakatable_assets, assets.personal_use, assets.rental_property, assets.rent_income, assets.investment_holding, assets.retirement_locked, assets.retirement_withdrawable, assets.crypto, assets.trade_goods_valuation, payment.early_payment_limit, payment.overpayment_carry_forward, arrears.prior_zakat_reduces_later_base, loss_after_due.
  * Team values: rate 0.025 and calendar lunar everywhere; paper_money_metal gold (maliki, shafii, hanbali) and user_choice (hanafi).
- app/models/zakat/decision.rb: immutable value object (Data.define) with rule_key, status (:applied, :not_applicable, :unsupported, :adopted), value, citation; predicates supported?, adopted?.
- app/models/zakat/madhhab/policy.rb: loads and caches the YAML per (madhhab, version); #decision(key) returns a Decision (unsupported when the key is missing or status unsupported); #nisab_grams(profile) honours hanafi_nisab_metal; #rate; #to_h for snapshots. Raise on unknown madhhab.
- app/models/zakat/madhhab/base.rb (Template Method) holding rules shared by all four: lunar calendar, 2.5%, BigDecimal rounding; madhhab subclasses only if a rule needs code rather than data.

Tests (test/models/zakat/madhhab/policy_test.rb, test/models/zakat/policy_files_test.rb):
1. Every policy file parses and has every required key.
2. Every entry with status documented or adopted has a citation with a book.
3. rate = 0.025 and calendar = lunar in all four.
4. paper_money_metal: gold for maliki/shafii/hanbali; user_choice for hanafi; Policy#nisab_grams gives 595 for a Hanafi silver profile and 85 otherwise.
5. A missing key returns an unsupported Decision, never nil and never a default value.
6. No policy file has status: unsupported entries (team rule: prevailing view); out_of_scope items are listed separately.
7. Unknown madhhab raises.
8. Cross-check against the matrix: combine.gold_silver is by_parts for maliki and the matrix value for the others (assert the exact values you copied, with the matrix row in a comment).

Report: every entry you set to adopted for hanafi, shafii and hanbali, with the basis you used, so the team can review them.
```

---

## Step 3: Price resolver (FX, gold, silver)

```text
STEP 3 - Zakat::PriceResolver (Chain of Responsibility + Circuit Breaker + Adapter).

Read: docs/zakat-architecture.md section 6.5; app/models/exchange_rate.rb, app/models/exchange_rate/provided.rb (find_or_fetch_rate, FALLBACK_DOWN_KEY, rate_sql), app/models/provider/registry.rb, test/models/exchange_rate_test.rb (how providers are stubbed).

Behaviour:
- Zakat::PriceResolver.new.quote(from:, to:, date:) returns Zakat::PriceQuote (Data: from, to, date, value BigDecimal, source, fetched_at) or Zakat::PriceQuote::HELD.
- Order: stored rate for that date that is still valid -> primary provider -> fallback provider -> HELD.
  * A stored rate for a past date is valid forever (history does not change).
  * A stored rate for today is valid for 24 hours after it was stored (TTL); after that try the providers again; if both fail, a stored rate within TTL is still used, an older one is not.
  * Reuse ExchangeRate.find_or_fetch_rate and its provider chain; do not add a new provider class unless the configured providers cannot return XAU/XAG. If they cannot, STOP and report which provider/plan supports XAU and XAG.
- Metals: gold and silver are the currencies XAU and XAG (per troy ounce). Zakat::PriceResolver#gram_price(metal:, currency:, date:) = rate(XAU or XAG -> currency) / 31.1034768.
- Never read prices from params, the profile or the client.
- Same currency returns value 1 with source "identity".

Tests (test/models/zakat/price_resolver_test.rb), stub providers with Mocha, no network:
1. Primary up -> quote from primary, stored in exchange_rates.
2. Past date already stored -> no provider call.
3. Today stored 2 hours ago, primary down -> stored rate used (within TTL), source says cached.
4. Today stored 30 hours ago, primary down, fallback up -> fallback value.
5. Primary and fallback down, no valid stored rate -> HELD.
6. gram_price: XAU->USD 3110.34768 gives 100.00 per gram (to 4 dp); XAG works the same.
7. Identity quote for same currency.
```

---

## Step 4: Daily pool and hawl engine

```text
STEP 4 - Zakat::DailyPool (Pipes & Filters) and Zakat::HawlEngine (State machine, per-madhhab Strategy).

Read: docs/zakat-architecture.md sections 6.3, 6.4, 6.6, 6.7; app/models/zakat/wealth_series.rb (current SQL series: reuse the SQL approach), app/models/zakat/hawl_tracker.rb (current walker: reuse what fits), app/models/zakat/account_setting.rb, the policy files from step 2, docs/zakat-research/en/05-maliki-supplement.md sections on hawl and lots.

DailyPool.new(profile:, from:, to:).days -> [PoolDay(date, zakatable_value, nisab_value, lines, flags)]
- Accounts: Account.included_in_finances_for(user) visible ones, including accounts shared with the user.
- Each line = balance on that date x share_fraction x category treatment from the policy, converted to the user's currency with the step-3 resolver rate for THAT date.
- Category -> policy key: cash and gold/silver count in full; trade_goods at value; personal_use excluded; rental_property building excluded; investment_holding, retirement_*, crypto follow their policy keys; an unsupported key flags the line UNSUPPORTED (value not counted, flag kept).
- Debts (category debt) reduce the pool only as debts.owed_by_payer / debts.deferred / debts.offset_with_non_zakatable_assets say. Loan balance = outstanding principal as stored by Sure.
- Lines from settings that need_input? are flagged NEEDS_INPUT and not counted.
- A missing price for a day flags HELD.
- nisab_value = policy.nisab_grams(profile) x gram_price(nisab metal) on that date.
- combine rules: gold/silver/cash combined per combine.* (by_value or by_parts: by_parts means sum(metal_grams/nisab_grams) >= 1).

HawlEngine.new(profile:, pool:).run -> updates zakat_hawls rows (running/broken/due) for the profile:
- Start: first day pool >= nisab -> running hawl, started_on = that day.
- Persistence per hawl.nisab_persistence: ends_only (Hanafi: breaks only when the pool reaches 0), whole_year (breaks on any day below nisab), whole_year_tolerant (Hanbali: tolerance as written in the policy).
- Due: Hijri anniversary; state due if pool >= nisab on that date, else broken.
- acquired_wealth = separate_lot: inflows that are not internal transfers start their own lot (lot_key = inflow date) with its own hawl; profit_joins_principal keeps investment valuation gains in the principal's lot. Internal transfers = Transaction kinds funds_movement, cc_payment, loan_payment, investment_contribution.
- Spending reduces the OLDEST lot first (team decision). If the policy lacks any other rule the engine needs for a lot, STOP and ask the team; do not choose one.
- History shorter than the hawl: if the first recorded day is already >= nisab, mark NEEDS_INPUT ("when did you first reach the nisab?"); never assume the first recorded day.
- Running the engine twice gives the same rows (idempotent). It never touches finalized hawls.

Tests (test/models/zakat/daily_pool_test.rb, test/models/zakat/hawl_engine_test.rb) using fixtures + EntriesTestHelper and stubbed prices:
1. 20,000 cash above an 8,500 nisab for a full lunar year -> one hawl due, started on the first day, due on the Hijri anniversary.
2. Below nisab all year -> no hawl.
3. Dip below nisab mid-year: Hanafi hawl continues; Shafi'i and Maliki break and restart when nisab returns.
4. Hanafi dip to zero -> broken.
5. Shared account at 40% share counts 40% of the balance; unanswered share -> NEEDS_INPUT and not counted.
6. Personal-use property excluded; loan reduces the pool only for madhhabs whose policy deducts debt (assert per madhhab).
7. Maliki new salary deposit opens its own lot; a transfer between the user's own accounts does not.
8. Missing XAU price on a day -> HELD flag on that day.
9. Back-dated entry 8 months ago changes the running hawl after re-run.
10. Engine is idempotent and does not modify a finalized hawl.
```

---

## Step 5: Assessment facade, finalization and ledger commands

```text
STEP 5 - Zakat::Assessment (Facade), commands FinalizeObligation, RecordPayment, ProposeCorrection, ChangeMadhhab, and the explanation tree (Composite).

Read: docs/zakat-architecture.md sections 6.8 - 6.10, 7, 8.2 - 8.6; app/models/zakat/hawl.rb, ledger_entry.rb; steps 2-4 code.

Build:
- Zakat::Assessment.call(user:, as_of: Date.current) -> Result(status, expected, hawls, blockers, explanation)
  status: :not_enrolled | :needs_input | :held | :partial | :final (definitions in section 7; material = could change whether zakat is due or its amount).
  expected = 2.5% of the running hawl's pool on as_of (estimate only).
- Zakat::FinalizeObligation.call(hawl:) on/after due_on: re-run the pool for due_on, require status final, then hawl.finalize!(amount:, currency:, snapshot:) inside a transaction with a row lock. Snapshot holds pool lines, shares, categories, debts, prices with source and fetched_at, nisab, policy version and the citations of every decision used. Then apply waiting advances (oldest first).
- Zakat::RecordPayment.call(user:, amount:, currency:, paid_on:, idempotency_key:, entry: nil): converts at the paid_on rate (step 3), allocates to finalized hawls oldest due_on first, splitting across hawls with one group_key; leftover with no due hawl becomes an advance. Same idempotency key twice returns the existing rows. For Maliki: after each year's allocation re-test the nisab for later years (arrears.prior_zakat_reduces_later_base).
- Zakat::ProposeCorrection.call(hawl:): recompute a finalized hawl from current data; if it differs, add a pending arrears or overpayment row with the reason and both figures; never change the hawl.
- Zakat::ChangeMadhhab.call(profile:, madhhab:, hanafi_nisab_metal:, mode: :continue | :restart): continue = new hawl row with continued_from_id and the same started_on; restart = new hawl from today; old rows keep their madhhab.
- Zakat::Explanation: tree result -> pool -> lines -> decisions -> citations; adopted Maliki rules carry the label "adopted by the team as the prevailing Maliki view".
- Planner: monthly_saving = max(0, (expected - saved) / remaining Hijri months); 0 months -> "due now".
- Delete the old Zakat::Treatment, Zakat::WealthSeries, Zakat::HawlTracker and their tests once nothing uses them.

Tests:
1. Not enrolled -> :not_enrolled.
2. Unanswered share on a material account -> :needs_input with the account in blockers.
3. No price -> :held.
4. Finalize: amount fixed, snapshot has prices with source and citations; running it twice does nothing the second time.
5. Payment example from the team appendix: due 2,500, payments 1,000 and 500 -> remaining 1,000.
6. Oldest first: 1446 remaining 1,500 and 1447 due 3,000; pay 2,000 -> 1446 = 0, 1447 = 2,500; both rows share one group_key.
7. Payment before any due hawl -> advance; applied on the next finalization.
8. Same idempotency key twice -> one set of rows.
9. Payment in USD for an ILS hawl converted at the paid_on rate; amount_due unchanged.
10. Back-dated import after finalization -> pending arrears; remaining unchanged until accepted.
11. Change madhhab continue vs restart.
12. Planner: (3000 - 600) / 6 = 400; zero months -> due now.
```

---

## Step 6: Jobs (recalculate after sync, finalize daily)

```text
STEP 6 - Observer hook and scheduled finalization.

Read: app/models/account/syncer.rb (perform_post_sync), config/schedule.yml (format and active_job: true), an existing unique job using sidekiq-unique-jobs, docs/zakat-architecture.md sections 8.3 and 8.5.

Build:
- Zakat::RecalculateJob (unique per user): runs HawlEngine for every enrolled user who can see the synced account, then ProposeCorrection for finalized hawls whose dates overlap the changed range.
- Hook it from Account::Syncer#perform_post_sync without changing existing behaviour; a zakat failure must never fail the account sync (rescue, log with DebugLogEntry.capture per AGENTS.md).
- Zakat::FinalizeDueHawlsJob daily in config/schedule.yml (pick a minute that does not collide with existing entries): finalize hawls whose due_on <= today; held/needs_input stay due and retry next day.

Tests:
1. Syncing an account enqueues RecalculateJob for enrolled users only.
2. A raising zakat job does not break the sync.
3. FinalizeDueHawlsJob finalizes a due hawl and skips a held one.
4. Unique: two enqueues for the same user run once.
5. Full suite green, including existing Account::Syncer tests.
```

---

## Step 7: UI

```text
STEP 7 - Opt-in wizard, questions, dashboard and payments UI.

Read: AGENTS.md "UI changes", docs/llm-guides/design-system.md, app/components/DS/, the current app/views/zakat/* and app/controllers/zakat*, config/routes.rb zakat routes, config/locales/views/zakat/en.yml.

Build (Hotwire, DS components, t() for every string, no raw palette classes):
- Opt-in: explain (not every user is Muslim; opt-in only) -> choose madhhab -> Hanafi only: gold or silver -> confirm. Until enrolled the page shows only this.
- Questions: cards for NEEDS_INPUT settings (my share of this shared account; intent for property/investments/retirement) writing zakat_account_settings with confirmed_at. Only Account.writable_by owners can set category; a member can only set their own share.
- Dashboard: status banner (final / partial / held / needs_input), five figures Expected, Due, Saved, Paid, Remaining; hawl timeline with Hijri dates; monthly breakdown; explanation tree with citations; adopted Maliki rules labelled.
- Payments: form (amount, currency, date, optional link to a Sure transaction) -> RecordPayment; list of ledger rows; accept/reject pending corrections.
- Settings: change madhhab with continue/restart choice; disable zakat.
- Remove the old profile form fields for metal prices; controllers must not permit any price/rate/amount param except a payment amount.

Tests (controller + one system test if system tests run locally):
1. Not enrolled user sees opt-in only.
2. Enrol Maliki -> profile saved, no hanafi metal; enrol Hanafi without metal -> error.
3. A member cannot change the category of an account they do not own (404 like the existing settings controller).
4. Price params are ignored (assert unpermitted).
5. Payment form creates ledger rows oldest first.
6. bundle exec erb_lint on touched views; i18n keys exist (bundle exec i18n-tasks missing if configured).
```

---

## Step 8: Docs, demo data and final checks

```text
STEP 8 - Documentation, demo seed and the full pre-PR checklist.

Read: docs/zakat.md, docs/zakat-architecture.md, docs/zakat-research/*, docs/llm-guides/development.md (pre-PR checklist).

Do:
- Rewrite docs/zakat.md for users and judges: what it does, the four madhhabs, every rule with its citation (generated from the policy files if possible), team decisions (section 13), mufti consultations (names/dates: leave a clearly marked TODO for the team), limits (jewellery, data Sure does not store, unsupported keys per madhhab), and how recalculation works.
- A demo seed task (lib/tasks/zakat_demo.rake) that creates one demo user with: a cash account above nisab for 14 lunar months, a shared account at 40%, a loan, a back-dated import, one finalized hawl with two payments, and stubbed-free prices stored in exchange_rates for the dates used.
- Run the whole checklist: PARALLEL_WORKERS=4 bin/rails test (full suite, ~20,000 tests; close Chrome first), system tests if available, bin/rubocop, bundle exec erb_lint --lint-all, npx biome check (if JS touched), bin/brakeman --no-pager. Fix zakat issues; report anything outside zakat.

Report: final test counts, lint results, and a 10-line demo script.
```
