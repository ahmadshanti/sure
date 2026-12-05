# Zakat demo: script and Q&A

For the FTS hackathon demo: five minutes, then Q&A. Times are targets;
rehearse with a timer. Lines in quotes are said aloud; the rest is what is on
screen.

Before going on stage, check:
- the demo seed is loaded and the user is **not** enrolled yet;
- one account has a transaction from about 8 months ago, ready to edit;
- a second user is ready for the Shafi'i vs Hanafi comparison, with the same
  data;
- a way to force a price outage (provider switched off) is ready for the
  HELD screen, or a screenshot as a backup.

---

## 0:00 to 1:00 · The problem and the research

"Zakat is 2.5% of wealth held for a lunar year above a minimum, the nisab.
That sounds simple. It isn't: the four Sunni madhhabs disagree on the
details. Does wealth have to stay above the nisab all year? Does a salary
start its own year? Do your debts reduce what you owe? Get these wrong and
you tell someone the wrong amount for an act of worship."

"So we started with research, not code. We built a ruling matrix: 38
questions across the four madhhabs, 152 cells, each with a citation to the
madhhab's own books: Radd al-Muhtar, Hashiyat al-Dasuqi, al-Majmu',
Kashshaf al-Qina'. For the Maliki gaps we went to Dasuqi page by page.
Where the books are silent, for example which metal sets the nisab for paper
money, we called contemporary muftis."

"Our rule: no fiqh assumptions. The app applies only rules it can cite."

> On screen: the ruling matrix, scrolled briefly.

## 1:00 to 2:30 · The product

1. **Opt-in.** "Not every Sure user is Muslim, so zakat is off until you turn
   it on." Turn it on and choose **Hanafi**. Show the gold or silver choice,
   which only Hanafi gets.
2. **Five figures.** "Expected, Due, Saved, Paid, Remaining. We keep them
   apart on purpose: money you have saved is not money you have paid."
3. **Explanation.** Open one account line: balance, share, rule, citation.
   "Every number says which rule produced it and where that rule comes
   from."
4. **Same data, different madhhab.** Switch to the Shafi'i user. "Same
   accounts. Under Shafi'i, the dip in March broke the hawl. Under Hanafi
   only the two ends count, so zakat is due."
5. **NEEDS_INPUT.** Show the brokerage account on the review page: "Trading
   or holding? That is your intent, so we ask. Everything else, your share
   of a joint account, your hawl start, your payments, comes from your
   accounts."
6. **HELD.** Show the held screen. "If we can't get a trusted gold price, we
   show no number. A wrong number is worse than none."

## 2:30 to 4:00 · The technical side

- "Four new tables: profiles, account settings, hawls and an append-only
  ledger. Gold and silver prices reuse Sure's exchange-rate table as XAU and
  XAG."
- "One assessment pipeline in six stages: madhhab policy, classify accounts,
  prices, daily pool, hawl engine per madhhab, then the amount on the due
  date."
- "Each madhhab is a YAML policy file with citations. A scholar can review
  it without reading Ruby."
- "On the due date the amount is frozen with a snapshot of every input.
  Payments and corrections are ledger rows; nothing is rewritten."
- **Live:** edit the 8-month-old transaction. "Sure re-syncs the account,
  and our hook recalculates zakat. The finalized year doesn't silently
  change: the app proposes a correction for me to accept."
- "Built test-first: one failing test, then the code. Plus Sure's own
  regression tests after every step."

## 4:00 to 5:00 · Limits and next steps

"What we chose not to do, and say so in the app:"
- "Jewellery: Sure doesn't store weight, purity or use, so we don't guess."
- "Livestock, crops, minerals: different rules, out of scope."
- "Moon sighting: Hijri dates are calculated and can be a day off."

"Next: a scholar review of the policy files, payment reminders before the
due date, and jewellery once Sure can store it."

"A smaller feature that is right and honest about its limits. Thank you."

---

## Q&A answers

Keep answers under 30 seconds. Offer to show the screen.

**Why does the result differ by madhhab?**
Because the madhhabs genuinely differ. Show the Shafi'i and Hanafi users with
the same data: Shafi'i needs the nisab all year (al-Majmu' 6/8), Hanafi only
at both ends (Radd al-Muhtar 2/302).

**Where does each rule come from?**
From the policy file for that madhhab. Every rule has a book and page,
copied from our research matrix. The explanation on the page shows it.

**What if your sources disagree, or say nothing?**
We adopt the prevailing view of that madhhab and label it on the page as
"adopted by the team". It is marked `adopted` in the policy file, so a
reviewer can find every such case.

**Which metal for paper money, and why?**
No classical text answers it for any madhhab, since paper money did not
exist. Based on our mufti consultations: gold for Maliki, Shafi'i and
Hanbali; Hanafi users choose gold or silver.

**What if the price service is down?**
A stored rate from the last 24 hours, then the primary provider, then the
fallback. If all fail, the result is HELD: no final number rather than a
wrong one. The client never sends a price.

**What if I edit last year's transaction?**
The finalized amount does not change. The app recalculates, shows the
difference as arrears or overpayment, and you accept it. The original
snapshot is kept.

**How are payments applied?**
To the oldest unpaid year first. A payment in another currency is converted
at that day's rate; the amount owed stays fixed. Paying before anything is
due is an advance.

**What about shared or joint accounts?**
Nobody types a share. An account shared with no one who counts it is the
owner's; otherwise the owner and everyone who counts it share it equally,
so money is never counted twice.

**Why not jewellery?**
Sure doesn't store jewellery items, their weight, purity or use, and the
madhhabs rule on exactly those. We say so instead of guessing.

**Why lunar only?**
The hawl is a lunar year in all four madhhabs, and the team decided on it
with the muftis. The rate is 2.5%.

**Is this a fatwa?**
No. It is a calculator that shows its rules and sources, and it tells the
user to ask a scholar about their own case.

**How do you know it is correct?**
Test-first development, one test at a time. Sure's regression tests run
after every step, and the full suite runs at the end. The fiqh is checked
against the research, not against the code.

**Does it slow Sure down?**
After a sync, recalculation runs in a background job, so editing records is
not slowed. The daily pool is one SQL query over Sure's existing balances,
and finished years are frozen in a snapshot, so they are not recomputed.

**What if a user changes madhhab?**
Finished years keep their original madhhab. For the running year the user
chooses to continue under the new madhhab or restart from today.
