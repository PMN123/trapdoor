# Decision Log

Every material decision, why it was made, and what evidence forced it. Newest first.

---

## 2026-07-26 — Build day

### D28. Replace the four-panel wall with four task tabs

**Trigger.** During the proof-chain polish pass, the user explicitly removed the single-screen
constraint, rejected the four simultaneous boxes and top snapshot metadata, and supplied the SBB
design system plus Impeccable as usability and anti-slop references.

**Decision.** Use four content tabs inside one workspace: Policy graph, Controls, Probe, and
Evidence. The graph is selected by default; stage transitions open the view needed to understand the
returned result. Keep the six-link provenance chain and compact four-result ribbon above the
workspace, but move the complete source record into a closed disclosure inside the graph. Normal
vertical page scroll is allowed. The previous zero-page-scroll and four-visible-panels requirements
are superseded.

**Design system.** Use a reduced Swiss product language compatible with the requested YC reference:
white field, black and charcoal type, one orange action accent, square/low-radius flat surfaces,
strong dividers, and `"Helvetica Neue", Helvetica, Arial, sans-serif` with a compact type scale. No
gradient, glass, glow, shadow, decorative motion, nested cards, status-chip soup, or copied YC/SBB
asset is permitted. Tabs have short plain labels, one active state, native buttons, visible focus,
and linked tab/panel ARIA.

**Comprehension and honesty locks.** A plain reader must be able to tell whether the probe is not run,
currently awaiting an origin, model-backed, or deterministic. Only a returned `agent_status ==
"MODEL"` may read as a model-backed probe; cached mode says exactly that no model was called and
shows zero recorded tool calls. Configured model remains configuration only. All seven controls,
the selected walker trace, the complete historical title/summary, four-dimension grade, source
provenance, and sealed receipt remain available from existing data.

**Contract impact.** None. This is a client layout, copy, and styling decision only.

---

### D27. Make the historical proof chain the first-read interface

**Trigger.** After the mounted P2 client passed its functional gates, the user judged the interface
too cluttered and confusing for a demo and requested a frontend-only polish pass from exact SHA
`3f98c133535c4d2fa660b41e1eba302deebf7390`.

**Decision.** Preserve the graph, seven synthetic controls, nine-stage state machine, endpoint
contract, and single-screen constraint, but reorganise the first read around the actual historical
claim: one real regulatory failure under the 180-day rule, a broad repair rejected by four
controls, a narrow repair accepted with none, an append-only seal, and DHS's later 540-day response
as a four-dimension answer key. Add one prominent provenance chain from the configured backend
through probe/draft origin, Jac walker, regression, freeze, and historical grade. The configured
backend is never evidence that a model ran.

**Honesty and usability locks.** Cached mode must say that no model was called; the deterministic
demo draft was used. The revealed answer-key title and summary must expose the real-world human
impact. The probe's returned walker trace becomes the selected graph trace. A compact outcome
ribbon remains visible while detailed evidence changes by stage. No invented model activity,
people, hit rates, exact-fix claim, dependency, endpoint, or contract field is added. The graph
remains the dominant panel, all seven synthetic cases stay keyboard-selectable, rendered text stays
at least 14px, and the target viewports retain zero page scroll.

**Design direction.** Redesign-Preserve, variance 4, motion 2, density 7: one cool-neutral dark
theme, one cyan interaction accent, semantic red/green/amber only, 12px panel and 6px control
radii, native CSS, and no new dependency.

---

### D26. Separate shipped evidence from the research case library

**Trigger.** At the 15:26 P1 handoff the user reiterated that the immediate goal is a project they
can see and play with, while still wanting ingestion across many laws and cases with real impact if
time permits.

**Decision.** Finish and browser-gate the one deep, source-backed EAD flow before starting another
legal domain. Describe the shipped evidence precisely:

- one real historical regulatory episode — `8 CFR 274a.13(d)` as of `2022-01-01`, compared with
  `87 FR 26614`;
- seven synthetic applicant controls that exercise the deterministic evaluator and regression;
- a partial remedy match — one of four dimensions on the current live 240-day draft and two of four
  on the cached 540-day demo path; and
- six additional source-researched cases in `docs/product/CASE_LIBRARY.md` that are candidates for
  later implementation, not laws the current engine has executed.

The existing ingester does not make this a multi-law system. It is a source-specific sanitizer for
one eCFR section, and the runtime graph is currently seeded from a separately hand-extracted,
government-source-checked artifact. It does not batch titles, extract executable clauses, generate
controls, seed the graph, or ingest answer keys.

**Gate.** No bulk-law or second-domain implementation begins until P2 has replaced the Phase 3
client stubs, all seven controls are selectable, the cached end-to-end path passes in a real
browser, and the combined branch is committed. If time remains after that gate, choose one second
curated case and build it end to end; do not turn a folder of downloaded regulations into a claim
that Trapdoor analysed them.

**Presentation consequence.** Existing fictional-policy and exact-match language in the older
pitch, judge-Q&A and Devpost drafts is stale. P2 owns those presentation files and must replace it
with the precise claim above before submission.

---

### D25. Ship the existing real case before adding a second domain

**Trigger.** After the mounted integration landed, the user said the team was behind, wanted real
cases working in the website, disliked the current UI, and asked for two independent prompts for P1
and P2. The user also asked whether P2 should create a temporary mount and whether the client should
force the slow live model path.

**Decision.** Do not add Medicaid, SNAP, or another policy domain now. The engine already evaluates
seven server-backed scenarios against the source-cited 2022 EAD regulation. The fastest credible
feature is to expose those existing cases honestly: make each case selectable, show its facts and
walker trace, complete the live Phase 3 RPC sequence, and render the existing Jac graph semantics
as the primary visual.

**Parallel split.** P1 adds an opt-in, explicitly disclosed deterministic demo mode that selects the
cached draft without waiting for an LLM call; the default live-model behavior remains unchanged.
P2 works only in client Jac and CSS, consumes both MODEL and FALLBACK_CACHED results, and completes
the interactive case/graph UI against the existing contract. No endpoint or wire-shape change is
needed, so the branches can proceed independently.

**Verification choices.** P2 uses the real mount in `app.jac`; no temporary mount or preview entry
is permitted. Production and `--dev` must both build after the P2-owned server-type import fix.
The deterministic fallback path is the first browser gate. A live local-model run is optional after
the reliable nine-stage path passes and must use the exact tag installed on that machine.

**Corrected handoff.** D23's `c124f7f` was only a temporary safe base. It is superseded by mounted
integration SHA `2f13bfe33188c5e03f7db4904738dcb6ce38b189`; the mount commit itself is `f9e6d8d`.

---

### D24. JacHammer is a bounded deployment mirror

**Trigger.** The user confirmed sponsor Pro access for JacHammer and asked to include it in the
hosting plan. The earlier track notes left the platform path unresolved because the rubric and
track-page wording conflict.

**Decision.** After the mounted integration, tests, real-browser flow, and visual gate pass, deploy
the exact tested pushed SHA through `jachammer.ai`. This is a deployment mirror, not a feature:
add no endpoint, dependency, platform adapter, or contract change. Redeem the sponsor code only in
the user's account and keep it out of Git and logs.

**Kill rule.** Cap the attempt at 20 minutes and one redeploy. The hosted run must preserve visible
model/fallback disclosure, the full nine-stage path, and three dirty-state resets. If it does not,
record the demo locally with `jac start app.jac` and do not claim tool usage.

Full gate: `docs/strategy/JACHAMMER_DEPLOYMENT_PLAN.md`. Build receipt: R012 in
`docs/BUILD_LOG_2026-07-26.md`.

---

### D23. Prefer a working demo over internal completeness

**Trigger.** With P2's pre-integration CSS complete and P1's mounted integration still in progress,
the user asked to unblock the teammate and prioritise a working hackathon demo over internal
accuracy or completeness.

**Decision.** Use the latest pushed ancestry-safe baseline to start independent P2-owned work while
P1 finishes the mounted integration. Cut or simplify internals when that produces a more reliable
end-to-end demo in the remaining hours. Do not relax truthful labels, source provenance, visible
fallback disclosure, or the rule that Jac—not the LLM or the cinematic layer—determines the
displayed result.

**Handoff boundary.** `c124f7f255560196b2e1e942303e553d63888865` is the safe base SHA and already
contains `9f487e0`. It is not the final mounted-integration SHA; P1's newer `main.jac`,
`engine/answer_key.jac`, and `jac.toml` changes remain uncommitted. P2 may branch from the safe base
and cherry-pick `34a1fd7` and `b613730`, but live-browser acceptance still waits for the next
committed mounted integration SHA.

---

### D22. Koyal is a gated cinematic regression, not a proof engine

**Trigger.** Organizers announced a Koyal creative-use subtrack with three free Pro minutes and
asked for integrations or workflows beyond a pretty video. The user asked whether Koyal could be
integrated into Trapdoor and requested a plan.

**Decision.** Plan a three-branch cinematic regression: the same fictional composite and facts
under the baseline rule, the broad repair Jac rejects after `C-003` escapes, and the narrow repair
Jac accepts with only `C-001` changed. Koyal supplies the cinematic scenes; Trapdoor overlays every
case id, date, clause, verdict, patch status, hash, and historical grade from the live server.
Persistent copy says that Koyal visualizes and Jac verifies.

**Integration boundary.** No supported public Koyal API or SDK was found in official materials, so
the hackathon path is a manual script/shot-list handoff plus a downloaded local export. Do not call
undocumented web-app endpoints, store Koyal credentials, add a server endpoint, or change the
frozen contract. A supported API is a future upgrade unless Koyal confirms one directly.

**Gate.** Prepare the prompt pack now, but start no implementation or credit spend until R009's
mounted Phase 3, reset-race, browser, and visual gates pass. If that has not happened by 15:30,
cancel the in-app hook and use any pre-rendered excerpt only in the submission/sponsor presentation.
The hard feature freeze remains 16:30.

Full plan: `docs/strategy/KOYAL_INTEGRATION_PLAN.md`. Build receipt: R010 in
`docs/BUILD_LOG_2026-07-26.md`.

---

### D21. Phase 3 and the first client pass remain blocked at the integrity gate

**Trigger.** P1 and P2 each reported their assigned work complete and asked for independent
acceptance review and their next prompts.

**Decision.** Do not advance either owner to Phase 4 or a stretch feature. P1's deterministic
engine flow is strong and repeatable, but the answer key carries the wrong filing-window year,
dynamic 240-day grading contradicts static prose, and the freeze omits a field later used to grade
the reveal. P2's ingester and four-panel shell pass, but its Phase 3 client path is still a set of
shadow types, placeholders, a hard-coded 540-day proposal, and a browser-side substitute for the
server freeze. The merged server passes 39 tests, while the web client has no exported `app` and
cannot build or mount.

**Sequence.** P1 first corrects legal ground truth, grading prose, seal coverage, and durable draft
provenance, then creates the P1-owned mounted integration base. P2 starts only from that exact
integration SHA and replaces every placeholder with the live Phase 3 contract. Neither owner edits
the other's files. Phase 4 remains closed until the integrated build, real browser flow, visual
preflight, and reset-race test all pass.

Full evidence and the two handoff prompts: R009 in `docs/BUILD_LOG_2026-07-26.md`.

---

### D20. TasteSkill is an adapted UI audit, not a dashboard generator

**Trigger.** The user asked to use TasteSkill so the shipped frontend does not look generically
AI-generated and to integrate that discipline into the existing plan.

**Decision.** Vendor the reviewed `design-taste-frontend` v2 skill at exact upstream commit
`e988add20dab0fa97d7a76781c48961c8184288e` for both Codex and Claude. Apply it through
`docs/strategy/UI_TASTE_BRIEF.md` as an audit and hard preflight. The design read is a
single-screen, trust-first regulatory evidence instrument for agency staff and judges. The fixed
dials are variance 4, motion 2, and density 7.

**Scope adaptation.** TasteSkill itself excludes dashboards and data tables. Trapdoor therefore
keeps its real four-panel workbench, semantic table/log, Jac client, native CSS, frozen contract,
and P1/P2 ownership boundary. Its landing-page hero, required imagery, React/Next/npm defaults, and
advanced motion rules do not apply. No dependency, endpoint, route, field, feature, or legal claim
changes for this decision.

**Gate.** Before screenshots or video, P2 must pass the project-specific checks for projector
readability, visible focus, one theme/action-accent/radius system, structural status cues, honest
locked/fallback states, contract parity, three target resolutions, and the five-second first-failure
test. This bounded gate survives the plan's "cut polish and animation first" fallback.

Full handoff: `docs/strategy/UI_TASTE_BRIEF.md`. Build receipt: R007 in
`docs/BUILD_LOG_2026-07-26.md`.

---

### D19. Firecrawl is a gated post-freeze answer-key witness, not a new ingester

**Trigger.** Organizers announced a late Best Use of Firecrawl subtrack, judged on centrality,
technical difficulty, and creativity. The prizes are Firecrawl credits. The core Trapdoor engine
and UI remain the higher-priority path under the official JacHacks rubric.

**Decision.** Consider Firecrawl only behind the **2:45 PM stretch gate**. If Phase 3's
broad-reject/narrow-accept/freeze/hash path, the core test suite, and the first plain UI flow are all
green, Firecrawl may consume the one stretch slot. It replaces the Medicaid stretch beat; the team
does not attempt both. Until that gate, nobody edits code for this subtrack.

**Permitted architecture.** Firecrawl acts as the post-freeze answer-key witness. A Jac-controlled
reveal may scrape the allowlisted `87 FR 26614` page only after the proposal SHA-256 exists. Jac then
validates and hashes the evidence, persists its receipt, and compares it with the frozen proposal.
Firecrawl never enters the blind agent's tool grant and never replaces the pre-T eCFR ingestion path.

**Why this qualifies if it ships.** The web is locked until the proposed repair is committed, so
Firecrawl is part of a temporal evidence boundary rather than a decorative fetch. The reveal must
require a Firecrawl-produced evidence artifact; otherwise the award is not selected.

**Kill conditions.** Skip the subtrack if it takes more than 45 minutes, requires a new SDK or
blind-boundary change, fails two of three latency checks, regresses deterministic tests, or weakens
the four-minute demo. A disclosed Firecrawl-produced cached receipt is allowed as fallback. No key
or secret is ever committed.

Full discussion, evidence, and the prepared gated prompt: `docs/BUILD_LOG_2026-07-26.md` R004.

---

## 2026-07-25 — Session 6 (late evening)

### D18. Session windows anchored on submission: 8:15 / 1:15 / 6:15 — user's tiling adopted

**User's reasoning, which is correct.** Anchor backwards from the **7:15 PM hard submission
deadline** — the single moment where being blocked is unrecoverable. Everything else has a workaround.
Working back in 5-hour blocks gives **W1 08:15–13:15, W2 13:15–18:15, W3 18:15–23:15.**

**Why it beats D17's 6:30/11:30/4:30:**

- W3 opens **fresh** at 6:15 PM, immediately before the 6:45 internal deadline and 7:15 hard stop, and
  carries through judging, the second round, and closing. Under D17, W3 was already 2¼ hours depleted
  by submission time.
- Seams land on natural pauses: **1:15 PM** is inside lunch (1:00–2:15); **6:15 PM** is the boundary
  between building and submitting.

**The enabling mechanic.** The 5-hour window starts on the **first message**, not on waking. Preflight
is shell commands and reading output and needs no Claude, so: run preflight self-serve from 6:30,
send zero messages, start the clock deliberately at 8:15. This captures the early-morning buffer *and*
the submission-anchored alignment.

**Two residual risks, both documented in `PREFLIGHT.md`:**

1. **Preflight slipping to the venue.** An 8:15 start would put preflight against check-in, breakfast,
   the 10:00 keynote, and the 10:30 briefing (where the real rubric drops). Under two usable hours in
   a noisy room. Fallback if preflight can't happen before arrival: revert to the D17 6:30 tiling.
2. **W2 depletion at the 5:50 checkpoint.** Video recording (5:20–5:45) and the partial submission sit
   four hours into W2. Mitigation: front-load W2, finish the engine early, treat its final hour as
   low-Claude solo work.

**Process note.** Two consecutive corrections on the same question (D17, D18), both from the user.
The generalisable lesson: identify the unrecoverable failure point first and anchor the schedule to
it, rather than optimising local seam placement.

---

## 2026-07-25 — Session 5 (late evening)

### D17. Session windows corrected to 6:30 / 11:30 / 4:30 — user was right

**Claude's original plan (5:45 start) was wrong on two counts**, both caught by the user:

1. **It wasted most of window 1.** Preflight is ~2 hours inside a 5-hour window. Ending W1 at 10:45
   discarded roughly 3 hours of capacity for no benefit.
2. **W3 expired at 8:45 PM — exactly when second-round demos begin.** The worst possible boundary:
   locked out precisely when a callback demo might need rescuing.

**Corrected plan:** W1 06:30–11:30 (preflight + first 45 min of build), W2 11:30–16:30 (heaviest
build, ending *on* feature freeze), W3 16:30–21:30 (polish, submission, judging, second round,
closing).

A window seam is a refill, not a gap, so the objective is that every window is usefully occupied and
the last one covers the end of the event. The corrected seams also land better: 4:30 is feature
freeze, the most natural pause of the day.

**Residual risk:** exhausting W1 before 11:30 leaves the user blocked at 10:45, peak need. Mitigation:
keep Claude usage light during preflight (it's mostly shell commands and reading); stop asking Claude
around 10:00 if the window is running hot; if W1 does run dry, start Codex reset #1 immediately
instead of at 11:30 and let it carry Phase 0.

**7:00 is also viable** (W2 12:00–17:00, W3 17:00–22:00 — better late coverage, 30 min less preflight
buffer). Take it only if the install goes clean in the first half hour.

**Process note.** Claude optimised for seam placement without checking total capacity utilisation or
whether the final window covered the full event. Check the end state before optimising the middle.

---

## 2026-07-25 — Session 4 (late evening)

### D15. Tier 0 added — live and prospective defects now lead the demo

**Prompt.** The user noted every case in the library predated Claude's knowledge cutoff and asked for
current ones. Correct challenge: a July 2026 project leading with a 2022 fix is leaving its best
material unused.

**Found, and it reframes the project:**

- **Medicaid work reporting requirements.** CMS **interim final rule, June 2026**, implementing H.R. 1
  for expansion populations, **effective 31 July 2026** (FR 2026-11094), with states required to
  implement **no later than 1 January 2027**. Research already finds **19–37% of people
  who are already working** will lose coverage — because the enforced requirement is *documenting*
  work through state verification infrastructure that doesn't exist yet, not working. CBO projects
  **4.8M** coverage losses attributable to work requirements. The IFR narrowed medical frailty and
  reduced self-attestation flexibility.
- **SNAP ABAWD exemption removal** (H.R. 1, in force early 2026). Blanket exemptions eliminated for
  **veterans, people experiencing homelessness, and former foster youth**; ABAWD range widened to
  18–64. The surviving exemption paths require a licensed provider's documentation, caseworker
  contact, and affirmative request — **all of which presuppose the stable address that homelessness
  removes.** The proof requirement is anti-correlated with the condition it exists to recognise.

**Decision.** New **Tier 0** in `CASE_LIBRARY.md`, and it leads. Tiers 1–2 prove the *method* works;
Tier 0 proves the *product matters*. Demo sequence: validated retrodiction first (earns belief), then
the rule taking effect 31 July 2026 that nobody has fixed yet.

**The close.** The Medicaid rule is an **interim final rule whose comment period closes 31 July 2026**
— five days after the hackathon, docket CMS-2026-2047. Trapdoor's
output is literally submittable as a public comment. That converts the tagline — *proves how rules
break before people do* — from slogan into demonstrated fact.

### D16. Local Qwen3.6 becomes the planned default backend

**Decision.** The user confirmed Qwen3.6 running locally. Plan the scan around it; treat sponsor or
paid credits as upside.

**Preferred configuration is hybrid:** bulk scan local and free; a small paid balance (~$20 of Haiku)
reserved for judge-visible calls — demo-path hypothesis, repair draft, seed-case grading.

**Watch item.** Extraction fidelity is where model quality converts directly into whether findings
are real. If Qwen struggles with structured extraction specifically, buy a small Console balance
rather than shrink the scan. Throughput must be measured in preflight before scan size is set.

---

## 2026-07-25 — Session 3 (late evening)

### D13. Correction: "usage credits" ≠ API credits

**Error.** Claude read the user's "$100 in anthropic usage credits" as **API** credits and wrote a
budget around it in `PREFLIGHT.md` and `BACKTEST.md`. The user never said API. The inference was
wrong and went unflagged.

**Verified.** Anthropic support documentation confirms paid Claude subscriptions and Claude
Console/API billing are separate products; subscription usage credits cover Claude.ai and Claude Code
overflow and **cannot** pay for application API calls.

**Consequence.** The $100 funds tomorrow's *coding agents*, not Trapdoor's runtime inference. Model
access is now an **unresolved hard blocker** with its own document, `MODEL_BUDGET.md`, and five new
preflight checks (M1–M5). Scan size becomes a dial set by whatever backend is confirmed — sponsor
credits, Gemini free tier, local Ollama, or a small paid Console balance.

**Process note.** Assumptions about the user's resources must be stated as assumptions when made.

### D14. Case library built from real, cited defects across five sectors

**Decision.** Six hand-researched cases in `product/CASE_LIBRARY.md`, spanning health, immigration,
education, disability, and food/income support. Four Tier-1 (defect + published fix), two Tier-2
(documented harm, unpatched).

**Headline case: the ACA family glitch** (26 CFR 1.36B). Affordability was measured on *self-only*
coverage while ineligibility applied to the *whole family*, locking ~5M people out of subsidies.
Fixed by T.D. 9968 on 11 October 2022. It is the best demo case in the library because the defect is
purely structural and the remedy — index the measurement to the population it governs — is exactly
what a reasoning agent would propose.

**Also extracted:** six named defect patterns seeding the `DefectPattern` library, of which
`MISMATCHED_MEASUREMENT_SCOPE` and `THRESHOLD_STALENESS` are the most mechanically detectable at
scale.

**Not claimed.** Housing, veterans benefits, and FMLA are scan targets but have no hand-verified seed
case. They must not be presented as covered.

---

## 2026-07-25 — Session 2 (evening)

### D9. Backtesting against regulatory history becomes the core thesis

**Decision.** Trapdoor's central claim is no longer "it finds defects." It is: **run the agent on
regulation as it existed at time T, have it propose a repair, then check that repair against the
amendment the agency actually published later.** Across a large sample this yields a measured hit
rate with real ground truth.

**Why.** Every prior version required a judge to take the finding on faith. This version produces a
falsifiable number backed by U.S. government publications. It also generates three tiers that
together form a complete impact story: validated retrodictions, unpatched defects with documented
harm, and novel predictions.

**Consequence.** Blinding is now load-bearing — the agent proposing the fix must not be able to see
the answer. Enforced by tool grants. See `product/BACKTEST.md` and `product/AGENTIC_DESIGN.md`.

### D10. Multi-sector, not immigration-led

**Decision.** Eight CFR titles across immigration, food assistance, housing, Medicaid, Social
Security, student aid, veterans benefits, and FMLA.

**Why.** The previous session anchored on immigration largely because the user had mentioned it —
that was a bad reason and the user caught it. Breadth is independently better: a defect *pattern*
recurring across unrelated agencies is a structural finding, and far stronger than any single bug.

### D11. Agentic depth spec written explicitly

**Decision.** Five pillars — hypothesis-driven planning, a persistent defect-pattern library with a
*measurable* effect on iterations-to-finding, walker-backed tools, role separation by tool grant, and
self-correction from Grader feedback. Each must have something on screen that proves it.

**Why.** "Depth of Agentic Behavior" is a named criterion whose text explicitly rejects API
wrapping. The prior design would likely have read as sophisticated fuzzing.

**Non-negotiable floor.** Hypothesis-before-probe and the blinding boundary. Everything else in
`AGENTIC_DESIGN.md` can be cut for time; those two cannot.

### D12. Claim discipline formalised

**Decision.** Never "I found 1,000 broken laws" or "I solved them." Always: sampled N, flagged M,
K% matched actual amendments, graded by rubric, hand-verified on 20. Failures shown out loud.

**Why.** Rule 08 makes misrepresentation grounds for disqualification, and a judge only needs to ask
"show me finding #400" once. The precise version is also more persuasive — it reads as research
rather than salesmanship.

---

## 2026-07-25 — Session 1 (afternoon)

### D1. The 40% Jac rule was missed, and it reshapes the stack

**Evidence.** Live rule 07: *"at least 40% of your code in Jac. We WILL check your GitHub repo."*
The original `research/RULES_AND_RUBRIC.md` recorded only "must use Jac meaningfully."

**Decision.** UI written in Jac via `jac-client` (`.cl.jac` → React). No TypeScript files at all.

**Bonus.** Captures the rubric line rewarding *"single-file full-stack development"* — the
highest-value criterion the original plan had left entirely unclaimed.

### D2. The agent must generate cases, not select from fixtures

**Evidence.** Rubric: *"real autonomous behavior… wrapping an API call doesn't count."* Original
design had the LLM pick from six hand-authored applicants to find a counterexample the author had
planted.

**Decision.** `by llm(tools=[...])` generates typed `Applicant` objects against an unbounded space.

### D3. Interaction bugs, not single-clause defects

**Evidence.** The original "her documents burned in the fire" case is a single-clause enumeration
gap — findable by reading the clause, and already solved in real programs via self-certification.

**Decision.** Target defects that arise from *interaction* between clauses. Superseded in substance
by D9, which sources real interaction defects instead of authoring them.

### D4. No graph-visualisation library

**Decision.** CSS/SVG clause ladder. More legible on a projector than a force-directed layout, and
removes an integration dependency on a day with no slack.

### D5. Stop optimising for Best JacHammer

**Evidence.** JacHammer is $500; Agentic AI 1st is $2,000. Deep Jac use falls out of jac-client +
walkers + `by llm(tools=)` regardless.

**Decision.** Optimise for Depth of Agentic Behavior. JacHammer follows.

### D6. Toolchain landmines documented

**Evidence, verified by attempted install.** `pip install jac` installs a **Jinja asset compressor**
— the PyPI name is squatted. `pip install jaclang` yields **0.6.1**, predating `jac start`,
`jac create`, and jac-client, and failing on Python 3.10. Correct path: the official install script,
or `pip install jaseci`. **Requires Python 3.12+.**

**Decision.** `JAC_GROUND_TRUTH.md` created as the anti-hallucination reference, pasted into every
agent session.

### D7. Stale facts corrected

Prizes $8,100 → **$8,600** (new **AI for Defense** track, $500, Initium). Day ends **9:30 PM**, not
7:15 — second-round demos at 8:45. The published rubric is **superseded at the 10:30 AM briefing**.
The build plan previously ran straight through the 11:00–12:00 Jac workshop flagged "DON'T SKIP
THIS." Organizer questions cut from five to one: whether 40% Jac is measured by GitHub Linguist.

### D8. Pre-writing submission code: declined

**Evidence.** Rule 03 restricts coding to 10:45 AM–7:15 PM with commit history checked; rule 08
makes misrepresentation grounds for disqualification.

**Decision.** The user asked for pre-written code; Claude declined and built the maximum legal
preparation instead — verified environment, ground-truth syntax reference, literal implementation
spec, and acceptance tests.

**Secondary reasoning.** For a fully agentic build the bottleneck is Jac syntax hallucination and
toolchain breakage, not typing speed. Code written tonight against an uninstalled toolchain, by
someone who cannot debug it by hand, is a liability rather than an asset.

---

## Standing decisions (not revisited)

- **Two-person team, zero hand-written code.** All implementation is agent-driven; spec precision is
  therefore the only lever. Second member joined 26 July ~10:20 (registered, checked in). P1 owns the
  engine (`main.jac`, walkers, agent loop); P2 owns the client (`*.cl.jac`, styling) plus video,
  Devpost and reset testing, driving their own agent pair against a **written walker contract**. File
  ownership is absolute, across people and agents alike — `strategy/AGENT_PLAYBOOK.md` → "Team".
  Scope did **not** grow to absorb the extra capacity; it buys depth and slack, not features.
- **Session windows.** Claude window 1 05:45–10:45 (preflight), window 2 10:45–15:45 (build),
  window 3 15:45–20:45 (polish, submission, judging). Codex reset #1 at 11:30 for the UI track;
  **reset #2 held until after 16:00** as an emergency lifeline.
- **Institutional users, not consumer.** Primary: agency rulemakers and legislative staff.
  Secondary: legal aid, ombudsmen, oversight bodies. Explicitly *not* a benefits navigator —
  CivicMesh already won Agentic AI in Spring occupying that lane.
- **Deterministic trust boundary.** No LLM output activates a clause or decides eligibility. Ever.
- **Feature freeze 16:30. Internal submit deadline 18:45.** Both hard.

---

## Open questions

| # | Question | Owner | By |
|---|---|---|---|
| 1 | Is 40% Jac measured by GitHub Linguist? Does generated/config code count? | `#ask-an-organizer` | Early Sunday |
| 2 | Does a Jac MCP server exist (`jac mcp --help`)? If so, wire into both agents. | Preflight | 10:45 |
| 3 | Does the 10:30 briefing rubric differ from the Devpost criteria? | Briefing | 10:45 |
| 4 | Verify the EAD citations (87 FR 26614, FR 2024-28584, FR 2025-19702) against primary sources | User | Before demo |

---

## 2026-07-26 — Live intake workflow

### D10. No finding exists before a user-selected source is analyzed

**Decision.** The product opens on source intake. A user either selects a live eCFR search result or
uploads a PDF, explicitly starts analysis, sees progress based on completed real chunks, and only
then reaches candidate findings. The prior prewritten scenario remains available only as a
secondary verification lab after a matching source has actually been analyzed.

### D11. Live official sources and the configured model are mandatory

**Decision.** Federal rule selection uses the public eCFR API, with the latest available official
annual CFR XML on GovInfo as a disclosed failover. Uploaded PDFs are parsed locally. Findings come
from the configured `by llm` model and an ungrounded evidence quote is withheld. No sample source,
sample finding, silent fallback result, or simulated model success may appear in the primary flow.

### D12. Frontend work proceeds as separate user-visible checkpoints

**Decision.** Implement and validate one capability at a time: intake backend, source-selection
screen, analysis screen, findings screen, then integrated visual/accessibility testing. No local
worker is used for this sequence.
