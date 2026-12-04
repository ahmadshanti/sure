---
name: zakat-audit
description: Audit the Zakat feature on the feature/zakat branch of Sure for bugs, security gaps, fiqh mismatches with the team's research, and missing tests. Use when asked to audit, review, check or find bugs in the zakat feature.
---

# Zakat feature audit

You are auditing the Zakat feature that team QalTech added to Sure (Rails 8, PostgreSQL, Hotwire) for the Foothill hackathon. The code was written without ever being run, so expect real bugs. Your job is to **find and prove problems**, not to praise the code.

Work read-only. Do **not** change code, run migrations, start `rails server`, or push, unless the user explicitly asks. Ask before running `bin/rails db:migrate` (the repo's AGENTS.md forbids running migrations automatically).

## 1. Load context first

Read these before looking at any code:

1. `AGENTS.md`, `CLAUDE.md`, `docs/llm-guides/architecture.md`, `docs/llm-guides/design-system.md`, `docs/llm-guides/testing.md`
2. `docs/zakat.md` — what the feature claims to do
3. `docs/zakat-research/en/01-asset-types.md`, `02-nisab-and-hawl.md`, `03-obligations-ledger.md` — the research decisions the code must follow
4. `docs/zakat-research/README.md` — decisions log

Then list everything the branch changed:

```
git diff --stat main...HEAD
git log --oneline main..HEAD
```

## 2. The decisions the code must match

The team decided the following. Every mismatch between this list and the code is a finding.

| # | Decision |
|---|---|
| D1 | Two preset profiles only. **Saudi/IslamQA (default):** silver nisab 595 g (gold 85 g shown for reference), majority hawl (one day below nisab breaks the hawl), no debt deduction, lunar year 2.5%. **Hanafi:** 87.48 g / 612.36 g weights, hawl judged at its start and end only (breaks only if net wealth reaches zero), deduct up to 12 monthly instalments of long-term debt, credit cards deducted in full. |
| D2 | Zakat payments are NOT tracked. Past hawls are recalculated when records change, and docs must say so. |
| D3 | The hawl-break test runs on the pool of zakatable assets (cash, crypto, gold, trade goods, shares), not cash only. Personal-use assets are excluded. |
| D4 | If an included account has no exchange rate, the headline expected zakat is replaced by an "incomplete" state naming the account. Never treat a missing rate as 1:1 and never silently present a partial total as final. |
| D5 | Only accounts the user **owns** count by default. Accounts shared with the user are listed as "shared, not counted". No account may be counted for two users. |
| D6 | Pensions are excluded until received, identified by an explicit Investment subtype list (401k, roth_401k, 403b, 457b, tsp, ira, roth_ira, sep_ira, simple_ira, sipp, workplace_pension_uk, rrsp, lira, rrif, lif, lrif, prif, rlif, dpsp, prpp, super, smsf, pillar_3a, riester, nps, apy, epf, ppf) — NOT by `tax_treatment` (which wrongly catches isa, tfsa, 529_plan, hsa). |
| D7 | The hijri hawl anniversary is the same Hijri day/month next year (tabular calendar, labelled approximate), not +354 days. |
| D8 | Every figure on the page shows its rule and source; fiqh terms have a plain-English gloss; the page says it is not a fatwa. |

## 3. Run the checks

Run these and record the exact output of every failure:

```
bin/rails test test/models/zakat test/controllers/zakat_controller_test.rb test/controllers/zakat
bin/rails test
bin/rubocop app/models/zakat* app/controllers/zakat* app/helpers/zakat_helper.rb test/models/zakat test/controllers/zakat*
bundle exec erb_lint app/views/zakat
bin/brakeman --no-pager
bundle exec i18n-tasks missing en
```

If a command does not exist in this repo, check `docs/llm-guides/development.md` for the right one and say which you used.

Also confirm `db/schema.rb` matches `db/migrate/20261204120000_create_zakat_tables.rb` (tables, columns, defaults, check constraints, foreign keys with `on_delete: :cascade`, schema version).

## 4. Audit checklist

Go through every item. For each, read the code, then try to break it.

### Correctness of the calculation
- `app/models/zakat/hawl_tracker.rb`: hawl starting on the first day; due date landing exactly on a series date vs. beyond it; wealth exactly equal to nisab; a hawl starting on the history's first day (`started_at_history_start`); back-to-back hawls; zero and negative wealth under both methods.
- `app/models/zakat/hijri_date.rb`: conversion round-trip, 30th of a month in a 29-day month, leap years.
- `app/models/zakat/treatment.rb`: sign of every contribution; liabilities with negative (credit) balances; `long_term_shares` cash vs holdings split; percent nil vs 0.
- `app/models/zakat/wealth_series.rb`: liability balance sign in `balances.end_balance`; accounts with no balance on early days; balances in a currency different from the account's; the `rate_sql` fallback to a *later* rate; performance with 20+ accounts over 1,065 days (count rows and time the query).
- `app/models/zakat/assessment.rb`: `history_start` when there are no balances; `monthly_breakdown` when the hawl started this month; `expected_zakat` below nisab; nisab conversion when `price_currency` differs from the family currency; `Money` currency mismatch errors.
- Hand-check one scenario: write down a small set of balances, compute the zakat by hand, and compare with the code's result.

### Security and data access
- Family tenancy: can any query read another family's accounts, balances or settings?
- `Zakat::AccountSettingsController#update`: IDOR — can a user change the rule on an account they can only read, or one in another family? Are strong params tight?
- `Zakat::ProfilesController`: can one user edit another user's profile?
- Shared accounts: is any account counted for two users (D5)?
- Brakeman findings, SQL built by string interpolation, unescaped output in views, external links missing `rel="noopener noreferrer"`.

### Rails and Zeitwerk
- The `Zakat` module (`app/models/zakat.rb`) is also the namespace for `app/controllers/zakat/`. Confirm autoloading works (`bin/rails zeitwerk:check`).
- Table names via `table_name_prefix` ("zakat_profiles", "zakat_account_settings").
- `belongs_to` targets resolve to `::Account` and `::User`.
- Routes: `resource :zakat` plus `namespace :zakat` — check `bin/rails routes | grep zakat` for clashes.

### Views and UX
- Every `t(...)` key exists in `config/locales/views/zakat/en.yml` (lazy lookups inside partials resolve differently from the action view).
- Every DS component is called with arguments it accepts (`DS::Card`, `DS::Table#with_column`, `DS::Disclosure`, `DS::Pill`, `DS::ProgressRing`, `DS::Link`, `DS::Alert`).
- Nil handling when the profile is missing, nisab is nil, there are no accounts, or there is no current hawl.
- Design-system rules: no raw palette classes or hex, `icon` helper only, money marked `privacy-sensitive`.
- Mobile: the nav item is `desktop_only` — is the page reachable on mobile?

### Requirements from the hackathon brief
- Updated results after **add, edit, delete and import** of records, including earlier months. Is there a test for each? Import is the most likely gap.
- Existing features still work (full test suite green).
- Docs explain rules, sources, assumptions and limits, and match the code.

### Research consistency
- Compare D1–D8 with the code line by line.
- List any rule in the code that has no source in `Zakat::Source`, and any source key that does not exist.
- Flag any place the code mixes views from different profiles without a label (talfiq).

## 5. Report

Write the report to `docs/zakat-research/audit-<YYYY-MM-DD>.md` and show a summary in chat.

Start with a one-paragraph verdict: is this safe to demo tomorrow?

Then a findings table, most severe first:

| # | Severity | Area | File:line | What is wrong | How to reproduce | Suggested fix |
|---|---|---|---|---|---|---|

Severity:
- **Blocker** — crashes, wrong zakat amount, data leak, or failing tests.
- **High** — mismatch with decisions D1–D8, missing required test, docs contradict code.
- **Medium** — edge case giving a wrong number in uncommon data.
- **Low** — style, lint, wording.

After the table, add:
- **Hand-checked scenario** — inputs, your manual result, the code's result.
- **Test gaps** — tests to add, with names.
- **Commands run** — each command and pass/fail.

Only report problems you have evidence for. If you could not verify something, list it under "Not verified" instead of guessing.
