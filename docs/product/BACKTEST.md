# Backtesting Regulation

**This is the core idea. Everything else in the repo serves it.**

> **Build-day claim limit (2026-07-26).** Lead with one predeclared historical EAD retrodiction:
> `8 CFR 274a.13` at **T = 2022-01-01**. The later amendment is the answer key, accessible only
> after the proposal is frozen and hashed. The current Medicaid community-engagement IFC is an
> optional prospective companion, explicitly labelled unverified and requiring human review. Do not
> claim a sampled denominator, hit rate, hand-grade agreement, or cross-sector recurrence from these
> one or two cases; those remain the post-hackathon evaluation plan.

Trapdoor doesn't just claim to find defects in rules. It proves the claim the way a quant proves a
trading strategy: **run it on history and check it against what actually happened.**

Point the agent at a regulation *as it existed in 2019*. It finds a contradiction and proposes a
repair. Then look at what the agency actually did in 2022. If the agent's proposal matches the real
amendment, that's not a demo — that's a **validated true positive with independent ground truth.**

Do that across a thousand rules and you have a **hit rate**.

---

## Why this is the strongest possible version of the project

| Old framing | Backtest framing |
|---|---|
| "My tool found a bug" — judge must take your word | "My tool proposed 340 fixes; 71% matched what the agency later did" |
| One anecdote | A measured hit rate with a denominator |
| Fictional or unverified | Ground truth published by the U.S. government |
| Demo | Experiment |

And it produces exactly the three tiers you described, which together tell a complete impact story.

---

## The three tiers

### Tier 1 — Retrodiction (the credibility engine)

Defect existed at time T. Agency amended at T+n. **Agent proposes the fix without seeing the
amendment.** Graded against what actually happened.

This tier's only job is to earn the right to be believed about Tiers 2 and 3. Lead with it.

*Known-good candidates to seed:* the EAD automatic-extension gap (8 CFR 274a.13, patched 2022,
**removed again October 2025**); the PSLF eligibility interaction (34 CFR 685 — wrong loan type plus
wrong repayment plan silently disqualified years of payments, eventually addressed by waiver).

### Tier 2 — Known harm, still unpatched

Defect exists, documented harm (litigation, GAO reports, IG findings, advocacy filings, press), no
amendment yet.

**These are your actionable findings.** A legal aid org or oversight body could use one tomorrow.

### Tier 3 — Novel predictions

Defect found, no known harm, no amendment. Nobody has hit this yet.

**This is the actual product value** — and Tier 1 is what makes anyone believe it. Say plainly:
"these are predictions. I can't prove them. But the method that generated them was right 71% of the
time on cases where we can check."

---

## Sectors — deliberately broad

Immigration is one row, not the thesis. Breadth is the point: a defect *pattern* that recurs across
unrelated agencies is a much stronger finding than any single bug.

| Title | Domain | Why defect-dense |
|---|---|---|
| 8 CFR | Immigration | Filing windows vs. agency processing time |
| 7 CFR 273 | SNAP | Income thresholds, deductions, documented benefits cliffs |
| 24 CFR 5, 982 | HUD / housing vouchers | Inspection requirements vs. lease deadlines |
| 42 CFR 435, 438 | Medicaid | Retroactive coverage vs. application windows |
| 20 CFR 404, 416 | Social Security / SSI | Disability determination timelines vs. continuing eligibility |
| 34 CFR 668, 685 | Federal student aid | PSLF-style multi-condition eligibility interactions |
| 38 CFR 3 | Veterans benefits | Effective dates vs. evidence development |
| 29 CFR 825 | FMLA | Hours-worked eligibility vs. notice requirements |

**Cross-sector recurrence is a headline finding.** If TEMPORAL_DEADLOCK shows up in immigration,
housing, *and* veterans benefits, that's a structural claim about how rules are written — far more
interesting than any individual defect.

---

## Data sources (both verified, both free, neither needs auth)

### eCFR — the rule, at any point in time

- `GET /api/versioner/v1/full/{date}/title-{n}.xml` — full title text **as of a date**
- Versions endpoint — historical version list per title, i.e. *when* each section changed
- **Gotcha:** returns the entire title XML even when you pass subtitle/chapter/part subset
  parameters. Payloads are large. Fetch once per title-date, cache to disk, slice locally.

### Federal Register — the answer key

- `GET https://www.federalregister.gov/api/v1/documents.json`
- Documents carry **CFR references**, RIN, docket ID, agency, publication and effective dates, plus
  the agency's own stated reasoning for the change.

That reasoning field matters: it often says *why* they amended, which is how you grade whether the
agent identified the same problem rather than coincidentally editing the same paragraph.

---

## Methodology — the part that makes it science

An unblinded, cherry-picked backtest is worthless, and a sharp judge will probe exactly here. Four
rules:

### 1. Blinding is enforced in code, not by convention

The Prospector, Adversary, and Repair Drafter receive a **sanitised** eCFR body as of date T only.
They have no tool that can reach the Federal Register, any eCFR date after T, or raw eCFR XML.
Before the blind `Source` is created, ingestion removes `XREF`, `EFFDNOTE`, and `CITA` elements and
their text, which can otherwise name later amendments inline. Only the Grader gets post-T material.

**This is the single detail most likely to impress a technical judge.** Say it explicitly: *"the
agent proposing the fix cannot see the answer. That's enforced by which tools it's given."*

### 2. Sample first, check second

Do **not** start from "rules that were amended" — that conditions on the outcome and inflates every
number. Sample N sections from the target titles, run the agent, *then* look up what happened.

Report the full denominator:

> Of **1,000** sections sampled, the agent flagged **210** as containing candidate defects. **96** of
> those sections were subsequently amended. In **68** cases the amendment addressed the flagged
> defect. The remaining **114** flagged sections are unpatched — **31** have documented harm.

That paragraph is the entire pitch. Every number in it is checkable.

### 3. Grade honestly and show the rubric

Three grades — **match** (same defect, materially same remedy), **partial** (same defect, different
remedy), **miss**.

Grading is done by an LLM judge against the actual amendment text. **That is itself a judgment call,
so hand-verify a sample** — at least 20 — and report the agreement rate between your hand grades and
the automated ones. Never show a hit rate without saying how it was graded.

### 4. Report the failures out loud

Include a miss in the demo. "Here's one it got wrong, and here's why — it proposed extending the
deadline; the agency instead removed the requirement entirely."

A presenter who volunteers their error rate is enormously more credible than one who doesn't. Judges
have seen a hundred projects claim 98% accuracy.

---

## Operational reality — read before committing to 1,000

Rough call budget: ~1,000 extraction calls, ~2,400 probe iterations across deep-scanned candidates,
~150 repair drafts, ~150 grades. **Order of 3,500–4,000 model calls.** On Haiku with short contexts
that's roughly $15–40 of your $100 — feasible, not free.

Wall clock parallelised ~20-wide: **30–60 minutes.**

Three operational rules that decide whether this works:

1. **Kick off the batch by 1:30 PM at the latest.** It runs in the background while you build the UI.
   If it starts at 4:00 you have no results.
2. **Checkpoint to disk after every rule.** A crash at rule 800 must not cost you 800 rules.
3. **Scale is a dial, not a commitment.** 1,000 is the target; 200 still gives a real hit rate. Set
   it so that whatever has finished by 4:30 is presentable. Never let the batch be a single point of
   failure for the demo.

---

## What you can and cannot say

**Can say:**

- "Sampled N sections across 8 federal titles."
- "Flagged M candidate defects, with citations to verbatim source text."
- "On the subset where the government later amended the rule, K% of its proposals matched the actual
  amendment."
- "Graded by an LLM judge, hand-verified on 20 cases with X% agreement."
- "Here are 31 unpatched defects with documented harm, and here's one it got wrong."

**Cannot say:**

- "I found 1,000 broken laws." You sampled 1,000; you flagged far fewer.
- "I solved them." You proposed candidate repairs that passed your own regression tests.
- Any accuracy number without its denominator and grading method attached.

Rule 08 makes misrepresentation grounds for disqualification. The precise version is also the more
impressive one — it's the difference between sounding like a founder and sounding like a researcher,
and the second wins this room.
