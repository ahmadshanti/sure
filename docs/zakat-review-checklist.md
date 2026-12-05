# Zakat review checklist (Baraa)

Section 8 tasks 1 to 3 of `docs/zakat-team-context.md`. These need a person:
the policy files, the call notes and the printed books.

## 1. Policy file review (after Ahmad pushes step 2)

Files: `config/zakat/policies/v1/{hanafi,maliki,shafii,hanbali}.yml`.

For **every** rule:
- [ ] The value matches the cell in `docs/zakat-research/en/04-madhhab-ruling-matrix.md`
      (Maliki: `05-maliki-supplement.md`, which overrides the matrix where they differ).
- [ ] The citation (book, volume/page) is copied exactly.
- [ ] `status: adopted` entries: the `basis` says why this is the prevailing
      view, and names a source or the mufti consultation.
- [ ] No rule exists that the research does not support.

Rules most likely to go wrong (check first):
- [ ] Hawl persistence: Hanafi ends only; Maliki, Shafi'i and Hanbali whole
      year; Hanbali one-to-two-grain tolerance.
- [ ] Debts: Shafi'i none. Maliki: cash **and trade goods**, after other
      property (Dasuqi 1/480, 1/482–483; the matrix said "cash only").
      Hanafi human claimants only. Hanbali due or deferred.
- [ ] New money: Hanafi joins the hawl; the other three get their own lot,
      and Shafi'i and Hanbali join it with existing wealth to reach the nisab.
- [ ] Combining gold and silver: Hanafi by value; Hanbali and Maliki by
      parts; Shafi'i not combined.
- [ ] Paper-money nisab metal: gold for Maliki, Shafi'i and Hanbali; Hanafi
      `user_choice`.
- [ ] Early payment: Shafi'i not beyond one year; Hanafi several years;
      Maliki about a month.

## 2. Mufti consultations

Fill the table at the end of `docs/zakat.md`. For each call:

- [ ] Full name and title
- [ ] Madhhab or institution
- [ ] Date of the call
- [ ] Exact question asked
- [ ] Answer, in their words where possible
- [ ] Permission to name them publicly (if not, write "a Hanafi mufti in …")

## 3. Dasuqi page numbers (printed Dar al-Fikr, 4 vols)

The supplement cites OpenITI/Shamela page markers, which may be one page off
from the print. Check each against the print, then fix
`05-maliki-supplement.md` and `maliki.yml` together.

| Ref | Print page | OK? |
| --- | --- | --- |
| 1/436 | | |
| 1/437 | | |
| 1/438–439 | | |
| 1/444–445 | | |
| 1/454 | | |
| 1/455–456 | | |
| 1/457 | | |
| 1/458 | | |
| 1/459 | | |
| 1/460–462 | | |
| 1/465–466 | | |
| 1/471–475 | | |
| 1/480–483 | | |
| 1/484 | | |
| 1/485 | | |
| 1/499 | | |
| 1/500 | | |
| 1/501–502 | | |
| 1/504 | | |
