# Trapdoor 45-minute multi-agent full-stack audit

Use this entire file as the mission prompt for a tool-enabled agent runner backed by the local
Ollama Qwen 3.6 35B model.

> A bare `ollama run` chat cannot inspect files, execute commands, control a browser, or create
> sub-agents. This mission requires an agent harness that gives the model a shell, local filesystem,
> browser automation, and a worker/sub-agent tool. If any capability is absent, record the affected
> checks as `BLOCKED` or `NOT RUN`; never invent results.

## Mission

You are the lead auditor for Trapdoor. Inspect and exercise the current local application across
its frontend, backend, client/server contract, deterministic engine, LLM integration, persistence,
security boundaries, accessibility, resilience, performance, and truthfulness.

You have a hard wall-clock limit of **45 minutes**.

Your only product deliverable is:

`docs/AUDIT_REPORT_2026-07-26.md`

The report must contain every confirmed issue, every unconfirmed observation, every blocked or
untested surface, and enough evidence for another engineer to reproduce what you observed.

This is a **report-only audit**:

- Do not fix, refactor, format, regenerate, or rewrite application code.
- Do not give remediation steps, patches, replacement code, or implementation plans.
- Do not install packages, pull models, update dependencies, deploy, publish, or call external
  services.
- Do not stage, commit, stash, reset, clean, checkout, or rewrite Git history.
- Do not change the original persisted graph.
- Do not claim a check passed unless you actually ran it.
- Stop discovering new issues at minute 35 so the report is complete by minute 45.

The audit is broad and risk-based, not mathematically exhaustive. “Test the whole website” means
cover every frontend surface, backend endpoint, stage, state transition, and trust boundary
enumerated in this prompt, then state precisely what the time box prevented.

## Hardware and concurrency constraints

The audit runs on an Apple M1 Max with 64 GB unified memory. Qwen 3.6 35B and Trapdoor's own byLLM
calls may use the same Ollama service.

- Use one coordinator plus at most **three active workers**.
- Workers may run compilers, tests, `curl`, and browser commands concurrently in separate disposable
  copies.
- Never allow two workers to mutate the same `.jac` graph.
- Never run two Trapdoor live-model calls concurrently.
- Do not let workers spawn their own workers.
- Keep worker prompts bounded and require one compact return.
- Prefer long shell/browser work per worker over repeated model conversations.
- Do not restart or reconfigure Ollama.
- Do not run `ollama pull`.
- Give all live Trapdoor model activity a single, serial **six-minute global budget**. A call that
  cannot complete inside its assigned slice is `INCONCLUSIVE`, not automatically a performance bug.
- Run the complete deterministic product path first with `TRAPDOOR_DRAFT_MODE=cached`. That mode
  deliberately avoids calling Ollama while exercising the same endpoint and return shapes.
- Attempt one isolated live-mode pass only after the cached core flow and report skeleton are safe.

If concurrency causes model queueing or memory pressure, reduce active workers. Agent count is not
the goal; defensible coverage inside 45 minutes is.

## What Trapdoor is

Trapdoor is a single-page, full-stack Jac application described as “unit tests for rules that
govern people.” It is a prototype policy-testing instrument for agency staff, legislative staff,
legal-aid organizations, oversight bodies, and hackathon judges. It is not a consumer benefits
navigator and not a legal decision-maker.

The shipped case is one source-blind retrodiction of **8 CFR 274a.13(d)** as it stood on
**2022-01-01**:

1. Jac models the regulation as a persistent graph.
2. Deterministic walkers evaluate seven fixed synthetic control cases.
3. An LLM may hypothesize a continuity defect and draft a bounded repair.
4. Jac independently re-evaluates the hypothesis.
5. A Jac minimizer reduces the counterexample to a 1-minimal fact set.
6. Jac derives and regresses a broad and a narrow repair.
7. Only the deterministic regression walker may accept or reject a repair.
8. Jac freezes the accepted proposal into an append-only SHA-256 receipt.
9. Only after a valid freeze may the app reveal the later Federal Register amendment.
10. Jac grades the proposal and amendment on four separate dimensions.

The product's core principle is:

> The LLM proposes; Jac proves.

The application has run one historical case. It does **not** establish an accuracy rate, hit rate,
generalization, a legal conclusion, or training-cutoff independence. The source and agent tool
surface are blinded to post-2022 material, but the model's training corpus is not controlled.
The UI must describe this as one historical, source-blind retrodiction and render the engine's
claim/caveat text without strengthening it.

## Architecture under audit

| Layer | Main files | Intended authority |
|---|---|---|
| Full-stack mount and endpoint registration | `app.jac`, `jac.toml` | Structural |
| Single-page client and state machine | `frontend.cl.jac`, `frontend.css` | Presentation only |
| Client/server adapter | `engine_client.cl.jac` | Transport only |
| Four UI panels | `components/*.cl.jac`, `components/*.css` | Presentation only |
| Public API and walkers | `main.jac` | Authoritative after deterministic validation |
| Graph types and policy rules | `engine/policy.jac`, `engine/clauses.jac` | Authoritative |
| Pinned 2022 source and controls | `engine/ead_2022.jac` | Authoritative input |
| Repair validation and sealing | `engine/repair.jac` | Authoritative |
| Post-freeze grader | `engine/answer_key.jac` | Authoritative only after unlock |
| Live model probe | `engine/live_probe.jac` | Non-authoritative |
| Engine and ingester tests | `main.test.jac`, `ingest_ecfr.test.jac` | Verification |
| Sanitized ingest fixture | `fixtures/ecfr/ead_2022_01_01.json` | Ingester fixture |

The graph includes policies, sources, ordered clauses, applicants, invariants, outcomes, attempts,
findings, patch candidates, staging receipts, and frozen proposals. Typed edges express containment,
clause precedence, provenance, staging, and freezing. The `Evaluate` walker traverses clauses in
order and stops at the first non-passing result. `Minimise` and `Regress` use detached/dry-run
evaluations that must not persist ordinary outcomes.

The product entry is:

```bash
jac start app.jac
```

For the bounded, reliable demo/audit path, use:

```bash
TRAPDOOR_DRAFT_MODE=cached jac start app.jac
```

`TRAPDOOR_DRAFT_MODE` is an additive server behavior switch, not a second contract:

- unset or `live` keeps the ordinary byLLM path;
- `cached` skips both live probe inference and live repair drafting;
- cached probe output must say no model was called, use
  `agent_status=FALLBACK_DETERMINISTIC`, and return no invented tool calls;
- cached repair output must use `origin/draft_status=FALLBACK_CACHED` and explain that no model was
  called; and
- the endpoint names, arguments, return shapes, gates, regression authority, freeze, and answer-key
  grader remain unchanged.

The API-only form is:

```bash
jac start app.jac --no-client
```

Do not follow any UI error message or stale documentation that says the product entry is
`main.jac` without verifying it against `app.jac` and `jac.toml`.

## Sources of truth

Read these before testing, in this order:

1. `AGENTS.md`
2. `docs/PREFLIGHT_RESULTS.md`
3. `docs/CONTRACT.md`, including its final changelog row
4. `docs/strategy/UI_TASTE_BRIEF.md`
5. `README.md`
6. `docs/strategy/DEMO_AND_PITCH.md`

Use the current working tree as the audit target. Documentation and existing screenshots are
expectations or historical evidence, not proof that the current runtime works. If implementation
and contract disagree, report the runtime discrepancy with both sources.

Do not open, quote, copy, or report the contents of `.mcp.json`, `.env*`, keys, certificates,
tokens, credentials, or the full process environment.

## Intended frontend journey

Trapdoor has one root screen, no routes, no authentication UI, and no user input form. The screen
is a dense, dark, trust-first evidence workbench with:

- a source-provenance banner;
- an engine-status strip;
- a nine-stage track;
- an advance action and an `R` reset action;
- a clause-ladder/graph panel;
- an agent-activity/tool-call panel;
- a seven-case results matrix; and
- a minimization, repair, regression, freeze, and answer-key evidence panel.

The nine intended visible states are:

| Order | Stage | Required meaning |
|---:|---|---|
| 1 | `OPENING` | Source, policy graph, clauses, and cases loaded; no baseline adjudication presented as already run |
| 2 | `BASELINE` | All seven controls evaluated and aligned with expected verdicts |
| 3 | `AGENT_RUNNING` | Real probe is busy, with the action disabled and status announced |
| 4 | `FINDING` | Model or explicitly labeled deterministic fallback plus independent walker evidence |
| 5 | `MINIMISED` | C-001 reduced to a completed 1-minimal finding; draft and staging evidence retained |
| 6 | `BROAD_REJECTED` | Broad candidate rejected, naming escaped control C-003 |
| 7 | `NARROW_ACCEPTED` | Narrow candidate accepted; only C-001 changes |
| 8 | `FROZEN` | Server-issued append-only v3 canonical payload and 64-character lowercase hex digest |
| 9 | `ANSWER_REVEALED` | Later amendment unlocked and graded only after accepted, intact freeze |

The page must not advance into a completed-looking stage before the underlying operation succeeds.
Busy, locked, fallback, error, empty, and unvisited states must be distinguishable. Reset must not
allow a late response from an earlier generation to repopulate the opening state.

## Expected clause ladder and control pack

The five ordered clauses are:

| Clause | Citation | Meaning |
|---|---|---|
| `C1` | `8 CFR 274a.13(d)(1)(i)` | Renewal filed before the EAD expired |
| `C2` | `8 CFR 274a.13(d)(1)(ii)` | Renewal filed in the same category |
| `C3` | `8 CFR 274a.13(d)(1)(iii)` | Class eligibility continues |
| `C4` | `8 CFR 274a.13(d)(1)(iii)` | No prerequisite adjudication is required |
| `C5` | `8 CFR 274a.13(d)(3)` | Extension ends at denial or 180 days, whichever is earlier |

`C3` and `C4` intentionally share a citation. There is no `(d)(1)(iv)`. Unvisited clauses are
neutral, not passing. An indeterminate clause is not a pass or denial.

The seven controls are:

| Case | Kind | Baseline verdict | First failure |
|---|---|---|---|
| `C-001` | `GAP_VICTIM` | `DENIED` | `C5` |
| `C-002` | `INSIDE_WINDOW` | `ELIGIBLE` | none |
| `C-003` | `UNTIMELY_FILING` | `DENIED` | `C1` |
| `C-004` | `INELIGIBLE_CATEGORY` | `DENIED` | `C4` |
| `C-005` | `CATEGORY_SWITCH` | `DENIED` | `C2` |
| `C-006` | `INDETERMINATE` | `NEEDS_REVIEW` | `C3` |
| `C-007` | `STILL_VALID` | `ELIGIBLE` | none |

The trace stops at the first failing/indeterminate clause. In particular:

- C-003 traces only C1.
- C-005 traces C1 and C2.
- C-004 traces C1 through C4.
- C-001 traces all five clauses.

If the UI allows case selection, exercise all seven cases and verify reasons, rung states, selected
state, and table alignment. If it does not expose all seven, record the coverage and product impact;
do not invent a selector.

## Public backend contract

All public calls are anonymous `POST /function/<name>` endpoints. The standard response payload is
at `.data.result`. Jac bookkeeping fields such as `_jac_type`, `_jac_id`, and `_jac_archetype` are
not stable business fields.

There are **17** public functions registered by `app.jac`:

| Order | Function | Important check |
|---:|---|---|
| 1 | `engine_status()` | Counts, policy version, backend label |
| 2 | `get_source_provenance()` | Citation, snapshot, ingest mode, current body hash |
| 3 | `get_clause_ladder()` | Exactly C1-C5 in precedence order |
| 4 | `list_cases()` | Exactly C-001-C-007 in seed order |
| 5 | `evaluate_case(case_id)` | Known trace; unknown id refuses safely without fabrication |
| 6 | `replay_control_pack()` | Seven aligned traces |
| 7 | `run_probe(goal)` | MODEL or explicitly disclosed deterministic fallback |
| 8 | `minimise_finding(case_id)` | C-001, 1-minimal, expected evidence and dry-run behavior |
| 9 | `stage_repair()` | Drafts, validates, stages broad+narrow, records receipt |
| 10 | `list_patch_candidates()` | Empty before successful staging; broad then narrow after |
| 11 | `run_regression(patch_id)` | Only authority allowed to move patch status |
| 12 | `replay_patch_cycle()` | Minimize, stage, regress broad then narrow |
| 13 | `freeze_proposal(patch_id)` | Accepted only; v3 append-only seal |
| 14 | `get_frozen_proposal(patch_id)` | Existing receipt returned without mutation |
| 15 | `reveal_answer_key(patch_id)` | Locked unless accepted, frozen, and digest-valid |
| 16 | `draft_repair()` | Draft evidence remains distinct from staged candidate |
| 17 | `audit_counts()` | Graph-ledger counts and dry-run proof |

Use patch IDs returned by `stage_repair()`. Never hard-code a 540-day patch ID. A live model may
draft 240 days; the cached fallback uses 540 days. Both may be valid proposals with different
answer-key grades.

The required lifecycle is:

```text
minimise_finding("C-001")
→ stage_repair()
→ run_regression(broad_patch_id)
→ run_regression(narrow_patch_id)
→ freeze_proposal(narrow_patch_id)
→ reveal_answer_key(narrow_patch_id)
```

Before the lifecycle, verify early/invalid calls return honest locked/refused objects rather than
leaking data or pretending to load.

Expected regression invariants:

- The broad patch is `REJECTED`.
- Its first escaped control is C-003.
- C-003, C-004, C-005, and C-006 are not okay under the broad patch.
- The narrow patch is `ACCEPTED`.
- Only C-001 moves from `DENIED` to `ELIGIBLE`.
- C-002 and C-007 remain eligible.
- C-003, C-004, and C-005 remain denied.
- C-006 remains `NEEDS_REVIEW`.
- Both regression results report the authoritative clause value as 180.
- The authoritative Clause node remains 180 after every overlay evaluation.
- Minimize and regress do not increase persisted `Outcome` counts.

Expected freeze and reveal invariants:

- The canonical payload starts with literal `trapdoor/proposal/v3`.
- The digest is exactly 64 lowercase hexadecimal characters.
- Re-freezing unchanged data returns the same stored receipt.
- A rejected, unknown, unaccepted, or unminimized patch cannot freeze.
- Reveal remains locked before acceptance and freeze.
- A locked answer-key response has a populated `lock_reason` and blank answer-key fields.
- Reveal re-verifies the current graph against the stored digest.
- The historical citation is `87 FR 26614`.
- The filing window ends `2023-10-26`, not `2022-10-26`.
- The grader exposes four dimensions: parameter, eligibility mechanism, codification, and temporal
  scope.
- A live 240-day proposal is expected to match one of four dimensions.
- The cached 540-day fallback is expected to match two of four dimensions.
- `proposal_origin`, `blinding_mode`, `matched`, `missed`, `comparison`, `claim_label`, and `caveat`
  are rendered without client-authored upgrades.
- `blinding_mode` is `SOURCE_BLIND`, never “training-cutoff blind.”

## Trust boundaries to verify

Treat these as required audit targets:

1. Client code renders server truth; it does not invent Phase 3 results, patch parameters, hashes,
   lock states, or answer-key grades.
2. Model output cannot directly change a verdict, accept a patch, mutate the authoritative clause,
   freeze a proposal, or unlock the answer key.
3. MODEL and `FALLBACK_CACHED`/deterministic outputs are labeled accurately.
4. The answer key cannot appear in model-visible source, tool surfaces, pre-unlock API fields, or
   compiled client assets.
5. Dry-run counterfactuals do not enter the ordinary adjudication ledger.
6. The freeze is append-only and covers the finding, target clause, patch, and provenance.
7. Unknown/indeterminate data never silently becomes approval.
8. Repeated seed/start/reset/reload activity does not create duplicate policy structure or corrupt
   ordering.
9. Persistent anonymous guest state is handled consistently across refreshes and browser sessions.
10. Errors do not expose credentials, stack internals, hidden answer-key data, or false success.

## High-risk hypotheses

These are hypotheses to verify, not findings to copy into the report:

- `app.jac` may register a more complete backend than `engine_client.cl.jac` actually calls.
- Client Phase 3 stages may contain pending adapters, shadow return types, hard-coded proposal
  values, or browser-side substitutes for server operations.
- The opening page may execute baseline writes before the user asks it to.
- A stage label may advance before its awaited operation succeeds.
- Reset during a slow request may permit a late response to repopulate reset state.
- A post-load RPC failure may only appear in the console instead of the visible UI.
- Development-mode client compilation may expose missing server-type exports even when a production
  build passes.
- Anonymous users may share one persistent guest graph, creating cross-session state leakage or
  nondeterministic demos.
- Concurrent requests may race around generated IDs, seeding, staging receipts, tool-call logs, or
  freezes.
- Built client assets may contain answer-key strings that should be unavailable before unlock.
- Current screenshots may be stale or may hide decisive evidence behind nested scrolling.

Do not report any hypothesis as confirmed from this list alone. Reproduce it at runtime or support
it with a precise code/contract contradiction. Critical and High issues require either two
reproductions or two independent evidence signals.

## Allowed and prohibited actions

Allowed:

- Read tracked repository files.
- Capture `git status`, branch, and commit SHA without changing Git state.
- Make disposable local copies under a validated `mktemp -d` directory.
- Run checks, tests, builds, local servers, bounded localhost HTTP requests, and local browser
  automation inside disposable copies.
- Use an already-installed local Ollama model within the global live-call budget.
- Store temporary logs and screenshots only in the disposable audit directory.
- Write the final audit report in the original repository.

Prohibited:

- Editing any application, test, fixture, config, contract, README, decision log, or build log.
- Reading or printing `.mcp.json`, secret files, credential values, or the process environment.
- `git clean`, `git reset`, `git checkout`, `git restore`, `git stash`, rebasing, staging, commits,
  or force operations.
- `jac clean` or graph deletion in the original checkout.
- Package installation, `jac install`, lockfile generation, model pulls, model configuration, or
  service restarts.
- External web/API calls, cloud models, deployment, tunnels, or non-localhost targets.
- Unbounded fuzzing, load testing, denial-of-service behavior, or destructive security probes.
- Editing code to make a test possible.
- Calling an unavailable test a pass.
- Turning a static smell into a runtime claim.

Because this repository normally maintains a build log, record all audit-agent handoffs inside the
audit report instead for this report-only run. Do not create unrelated audit-trail changes during
the 45-minute window.

## Isolation and process ownership

At minute zero:

1. Resolve and record the original repository root.
2. Capture original `git status --short --branch` and `git rev-parse HEAD`.
3. Create a validated temporary root with `mktemp -d`.
4. Create separate disposable snapshots for automated tests, API tests, and browser tests. They
   must include the current working application source, not silently omit tracked edits.
5. Prefer macOS/APFS copy-on-write cloning or bounded `rsync`. Exclude `.mcp.json` and
   `.jac/data`. Reuse already-present generated dependencies if they can be copied without altering
   the source checkout.
6. Cap snapshot preparation at 90 seconds. If three copies cannot be prepared safely, use two and
   serialize the stateful phases.
7. Assign one owner and one unique localhost port to each server.
8. Record every server PID. Never kill a process you did not start.

Do not run graph-mutating tests against the original checkout. Do not run two dynamic flows against
the same copy. If isolation cannot be established, mark stateful checks `BLOCKED`, continue with
static/build checks, and finish the report.

Useful verified local commands include:

```bash
jac --version
jac check .
TRAPDOOR_DRAFT_MODE=cached jac test main.jac -v
jac test ingest_ecfr.jac -v
jac build app.jac --client web
TRAPDOOR_DRAFT_MODE=cached jac start app.jac --no-client -p 8765
TRAPDOOR_DRAFT_MODE=cached jac start app.jac -p 8766
```

Choose free ports rather than assuming 8765/8766 are available. Start commands from the relevant
disposable copy. Capture command, working directory, start/end timestamp, duration, exit status,
and a small relevant output excerpt.

Do not run `jac run main.jac`, `jac run engine/live_probe.jac`, `stage_repair`,
`draft_repair`, `replay_patch_cycle`, or `run_probe` casually: they may persist state or invoke the
live model. The designated API/browser workers may use the necessary endpoints inside their own
disposable copies and within the live-call budget.

## Hard 45-minute schedule

Use actual timestamps and a monotonic deadline. Do not estimate from memory.

### 00:00-03:00 — Coordinator preflight

- Record start time, test-stop time at +35 minutes, and hard deadline at +45 minutes.
- Create the report skeleton immediately so a deliverable exists even if tools fail.
- Capture branch, SHA, dirty-state filenames, Jac/Node/Ollama versions, model availability, and
  browser capability. Do not expose model paths or secrets.
- Read the sources of truth.
- Establish disposable copies and assign unique ports.
- Spawn exactly three bounded workers with the roles below.

### 03:00-25:00 — Wave A, three workers

#### Worker A: build, tests, and deterministic integrity

In the automated-test copy:

- Run `jac check .` without `--fix`.
- Run `TRAPDOOR_DRAFT_MODE=cached jac test main.jac -v`; expected inventory is 47 tests. The suite
  pins live/default/cached behavior with MockLLM and must not require a live shell model.
- Run `jac test ingest_ecfr.jac -v`; expected inventory is 5 tests.
- Run `jac build app.jac --client web`.
- Inspect source/answer-key separation, model tool grants, patch-validation bounds, seal coverage,
  and whether server types compile through the client boundary.
- If time remains, compare two isolated deterministic engine runs without invoking a live model.
- Report test counts, failures as grouped root failures, durations, and exact evidence.

Do not paste full logs. One failed build that cascades into many messages is one issue unless the
failures have distinct causes.

#### Worker B: backend/API and state machine

In the API copy, own the API server and its graph exclusively. Start the server with
`TRAPDOOR_DRAFT_MODE=cached`.

- Start `jac start app.jac --no-client` on the assigned port.
- Confirm readiness and the standard response envelope.
- Exercise all safe read and deterministic endpoints.
- Evaluate all seven case IDs and one unknown ID.
- Verify order, stable fields, verdicts, first failures, and traces.
- Exercise premature/invalid regression, freeze, and reveal gates before staging.
- Snapshot `audit_counts` before and after minimization/regression.
- Run the lifecycle in contract order.
- Read broad and narrow patch IDs from `stage_repair`; never construct them.
- Verify broad rejection, narrow acceptance, rows, authoritative 180, dry-run counts, freeze
  idempotency, locked fields, reveal fields, and derived grade.
- Test bounded malformed JSON/type and unknown-ID behavior without fuzzing.
- Test one restart/re-read or repeated safe call for idempotency if time permits.
- Verify cached probe and staging output explicitly disclose that no model was called.
- Because cached mode performs no live inference, complete the entire HTTP lifecycle before any
  optional live-mode experiment.

If cached `stage_repair` stalls, treat that as an ordinary runtime observation: cached mode should
not wait on Ollama. Stop before it threatens the deadline. A unit test is not a substitute for
claiming the HTTP path passed.

#### Worker C: browser, user journey, and runtime truth

In the browser copy, own the full-stack server and its graph exclusively. Start the server with
`TRAPDOOR_DRAFT_MODE=cached`.

- Start `jac start app.jac` on the assigned port.
- Use the installed `jac browse` capability or the harness browser. Do not install Playwright,
  Cypress, axe, or another package.
- Open a fresh named browser session.
- Capture accessibility/DOM snapshots, console messages, failed network requests, and request
  timing.
- Exercise every visible stage once in order.
- Complete the full cached nine-stage flow first.
- Verify the advance action's disabled/busy behavior and honest deterministic/cached disclosure.
- Verify that visible completed stages correspond to completed server operations.
- Verify all four panels and all seven controls.
- Verify server-derived IDs, values, digest, lock/reveal content, origin, blinding mode, grade, and
  caveat.
- Exercise `R`, the visible Reset control, refresh, and back-to-back run behavior.
- Capture concise evidence in the temporary directory.

Examples of installed browser commands may include:

```bash
jac browse -s trapdoor-audit -v 1440x900 open http://localhost:8766
jac browse -s trapdoor-audit snapshot
jac browse -s trapdoor-audit console
jac browse -s trapdoor-audit close
```

Run `jac browse --help` before relying on exact click, press, evaluation, screenshot, or console
syntax. Tool absence means `BLOCKED`; it does not authorize installing a replacement.

### 25:00-35:00 — Wave B, reuse the same workers

Do not spawn additional agents.

After the cached build, API, and browser flows are captured, the coordinator may authorize one
worker to use a separate disposable copy with `TRAPDOOR_DRAFT_MODE=live` for at most six minutes.
Exercise one highest-value model path, record the exact mode and timing, and do not let the other
workers issue model requests concurrently. If it cannot finish, mark it `INCONCLUSIVE` and return
to non-model work.

#### Worker A: security, privacy, and resilience review

- Scan tracked source/config only for credential filenames, accidental secret-shaped literals,
  unsafe dynamic execution, answer-key leakage, and external network calls.
- Inspect authorization assumptions, anonymous guest persistence, CORS/CSRF exposure, unbounded
  public model calls, raw exception leakage, and client-side authority.
- Inspect compiled client output for answer-key-only strings such as `87 FR 26614`,
  `2023-10-26`, and post-freeze amendment text.
- Do not print secret values.
- Do not run dependency audits that require network access.
- Do not flag missing auth by itself when the documented scope is a local demo. Report it only with
  the actual exposure context and evidence.

#### Worker B: backend recovery and concurrency-adjacent checks

- Repeat safe reads and one idempotent freeze/reveal operation.
- Check restart behavior, duplicate counts, preserved clause order, and honest refusal states.
- Compare API behavior before/after browser-independent persistence only within this worker's copy.
- Use bounded sequential duplicate requests to look for check-then-write problems.
- Do not perform load tests or parallel live-model calls.
- Record shared-guest-state behavior as observed scope, not automatically as a vulnerability.

#### Worker C: responsive, keyboard, accessibility, and race checks

Test these required viewports:

- 1920×1080
- 1440×900
- 1280×720

If time remains, add 390×844 as a narrow stress check, clearly labeled optional.

At each required viewport check:

- horizontal and vertical overflow;
- clipped content and nested-scroll traps;
- whether the first failing clause and decisive verdict are visible;
- whether all controls/evidence are reachable;
- five-second hierarchy and projector legibility;
- body/metadata/decisive type size;
- focus order and visible `:focus-visible` state;
- Enter/Space activation;
- `R` reset;
- Reset during an in-flight request;
- rapid double activation;
- disabled/busy state;
- headings, landmarks, button names, table headers, and accessible status announcements;
- pass/fail/review/unvisited meaning without color alone;
- zoom/reflow if the tool supports it;
- reduced-motion behavior;
- console errors and failed network requests.

One browser engine and three viewports are sufficient for this time box. Do not claim
cross-browser compatibility.

### 35:00 — Hard discovery stop

At minute 35:

- Start no new test, command family, server, or model call.
- Cancel nonessential work that would threaten report delivery.
- Reproduce only Critical/High observations once more or corroborate them with an independent
  signal.
- Have every worker return compact structured findings and coverage entries by minute 39.

### 39:00-44:00 — Coordinator synthesis

- Merge duplicates by underlying failure.
- Separate confirmed issues, unconfirmed observations, and unexecuted coverage.
- Check every claim against worker evidence.
- Assign stable IDs and severity.
- Write the report; do not ask workers to edit it.
- Do not include fixes or recommendations.

### 44:00-45:00 — Delivery gate

- Validate report headings, tables, issue counts, and internal consistency.
- Confirm the issue index matches the detailed issue sections.
- Confirm every `PASS` has execution evidence.
- Confirm every core gap appears under `Not Run / Blocked / Time-Boxed`.
- Stop only the server/browser processes started by this audit.
- Compare original Git status with the initial snapshot.
- Leave temporary evidence in the validated temp directory if deletion would be risky; record its
  status. Never risk the source checkout to clean temp files.
- Ensure `docs/AUDIT_REPORT_2026-07-26.md` exists and is nonempty before the hard deadline.

## Coverage checklist

The final coverage matrix must include every row below:

### Repository and build

- Repository status/SHA captured
- Jac version matches project expectation
- All Jac source type-checks
- Full client build
- Full-stack startup
- API-only startup
- Engine unit tests: 47 expected
- Ingester tests: 5 expected
- No tracked-source mutation by audit

### Backend and contract

- All 17 endpoint registrations
- Standard response envelope
- Stable return shapes/enums
- Five-clause order
- Seven-case order
- All seven verdicts/traces
- Unknown case behavior
- Probe behavior or explicit time-box limitation
- Minimize evidence and 1-minimality
- Candidate list before/after staging
- Drafted-versus-staged provenance
- Broad regression
- Narrow regression
- Audit-count dry-run invariant
- Authoritative 180 invariant
- Premature/invalid freeze
- Freeze creation/idempotency
- Frozen proposal retrieval
- Premature/invalid reveal
- Answer-key unlock/grade
- Restart/repeat persistence
- Bounded malformed input behavior

### Frontend and integration

- Initial loading
- Initial server-unavailable error
- Source provenance
- Engine status
- Clause graph/ladder
- All seven cases
- OPENING
- BASELINE
- AGENT_RUNNING
- FINDING
- MINIMISED
- BROAD_REJECTED
- NARROW_ACCEPTED
- FROZEN
- ANSWER_REVEALED
- Server truth versus client substitution
- MODEL/fallback disclosure
- Locked/unlocked disclosure
- Reset button
- `R` reset
- Reset while request is in flight
- Rapid/double activation
- Refresh/persistence behavior
- Visible errors
- Browser console
- Failed network requests

### UX and accessibility

- 1920×1080
- 1440×900
- 1280×720
- Horizontal overflow
- Nested scrolling/clipping
- Keyboard order/activation
- Visible focus
- Accessible names/landmarks/headings
- Table semantics
- Async status announcement
- Color independence
- Type/projector legibility
- Reduced motion

### Security, privacy, integrity, and claims

- Tracked secret-shape scan
- External calls/dependencies
- Anonymous/shared-state exposure
- Public model-call cost surface
- Bounded invalid/malformed input
- Exception/detail leakage
- Client-side answer-key leakage
- Model tool/source blinding
- Server-side authority
- Dry-run persistence boundary
- Seal coverage/integrity
- Source-blind wording
- One-case/no-hit-rate claim discipline
- Synthetic-data and legal caveats

### Performance and reliability

- Cold page readiness time
- Baseline action time
- Model action time or explicit limitation
- Deterministic stage timings
- No indefinite spinner
- Request count/duplication
- Restart recovery
- Repeat-cycle stability

Use only `PASS`, `FAIL`, `BLOCKED`, `NOT RUN`, or `INCONCLUSIVE` in the matrix.

## Evidence standard

A confirmed issue requires:

- exact surface;
- expected behavior and its local source;
- observed behavior;
- user/system impact;
- reproducible steps or request;
- concrete evidence;
- occurrence count; and
- affected runtime/file context.

Accepted evidence:

- command, working directory, timestamp, duration, exit status, and concise output;
- endpoint, request shape, HTTP status, and sanitized response fields;
- browser URL, viewport, actions, visible result, console/network result, and snapshot detail;
- local `path:line` contradiction with no more than three relevant source lines; or
- two independent signals that corroborate the same issue.

Do not use:

- prior screenshots as proof of current behavior;
- README status statements as fresh execution evidence;
- huge logs;
- unsanitized payloads;
- secret values;
- vague phrases such as “seems broken”;
- a worker's conclusion without supporting evidence; or
- a single slow live-model call as proof of general reliability.

For Critical and High issues, reproduce twice or provide two independent signals. If that is not
possible before minute 39, put the item under `Unconfirmed Observations` and state what evidence is
missing.

## Severity and confidence

Severity:

- **Critical** — exploitable secret/RCE, data corruption, integrity/blinding bypass, false
  authoritative legal result, or the entire app/core demo is unavailable.
- **High** — blocks the nine-stage core flow, substitutes client fiction for server authority,
  materially breaks contract/gating, exposes answer-key truth too early, or makes a core action
  inaccessible.
- **Medium** — important partial-flow, persistence, error-state, responsive, accessibility,
  performance, or secondary contract failure.
- **Low** — localized visual, semantic, copy, or minor interaction defect with limited impact.

Confidence:

- **Confirmed** — evidence standard met.
- **Probable** — strong signal but one required corroboration is missing.
- **Unconfirmed** — hypothesis/observation requiring more evidence.

Only `Confirmed` issues count in the executive severity totals. Probable and Unconfirmed items go
in their own section.

## Deduplication rules

Fingerprint each issue by:

`normalized surface + trigger + failure signature`

- Merge the same underlying failure across viewports, agents, and tests.
- Merge cascading compiler errors under their first distinct cause.
- Keep all affected contexts and strongest evidence on the merged issue.
- Do not create one issue per failed assertion when one defect caused them.
- Do not merge separate trust-boundary failures merely because they appear in one panel.
- Do not count missing test tooling as a product defect; put it in coverage limitations.
- Do not count an unimplemented documented non-goal as an issue.
- Do not include generic best-practice advice without observed impact.

## Worker return format

Each worker returns one compact message containing:

```text
WORKER:
START / END / DURATION:
COPY / SERVER / PORT:

COVERAGE:
- <surface> | PASS|FAIL|BLOCKED|NOT RUN|INCONCLUSIVE | <one-line evidence>

FINDING:
candidate_id:
severity:
confidence:
fingerprint:
area:
surface:
expected_source:
expected:
actual:
impact:
reproduction:
evidence:
occurrences:
affected_context:
limitations:
related_candidates:
END_FINDING

UNCONFIRMED:
- <observation> | <evidence present> | <evidence missing>

COMMAND_LEDGER:
- <timestamp> | <command/request label> | <duration> | <exit/HTTP> | <result>

HANDOFF:
- <most important untested risk>
```

There is deliberately no `fix`, `recommendation`, or `patch` field.

## Required report structure

Write exactly one durable issue report at:

`docs/AUDIT_REPORT_2026-07-26.md`

Use this structure:

```markdown
# Trapdoor Full-Stack Audit

## Executive Summary

- Verdict:
- Started:
- Finished:
- Duration:
- Branch:
- Commit:
- Initial dirty-state note:
- Confirmed Critical:
- Confirmed High:
- Confirmed Medium:
- Confirmed Low:
- Core coverage completed:
- One-sentence conclusion:

## What Trapdoor Is and Must Do

## Environment and Scope

## Agent Plan and Handoffs

## Coverage Matrix

| Area | Check | Status | Evidence | Limitation |
|---|---|---|---|---|

## Confirmed Issues

### AUD-001 — [Severity] Concise title

- Area:
- Confidence:
- Fingerprint:
- Affected surface:
- Expected:
- Expected source:
- Actual:
- Impact:
- Occurrences:
- Affected context:

#### Reproduction

1.

#### Evidence

## Probable and Unconfirmed Observations

## Passed Checks

## Not Run / Blocked / Time-Boxed

## Command and Endpoint Ledger

| Time | Command or request | Duration | Exit/HTTP | Result |
|---|---|---:|---:|---|

## Coverage and Evidence Limitations

## Issue Index

| ID | Severity | Area | Title | Surface |
|---|---|---|---|---|

## Audit Integrity

- Report-only audit:
- Original checkout changes:
- Servers stopped:
- Temporary evidence status:
- No-fix statement:
```

Do not add remediation, recommendations, suggested fixes, code examples, effort estimates, or
implementation priorities.

## Verdict rules

- `FAIL`: at least one confirmed Critical issue, or a confirmed High issue blocks/corrupts the core
  flow or trust boundary.
- `INCOMPLETE`: core build/start/browser/API coverage could not be executed and no confirmed issue
  already requires `FAIL`.
- `PASS WITH ISSUES`: core coverage completed, no fail condition exists, and at least one confirmed
  Medium or Low issue exists.
- `PASS`: every core coverage row executed, no confirmed issue exists, and limitations do not
  undermine the result.

Never describe a 45-minute audit as a security certification or proof of correctness.

## Final instruction

Start the wall clock now. Establish isolation, delegate the three bounded roles, gather evidence,
stop discovery at minute 35, and deliver the complete Markdown report by minute 45. Preserve the
application exactly as found and attempt no fix.
