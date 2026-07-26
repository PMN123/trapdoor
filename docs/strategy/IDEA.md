# Trapdoor

> **Unit tests for rules that govern people.**

Trapdoor compiles **real federal regulation** into an executable Jac graph, turns an LLM loose to
*generate* applicants that break it, and deterministically regression-tests a narrow repair.

**Closing line:** "Trapdoor proves how rules break before people do."

> **Superseded in part.** As of the 2026-07-25 evening revision, the corpus is real federal
> regulation via the eCFR API, anchored on a verified immigration case. **Read `../product/CORPUS.md`
> first** — it carries the anchor case, the claim discipline, and the user model. The fictional
> Bayhaven policy below is retained only as the ingestion-failure fallback.

---

## What changed on 2026-07-25 (read this first)

Four decisions were reversed after checking the live rules and the Jac toolchain. Details in
`CHANGELOG_2026-07-25.md`; the short version:

1. **The UI is written in Jac** (`jac-client`, `.cl.jac`), not React/TS. Rule 07 requires ≥40% Jac by
   repo volume, and the rubric explicitly rewards "single-file full-stack development."
2. **The agent generates applicants; it no longer picks from a fixture list.** A search over six
   hand-written cases for a planted answer is not a search, and "Depth of Agentic Behavior" is a
   named judging criterion.
3. **The bug is an interaction between clauses, not a defect in one clause.** The old
   burned-documents story was a single-clause enumeration gap — findable by reading Clause 3, which
   makes the graph machinery look like overkill and the agent look dim.
4. **No graph-visualisation library.** A CSS/SVG clause ladder reads better on a projector than a
   force-directed hairball and removes an integration risk.

---

## The fictional policy

Synthetic. Label it as such on screen. Seven clauses, deliberately reasonable-looking.

### Bayhaven Emergency Housing Grant, revision 1

A one-time $2,500 grant to residents displaced by the Bayhaven wildfire.

1. **Displacement.** The applicant's primary residence must be in an officially affected zone and
   currently uninhabitable. Uninhabitability is established by a county structural inspection report.
2. **Identity.** One government-issued photo ID.
3. **Address.** Name and affected address must appear together on a lease, deed, or utility bill
   dated within 90 days before the fire.
4. **No duplicate aid.** No member of the applicant's household may have already received this grant.
5. **Deadline.** Applications must arrive within 30 days of the evacuation order.
6. **Guardian exception.** A guardian may apply for a displaced minor using the guardian's ID.
7. **Manual review.** Staff may request more evidence, but missing required evidence still results
   in denial.

Nothing in that list looks wrong. That's the point.

---

## The invariants

The agent is searching for violations of these. They live in the graph as `Invariant` nodes.

| ID | Statement |
|---|---|
| **I1 — Access** | A legitimately displaced resident who can establish identity, residence, loss, and non-duplication through credible evidence should not be denied. |
| **I2 — Satisfiability** | For every applicant class the policy intends to serve, there must exist *some* reachable sequence of real-world events under which that applicant is approved. |
| **I3 — Anti-fraud** | No one may receive more than one grant for the same pre-fire residence. |

**I2 is the star.** "Is this policy even satisfiable for the people it's for?" is a question nobody
asks about rules, and it is exactly what a search engine over a graph is good at answering. Lead the
pitch with it.

---

## Bug A — the temporal deadlock (lead with this)

**Clauses 1 × 5.** Clause 1 requires a county structural inspection to prove uninhabitability.
Clause 5 requires filing within 30 days of the evacuation order. The county inspection backlog after
a mass-casualty fire runs 45 days.

For anyone whose home suffered **partial structural damage** — smoke saturation, foundation
movement, a compromised roof — the proof Clause 1 demands **cannot exist** before the deadline in
Clause 5 expires. Total-loss victims are fine: their damage is visually obvious and needs no
inspector. So the policy silently serves the people who lost everything and excludes the people
whose homes are merely uninhabitable.

This violates **I2**. It is not a counterexample — it is a *proof of unsatisfiability* for an entire
applicant class, and that is a genuinely stronger claim than "we found someone who got denied."

**The repair:** the 30-day clock tolls while a county inspection request is pending, capped at 90
days total.
**Why it doesn't open a fraud door:** tolling requires a verifiable pending-inspection record ID.
You cannot toll by asserting that you meant to request one.

---

## Bug B — the household paradox (hold for the second round)

**Clause 4, unaided by any definition.** "No member of the applicant's household" — measured *when?*
The policy never says. Two legitimate readings, two opposite failures:

- **Measured pre-fire:** Marcus and Dana are unrelated roommates on a shared lease. Dana files
  first and receives $2,500. Marcus is now denied, though he independently lost everything he owned.
  One grant covers two adults. *Violates I1.*
- **Measured at application:** a married couple who evacuated to different cities are now two
  households. They receive $5,000 for one pre-fire home. *Violates I3.*

The same undefined word under-pays roommates and over-pays a split couple. **The fraud case is the
bug inverted** — which means your anti-fraud regression comes free instead of being bolted on.

**The repair:** household is fixed as of the evacuation-order date, and unrelated co-tenants each
holding independent lease liability count as separate households.
**Both failures close with one definition**, and post-hoc household splitting still fails because
the measurement date is pre-fire.

---

## Why this beats the old version

The old story was: a wildfire burned Elena's papers and the policy demanded papers. That's the first
thing anyone thinks of, real relief programs solved it decades ago with self-certification, and you
find it by *reading Clause 3*. No graph, no walkers, no search required — which makes the whole
architecture look like theatre.

A deadlock between two clauses is invisible on the page, requires reasoning over relationships to
find, and is exactly what a walker traversing an executable policy graph is *for*. The machinery now
matches the bug.

---

## The agent loop — this must be real

The LLM does **not** choose from a fixture list. It generates applicants against a typed schema:

1. `by llm(tools=[...])` proposes a candidate `Applicant` — a typed object, not free text
2. Schema validation rejects anything malformed or referencing unknown evidence types
3. A deterministic walker evaluates it against the policy graph and returns an ordered trace
4. An invariant checker asks whether this outcome violates I1, I2, or I3
5. No violation → the trace is fed back and the agent picks a different boundary to probe
6. Violation → deterministic **delta-debugging** minimises it: drop one fact at a time, keep the failure

Every attempt persists as a node. The search space is unbounded, so nothing is planted, and running
the demo twice may surface different counterexamples. That's a feature — say so out loud.

**The trust boundary is non-negotiable:** the LLM proposes applicants and drafts repair text. It
never decides eligibility, never activates a clause, and never approves its own patch. Deterministic
walkers do all three.

**Product thesis: the LLM proposes; Jac proves.**

---

## Regression pack

Keep a small fixed pack as protected controls, then let the agent's generated cases pile on top. By
demo time you should be able to say a real number: *"41 legitimate cases still pass, 9 fraud cases
still fail."* A live counter beats a six-row table.

| Control | Purpose | Rev 1 | Patched |
|---|---|---|---|
| Total-loss tenant | Standard eligible | Eligible | Eligible |
| Partial-damage tenant | Bug A victim | Denied | Eligible |
| Roommate, second filer | Bug B victim | Denied | Eligible |
| Split couple, second filer | Bug B fraud dual | Eligible | **Denied** |
| Filed day 44, no inspection pending | Genuinely late | Denied | Denied |
| Fabricated address | Fraud control | Denied | Denied |
| Minor via guardian | Clause 6 path | Eligible | Eligible |

The split-couple row is the most valuable line in the table: the patch makes something *stop*
passing. A repair that only ever turns things green is a repair nobody has stress-tested.

---

## Must ship / cut

**Must ship:** the seven-clause policy graph; three invariants; a live generating agent loop; one
minimised counterexample; a **rejected** broad patch shown in red before the accepted narrow one;
deterministic before/after regression counts; a legible clause ladder; a reset key.

**Cut without debate:** graph-viz libraries; PDF/OCR; real statutes; auth; RAG or vector search;
multilingual; mobile layout; more policies; deployment.

**Never cut:** the rejected patch (it is your best twenty seconds — it proves the LLM isn't in
charge), the fraud regression, the fictional-data disclosure, and the reset.

---

## Tracks

**One main track: Agentic AI** ($2,000 first / $1,000 second). **Confirmed 26 July** — the published
track list says pick one main track, then select special awards, which are judged separately. Social
Impact and Fintech/Open are **not** selected. `research/RULES_AND_RUBRIC.md` predates this and still
says otherwise; it is out of date.

Special awards: **Best Use of Jac** ($400) and **AI for Defense** ($500, must use Jac). Exact
framing, including the CFR Title 48 / DFARS extension for the defense claim, is in
`DEVPOST_DRAFT.md` → Intended tracks.

<details><summary>Superseded multi-track plan — dead, not conditional. Retained for the record only;
the one-main-track rule is confirmed.</summary>

> Submit to **Agentic AI** ($2,000 — the real target), **Social Impact** ($1,500), and consider
> **AI for Defense** ($500, Initium — "decision support" is explicitly listed; rules-verification for
> ROE or clearance eligibility is an honest fit if you can say it without stretching).

If multiple main tracks *are* permitted, Social Impact is the strongest second — the EAD gap cost
real people their legal work authorisation, which is a Social Impact story told with an Agentic AI
mechanism.

</details>

**Superseded by the official rubric — see `RUBRIC.md`.** Both the advice and the award names below
were wrong, and the correction inverts the guidance:

- **"Depth of Agentic Behavior" is not a criterion and never was.** The published rubric is four
  criteria for every track: **Use of Jac 40%**, Real-World Use Case 20%, Technical Execution 20%,
  Demo & Story 20%.
- **Use of Jac is worth double any other criterion, and scoring below 3 on it disqualifies the
  project from every track and every prize.** It is not a $400 side quest — it is the single largest
  determinant of the $2,000.
- **The highest Use of Jac score also wins Best JacHammer**, per the rubric. (The track page
  describes JacHammer as a jachammer.ai tool award instead; the rubric is later and more specific,
  and the action is the same under either reading.)

So: deep Jac use is no longer something to avoid chasing. It **is** the goal — with the caveat that
the rubric rewards Jac doing *real work at the center of the product*, not language-feature tourism.
Trapdoor already satisfies that; the remaining task is to **show it on screen**, which is now a
scripted beat in `DEMO_AND_PITCH.md`.

---

## Language discipline

**Say:** "policy regression testing", "proof of unsatisfiability", "minimal human counterexample",
"synthetic fictional policy", "the LLM proposes, Jac proves".

**Avoid:** "policy simulator", "AI decides who gets benefits", "bias eliminated", "legal compliance
guaranteed", "a team of specialized agents".

---

## Source of truth

Reconcile every operational claim against the live [SF hacker guide](https://jachacks.org/sf-guide/#rules)
and [Devpost page](https://jachacks-sf.devpost.com/) before submitting. If this plan conflicts with
either, the live page wins.
