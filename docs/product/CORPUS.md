# Real Rules — Corpus and Claim Discipline

Decision: **Trapdoor runs on real federal regulation, not a fictional policy.**

This kills the single biggest weakness in the old plan — you were authoring both the rule *and* the
bug, which makes any finding circular. Real rules mean you didn't write the bug, and the demo stops
being a movie.

---

> **Read `BACKTEST.md` first.** The corpus is multi-sector across eight CFR titles, and the central
> method is backtesting proposals against amendments the agencies actually published. The EAD case
> below is **one worked Tier-1 example**, not the thesis. It appears in detail here because it was
> verified by hand and makes a good demo anchor — not because immigration is the focus.

## Worked Tier-1 example: the EAD work-authorization gap

`8 CFR 274a.13` governs Employment Authorization Documents. The structure creates a textbook
temporal deadlock:

- A noncitizen's EAD expires on a fixed date.
- Renewal (Form I-765) can only be filed within a bounded window before expiry.
- USCIS processing routinely exceeded the automatic extension period.

**Result:** people who were fully eligible to work, who filed on time, and who did nothing wrong,
**lost their legal work authorization while their renewal sat pending.** They lost jobs over it.

### Why this is the strongest possible demo case

**The government confirmed the bug by patching it, then un-patched it.** You are not asserting a
legal conclusion — you are citing a documented regulatory history:

| Date | Action | Citation |
|---|---|---|
| Pre-2022 | 180-day automatic extension; processing exceeded it | 8 CFR 274a.13(d) |
| May 2022 | Temporary final rule → 540 days, explicitly covering people who **already experienced a gap** | 87 FR 26614 |
| Apr 2024 | Second temporary final rule → 540 days | 89 FR 24628 |
| Dec 13 2024 | **Permanent** final rule → 540 days | [FR 2024-28584](https://www.federalregister.gov/documents/2024/12/13/2024-28584/increase-of-the-automatic-extension-period-of-employment-authorization-and-documentation-for-certain) |
| **Oct 30 2025** | **DHS removes automatic extensions entirely** | [FR 2025-19702](https://www.federalregister.gov/documents/2025/10/30/2025-19702/removal-of-the-automatic-extension-of-employment-authorization-documents) |

That last row is the kill shot. DHS spent three years acknowledging and patching this deadlock, made
the fix permanent, and then removed it in October 2025. **The bug is live again right now.**

This gives you something no fictional policy can: **ground truth.** The 2022 rule is the answer key.
Your tool finding this deadlock is a *validated true positive*, not a claim a judge has to take on
faith.

Bay Area relevance is direct: H-4 and L-2 dependent spouses across the tech workforce, asylum
seekers, and adjustment-of-status applicants all depend on this provision.

**Verify these citations yourself before you present them.** Read the two Federal Register documents.
If any detail here is off, the whole demo inherits the error.

---

## The corpus: eCFR API

Base URL `https://www.ecfr.gov`. REST API with interactive docs at
[/reader-aids/ecfr-developer-resources/rest-api-interactive-documentation](https://www.ecfr.gov/reader-aids/ecfr-developer-resources/rest-api-interactive-documentation).
Free, no auth, structured XML/JSON derived from GPO bulk data. **No PDF, no OCR** — which is why this
doesn't violate the "cut ingestion" rule that killed the original plan's scope.

Target titles, chosen for dense eligibility/deadline structure:

| Title | Domain | Why |
|---|---|---|
| 8 CFR | Immigration | The anchor case. Deadlines vs. processing time everywhere. |
| 7 CFR 273 | SNAP | Documented benefits-cliff interactions; income tests and deductions interlock |
| 24 CFR 982 | Housing Choice Vouchers | Inspection requirements vs. lease deadlines — same deadlock shape |
| 42 CFR 435 | Medicaid eligibility | Retroactive coverage vs. application windows |

Scan a few thousand sections. That's minutes over the API, not a pipeline project.

---

## Claim discipline — read this before writing any pitch copy

**Do not say "I scoured 1,000 rules and found solutions."** Three problems:

1. **It isn't true.** You will have run an extractor over N sections and surfaced M candidates. You
   will have verified one.
2. **Rule 08 makes misrepresentation grounds for disqualification.** "Misrepresenting what your
   project actually does" is the exact wording. Don't hand them that.
3. **A judge will test it.** "Show me finding #400." If it's an extraction artifact you've never
   looked at, you lose the room in one question.

### The honest sentence, which is also the stronger one

> "I ran it across **N sections** of real federal regulation. It surfaced **M candidate
> contradictions** with citations back to source text. Most need a human to check — that's the point.
> Here's the one I verified end to end, and here's how I know it's real: DHS patched it in 2022."

That is more impressive than the overclaim, because it shows you understand what your tool is and
isn't. Overclaiming reads as naïveté about law; precision reads as rigor.

### The framing that makes false positives a feature

**Trapdoor is a linter for regulation.**

Linters have false positives. Nobody holds it against them, because a linter that flags forty
suspicious spots in two hundred thousand pages is indispensable even when half are noise — a human
was never going to read those pages at all. This framing:

- keeps the "unit tests for rules" family metaphor intact
- disarms every accuracy objection before it's raised
- is an honest description of what you built

Say **"candidate contradictions for human review,"** never "bugs I found in federal law."

---

## Guardrails against garbage-in

The real risk of a real corpus: your extractor drops a subsection, the search "finds" a
contradiction, and you present a parser bug as a defect in federal law. Mandatory mitigations:

1. **Every finding shows verbatim source text** and a citation next to the structured extraction. If
   a judge wants to check, the check takes ten seconds.
2. **Every finding is labelled `UNVERIFIED` by default.** Only the EAD case carries a `VERIFIED`
   badge, with the Federal Register citations on screen.
3. **Confidence is never displayed as a percentage.** You cannot calibrate it and a number invites
   trust you haven't earned.
4. **A visible caveat:** "Extraction is automated and imperfect. Findings are candidates for human
   review, not legal conclusions."

That caveat on screen will *raise* your score with any judge who knows the domain.

---

## Who this is for — answering the user question

**Institutional, not consumer.** State it plainly to judges; it shows you've mapped the landscape.

**Primary user: agency rulemakers and legislative staff.** They ship rules and currently have no way
to test one before it governs people. This keeps the unit-test metaphor exact — you run tests
*before* deployment.

**Secondary: legal aid organizations, ombudsmen, and oversight bodies** (GAO, inspectors general,
state auditors). They see the downstream damage and need systemic evidence rather than one client's
story. Chronically under-resourced, and this is exactly the triage they can't afford to do by hand.

**Explicitly not the general public.** An individual doesn't need to know a rule is unsatisfiable in
general — they need help with their specific case. That's a benefits navigator, and CivicMesh already
won the Agentic AI track in Spring doing it. **Say this out loud in Q&A.** "We're not a benefits
navigator — we test the rule before it reaches the person" is the cleanest possible differentiation
from the nearest prior winner, and it proves you did your homework.

---

## What this costs

Ingestion adds roughly 60–90 minutes. Pay for it by **cutting Bug B (the household paradox)** — a
real corpus makes a second synthetic bug redundant. The rest of the architecture is unchanged:
evaluator, invariants, agent loop, minimiser, and regression all work the same on real clauses.

If ingestion isn't working by **1:30 PM**, fall back to a hand-checked extract of `8 CFR 274a.13`
plus the fictional Bayhaven policy as a second data set. You keep the verified real anchor case,
which is the part that matters, and lose only the scale claim.
