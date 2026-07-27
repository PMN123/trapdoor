# Demo and Pitch

> **CURRENT LEAD — real law only. Binding scope: `AGENT_PLAYBOOK.md` → "Binding build-day scope."**
>
> **Beat 1 — must ship. The whole point.** The agent reads `8 CFR 274a.13` **as it existed at
> T = 2022-01-01**, blind. It finds the EAD deadlock, minimises it, has a broad repair rejected, and
> gets a narrow repair accepted. *Then* the proposal is frozen and hashed and the real amendment is
> revealed — **the government addressed the same failure mode, by a different instrument.** That is
> the sentence the demo exists to earn: *"my product found the defect a federal agency later fixed,
> without being allowed to see the fix."* The grader scores the **remedy** on four dimensions and
> reports a **partial match: 2 of 4** on the cached 540-day run, **1 of 4** on the live local-model
> run. Say "partial match" out loud. **Never call it the same fix, and never quote a hit rate** —
> there is one episode and no denominator.
>
> **Beat 2 — stretch, gated at 2:45. Not cut, not promised.** Same agent, same graph machinery, new
> source slice: the **Medicaid community-engagement IFC** (FR `2026-11094`, 42 CFR 435). Effective
> and comments closing **31 July 2026**, states implement by **1 January 2027**, docket
> **CMS-2026-2047**. No answer key exists — so it ships labelled **`UNVERIFIED — candidate finding`**
> and you say plainly that beat 1's validation does not transfer to it.
>
> **Close, if beat 2 ships:** *"It's an interim final rule. The comment period closes Friday — five
> days from now. This output is a comment."*
> **Close, if it doesn't:** *"One case, checkable end to end. Here's where it goes next."*
>
> **Bayhaven is not planned.** Real law is the product. Bayhaven remains a design/reference fixture,
> not a public-demo or runtime fallback; if the EAD source path fails, use the sanitised EAD fixture
> and preserve the real-law demonstration.
>
> **ACA family glitch** — retained as the alternate anchor if EAD disappoints. Cite **87 FR 61979**
> (13 Oct 2022, FR doc `2022-22184`); the Federal Register API returns **zero** hits for "T.D. 9968",
> so a judge searching that string finds nothing.
>
> The click path below has been rewritten for EAD. The *structure* — one failure, one rejected patch,
> one accepted patch, counts updating — is unchanged from the original and still correct; the
> Bayhaven version is retained collapsed beneath it.

<details><summary>Earlier two-beat framing (ACA glitch → Medicaid) — retained for reference, not
deleted. Superseded only in which case leads.</summary>

> 1. **Earn belief:** the agent proposes a fix for the ACA family glitch (2022) blind, and it matches
>    what Treasury actually did (87 FR 61979).
> 2. **Then spend it:** the same agent, same method, on the Medicaid work reporting interim final
>    rule — effective 31 July 2026, states implementing by 1 January 2027 — whose coverage losses
>    have not yet materialised at scale.
> 3. **Close:** "It's an interim final rule. Comments are open. This output is a comment."

Still viable. The only change is that **EAD leads instead of the ACA glitch**, because the EAD slice
is the one whose blinded 2022-01-01 snapshot has been verified to still read "180 days".

</details>

> **Model discipline.** Typed local calls run ~21s. Treat the LLM as **one live beat**, not a
> 20-iteration live loop: run the agent live once, and have the candidate applicant plus both patch
> drafts cached one key away. Warm the model (`ollama run qwen3.6 ""`) before recording *and* before
> judging — `ollama ps` was empty at 00:40, so a cold first call will stall the demo. If you fall
> back to cache mid-demo, say so out loud.

One story: **a real federal rule was impossible to satisfy for people who had done everything right,
an agent discovered it without being told and without being allowed to see the fix, and the repair it
proposed matches the published remedy on some graded dimensions and misses on others** — a partial
match the engine scores on screen, not a hit.

**Two people, one voice.** P1 drives and narrates simultaneously — rehearse the hands, not just the
words. P2 does **not** co-present: two narrators on a four-minute demo reads as an unrehearsed team.
P2 resets the graph to opening state between judging groups, watches the clock, and takes Q&A on
roadmap and Jac internals *after* P1 stops talking at 4:00. Judging runs in parallel groups, so the
reset between groups is real work and it is what the second pair of hands is for.

Rules note: at least one team member must be present for live judging. Both are checked in, so both
should be at the table — including the 8:45 second round.

---

## Rehearsed click path — EAD, real law

1. Open the policy graph. On screen: **"8 CFR 274a.13 · snapshot 2022-01-01 · amendment
   cross-references stripped at ingest."** Say the blinding out loud here, not later — it frames
   everything that follows.
2. **Run baseline** — control cases resolve, counts appear. A timely filer with a pending renewal,
   an untimely filer, an ineligible applicant.
3. **Run the agent.** One live beat. Narrate while it works: *"It's writing applicants nobody wrote
   in advance and running them through the rule as it stood in January 2022."*
4. A **continuity violation** appears: someone filed on time, is still eligible, and loses work
   authorisation anyway while the renewal sits pending.
5. Open the trace: the automatic extension is bounded, agency processing outruns it, and nothing in
   the rule bridges the gap. Point at the verbatim source text beside it.
6. **Minimise** — the fact set shrinks to the smallest case that still breaks.
7. **Draft patch** → the broad version ("extend everyone") → **Verify** → **rejected, in red**,
   naming the control case that now wrongly passes.
8. Narrow patch → **Verify** → accepted. Counts update deterministically.
9. **Freeze and hash the proposal. Show the hash.** Only now unlock the Grader.
10. **Reveal the answer key** — the 2022 Federal Register amendment (**87 FR 26614**). *"It could not
    see this. It found the same failure and reached the same number, by a different instrument."*
    This is the beat the whole demo exists for; pause on it — and read the **matched** and **missed**
    columns as they render (`PARTIAL MATCH on 2 of 4` in cached mode) instead of summarising the
    screen as a hit.
11. *(Beat 2, only if it shipped)* Same machinery, Medicaid IFC, labelled **`UNVERIFIED — candidate
    finding`**. Say plainly that there is no answer key for this one.
12. Reset with `R`.

<details><summary>Earlier Bayhaven click path — retained for reference, not deleted.</summary>

1. Open the Bayhaven policy graph. Seven clauses. "Fictional policy · synthetic applicants" on screen.
2. **Run baseline** — control cases resolve, counts appear.
3. **Run red-team.** Let it generate live. Narrate while it works: *"It's writing applicants nobody
   wrote in advance and running them through the policy."*
4. A violation of **I2 — satisfiability** appears.
5. Open the trace: the applicant needs an inspection report to satisfy Clause 1, and the inspection
   takes longer than Clause 5's deadline allows.
6. **Minimise** — the fact set shrinks to the smallest case that still breaks.
7. **Draft patch** → the broad version → **Verify** → **rejected, in red**, naming the fraud case
   that would slip through.
8. Narrow patch → **Verify** → accepted. Counts update. The split-couple case now correctly *fails*.
9. Reset with `R`.

</details>

**Never watch a spinner.** Every model-dependent step has a cached fallback one key away.

---

## 90-second video script

> **STALE — do not record this take.** The script below narrates the retired **Bayhaven** fictional
> disaster-relief fixture: a fictional policy, a thirty-day deadline against a forty-five-day
> inspection, and invariant `I2`. **None of that is what the app now runs.** The shipped build is
> real law — `8 CFR 274a.13` pinned at 2022-01-01, five clauses `C1`–`C5`, seven **synthetic
> applicant controls**, and one **real historical regulatory episode** (87 FR 26614) graded as a
> partial remedy match. Re-record against the *Rehearsed click path — EAD, real law* above. Video
> work is deliberately deferred until after integration; the table is kept only so the timing
> skeleton is not lost.

<details><summary>Retired Bayhaven 90-second script — timing reference only, not a recordable take.</summary>

| Time | Line | Screen |
|---:|---|---|
| 0:00–0:08 | "Software gets unit tests. The rules that decide who receives emergency aid don't. This is Trapdoor." | Title |
| 0:08–0:18 | "It compiles a fictional disaster-relief policy into an executable Jac graph — clauses, evidence, and applicants are all nodes." | Clause ladder |
| 0:18–0:30 | "Then an agent writes applicants we never wrote, and runs them through the policy looking for a rule that contradicts itself." | Agent log streaming |
| 0:30–0:46 | "It finds one. Clause 1 demands a county inspection to prove your home is uninhabitable. Clause 5 gives you thirty days to file. The inspection takes forty-five. For anyone with partial damage, this policy is impossible to satisfy." | Trace, deadlock highlighted |
| 0:46–0:58 | "Not a counterexample — a proof. An entire class of legitimate survivors can never be approved." | Invariant I2 failing |
| 0:58–1:12 | "It drafts a repair. The broad one is rejected — deterministic walkers show it would let a fraud case through. The LLM proposes; Jac proves." | Rejected patch in red |
| 1:12–1:24 | "The narrow one tolls the deadline while an inspection is pending. Every legitimate case passes. Every fraud case still fails." | Counts updating |
| 1:24–1:30 | "Trapdoor proves how rules break before people do." | Logo |

</details>

---

## Four-minute live pitch — rubric-structured, real law

> **Rewritten 26 July against the official rubric** (`RUBRIC.md`). Two changes from the previous
> version: it runs on **EAD real law**, which is the locked scope, and it contains a **dedicated code
> beat**, because Use of Jac is 40% of the score and the rubric says *"point to it in your demo,
> don't just say it."* The Bayhaven version below is retained as the ingestion-failure fallback.

The rubric asks for three things in your four minutes, in this order: **(1) say who it's for and what
breaks for them today, (2) run the core workflow live, (3) show where Jac runs.** This script is
those three, in that order, with the evidence beat last.

**0:00–0:35 — Who it's for, and what breaks today.** *(Criterion 02 — name a person, not a market)*

> "This is a regulation writer at USCIS. Her job today is deciding whether a 180-day automatic
> extension is long enough to cover a work-permit renewal. She ships it. Eighteen months later she
> finds out it wasn't — from complaints, from people who filed on time, did everything right, and
> lost the legal right to work while the agency sat on their paperwork.
>
> She had no way to test that rule before it governed anyone. Software gets unit tests. The rules
> that decide whether you can legally hold a job don't."

**0:35–2:30 — Run the core workflow. Live.** *(Criterion 04 — show, don't describe)*

State the blinding **out loud, here, before anything runs**: "8 CFR 274a.13, snapshot January 2022,
every amendment cross-reference stripped at ingest. It cannot see the future."

Run the agent live. Narrate while it works: *"It's writing applicants nobody wrote in advance and
running them through the rule as it stood in January 2022."* Land the continuity violation — someone
filed on time, remains eligible, and loses work authorisation anyway while the renewal sits pending.
Then: minimise → broad patch **rejected in red**, naming what slips through → narrow patch accepted →
counts update deterministically.

**Attempt live every time.** Cache is the fallback, not the plan — and if you fall back, say so.

**2:30–3:15 — Show where Jac runs.** *(Criterion 01 — 40% of the score. Do not skip. Do not narrate this from the app.)*

Open `main.jac` on screen. Two things, nothing else:

1. **A walker traversing the graph** — `visit`, the edge filter, the ordered trace being built.
   > "This is the evaluator. It walks the clause graph and leaves an auditable trace. There's no
   > database and no ORM in this project — the graph *is* the policy, and the walker *is* the
   > business logic."
2. **The `by llm(tools=[...])` signature.**
   > "And there is no hand-written prompt anywhere in this file. The type signature is the
   > specification. The model proposes applicants and drafts repairs — it never decides eligibility
   > and never approves its own patch. Deterministic walkers do both."

**3:15–3:45 — Real evidence.** *(Criterion 04's 5-descriptor is "demoed with real evidence")*

Put the published Federal Register amendment on screen **beside** the agent's proposal. Say almost
nothing and let them read the matched and missed columns.

> "It proposed this against the rule as it stood in January 2022, without being allowed to see what
> came next. The agency published that. The grader scores it a partial match — two of four
> dimensions: the parameter and the eligibility mechanism agree, the drafting instrument and the
> temporal scope do not."

**Do not say "the same fix."** DHS added a temporary `(d)(5)` with a filing window closing
2023-10-26 and revived already-lapsed authorizations; Trapdoor rewrites `(d)(3)` permanently. Let the
`MATCHED` / `MISSED` columns make the claim — they are on screen precisely so nobody has to overstate
it.

**3:45–4:00 — Close, then stop talking.**

> "One rule, one repair, checked against what actually happened. Trapdoor: unit tests for rules that
> govern people."

**Do not add a roadmap sentence.** *"You're scored on what you show, not what you promise."* Every
extension — other titles, other sectors — is a **Q&A answer**, not a pitch beat. **There is no hit
rate to quote.** One episode, no denominator: if a judge asks how often it is right, the honest
answer is that this build establishes one graded retrodiction, not a rate.

<details><summary>Previous three-minute Bayhaven pitch — retained as the ingestion-failure fallback</summary>

Build three minutes. Hold the fourth for questions — the format is published as four minutes but the
rubric text says three, so this covers both.

**0:00–0:25 — Hook.** "After the Bayhaven fire, Marcus's house is standing but uninhabitable — smoke
damage, cracked foundation. To get relief he needs a county inspector to certify that. The inspection
queue is forty-five days. The application deadline is thirty. There is no sequence of events where
Marcus gets help. Nobody wrote that rule to exclude him — it's what happens when two reasonable
clauses meet. Software gets unit tests. Rules that govern people should too."

**0:25–0:45 — Product.** "Trapdoor compiles a policy into an executable graph, generates adversarial
applicants, finds the smallest case the rules wrongly reject, and regression-tests a repair." Show
the ladder. State clearly that the policy and people are synthetic.

**0:45–1:30 — The find.** Run the red-team live. "Every clause, evidence type, and applicant is a Jac
node. Walkers carry each applicant through the requirements and leave an auditable trace. The agent
has tools — it can evaluate a case, read the trace, and check invariants — so it plans its next probe
from what it just learned." Land the deadlock. "This isn't 'we found someone unlucky.' It's a proof
that a class of people can never be approved."

**1:30–2:15 — Repair and proof.** "It proposes a fix. But it can't approve its own work." Show the
broad patch **rejected** with the fraud case named. Then the narrow patch: toll the deadline while an
inspection is pending, capped at ninety days, requiring a verifiable pending-inspection record.
"Marcus passes. The duplicate-household case still fails. The fabricated address still fails."

**2:15–2:40 — Why Jac.** "Not an LLM wrapper. Policy, evidence, attempts, and outcomes live in a
persistent graph. Walkers are executable audits. `by llm()` with tools gives the agent a real
planning loop over that graph. The frontend is Jac too — the whole stack is one language. The LLM
proposes. Jac proves."

**2:40–3:00 — Close.** "Today it's one fictional grant. The same primitive tests admissions rules,
insurance protocols, or internal company policy before the edge cases become real people. Trapdoor:
unit tests for rules that govern people."

</details>

---

## Second round (8:45 PM)

If you're called back, do **not** repeat the pitch. They've seen it. Open with:

> "Last time I showed you one bug. Let me show you the second one it found — and this one fails in
> both directions at once."

Then Bug B: the household paradox under-pays roommates *and* over-pays a split couple through the
same undefined word, and the fraud case is the bug inverted. Ninety seconds. Then invite them to
break it.

---

## Judge Q&A

**Why is this agentic?** It observes graph state, chooses a boundary to probe, calls walker-backed
tools, reads the trace, and changes strategy based on what failed. The attempt chain is on screen —
you can watch it change approach.

**Did you plant the bug?** No. The bug is a property of the pinned rule text, not of the fixtures:
the seven controls are **synthetic applicants constructed from the regulation**, and the failure is
derived by walking `C1`–`C5` and minimising. Say it that way. **Do not claim the applicants are
regenerated differently on every run** — the control pack is fixed and seeded so the demo is
reproducible, and in `TRAPDOOR_DRAFT_MODE=cached` no model call is made at all. The honest line:
*"the cases are fixed so you can re-run them; the defect is in the rule, and the minimiser proves
which seven facts are load-bearing."*

**Does AI decide eligibility?** No. The model generates test cases and drafts text. Explicit
conditions and deterministic walkers produce every verdict.

**Why not a spreadsheet?** A spreadsheet can't tell you that two clauses are jointly unsatisfiable.
That's a reachability question over relationships, which is what walkers do.

**Is this legal advice?** No. The **regulation is real** (`8 CFR 274a.13`, pinned at 2022-01-01); the
**seven applicant controls are synthetic** and are not real people or real filings; and the whole
thing is a pre-deployment testing instrument, not an eligibility authority.

**How do you stop the repair from enabling fraud?** The patch is staged, not applied. It activates
only if every previously-eligible case still passes and every fraud control still fails. You saw one
get rejected.

**What's next?** Versioning, policy-author approval workflows, larger invariant suites, domain
validation. Not autonomous deployment.

---

## Failure choreography

| Breaks | Do |
|---|---|
| LLM stalls | Press the cached-result key. "I saved a run so I can show you the whole proof." |
| Patch call fails | Load the preloaded candidate |
| Regression fails | Show the saved before/after counts, explain the deterministic tests |
| UI dies | Play the 90-second video, answer architecture questions from the static diagram |

**Never narrate debugging.** One sentence of recovery, then keep moving. Judges forgive a failure
handled calmly and remember a failure handled badly.

---

## Quality gate

- [ ] Failing clause identifiable in five seconds from twelve feet
- [ ] The word "impossible" is said out loud
- [ ] The rejected patch appears in red before the accepted one
- [ ] A case *stops* passing after the patch
- [ ] Real-regulation provenance visible throughout: citation, `snapshot 2022-01-01`, `body_sha256`,
      and the synthetic-control disclosure. **Not** "fictional policy" — the regulation is real
- [ ] The answer key reads as a **partial match (2 of 4 cached / 1 of 4 live)**, never as the same fix
- [ ] No hit rate, accuracy figure, or success rate is spoken or on screen
- [ ] Three-minute and four-minute versions both end clean, unrushed
- [ ] Reset works from any state, including mid-failure
