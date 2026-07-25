# Trapdoor Build-Day Plan

**Operating window:** 10:45 AM–7:15 PM.  
**Hard rule:** a stable, recordable vertical slice beats an ambitious half-product.

Use the live [SF guide and rules](https://jachacks.org/sf-guide/#rules) and [Devpost page](https://jachacks-sf.devpost.com/) as the final authority for timing, eligibility, submission fields, and video requirements.

## Definition of done

By feature freeze, one uninterrupted path must:

1. load the fictional Bayhaven policy;
2. display its Jac graph;
3. evaluate six synthetic applicants;
4. show Elena denied at Clause 3;
5. run or replay the agentic counterexample search;
6. show the narrow repair;
7. deterministically rerun all cases;
8. show Elena pass while duplicate/fraud cases still fail;
9. reset to the opening state.

## Exact schedule

| Time | Objective | Exit condition |
|---|---|---|
| 10:45–11:00 | Lock thesis and scope | Everyone can repeat: “The LLM proposes; Jac proves.” Must/cut lists accepted. |
| 11:00–11:20 | Define demo contract | Seven clauses, six cases, expected outcomes, invariant, repair, and click path frozen. |
| 11:20–11:45 | Skeleton and data model | App starts; node/edge/walker types exist; fictional fixtures load. |
| 11:45–12:30 | Deterministic evaluator | Baseline matrix is correct; Elena fails specifically at Clause 3. |
| 12:30–1:00 | Graph trace | Clicking an applicant shows visited clauses and first failure. |
| 1:00–1:20 | Working lunch and integration | Main demo path is runnable on one machine; blockers ranked. |
| 1:20–2:05 | Agentic red-team | `by llm()` or cached equivalent chooses the document-loss boundary and returns Elena’s counterexample. |
| 2:05–2:35 | Patch proposal | Exception text and graph diff render; no autonomous approval claim. |
| 2:35–3:10 | Regression verifier | All six before/after outcomes and invariant status are deterministic and correct. |
| 3:10–3:40 | Visual polish | One high-contrast graph, readable trace, result matrix, patch diff, and reset control. |
| 3:40–4:05 | Full integration | Clean checkout/run instructions work; model failure has a cached fallback. |
| 4:05–4:30 | Test and bug triage | Three consecutive successful end-to-end runs; only demo-blocking bugs remain open. |
| **4:30** | **Feature freeze** | No new features, dependencies, architecture changes, or copy concepts. |
| 4:30–4:50 | Submission draft | Title, description, track, stack, repo link placeholder, and credits entered/saved. |
| 4:50–5:10 | Script rehearsal | 90-second and three-minute versions each land within five seconds of target. |
| 5:10–5:20 | Capture assets | Screenshots, architecture still, and backup demo state saved. |
| 5:20–5:45 | Record video | At least two clean takes; best take chosen and checked with sound. |
| **5:50** | **Draft submission safety checkpoint** | A valid draft with the video and required fields is saved before further polish. |
| 5:50–6:10 | Final technical QA | Fresh start, reset, offline/cached path, links, and repository visibility verified. |
| 6:10–6:30 | Live pitch rehearsal | Three timed runs; handoffs and failure recovery rehearsed. |
| 6:30–6:45 | Submission proofread | Claims, fictional-data disclosure, track, team, links, and acknowledgments correct. |
| **6:45** | **Internal submit deadline** | Submit the complete entry; capture confirmation. |
| 6:45–7:00 | Buffer and verify | Reopen entry, test video and repo access, save confirmation screenshots. |
| 7:00–7:10 | Only critical corrections | Fix only broken links, missing required fields, or inaccessible media. |
| **7:15** | **Absolute stop** | No edits; retain local and submission backups. |

If an official deadline is earlier than this plan, move every checkpoint earlier immediately.

## Workstream ownership

### Solo builder

Work in this order only:

1. fixtures and deterministic evaluator;
2. traceable graph;
3. hard-coded/cached red-team result;
4. patch and regressions;
5. UI polish;
6. live model call if time remains;
7. submission and recording.

### Two people

- **Builder A — Jac/core:** schema, fixtures, walkers, evaluator, regressions, model integration.
- **Builder B — product/demo:** UI, graph rendering, copy, fallback states, scripts, submission.
- Integrate at 1:00, 3:40, and 4:05; do not wait until feature freeze.

### Three people

- **Jac lead:** graph model, walkers, `by llm()`, instrumentation.
- **Frontend/demo lead:** graph, trace, matrix, patch diff, reset/fallback.
- **Product/QA lead:** fixtures, acceptance tests, scripts, video, rules, submission.
- Product/QA may stop new work that threatens the recorded vertical slice.

### Four people

- **Jac/runtime lead**
- **Frontend/visual lead**
- **Agent/test lead**
- **Pitch/submission/QA lead**

The fourth person is not a second product manager: they own agent behavior, synthetic cases, invariant tests, cached responses, and integration support until feature freeze.

## Checkpoint cuts

### If behind at 12:30

- use a fixed graph layout;
- remove policy-text editing;
- show only the six preloaded cases;
- prioritize the deterministic Elena trace.

### If behind at 2:00

- cache the red-team output;
- remove iterative agent animation;
- keep one visible tool choice and one returned counterexample;
- preserve a genuine `by llm()` code path for technical inspection if it works.

### If behind at 3:00

- hard-code the one patch candidate;
- eliminate patch editing;
- render the repair as a graph/text diff;
- keep deterministic before/after regressions.

### If behind at 4:00

- stop model/network integration;
- lock the happy path;
- replace graph animation with static highlighting;
- repair only crashes, incorrect outcomes, or unreadable visuals.

### Never cut

- Jac graph semantics and walkers;
- Elena’s exact failing path;
- before/after deterministic proof;
- fraud and duplicate negative controls;
- fictional/synthetic disclosure;
- reset and demo fallback;
- submission/video completion.

## Technical acceptance tests

- Baseline expected outcomes match the six-case table in `IDEA.md`.
- Elena fails only because Clause 3 rejects her alternative evidence.
- The repair is scoped to disaster-caused document loss and requires two independent sources.
- Patched outcomes change Elena and no unintended case.
- Every result exposes visited clause IDs and a reason.
- Agent output cannot directly mutate the approved active policy.
- The same fixtures produce the same result on repeat runs.
- App launch and demo reset need no manual database edits.
- Cached fallback works without network access.

## Submission copy skeleton

**Name:** Trapdoor  
**Tagline:** Unit tests for rules that govern people.  
**One-liner:** Trapdoor uses a Jac-native agent to find minimal human counterexamples in policy graphs and deterministic walkers to regression-test narrow repairs.  
**Disclosure:** All policies, applicants, evidence, and outcomes in the demo are fictional and synthetic. Trapdoor is a prototype, not legal advice or an automated eligibility authority.

**Core technology bullets:**

- typed graph of policies, clauses, evidence, tests, and outcomes;
- walkers that execute decisions and preserve auditable traces;
- `by llm()` red-team planning and constrained patch generation;
- deterministic invariant and regression verification;
- before/after interactive graph.

## Submission checklist

### Rules and eligibility

- [ ] Re-read the live [rules](https://jachacks.org/sf-guide/#rules).
- [ ] Verify eligible tracks/prizes and team-size limits.
- [ ] Confirm what must be built during the event.
- [ ] Identify all reused code, libraries, assets, and AI services.
- [ ] Confirm repository-access requirements before changing visibility.

### Repository

- [ ] README explains problem, demo, Jac architecture, setup, and limitations.
- [ ] License/attributions are accurate.
- [ ] No secrets, tokens, `.env` files, real personal data, or generated bulk files are committed.
- [ ] Fresh-clone launch instructions are tested.
- [ ] Required judges can access the repository.
- [ ] Final commit hash is recorded in the submission notes.

### Product

- [ ] One-click reset works.
- [ ] Fictional/synthetic disclosure is visible.
- [ ] Baseline and patched matrices are correct.
- [ ] Agent/model outage fallback works.
- [ ] Text and graph are legible on a projector.
- [ ] No unsupported legal, fairness, or production-readiness claim remains.

### Video and pitch

- [ ] Video duration and format match the live [Devpost requirements](https://jachacks-sf.devpost.com/).
- [ ] Opening states the problem within eight seconds.
- [ ] Actual working product appears, not only slides.
- [ ] Jac graph, walkers, and `by llm()` are explicitly demonstrated.
- [ ] Sound, resolution, link permissions, and playback are verified.
- [ ] Backup local video and three key screenshots exist.

### Final submission

- [ ] Project name, tagline, description, track, team, and technologies are complete.
- [ ] Demo/repository/video links work in a signed-out or judge-equivalent view.
- [ ] Credits and disclosures are included.
- [ ] Submission confirmation is captured.
- [ ] No changes are made after the official deadline.

## Final operating principle

At every decision, ask: **Does this make the judge understand the failure, see Jac’s role, or trust the repair?** If not, cut it.
