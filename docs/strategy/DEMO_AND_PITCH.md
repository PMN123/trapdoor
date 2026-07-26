# Demo and Pitch

> **SUPERSEDED LEAD — the binding scope is `AGENT_PLAYBOOK.md` → "Binding build-day scope."**
>
> The demo is **one** case: the **EAD retrodiction**, `8 CFR 274a.13` at `T = 2022-01-01`, blind,
> with the 2022 amendment revealed only after the proposal is frozen and hashed. The two-beat
> "earn belief then spend it" structure below is **cut** — the playbook explicitly rules out a
> novel-current-rule prediction.
>
> - **ACA family glitch** — not the lead. If ever cited, use **87 FR 61979** (13 Oct 2022, FR doc
>   `2022-22184`). The Federal Register API returns **zero** results for "T.D. 9968", so a judge
>   searching that string finds nothing. Cite the FR number.
> - **Medicaid IFC** — roadmap and Q&A only, not a demo beat. FR `2026-11094`, effective and comments
>   closing **31 July 2026**, states implement by **1 January 2027**, docket CMS-2026-2047.
>
> The *structure* below — one failure, one rejected patch, one accepted patch, counts updating — is
> unchanged and still correct. Swap Bayhaven content for the EAD slice, keep the beats.

> **Model discipline.** Typed local calls run ~21s. Treat the LLM as **one live beat**, not a
> 20-iteration live loop: run the agent live once, and have the candidate applicant plus both patch
> drafts cached one key away. Warm the model (`ollama run qwen3.6 ""`) before recording *and* before
> judging — `ollama ps` was empty at 00:40, so a cold first call will stall the demo. If you fall
> back to cache mid-demo, say so out loud.

One story: **a relief policy is mathematically impossible to satisfy for the people it was written
for, an agent discovers this without being told, and a narrow repair fixes it without opening a
fraud door.**

Solo presenter. You drive and narrate simultaneously — rehearse the hands, not just the words.

---

## Rehearsed click path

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

**Never watch a spinner.** Every model-dependent step has a cached fallback one key away.

---

## 90-second video script

Record this first. It is your safety asset — if the app dies at 7:30, this is what you show.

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

---

## Three-minute live pitch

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

**Did you plant the bug?** No — and here's the test: reset and run it again. The generated applicants
differ each time. It's searching an unbounded space, not replaying a script. *(Only say this if
you've verified it. If you haven't, say "the cases are generated at runtime; the bug is a property of
the policy, not the fixtures.")*

**Does AI decide eligibility?** No. The model generates test cases and drafts text. Explicit
conditions and deterministic walkers produce every verdict.

**Why not a spreadsheet?** A spreadsheet can't tell you that two clauses are jointly unsatisfiable.
That's a reachability question over relationships, which is what walkers do.

**Is this legal advice?** No. Fictional policy, synthetic applicants, a pre-deployment testing
instrument.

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
- [ ] "Fictional policy · synthetic applicants" visible throughout
- [ ] Three-minute and four-minute versions both end clean, unrushed
- [ ] Reset works from any state, including mid-failure
