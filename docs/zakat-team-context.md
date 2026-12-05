# Zakat feature: full team context

Start here. This page tells a new teammate (or a new Claude session) everything needed to join the work: the goal, what is decided, what is built, where each thing lives, how to run it, and what to do next.

Last updated: Saturday 5 December 2026, 02:00 (Asia/Jerusalem).

---

## 1. The goal

- **Event:** Foothill Technology Solutions (FTS) hackathon. Team **QalTech**: Ahmad Al-Shanti and Baraa Afana. Target: first place.
- **Task:** add a Zakat feature to Sure (Rails 8, PostgreSQL, Redis, Hotwire). Users must be able to:
  1. see their expected zakat from their own records;
  2. understand how each amount was calculated and which rules were used;
  3. get updated results when they add, edit, delete or import records, including earlier months;
  4. (nice to have) see a monthly breakdown.
- **Judging line we design around:** "A smaller feature that works correctly and clearly explains its limits is better than a larger feature with incorrect results."
- **Deliverables:**
  - Public fork branch: https://github.com/ahmadshanti/sure, branch `feature/zakat` (code, migrations, tests, docs).
  - Live demo of up to 5 minutes: research, product/UX and technical choices, then Q&A.
- **Submission:** portal https://sidequest-portal.foothilltech.net/team, **Saturday 08:00 to 10:00**. Each submission records the commit at that moment, so **resubmit after every push**.

---

## 2. Status right now

| Phase | Status |
|---|---|
| Research (four madhhabs + Maliki supplement) | Done |
| System design (architecture, 4-table schema, diagrams) | Done |
| Step 1: schema and models | **Done** (23 tests green) |
| Step 2: madhhab policy YAML + policy engine | Next (Ahmad) |
| Steps 3 to 8 | Not started |

Known red tests: 19 errors in the **old** zakat code (`Zakat::Assessment`, `Zakat::Treatment`, the old zakat controllers and views). They still use columns that the new schema removed. This is expected; steps 5 and 7 replace that code. Everything outside zakat in the focused regression set passes.

---

## 3. Where everything lives

| What | File |
|---|---|
| **This page** | `docs/zakat-team-context.md` |
| Architecture (patterns, 4 tables, flows, decisions in section 13) | `docs/zakat-architecture.md` |
| Step-by-step Claude Code prompts (TDD) | `docs/zakat-implementation-prompts.md` |
| Diagrams (flow with DB access, DB design) | `docs/zakat-diagrams/*.png` |
| Research: asset types, nisab and hawl, obligations ledger | `docs/zakat-research/en/01..03-*.md` |
| Research: four-madhhab ruling matrix (152 cells) | `docs/zakat-research/en/04-madhhab-ruling-matrix.md` |
| Research: Maliki supplement with `maliki.yml` values | `docs/zakat-research/en/05-maliki-supplement.md` |
| Arabic research notes (original questions 1 and 2) | `docs/zakat-research/*.md` |
| Full research reports (four madhhabs; Maliki) | `docs/zakat-research/final-reports/` |
| Researchers' notes behind every citation | `docs/zakat-research/notes/` |
| User-facing doc (to be rewritten in step 8) | `docs/zakat.md` |
| Migration | `db/migrate/20261204120000_create_zakat_tables.rb` |
| Models | `app/models/zakat.rb`, `app/models/zakat/*.rb` |
| Tests | `test/models/zakat/*_test.rb` |
| Policy files (created in step 2) | `config/zakat/policies/v1/<madhhab>.yml` |
| Read-only audit skill for Claude Code | `.claude/skills/zakat-audit/SKILL.md` (written before the final decisions; use with care) |

---

## 4. Every decision the team made

These are final. Code and prompts follow them; do not reopen them without telling Ahmad.

1. **Opt-in only.** Not every Sure user is Muslim. The madhhab is chosen when the user turns zakat on.
2. **Madhhabs only:** Hanafi, Maliki, Shafi'i, Hanbali. No country or region profiles.
3. **Lunar (Hijri) year only.** Rate 2.5%.
4. **Paper-money nisab metal:** gold for Maliki, Shafi'i and Hanbali. Hanafi users choose gold or silver at opt-in. Gold 85 g, silver 595 g (pure), 7:10 weight ratio.
5. **No fiqh assumptions.** Every ruling comes from the policy YAML, copied from the research with a citation.
6. **Prevailing view:** where a madhhab's sources disagree or a case is not documented, the prevailing view of that madhhab is adopted (`status: adopted`) and the UI labels it "adopted by the team as the prevailing view". This applies to all four madhhabs.
7. **Obligation fixed on the due date.** Any increase after it waits for the next lunar hawl. A finalized hawl is never rewritten; later data changes become corrections the user accepts.
8. **Payment in another currency or metal:** the obligation stays fixed; only the payment is converted, at the payment-day rate (Khalil, mashhur).
9. **Payments are allocated oldest due hawl first.** A payment before any hawl is due is an advance, applied at the next finalization.
10. **Separate lots** (new money with its own hawl, e.g. Maliki salary): spending reduces the **oldest** lot first.
11. **Mid-hawl madhhab change:** the user chooses to continue the running hawl or restart.
12. **Prices from the server only.** FX, gold (XAU) and silver (XAG) through Sure's exchange-rate providers. Order: valid stored rate -> primary provider -> fallback provider -> **hold** (no final result). TTL 24 hours for today's rate. The client never sends a price.
13. **Ownership share:** Sure has no ownership %, so the share is equal parts for the owner and every user who counts the account in their finances (100% when nobody else does), worked out from Sure's sharing, never typed in. The parts always add up to 100%.
14. **Only data Sure stores.** If a ruling needs data Sure lacks, the app asks the user (NEEDS_INPUT) or documents it as out of scope. **Jewellery is out of scope.**
15. **Schema simplified to four tables** with no requirement lost (section 5 of the architecture).
16. **Mufti consultations:** the team consulted contemporary muftis by phone; their names, dates and answers must be recorded in `docs/zakat.md` (open item for Baraa).

---

## 5. The design in one minute

**Flow:** a record change (edit, import, bank sync, family sync) -> Sure rebuilds daily balances -> post-sync hook queues a zakat recalc job. A daily cron closes due hawls. The zakat page calls the same pipeline.

**Assessment pipeline (one facade, six stages):**

1. Madhhab policy (Strategy + Template Method)
2. Classify each account + ownership share (Chain of Responsibility + Specification)
3. Prices: cache, primary, fallback, hold (Chain + Circuit Breaker + Adapter)
4. Daily zakatable pool (Value Objects)
5. Hawl engine per madhhab, lunar (State machine)
6. Amount on the due date, frozen with a snapshot (Memento)

Then the **ledger** (append-only + idempotency key) and the **page** (Composite explanation tree with citations).

**Four tables:**

| Table | Holds |
|---|---|
| `zakat_profiles` | opt-in, madhhab, Hanafi nisab metal, policy version. No prices. |
| `zakat_account_settings` | per account and user: zakat category, ownership share, confirmed_at |
| `zakat_hawls` | one row per lunar year (and per lot): state, dates, the fixed obligation, the snapshot jsonb, saved amount |
| `zakat_ledger_entries` | payments, advances, arrears, overpayments, cancellations; append-only |

Gold and silver prices live in Sure's existing `exchange_rates` table as currencies `XAU` and `XAG`.

**Result statuses shown to the user:** `not_enrolled`, `needs_input`, `held`, `partial`, `final`.

**Five figures on the page:** Expected, Due, Saved, Paid, Remaining.

---

## 6. How we build: TDD with one prompt per step

- Each step has its own prompt in `docs/zakat-implementation-prompts.md`. Paste **Shared rules** first, then the step.
- Strict red -> green -> refactor: one test at a time, seen failing before code is written.
- After each step:
  - the step's tests pass;
  - the focused regression set passes (zakat, exchange rates, account sync, balances, jobs);
  - `bin/rubocop` is clean on touched files;
  - one commit, then push.
- The full suite (~20,000 tests) runs **once**, in step 8. It takes over an hour on a laptop.
- If Claude Code needs a ruling that is not in the policy files, it **stops and asks**. Send fiqh questions to the team, not to Claude Code.

| Step | Part |
|---|---|
| 1 | Schema and models (done) |
| 2 | Madhhab policy YAML + policy engine |
| 3 | Price resolver (FX, XAU, XAG) |
| 4 | Daily pool + hawl engine (incl. lots) |
| 5 | Assessment facade, finalize, payments (oldest first), corrections, madhhab change, planner |
| 6 | Jobs: recalc after sync, daily finalization |
| 7 | UI: opt-in wizard, questions, dashboard, payments |
| 8 | Docs, demo seed, full checks |

---

## 7. Running it locally (Windows + WSL)

The app does not run well on native Windows Ruby. Ahmad's working setup:

1. Install WSL2 and Ubuntu: `wsl --install -d Ubuntu`, restart Windows, create the Linux user.
2. In Ubuntu:
   ```bash
   sudo apt update && sudo apt install -y build-essential git curl pkg-config \
     libssl-dev libreadline-dev zlib1g-dev libyaml-dev libffi-dev libgmp-dev \
     libpq-dev libvips-dev postgresql postgresql-contrib redis-server redis-tools
   sudo systemctl enable --now postgresql redis-server
   sudo -u postgres psql -c "CREATE ROLE $USER WITH SUPERUSER LOGIN PASSWORD 'postgres';"
   echo "127.0.0.1:5432:*:$USER:postgres" > ~/.pgpass && chmod 600 ~/.pgpass
   curl https://mise.run | sh
   echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc && source ~/.bashrc
   git clone -b feature/zakat https://github.com/ahmadshanti/sure.git ~/sure
   cd ~/sure
   mise use ruby@$(cat .ruby-version) node@lts
   cp -n .env.local.example .env.local && cp -n .env.test.example .env.test
   bundle install && npm install
   bin/rails db:prepare && bin/rails db:test:prepare
   ```
3. Run the zakat tests:
   ```bash
   PARALLEL_WORKERS=4 bin/rails test test/models/zakat/profile_test.rb test/models/zakat/account_setting_test.rb test/models/zakat/hawl_test.rb test/models/zakat/ledger_entry_test.rb
   ```

Tips:
- Work in `~/sure` inside WSL, never in a OneDrive folder.
- Run commands in the **Ubuntu** window (prompt ends with `$`), not PowerShell.
- Only one process at a time should run tests; two runs collide on `sure_test`.
- Close Chrome tabs before big test runs; RAM runs out.
- `git push` needs a GitHub Personal Access Token as the password.

---

## 8. Who does what now

**Ahmad (code):** steps 2 to 7 in order with Claude Code, push after each, resubmit on the portal after each push.

**Baraa (research, docs, demo). These do not touch the code, so they can run in parallel:**

1. **Review the policy files from step 2** (`config/zakat/policies/v1/*.yml`) against the research. Check every `adopted` entry and its basis. This is the most important review: wrong fiqh is the worst outcome.
2. **Record the mufti consultations:** names, dates, questions asked and answers, for `docs/zakat.md`.
3. **Check page numbers** in `05-maliki-supplement.md` against the printed Hashiyat al-Dasuqi (Dar al-Fikr, 4 vols). The digital copies may be off by one page.
4. **Draft `docs/zakat.md`** for users and judges: what the feature does, the four madhhabs, the decisions in section 4, the limits (jewellery, data Sure does not store), how recalculation works. Step 8 polishes it.
5. **Write the 5-minute demo script:**
   - 1 minute: the problem and the research (four madhhabs, no assumptions, muftis consulted)
   - 1.5 minutes: product (opt-in, madhhab choice, the five figures, the explanation with citations, NEEDS_INPUT questions, HELD when prices fail)
   - 1.5 minutes: technical (4 tables, pipeline and patterns, fixed obligation + ledger, recalculation after sync, TDD)
   - 1 minute: limits and what is next
6. **Prepare Q&A answers** (section 9).

To avoid git conflicts, Baraa edits only `docs/` and pulls before every push: `git pull --rebase origin feature/zakat`.

---

## 9. Likely judge questions

- **Why does the result differ by madhhab?** Show the same data under Shafi'i (nisab must hold all year) and Hanafi (only at both ends).
- **Where does each rule come from?** Every line in the explanation links to its citation in the policy file and the research.
- **What if a price service is down?** Stored rate within 24 hours, then fallback, then HELD: no final number is shown rather than a wrong one.
- **What if I edit last year's transaction?** The finalized obligation does not change; the app proposes a correction (arrears or overpayment) that the user accepts.
- **Shared accounts?** The owner and everyone who counts the account share it equally, so the same money is never counted twice. Nobody types a share.
- **Why not jewellery?** Sure does not store jewellery items, weight, purity or use; the app says so instead of guessing.
- **Why lunar only?** Team decision with the muftis; the rate is 2.5% on a Hijri year.
- **How do you know it is correct?** TDD, one test at a time, plus the focused regression set after every step and the full suite at the end.

---

## 10. Glossary

| Term | Meaning |
|---|---|
| Nisab | Minimum wealth for zakat to be due: 85 g gold or 595 g silver |
| Hawl | One lunar year of holding the nisab |
| Mal mustafad | Wealth acquired during the year (salary, gift, inheritance) |
| Lot | A separate amount with its own hawl (when the madhhab gives new money its own year) |
| Ribh | Profit or growth of existing capital; joins its principal's hawl |
| Ta'jil | Paying zakat early |
| Fawr | Paying immediately when due |
| Mudir / Muhtakir | Continuous trader (values stock yearly) / holder waiting for a price rise (pays once on sale) |
| Mu'tamad / Mashhur | The relied-upon / well-known position of a madhhab |
| Adopted | Team choice of the prevailing view where sources disagree or are silent |
| NEEDS_INPUT | The app needs an answer from the user before counting an account |
| HELD | A required price is missing, so no final number is shown |
| UNSUPPORTED | A rule has no source; nothing is calculated for it |
