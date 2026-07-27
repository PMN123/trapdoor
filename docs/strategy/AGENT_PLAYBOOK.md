# Agent Playbook

You are writing zero lines of code. That makes **spec precision** your only lever. This file is the
spec — at 10:45 you paste Phase 1 and work starts immediately.

**Every session, first message:** paste `JAC_GROUND_TRUTH.md`. Non-negotiable. Jac's public corpus
is tiny and both Claude and Codex will invent plausible-looking syntax with total confidence.

## Binding build-day scope — decided before 10:45

**Ship one historical, source-cited EAD retrodiction:** `8 CFR 274a.13` as it existed at
**T = 2022-01-01**. The app must show one graph, one minimal counterexample, one rejected broad
repair, one accepted narrow repair, and a deterministic regression replay. The 2022 amendment is
the answer key and is available only after the proposal is frozen and hashed.

This is the build, not a fallback. **Real law only — the fictional Bayhaven policy is not the
product and is not planned for the demo.**

**Critical path (must ship):**

- The EAD retrodiction above, end to end.
- One planning agent with walker-backed tools, plus deterministic minimisation and regression.
  Do not *claim* a six-role or multi-agent pipeline unless it actually ships.

**Deferred — nothing here is deleted; each is a stretch with a time gate. Never start one if the
critical path is unfinished.**

| Idea | Gate | Cost if attempted |
|---|---|---|
| **Beat 2 — Medicaid IFC candidate finding** (FR 2026-11094, 42 CFR 435) | Start only if Phase 3 is green **by 2:45** | Cheap *only* if it reuses the **identical** node types, evaluator, and invariant checks and merely swaps the source slice. If it needs new clause semantics, it is a second product — stop. |
| Multi-title / cross-sector scan | Post-hackathon | Roadmap answer in Q&A |
| Hit rate with a denominator | Post-hackathon | Needs a sample frame you won't have |
| Pattern library + learning curve | Post-hackathon | Needs many rules to show a slope |
| Six-role agent pipeline | Post-hackathon | One agent ships; describe the rest as design |
| Bug B / household paradox | Post-hackathon | Synthetic; superseded by real law |
| Bayhaven fixture | Reference only — real law is the demo | Retain it as a deterministic design fixture; do not use it as the public demo or runtime fallback |

**Claim discipline is per-beat.** Beat 1 is a *validated retrodiction* — there is a published answer
key. Beat 2, if it ships, is a **candidate finding with no answer key**, labelled `UNVERIFIED` on
screen. Never let the credibility of beat 1 silently transfer to beat 2; say the difference out loud.

The public claim is correspondingly narrow: **"On a predeclared 2022 snapshot, Trapdoor proposed a
candidate repair before it could access the later amendment; here is the deterministic trace and the
published answer key."** No denominator, accuracy, or generalisation claim follows from one case.

---

## Team — two people, two tracks

Second member joined 26 July, ~10:20. Registered and checked in. Team size 1–4, so this is clean on
the rules.

| | Owns | Never touches |
|---|---|---|
| **P1** (you) | `main.jac`, node/edge types, every walker, the `by llm(tools=)` agent loop, minimiser, regression. **Phases 0–4.** | `*.cl.jac`, styling |
| **P2** (teammate) | `*.cl.jac`, Tailwind, the four panels. **Phase 5**, from 11:30. Then video, Devpost draft, screenshots, reset testing. | `main.jac`, walker internals |

P2 is a generalist who drives agents well, so they run **their own Claude/Codex pair** on the client
track. That roughly doubles agent throughput — which is only safe if the file boundary is absolute.

**The contract comes first.** Before 11:30, P1 writes down the walker names, arguments, and
`reports` shapes the UI will call, and hands them to P2. P2 builds against that contract and against
seeded fixtures — **not** against a running engine. If the contract changes, P1 says so out loud; a
silent rename is the one thing that costs an hour you don't have.

**Two clones, not one.** `jac run` persists the root graph in `.jac/`, so two people running in the
same working directory accumulate each other's nodes and read wrong counts. Separate clones (or
`git worktree`). `.jac/` stays gitignored.

**Git discipline.** Short-lived branches, merge to `main` often, no force-push. Every commit from
**both** people must be timestamped inside 10:45 AM–7:15 PM — organizers may inspect commit history.

**The 11:00 workshop is now free.** P2 attends while P1 builds, and brings back anything the
compiler docs got wrong. Mentors and organizers are in that room and being seen counts. This
resolves the tradeoff `BUILD_DAY_PLAN.md` agonised over as a solo build — take it.

---

## Resource plan

| Resource | Allocation |
|---|---|
| Claude window 1 (8:15 AM–1:15 PM) | Preflight tail, briefing, build start. **Phases 0–2.** Clock starts on your first message — don't message during preflight. |
| Claude window 2 (1:15–6:15 PM) | **Phases 3–6.** Freeze, video, 5:50 checkpoint. Front-load it; the last hour lands at video recording. |
| Claude window 3 (6:15–11:15 PM) | **Submission crunch**, judging, second round, closing. Opens fresh right before the 6:45 internal deadline. |
| Codex reset #1 | Spend at 11:30 on the UI track, in parallel with Claude on the engine. |
| Codex reset #2 | **Hold until after 4 PM.** Emergency only. Not a productivity boost. |
| Model backend | Local `ollama_chat/qwen3.6` is the default. Do not assume Claude API credit or a cloud model works until a three-minute preflight proves it. |

**Parallelism rule:** P1's agents own `main.jac` and the engine. P2's agents own `*.cl.jac` and
styling. **No file has two owners — across people or across agents.** Define the walker contract
(names, arguments, report shapes) before splitting, then let both tracks work against it
independently. With four agent sessions live instead of two, this rule stops being advice and starts
being the thing that keeps the repo compiling.

---

## The build phases

Each phase has an acceptance test. **Do not advance on an untested phase.** You cannot debug Jac by
hand, so a passing test is your only ground truth.

### Phase 0 — Establish the blind source boundary (10:45–11:15)

> Fetch only the eCFR title-8 snapshot for **2022-01-01** and slice `8 CFR 274a.13`. Before creating
> any `Source` node or exposing any text tool, strip `XREF`, `EFFDNOTE`, and `CITA` elements **and
> their text** from the XML. These inline provenance elements can name later amendments and would
> otherwise leak the answer into the blind zone.
>
> Keep the raw snapshot only as a local, unserved audit artifact. The blind graph contains the
> sanitised section body, its citation, snapshot date, source URL, and a record of how many elements
> were removed. No blind-zone tool may fetch eCFR freely or read the raw artifact. The Grader may
> access the Federal Register only after the draft repair has been frozen and hashed.
>
> On screen, show: **"Snapshot: 2022-01-01 · amendment cross-references stripped at ingest."**

**Acceptance:** the source panel identifies `8 CFR 274a.13`, `T = 2022-01-01`, and the removal count;
the text available to the agent contains none of the removed tags or their amendment references. If
this boundary is not working by 11:15, use the hand-checked EAD extract with the same sanitised
fixture; do not begin a broad ingestion pipeline.

### Phase 1 — EAD graph + deterministic evaluator (11:15–12:15)

> Build the EAD historical-rule graph from the sanitised 2022 source: the bounded automatic
> extension, timely filing, pending application, and processing-duration conditions. Nodes:
> `Policy`, `Clause`, `Applicant`, `Invariant`, `Outcome`, `Attempt`, and `PatchCandidate`; typed
> edges express dependency and precedence. Seed it from `root` in a `with entry` block.
>
> Write an `Evaluate` walker that carries an `Applicant` through the clauses in fixed precedence
> order and reports an `Outcome` containing: verdict (`ELIGIBLE` / `DENIED` / `NEEDS_REVIEW`), the
> ordered list of visited clause IDs, and the ID of the first failing clause with its reason.
>
> Same applicant must always produce the same verdict and the same trace order. Include controls for
> a timely pending filing that outlasts the historical extension, an untimely filing, and an
> ineligible/invalid case so a broad "extend everyone" repair has a visible failing regression.

**Acceptance:** fixed controls reproduce the expected historical outcomes, including the EAD gap,
and the trace always points to the same first failing rule. **Before adding UI**, prove the composed
path once: `by llm(tools=[...])` invokes a walker against this persisted graph and receives a typed
trace. Standalone typed-output and standalone tool-call tests do not satisfy this gate.

### Phase 2 — One planning agent + composed tool path (12:15–1:30)

> Add the EAD continuity invariant and deterministic regression checks. Declare the applicant fields
> with `sem` annotations. Expose only walker-backed tools needed to inspect the sanitised graph,
> evaluate a candidate, read its trace, and inspect prior attempts. The model cannot access raw eCFR
> XML, Federal Register, or an arbitrary network fetcher.
>
> Now the red-team. Declare `Applicant` fields with `sem` annotations so byLLM knows what each means.
> Expose walker-backed tools to the model: `evaluate_applicant(a: Applicant) -> Outcome`,
> `get_trace(outcome_id)`, `check_invariants(o: Outcome) -> list[str]`, and
> `list_prior_attempts() -> list[str]`.
>
> `def red_team(goal: str) -> Applicant by llm(tools=[evaluate_applicant, get_trace,
> check_invariants, list_prior_attempts]);`
>
> The agent generates a candidate, calls the evaluator, reads the trace, and iterates toward an
> invariant violation. Persist every attempt as an `Attempt` node linked to its `Outcome`. Cap the
> build/rehearsal loop; the live demo uses one time-boxed attempt and a clearly disclosed cached run
> if it stalls. Never let LLM output mutate a `Clause`.

**Acceptance:** one persisted, tool-using run reaches the EAD continuity counterexample and records
its hypothesis, tool calls, and ordered walker trace. If the tool loop cannot do this by 1:30, switch
to deterministic search over model-generated candidates; keep the transparent trace and do not claim
the unshipped loop.

### Phase 3 — Minimiser + patch cycle (1:30–2:45)

> Deterministic delta-debugging: given a violating `Applicant`, remove one fact at a time and re-run
> `Evaluate`. Keep the removal if the violation survives. Output the minimal fact set that still
> breaks the policy. No LLM in this loop.
>
> Then: `def propose_patch(finding: Finding) -> PatchCandidate by llm();` returning structured clause
> text plus which clause it amends. Patches stage as `PatchCandidate` nodes — **never active on
> creation.**
>
> A `Regress` walker re-runs every stored case against baseline and staged patch. A patch is accepted
> only if the target case flips to eligible, every previously-eligible case stays eligible, and every
> invalid-control case stays denied.

**Acceptance:** a deliberately overbroad extension is **rejected** because a named control now
passes; the narrow staged repair fixes the EAD counterexample while the complete control pack keeps
passing. Only then freeze and hash the proposed repair, reveal the later Federal Register amendment,
and label the comparison as one retrodiction—not a hit rate.

### Phase 4 — Deferred work (2:45 gate). Nothing here is cancelled.

Check the clock at **2:45**. If Phase 3 is green and the UI is integrating cleanly, you may start
**exactly one** item from the deferred table in the binding-scope block — in practice that means
**beat 2, the Medicaid IFC candidate finding**, and only by swapping the source slice into the
existing evaluator. Same node types, same invariants, same regression walker. The moment it wants new
clause semantics, abandon it and keep the working single-case demo.

If Phase 3 is **not** green at 2:45, start nothing. Rehearse and improve the
source → proposal → answer-key explanation instead. A second product half-built is worse than one
case explained perfectly.

Everything else — cross-title scan, automatic clause extraction, pattern-library learning curve,
additional agent roles, Bug B — stays deferred and is your roadmap answer in Q&A. Keep the docs; they
are what you point at when a judge asks "where does this go next?"

### Phase 5 — UI (**P2 owns this**, parallel from 11:30; integrate 3:30–4:30)

> Before editing, read the vendored `design-taste-frontend` skill and
> [`UI_TASTE_BRIEF.md`](UI_TASTE_BRIEF.md). Trapdoor is product UI, so apply the skill's audit,
> consistency, accessibility, and anti-slop gates; do not import its landing-page architecture,
> imagery, motion, or dependency defaults.
>
> `.cl.jac` components only. Tailwind. **No graph-visualisation library.**
>
> Four panels: (1) a vertical **clause ladder** for the EAD rules, the walker's path lights up top to
> bottom, first failing clause in red; (2) an **agent activity log** streaming attempts as they
> happen; (3) a **results matrix** — cases × verdict, before and after, with live pass/fail counts;
> (4) a **patch diff** — rejected in red above accepted in green.
>
> Readable from twelve feet. Large type, high contrast, dark background. `R` key resets to opening
> state.

**Acceptance:** a stranger looks at the screen for five seconds and can point at the failing clause;
the hard preflight in `UI_TASTE_BRIEF.md` passes before screenshots or video.

### Phase 6 — Freeze and record (4:30–5:50)

**4:30 is feature freeze.** No new features, dependencies, or copy concepts after this, regardless of
how much time appears to remain.

Record the 1:30 video first — it's your safety asset. Two clean takes minimum, check the audio.
Draft Devpost submission by **5:50** (partial-submission checkpoint).

### Phase 7 — Submit and rehearse (5:50–7:15)

**Internal submit deadline 6:45.** The 7:15 deadline is hard and organizers say late entries are not
accepted. Then rehearse the four-minute demo three times against a clock.

Before submitting, verify: repo is **public**, `.env` and keys are **not** committed, ≥40% Jac per
GitHub's language bar, README explains setup, and you have **starred** `github.com/jaseci-labs/jac`
(it's on the official checklist).

---

## Standing rules for every agent session

Paste these alongside the ground truth:

1. Verify against `JAC_GROUND_TRUTH.md` before writing Jac. If unsure, say so — do not guess syntax.
2. Never write FastAPI routes or fetch calls. `walker:pub` *is* the endpoint.
3. Never write a `.ts`, `.tsx`, or `.js` file. UI is `.cl.jac`. Repo must stay ≥40% Jac.
4. `by llm()` returns typed objects, never free text to be parsed.
5. No LLM output may mutate a `Clause` or activate a `PatchCandidate`.
6. After every change, run the acceptance test for the current phase and report the actual output.
7. Do not refactor working code. There is no tomorrow for this repo.
8. If blocked twice on the same error, stop and say so rather than trying a third approach.

---

## Failure protocols

| Failure | Response |
|---|---|
| Agent invents Jac syntax | Re-paste ground truth §7. Check against Jac GPT. Do not let it "try another approach" a third time. |
| `by llm()` won't return typed objects | Fall back to a single string field parsed by a deterministic Jac function. Ugly, works, keeps the loop real. |
| Tool-calling loop doesn't fire | Replace with an explicit deterministic search over generated fact combinations. You lose byLLM points, keep the demo. Decide by 1:30, not 4:00. |
| jac-client won't build | Serve a static page from a `walker:pub` returning pre-rendered HTML. Ugly, still Jac, still 40%. |
| Behind at 2:00 | Defer the Medicaid companion. Finish the EAD regression and source/answer-key view. |
| Behind at 3:00 | Cut the minimiser. Show the raw counterexample instead. |
| Behind at 4:00 | Stop all model integration. Lock the happy path. Fix only crashes and wrong outcomes. |
| Everything is broken at 5:00 | Record the video of whatever *does* work, submit that, and demo honestly. A working slice beats a broken whole. |

---

## The one thing to protect

If you have to choose, protect this sequence over everything else:

**Pinned, sanitised 2022 source loads → agent proposes a case through walker tools → a violation
appears → the minimiser reduces it → a broad patch is rejected in red → a narrow patch passes → the
proposal is hashed → the later amendment is revealed → counts update.**

That sequence *is* the product. Graph aesthetics, the second bug, animations, and the reset key are
all negotiable. That is not.
