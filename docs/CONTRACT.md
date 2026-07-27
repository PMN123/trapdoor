# The walker contract — v1, FROZEN

**P1 owns this file. P2 reads it and never edits it.** It is the single source of truth for the
seam between the engine and the client. `TEAM_SPLIT.md` requires it to exist before 11:30; it was
frozen at **11:20 on 26 July 2026** and has moved six times since (see the changelog at the
bottom). **The last move that requires a UI change is ~14:10, the P1 integrity correction: it
changes one answer-key value, the wording of two answer-key strings, every proposal `sha256`, and
the meaning of `PatchStagingRun.draft`. Read that changelog row before the next UI pass.** The
newest row, ~15:30, adds the opt-in `TRAPDOOR_DRAFT_MODE` demo mode and changes no shape and no
client code — see *Demo mode* below.

The canonical copy lives in the docstring at the top of [`engine_core.jac`](../engine_core.jac#L10). This file is
the same contract with worked examples, kept so P2 never has to open an engine file to build against
it.

**If anything here changes, P1 says so out loud in chat.** A silent rename is the one failure that
costs an hour neither of us has.

---

## Transport

Every endpoint is a `def:pub` function, not a walker. That is deliberate: per `jac-sv-endpoints`,
an endpoint that does not itself `visit` should be a function, and the traversal happens *inside*
via `root spawn Evaluate(...)`. You get typed returns and dot access instead of `reports[0]`
unwrapping.

**From client Jac:**

```jac
sv import from main { evaluate_case, replay_control_pack, get_clause_ladder, TraceView, ClauseView }

async def load() {
    view = await evaluate_case(case_id="C-001");   # always await - sv stubs are async
    print(view.verdict);                            # "DENIED"
}
```

**From raw REST** (what P2's fixtures can be generated from):

```bash
curl -s -X POST http://localhost:8000/function/evaluate_case \
  -H "Content-Type: application/json" -d '{"case_id":"C-001"}'
```

Responses use the standard envelope — the payload is at `.data.result`:

```json
{"ok": true, "type": "response",
 "data": {"result": { ...TraceView... }, "reports": []},
 "error": null, "meta": {"extra": {"http_status": 200}}}
```

Returned objects carry `_jac_type` / `_jac_id` / `_jac_archetype` bookkeeping keys. The Jac client
rehydrates them into typed instances automatically; a raw REST consumer should read the real fields
and ignore those three.

### Request bodies — one rule, no envelope

**The request body is a JSON object whose keys are the function's declared parameter names.** That
is the whole rule, and it is the same for all 17 endpoints:

| Endpoint shape | Body |
|---|---|
| `def:pub evaluate_case(case_id: str)` | `{"case_id": "C-001"}` |
| `def:pub freeze_proposal(patch_id: str)` | `{"patch_id": "..."}` |
| `def:pub run_probe(goal: str)` | `{"goal": "..."}` |
| `def:pub engine_status` *(no parameters)* | `{}` |

**There is no `{"args": [...]}` envelope.** Sending one is a 422 on every endpoint that takes a
parameter, because `args` is not a declared parameter name and the real one is then missing. The
zero-parameter endpoints appear to accept `{"args": [...]}` only because they ignore the body
entirely — they accept any JSON object, including `{}`. Do not read that as a second calling
convention; there is one convention, and `{}` is what the fixture loop above sends.

### What an error looks like — 422 vs. a domain refusal

These are two different things and they are easy to confuse:

- **HTTP 422 means the request never reached the engine.** A required field is missing, or a field
  has the wrong JSON type. The body is FastAPI's `{"detail": [...]}` schema report, naming the
  offending field. It describes *the request*, not the state of the run, and it discloses nothing
  beyond the parameter names this contract already publishes.
- **A refused *operation* is HTTP 200 with the normal envelope.** Lifecycle violations are answers,
  not errors: the engine returns the endpoint's own return type with the refusal stated in a field.
  Freezing an unstaged patch returns a `ProposalView` with `frozen: false`, empty `sha256`, and the
  reason in `note`. Revealing before the freeze returns an `AnswerKeyView` with every answer field
  blank and the reason in `lock_reason`. An unknown `case_id` returns a `TraceView` with verdict
  `NEEDS_REVIEW`, an empty `trace`, and the reason in `reason`.

So a client must not treat "the operation was refused" as a transport failure. Check the domain
field (`frozen`, `lock_reason`, `verdict`), not the status code. The status code is 200 whenever the
engine actually ran, **including when it ran and said no** — which is the behaviour the answer-key
lock depends on.

---

## Endpoints

| Function | Argument | Returns |
|---|---|---|
| `engine_status()` | — | `EngineStatus` |
| `get_source_provenance()` | — | `SourceView` |
| `get_clause_ladder()` | — | `list[ClauseView]`, precedence order `C1 … C5` |
| `list_cases()` | — | `list[CaseView]`, seed order `C-001 … C-007` |
| `evaluate_case(case_id: str)` | `case_id` | `TraceView` |
| `replay_control_pack()` | — | `list[TraceView]`, same order as `list_cases()` |
| `run_probe(goal: str)` | `goal` | `ProbeRun` |
| `minimise_finding(case_id: str)` | `case_id` | `FindingView` |
| `stage_repair()` | — | `PatchStagingRun` |
| `list_patch_candidates()` | — | `list[PatchView]`, staging order: broad then narrow |
| `run_regression(patch_id: str)` | `patch_id` | `RegressionResult` |
| `replay_patch_cycle()` | — | `list[RegressionResult]`, broad then narrow |
| `freeze_proposal(patch_id: str)` | `patch_id` | `ProposalView` |
| `get_frozen_proposal(patch_id: str)` | `patch_id` | `ProposalView` |
| `reveal_answer_key(patch_id: str)` | `patch_id` | `AnswerKeyView` |
| `draft_repair()` | — | `PatchDraftRun` |
| `audit_counts()` | — | `AuditCounts` |

The ten below the line are **Phase 3. Everything above them is untouched** — no v1 name, argument
or field was renamed or removed.

### The order is enforced, and `list_patch_candidates()` starts empty

This is the one behavioural change most likely to surprise a panel that already worked. Candidates
are no longer seeded when the graph is built. They come from a drafted repair, and drafting is
gated on a completed 1-minimal finding:

```
minimise_finding("C-001")      a 1-minimal FindingView, found=true
  -> stage_repair()            the model drafts; Jac validates and stages TWO candidates
  -> run_regression(broad)     REJECTED, names C-003
  -> run_regression(narrow)    ACCEPTED
  -> freeze_proposal(narrow)   SHA-256
  -> reveal_answer_key(narrow) unlocked
```

Before `stage_repair()` succeeds, `list_patch_candidates()` returns `[]` and `run_regression` on
any id returns a `RegressionResult` with `rows: []` and `rejected_because` naming the missing
patch. **A blank patch panel means "not staged yet", not "loading".** Call `stage_repair()` and
render `PatchStagingRun.note` if `staged` is false.

`replay_patch_cycle()` runs the whole sequence — minimise, stage, both regressions — in one call
and is the simplest thing to wire a "run the cycle" button to.

**Patch ids now carry the drafted parameter:** `NARROW_ELIGIBLE_<days>` and
`BROAD_UNCONDITIONAL_<days>`. At the 540-day cached parameter these are byte-identical to the v1
strings, but the model picks the number, so **read the ids off `PatchStagingRun.narrow_patch_id` /
`.broad_patch_id` rather than hardcoding them.** On the local `ollama_chat/qwen3.6` backend the
model currently drafts **240**, which makes the live ids `NARROW_ELIGIBLE_240` /
`BROAD_UNCONDITIONAL_240`.

**Ordering is a guarantee, not an accident.** `get_clause_ladder()` and `list_cases()` both return
in graph edge-creation order, which is stable across runs and restarts. `replay_control_pack()[i]`
always corresponds to `list_cases()[i]`. Index-align them freely.

`evaluate_case` with an unknown id does **not** raise — it returns a `TraceView` with verdict
`NEEDS_REVIEW`, an empty `trace`, and a reason naming the missing id.

---

## Shapes

```jac
obj EngineStatus {
    has policy_citation: str;      # "8 CFR 274a.13"
    has snapshot_date: str;        # "2022-01-01"
    has clause_count: int;         # 5
    has case_count: int;           # 7
    has invariant_count: int;      # 3
    has source_sha256: str;        # 64 hex chars - show this on screen
    has llm_backend: str;          # "ollama_chat/qwen3.6"
}

obj SourceView {
    has citation: str;
    has snapshot_date: str;              # "2022-01-01" - the blind date, put it in the banner
    has source_url: str;
    has body: str;                       # the pinned regulation text, newline-separated
    has ingest_mode: str;                # "HAND_EXTRACT" | "INGESTED"
    has stripped_elements: list[str];    # ["XREF", "EFFDNOTE", "CITA"]
    has stripped_count: int;             # honestly 0 while ingest_mode is HAND_EXTRACT
    has provenance_note: str;            # says why the count is 0 - display it, do not hide it
    has body_sha256: str;
}

obj ClauseView {
    has clause_id: str;      # "C1" .. "C5" - the ladder rung id, also used in TraceView.trace
    has citation: str;       # "8 CFR 274a.13(d)(1)(i)"
    has heading: str;        # short label, safe for a 12-foot-readable rung
    has precedence: int;     # 1..5
    has text: str;           # the clause body
    has param_days: int;     # 180 on C5, 0 elsewhere - this is the number a patch changes
}

obj CaseView {
    has case_id: str;                 # "C-001"
    has label: str;                   # one-line human description
    has control_kind: str;            # see the control-pack table below
    has expected_verdict: Verdict;    # the historical answer this case pins
    has category: str;
    has renewal_category: str;
    has ead_expires_on: str;          # ISO date
    has renewal_filed_on: str;        # ISO date, "" = never filed
    has as_of: str;                   # ISO date the check is run *as of* - never "today"
    has renewal_pending: bool;
    has renewal_denied: bool;
    has continuing_eligibility: str;  # "yes" | "no" | "unknown"
    has notes: str;
}

obj StepView {
    has clause_id: str;
    has citation: str;
    has heading: str;
    has status: ClauseStatus;   # "PASS" | "FAIL" | "INDETERMINATE"
    has reason: str;            # human-readable, already formatted - render verbatim
}

obj TraceView {
    has case_id: str;
    has case_label: str;
    has policy_version: str;           # "2022-01-01"
    has verdict: Verdict;
    has trace: list[str];              # ordered visited clause ids, e.g. ["C1","C2","C3","C4","C5"]
    has first_failing_clause: str;     # "" when nothing failed
    has reason: str;                   # the deciding reason - the one sentence to put on screen
    has steps: list[StepView];         # same length and order as `trace`
    has outcome_id: str;               # e.g. "C-001@2022-01-01#3" - the persisted audit id
    has evaluated_as_of: str;
}

obj Hypothesis {
    has defect_pattern: str;    # e.g. "TEMPORAL_DEADLOCK"
    has clause_id: str;         # the clause the model claims is at fault
    has statement: str;         # one sentence
    has probe_case_id: str;
}

obj ProbeRun {
    has attempt_id: str;         # "A1", "A2", ... persisted across the demo
    has goal: str;
    has hypothesis: Hypothesis;
    has tool_calls: list[str];   # in order, e.g. ["list_seeded_cases()", "evaluate_case(C-001)"]
    has trace: TraceView;        # what the walker independently found
    has confirmed: bool;         # walker agrees with the hypothesis
    has agent_status: str;       # "MODEL" | "FALLBACK_DETERMINISTIC"
    has agent_note: str;         # "" unless the ReAct loop stalled
}
```

## Phase 3 shapes — minimisation, patches, regression, freeze, answer key

```jac
obj FactView {
    has fact_id: str;              # "renewal_filed_on"
    has value: str;                # "2021-07-15"
    has kept: bool;                # True = load-bearing, in the minimal set
    has verdict_without_it: str;   # what deleting it does to the violation
}

obj FindingView {
    has finding_id: str;                  # "F-C-001"
    has case_id: str;
    has violated_invariant: str;          # "I1"
    has invariant_heading: str;
    has summary: str;                     # one paragraph, render verbatim
    has original_facts: list[str];        # 11 entries, "key=value", fixed order
    has removed_facts: list[str];         # 4 entries - NOT load-bearing
    has minimal_facts: list[str];         # 7 entries - the 1-minimal set
    has removal_order: list[str];         # the fixed order deletion was tried in
    has minimality_checks: list[str];     # "renewal_pending: violation gone"
    has facts: list[FactView];            # original_facts joined to kept/why
    has one_minimal: bool;                # True - every surviving fact re-checked
    has evaluations: int;                 # 19 - real Evaluate spawns, show it
    has found: bool;                      # False = no violation, see `note`
    has note: str;                        # "" when found
    has first_failing_clause: str;        # "C5" - the rung the violation died on
}

obj PatchView {
    has patch_id: str;                    # "BROAD_UNCONDITIONAL_<days>" | "NARROW_ELIGIBLE_<days>"
    has kind: str;                        # "BROAD_UNCONDITIONAL" | "NARROW_PARAM"
    has target_clause_id: str;            # "C5" on both
    has target_citation: str;             # "8 CFR 274a.13(d)(3)"
    has proposed_text: str;
    has proposed_param_days: int;         # the drafted parameter, same on both
    has bypasses_predecessors: bool;      # True only on the broad one
    has rationale: str;
    has status: PatchStatus;
    has rejected_because: str;            # "" unless REJECTED
    has origin: str;                      # "MODEL_DRAFT" | "DERIVED_BROAD" | "FALLBACK_CACHED"
    has finding_id: str;                  # "F-C-001" - the counterexample behind it
    has derived_from_patch_id: str;       # set on the broad one only
    has is_temporary: bool;               # False - a parameter change is permanent
    has filing_window: str;               # "" - no window
    has resumes_lapsed_authorizations: bool;   # False - prospective only
}

obj PatchStagingRun {
    has staged: bool;                     # False = nothing staged, read `note`
    has origin: str;                      # narrow candidate's origin, see PatchView
    has draft: PatchDraft;                # the draft AS DRAFTED — see below
    has draft_status: str;                # "MODEL" | "FALLBACK_CACHED"
    has draft_note: str;                  # why it fell back, "" on the model path
    has validation_errors: list[str];     # every reason a draft was refused
    has finding_id: str;
    has narrow_patch_id: str;             # read the id from here, do not hardcode
    has broad_patch_id: str;
    has patches: list[PatchView];         # both, staging order
    has note: str;
    has receipt_id: str;                  # NEW — "S-F-C-001", the staging receipt
}

obj AuditCounts {
    has outcomes: int;                    # 7 after a control replay - must NOT move on a dry run
    has attempts: int;
    has findings: int;
    has patches: int;
    has frozen_proposals: int;
}

obj RegressionRow {
    has case_id: str;
    has label: str;
    has control_kind: str;
    has expectation: str;                 # see the table below
    has baseline_verdict: Verdict;
    has baseline_first_failing: str;
    has baseline_trace: list[str];
    has patched_verdict: Verdict;
    has patched_first_failing: str;
    has patched_trace: list[str];
    has patched_reason: str;
    has changed: bool;                    # baseline_verdict != patched_verdict
    has ok: bool;                         # the row satisfies its expectation
    has note: str;                        # pre-formatted - render verbatim
}

obj RegressionResult {
    has patch_id: str;
    has patch_kind: str;
    has status: PatchStatus;
    has accepted: bool;
    has rows: list[RegressionRow];        # 7, in list_cases() order
    has target_case_id: str;              # "C-001"
    has target_flipped: bool;
    has first_escaped_control: str;       # "C-003" on the broad patch, "" on the narrow
    has rejected_because: str;
    has failure_count: int;               # 4 on the broad patch, 0 on the narrow
    has authoritative_param_days: int;    # 180 — ALWAYS. Put it on screen.
    has policy_version: str;
}

obj ProposalView {
    has proposal_id: str;                 # "P-NARROW_ELIGIBLE_540"
    has patch_id: str;
    has finding_id: str;
    has frozen: bool;                     # False = refused, see `note`
    has canonical_payload: str;           # the exact bytes that were hashed
    has sha256: str;                      # 64 hex chars, "" when not frozen
    has note: str;
}

obj AnswerKeyView {
    has unlocked: bool;
    has lock_reason: str;                 # populated ONLY when locked
    has citation: str;                    # "87 FR 26614"
    has published_on: str;                # "2022-05-04"
    has title: str;
    has summary: str;
    has amended_param_days: int;          # 540
    has proposed_param_days: int;         # whatever the engine actually proposed
    has proposed_clause_id: str;          # "C5"
    has parameter_match: bool;
    has scope_match: bool;                # NOW FALSE - see the grading section below
    has comparison: str;
    has claim_label: str;                 # "one historical retrodiction" — quote it exactly
    has caveat: str;                      # render in full, do not truncate
    has proposal_sha256: str;
    # --- the four graded dimensions, reported separately
    has eligibility_mechanism_match: bool;    # True
    has codification_match: bool;             # False
    has temporal_scope_match: bool;           # False
    has matched: list[str];               # pre-formatted "dimension: detail" lines
    has missed: list[str];                # same shape - render both columns
    # --- what each side did, so the grade can be checked on screen
    has amended_paragraph: str;           # "8 CFR 274a.13(d)(5)"
    has proposed_paragraph: str;          # "8 CFR 274a.13(d)(3)"
    has amendment_mechanism: str;
    has amendment_filing_window: str;
    has amendment_resumes_lapsed: bool;   # True
    has proposal_origin: str;             # "MODEL_DRAFT" | "FALLBACK_CACHED" — show it
    has blinding_mode: str;               # "SOURCE_BLIND" — never say "training cutoff"
}

obj PatchDraft {
    has target_clause_id: str;
    has kind: str;
    has proposed_param_days: int;
    has proposed_text: str;
    has rationale: str;
}

obj PatchDraftRun {
    has draft: PatchDraft;
    has draft_status: str;                # "MODEL" | "FALLBACK_CACHED"
    has draft_note: str;
    has agrees_with_staged: bool;
    has staged_patch_id: str;             # "NARROW_ELIGIBLE_540"
}
```

### `RegressionRow.expectation`

| value | meaning | which cases |
|---|---|---|
| `TARGET_MUST_FLIP` | must become `ELIGIBLE` under the patch | `C-001` |
| `MUST_STAY_ELIGIBLE` | was eligible, must remain so | `C-002`, `C-007` |
| `MUST_STAY_DENIED` | invalid control — must remain denied | `C-003`, `C-004`, `C-005` |
| `MUST_STAY_NEEDS_REVIEW` | unknown must never become approval | `C-006` |

### The two regression outcomes, pinned

Both are asserted in `engine_core.test.jac`. If the UI shows anything else, the UI is wrong.

| patch | result | `first_escaped_control` | rows not ok |
|---|---|---|---|
| the broad candidate | **REJECTED** | **`C-003`** | `C-003`, `C-004`, `C-005`, `C-006` |
| the narrow candidate | **ACCEPTED** | `""` | none — only `C-001` changes |

**A flip is a movement, not a destination.** `target_flipped` is true only when the target was
`DENIED` under the pinned rule **and** `ELIGIBLE` under the patch, and acceptance additionally
requires that the target row was actually compared. A target that was already eligible produces
`ok=false` with a note beginning *"no flip to claim"*.

### Minimise and Regress are dry runs — nothing they evaluate is written down

`minimise_finding` and `run_regression` persist **zero** `Outcome` nodes. The minimiser's 19 probes
and the regression's 14 traversals per patch all run detached from the audit trail, and a patched
(overlay) traversal can never write an `Outcome` at all — a counterfactual must not sit in the
record wearing the same clothes as a real adjudication.

`audit_counts()` is how you show that on screen: snapshot it either side of the call and put the
unchanged `outcomes` number next to the result. `evaluate_case` and `replay_control_pack` still
write, because those are real adjudications.

Under the broad patch the waived rungs are **still walked and still returned**, marked as passing
with a reason naming the patch — so `C-003.patched_trace` is `["C1","C2","C3","C4","C5"]` where its
baseline was `["C1"]`. Render those rungs as *waived*, not as genuinely satisfied.

`authoritative_param_days` is `180` on **both** results. That is the point: a staged patch is
evaluated through an overlay and never written to the `Clause` node. Show the number.

### The gates between the steps

The order is in the endpoints section above. `reveal_answer_key` refuses in **five** situations,
and a refusal returns **every answer-key field blank** with `lock_reason` set:

| situation | `lock_reason` says |
|---|---|
| unknown `patch_id` | no staged patch under that id |
| status `STAGED` | run the regression first |
| status `REJECTED` | why the regression rejected it |
| `ACCEPTED` but not frozen | call `freeze_proposal` first |
| **sealed digest no longer matches the graph** | **`INTEGRITY FAILURE`, naming both digests** |

**A blank `citation` means locked, not loading.** Render `lock_reason`.

That last row is new and it is not decorative. `reveal_answer_key` rebuilds the canonical payload
from the live finding, clause and patch and re-hashes it before opening anything. If the recomputed
digest does not reproduce the sealed one, the key stays shut — a retrodiction you can edit after
sealing is not a retrodiction.

### `freeze_proposal` is append-only

It refuses on anything not `ACCEPTED`, and on an accepted patch whose finding is missing or is not
a completed 1-minimal counterexample. Beyond that there are exactly three outcomes:

| state | result |
|---|---|
| not sealed yet | mints the seal, `frozen=true` |
| sealed, data unchanged | returns the **existing** receipt, identical `sha256` — idempotent |
| sealed, data changed | **`frozen=false`**, `note` starts `REFUSED` and names both digests; the stored receipt is **not** overwritten |

**Canonical payload `v3`** (was `v2`). The first line of `canonical_payload` is the literal
`trapdoor/proposal/v3`, and the rule for what it covers is now structural rather than a hand-picked
list: **every** field of the `Finding`, **every** field of the target `Clause`, and **every** field
of the `PatchCandidate` except the seal itself. Fifteen keys were added — `finding_summary`,
`original_facts`, `removed_facts`, `removal_order`, `minimality_checks`, `target_clause_heading`,
`target_clause_precedence`, `target_clause_test_key`, `target_clause_fail_verdict`,
`target_clause_text`, `patch_status`, `patch_finding_id`, `patch_derived_from_patch_id`,
`patch_rejected_because`, `patch_rationale`. No `v2` key was renamed or removed.

Why it moved: `reveal_answer_key` reads `Clause.test_key` live and the answer key grades
`same_subject` on it, so under `v2` that field could be edited after the freeze and change the
reported comparison **without moving the digest**. `PatchCandidate.rationale` and
`PatchCandidate.finding_id` are provenance the screen asserts about a sealed proposal and were
likewise uncovered.

**Every proposal SHA-256 from before this change is stale** — the payload bytes changed, so the
digest did. It is a commitment to one specific proposal, **not a constant**: a different drafted
parameter is a different proposal and hashes differently. Do not caption the hash as a fixed value
the demo should always reproduce, and do not pin a `sha256` in a fixture.

### Claim discipline is part of the contract

`AnswerKeyView.claim_label` is the string `"one historical retrodiction"`. Render it verbatim and
render `caveat` in full. **Do not caption this as a hit rate, an accuracy figure, or a success
rate** — there is one case and no denominator, and `engine_core.test.jac` asserts those words never appear
in the claim label.

**The comparison is graded on four dimensions and it is a partial match, not a hit.** The earlier
version of this contract was wrong about the amendment. 87 FR 26614 did **not** raise the 180-day
figure in `(d)(1)` or `(d)(3)`. It added a **new temporary paragraph `(d)(5)`** that overrode them,
**retained `(d)(1)` in full**, gated the increase behind a **filing window** (properly filed on or
before **2023-10-26** — the last day of the 18-month period beginning 2022-05-04, including
applications filed earlier and still pending on that date), and **resumed employment authorization
for people whose 180-day extension had already lapsed**. Trapdoor proposes a permanent, in-place
rewrite of `(d)(3)`.

Ground truth for every value above is the GPO print of 87 FR 26614:
<https://www.govinfo.gov/content/pkg/FR-2022-05-04/pdf/2022-09539.pdf>. **The window ends 2023, not
2022** — `AnswerKeyView.amendment_filing_window` said `2022-10-26` until the integrity correction
recorded in the changelog below, and any P2 fixture or caption carrying that date must be
regenerated.

| dimension | field | value | why |
|---|---|---|---|
| parameter | `parameter_match` | depends on the draft | 540 vs 540 matches; the local model currently drafts 240, which does not |
| eligibility mechanism | `eligibility_mechanism_match` | **True** | the proposal leaves every `(d)(1)` condition in force, and so did DHS |
| codification | `codification_match` | **False** | DHS added a temporary `(d)(5)`; the proposal rewrites `(d)(3)` |
| temporal scope | `temporal_scope_match` | **False** | permanent, no filing window, no revival of lapsed grants |

`scope_match` is the conjunction of the last three and is therefore **`False`**. It was `True`
before this correction. **P2 must re-render that cell**, and should render `matched` and `missed`
as two columns rather than reducing the result to a single tick.

**Say "source-blind", never "training-cutoff-blind".** `blinding_mode` is the string
`"SOURCE_BLIND"`. What is controlled is the corpus and the tool grant; the model's training data is
not controlled and very likely contains the 2022 rule. A matching parameter may be recall, and the
`caveat` says so — which is exactly why `proposal_origin` belongs on screen.

`PatchDraftRun` is **no longer decorative.** The model's typed draft, once deterministic validation
accepts it, *is* the staged narrow candidate that `run_regression` runs and `freeze_proposal`
hashes. `agrees_with_staged` now asserts identity rather than coincidence. If
`draft_status != "MODEL"` — or `PatchView.origin` is `FALLBACK_CACHED` — show `draft_note`: a
fallback must never read as a model success, same rule as `ProbeRun.agent_status`.

### Staging is backed by an append-only receipt

`stage_repair()` writes one `StagingReceipt` the first time it drafts, and `PatchStagingRun.receipt_id`
names it (`"S-F-C-001"`). The receipt holds **the typed draft exactly as it arrived**, the
deterministic validation verdict and its errors, the fallback note, the chosen origin, and the two
staged ids. It is written once and never rewritten.

Two consequences P2 must render correctly:

1. **`PatchStagingRun.draft` is the draft as drafted, not the candidate that shipped.** On the model
   path they are the same object's values. **On a refused-draft run they differ** — `draft` is what
   the model asked for (which may be a `BROAD_UNCONDITIONAL` on the wrong rung), while `patches` and
   `narrow_patch_id` carry the cached candidate that shipped instead. Render them as two things:
   *"drafted"* and *"staged"*. Do not label `draft` as the proposal.
2. **`agrees_with_staged` can now legitimately be `false`.** It compares the receipt's recorded draft
   against the staged `PatchCandidate` on all five fields — target, kind, parameter, text and
   **rationale** — from two independent sources. It was previously computed by rebuilding the draft
   *from* that same patch, so it agreed by construction and skipped `rationale` entirely. A `false`
   on a `FALLBACK_CACHED` run is the correct, informative answer: the model's draft is not what is
   being regressed.

Repeat `stage_repair()` calls return every one of those evidence fields **verbatim** from the
receipt — nothing is re-drafted and nothing is reconstructed from the graph. Only `note` changes, to
say the run was read back rather than performed.

What the model still cannot do, enforced in Jac rather than by prompt: it cannot pick which clause
is amended (only the rung the counterexample failed at), cannot author a `BROAD_UNCONDITIONAL`
candidate, cannot write a `Clause`, and cannot move a `PatchStatus`. `authoritative_param_days` is
**`180` on both results, always.**

### Demo mode — `TRAPDOOR_DRAFT_MODE`, opt-in, environment only

**No endpoint, argument, return type, field or enum value changes. P2 needs no client change.** One
environment variable decides whether this engine calls a model at all:

| value | behaviour |
|---|---|
| unset, or `live` | the byLLM drafting path and the ReAct probe, exactly as documented above |
| `cached` | **no model call is made** — not attempted, not timed out, no output consumed |

Default is `live`, and only the exact string `cached` (trimmed, case-insensitive) selects the mode —
a typo falls through to the live model on purpose, because quietly switching the model off is the
worse failure.

Cached mode is not a shortcut *through* the engine. The cached 540-day candidate still clears
`validate_draft`, is staged by `stage_pair`, is regressed against all seven controls, is sealed by
the append-only `freeze_proposal` under canonical payload `v3`, and has its digest re-verified before
`reveal_answer_key` opens anything. Every gate documented above is the gate that ran.

What changes is **provenance**, reported in the vocabulary these views already had — so render it the
way you already render a fallback:

- `PatchStagingRun.origin` and `PatchView.origin` (narrow) → `"FALLBACK_CACHED"`
- `PatchStagingRun.draft_status` and `PatchDraftRun.draft_status` → `"FALLBACK_CACHED"`
- `AnswerKeyView.proposal_origin` → `"FALLBACK_CACHED"`
- `ProbeRun.agent_status` → `"FALLBACK_DETERMINISTIC"`, with `tool_calls == []`
- `draft_note` and `agent_note` state in words that no model call was made and name the mode

`receipt_id` is still `"S-F-C-001"`, `draft` and the staged candidate are still two records read from
two places, and the ids are still `NARROW_ELIGIBLE_540` / `BROAD_UNCONDITIONAL_540` — read them off
`PatchStagingRun`. Because the cached parameter is 540, `reveal_answer_key` grades **`PARTIAL MATCH
on 2 of 4`**, the same as the live-540 run and unlike the live-240 run.

`EngineStatus.llm_backend` is unchanged and still names the **configured** backend. It is not a claim
that a call was made — `draft_status` and `agent_status` are the fields that say that.

### Enums arrive as plain strings

Verified over the wire. These are `str`-based enums, so JSON gives you the bare string — no
`.value`, no object wrapper.

| Field | Values |
|---|---|
| `verdict` | `"ELIGIBLE"` · `"DENIED"` · `"NEEDS_REVIEW"` |
| `status` (`StepView`) | `"PASS"` · `"FAIL"` · `"INDETERMINATE"` |
| `agent_status` | `"MODEL"` · `"FALLBACK_DETERMINISTIC"` |
| `status` (`PatchView`, `RegressionResult`) | `"STAGED"` · `"ACCEPTED"` · `"REJECTED"` |
| `draft_status` | `"MODEL"` · `"FALLBACK_CACHED"` |

---

## The seeded control pack

Seven cases, fixed ids, fixed answers. **These are what the results matrix renders.** Every one of
them is asserted in `engine_core.test.jac`, so if the UI shows something different, the UI is wrong.

| case_id | control_kind | verdict | first failing | what it is |
|---|---|---|---|---|
| `C-001` | `GAP_VICTIM` | `DENIED` | **`C5`** | **The defect.** Filed early, right category, still eligible — denied on day 195 of a 180-day extension. |
| `C-002` | `INSIDE_WINDOW` | `ELIGIBLE` | — | Day 75 of the extension. Must stay eligible under any repair. |
| `C-003` | `UNTIMELY_FILING` | `DENIED` | `C1` | Filed 19 days late. Anti-fraud control — must stay denied. |
| `C-004` | `INELIGIBLE_CATEGORY` | `DENIED` | `C4` | Category needs an underlying application adjudicated first. Anti-fraud control. |
| `C-005` | `CATEGORY_SWITCH` | `DENIED` | `C2` | Renewal filed under a different category. Anti-fraud control. |
| `C-006` | `INDETERMINATE` | `NEEDS_REVIEW` | `C3` | Class eligibility not recorded. Unknown never becomes silent approval. |
| `C-007` | `STILL_VALID` | `ELIGIBLE` | — | EAD still inside its printed validity. Baseline eligible case. |

The trace lengths differ on purpose — the walker **stops at the first failing clause**, so `C-003`
returns `["C1"]`, `C-005` returns `["C1","C2"]`, `C-004` returns `["C1","C2","C3","C4"]`, and
`C-001` returns all five. The ladder must render unvisited rungs as neutral, not as passing.

### The clause ladder, as the section actually numbers it

| clause | citation | what it tests |
|---|---|---|
| `C1` | `8 CFR 274a.13(d)(1)(i)` | renewal properly filed **before** the EAD expired |
| `C2` | `8 CFR 274a.13(d)(1)(ii)` | renewal in the **same** employment authorization category |
| `C3` | `8 CFR 274a.13(d)(1)(iii)` | class eligibility **continues** notwithstanding expiration |
| `C4` | `8 CFR 274a.13(d)(1)(iii)` | category needs **no prerequisite adjudication** of an underlying application |
| `C5` | `8 CFR 274a.13(d)(3)` | extension terminates at the **earlier** of denial or 180 days |

**`C3` and `C4` share a citation, and that is correct.** Paragraph (d)(1)(iii) states two
independent conditions in one sentence; splitting them across two rungs is what lets the trace say
*which* of the two a case failed. Do not de-duplicate them in the UI.

**There is no `(d)(1)(iv)`.** Paragraph (d)(1) has exactly three subparagraphs. If a citation
string ever contains `(d)(1)(iv)`, it is a bug — `engine_core.test.jac` asserts against it.

**The category codes (`c09`, `c33`, …) are an evaluator classification, not section text.** The
section states the (d)(1)(iii) condition qualitatively and defers the category list to USCIS
publication. `C4`'s `steps[i].reason` says so in-line; render it verbatim and never caption the
codes as quoted from 274a.13.

---

## Panel wiring

| Panel | Call | Notes |
|---|---|---|
| **Clause ladder** | `get_clause_ladder()` once; `evaluate_case(id)` per selection | Light `trace` rungs in order. Paint `first_failing_clause` red. Rungs not in `trace` are *unvisited*, not passed. `steps[i].reason` is pre-formatted — render it verbatim. |
| **Results matrix** | `list_cases()` + `replay_control_pack()` | Index-aligned. Compare `CaseView.expected_verdict` to `TraceView.verdict`. |
| **Agent activity log** | `run_probe(goal)` | Stream `tool_calls` in order. If `agent_status != "MODEL"`, show `agent_note` — a fallback must never read as an agent success. |
| **Minimised finding** | `minimise_finding("C-001")` | Render `facts` in order; `kept=false` rows are the ones the minimiser deleted. `summary` and each `verdict_without_it` are pre-formatted. Put `evaluations` on screen — 19 real walker runs is the claim, and `audit_counts().outcomes` beside it is unchanged. |
| **Patch diff** | `stage_repair()` **first**, then `run_regression(id)` | `list_patch_candidates()` is `[]` until staging succeeds — render `PatchStagingRun.note`, not a spinner. Rejected (broad) in red above accepted (narrow) in green. `rejected_because` names `C-003`. Show `origin` on the narrow one. |
| **Results matrix, after** | `RegressionResult.rows` | Index-aligned with `list_cases()`. `changed` marks the one row that moved. Show `authoritative_param_days` (180) beside it. |
| **Frozen proposal** | `freeze_proposal(id)` | Show `sha256` at 12-foot size. `canonical_payload` is the receipt — offer it, do not hide it. `frozen=false` with a `REFUSED` note means the data moved under the seal; render the note. |
| **Answer key** | `reveal_answer_key(id)` | Locked until accepted **and** frozen **and** the digest still verifies. `unlocked=false` → render `lock_reason`; a blank `citation` is not "loading". When unlocked, render `matched` and `missed` as two columns, put `proposal_origin` and `blinding_mode` on screen, and render `claim_label` and `caveat` unedited. Do not reduce four dimensions to one tick. |
| **Audit ledger** | `audit_counts()` | Snapshot before and after the minimiser and the regression. `outcomes` not moving is the dry-run proof. |
| **Source banner** | `get_source_provenance()` | `"Snapshot: {snapshot_date} · amendment cross-references stripped at ingest"`, plus `body_sha256`. While `ingest_mode == "HAND_EXTRACT"`, also show `provenance_note`. |

---

## Fixtures

P2 builds against fixtures, not a running engine. Regenerate them any time with the engine running
on port 8000:

```bash
for fn in engine_status get_source_provenance get_clause_ladder list_cases replay_control_pack; do
  curl -s -X POST "http://localhost:8000/function/$fn" \
    -H "Content-Type: application/json" -d '{}' > "fixtures/api/$fn.json"
done
curl -s -X POST http://localhost:8000/function/evaluate_case \
  -H "Content-Type: application/json" -d '{"case_id":"C-001"}' > fixtures/api/evaluate_case_C-001.json
```

Start the engine API without bundling a client:

```bash
jac start --no-client        # note the hyphen; --no_client is not a flag
```

---

## Changelog

| When | Change |
|---|---|
| 11:20, 26 Jul | **v1 frozen.** Six deterministic endpoints and their shapes. `run_probe` listed as PROVISIONAL. |
| **~11:50, 26 Jul** | **Source-fidelity correction. No shape changed; five field *values* did.** The clause ladder was checked against the GPO print edition of 8 CFR revised as of 1 January 2022 and was wrong in two ways: the first four rungs were in the wrong order, and `C4` cited **`8 CFR 274a.13(d)(1)(iv)`, a subparagraph that does not exist**. Corrected per the table above. (Timestamp corrected from ~13:40 against commit `cc9f0c3`, *fix: correct the clause ladder against the real 1 Jan 2022 section text*, 11:50 PDT.) **What P2 must re-render:** the `first failing` column of the control table (`C-003` `C3`→**`C1`**, `C-004` `C1`→**`C4`**, `C-006` `C4`→**`C3`**; `C-001`, `C-002`, `C-005`, `C-007` unchanged), and the trace lengths (`C-003` is now the one-rung trace, `C-004` is four rungs). `ClauseView.citation`, `.heading` and `.text` changed for `C1`–`C5`; `C3` and `C4` now share `(d)(1)(iii)` on purpose. `SourceView.body` is now the full operative paragraph (d) transcribed from the print edition, so `body_sha256` / `EngineStatus.source_sha256` moved to `b6a65334…`, and `source_url` now points at the govinfo PDF rather than the eCFR versioner API. `CaseView.label` and `.notes` for `C-004` were reworded. **Regenerate `fixtures/api/*`.** |
| ~12:00, 26 Jul | `run_probe` promoted from provisional to frozen. `ProbeRun` gained **`agent_status`** and **`agent_note`** so a stalled ReAct loop is visible on screen instead of silently reading as an agent success. **Additive only — nothing was renamed or removed.** |
| **~12:14, 26 Jul** | **Phase 3 — additive only.** Eight new `def:pub` endpoints and their view shapes (`FindingView`, `FactView`, `PatchView`, `RegressionRow`, `RegressionResult`, `ProposalView`, `AnswerKeyView`, `PatchDraft`, `PatchDraftRun`), plus one new string enum `PatchStatus` (`"STAGED"`/`"ACCEPTED"`/`"REJECTED"`) and `draft_status` (`"MODEL"`/`"FALLBACK_CACHED"`). **No v1 endpoint, field or enum value was renamed, removed or reordered** — `TraceView`, `ClauseView`, `CaseView`, `StepView`, `SourceView`, `EngineStatus` and `ProbeRun` are byte-identical to v1. Existing `fixtures/api/*` for the v1 endpoints stay valid apart from the ~11:50 value changes above. (Timestamp corrected from ~13:55 against commit `31efb89`, *docs: publish the Phase 3 contract additions for P2*, 12:14 PDT.) |
| **13:19, 26 Jul** | **Phase 3 integrity correction. Shapes additive; four behaviours changed and P2 must re-render.** (1) **The model's draft is now the patch under test.** `stage_repair()` drafts through byLLM, validates deterministically, and stages that draft as the candidate `run_regression` runs and `freeze_proposal` hashes; the broad candidate is derived by Jac from the same draft. `PatchDraftRun` is no longer decorative and `agrees_with_staged` asserts identity. (2) **`list_patch_candidates()` returns `[]` until `stage_repair()` succeeds**, and `run_regression` on an unstaged id refuses — a blank patch panel is "not staged", not "loading". Patch ids are now `NARROW_ELIGIBLE_<days>` / `BROAD_UNCONDITIONAL_<days>`; **read them off `PatchStagingRun`**, and note the local model currently drafts **240**, not 540. (3) **`AnswerKeyView.scope_match` moved `True` → `False`** — the comparison is now graded on four dimensions against what 87 FR 26614 actually did (new temporary `(d)(5)`, `(d)(1)` retained, filing window, lapsed authorizations resumed), and `blinding_mode` is `SOURCE_BLIND`. (4) **`freeze_proposal` is append-only** — changed data now returns `frozen=false` with a `REFUSED` note instead of silently re-sealing, and `reveal_answer_key` re-verifies the digest and can return `INTEGRITY FAILURE`. **Additive:** `stage_repair()`, `audit_counts()`, `PatchStagingRun`, `AuditCounts`; `PatchView` +6 fields, `FindingView` +1, `AnswerKeyView` +11. **Nothing was renamed, removed or reordered.** Also: `minimise_finding` and `run_regression` now persist zero `Outcome` nodes. |
| **~14:10, 26 Jul** | **P1 integrity correction. One value corrected, two behaviours changed, one field added — nothing renamed, removed or reordered.** **(1) Corrected value.** `AnswerKeyView.amendment_filing_window` ends **`2023-10-26`**, not `2022-10-26`; `.summary` says *26 October 2023*. The 18-month window opened 4 May 2022 and closed 26 October 2023 — read off the GPO print of 87 FR 26614. **Regenerate any fixture or caption carrying the old date.** **(2) `AnswerKeyView.comparison` and `.caveat` are now derived, not fixed.** Both used to state that the parameter and the eligibility mechanism agree whatever the booleans said, which was false on the live 240-day draft. Both are now assembled from `matched`/`missed`: the headline count, the verdict sentence, the proposal's own shape clause and the recall-vs-reasoning sentence all follow the grade. **The strings changed; render them verbatim and never restate the count yourself.** Live 240 reads *PARTIAL MATCH on 1 of 4*; the cached 540 fallback reads *2 of 4*. **(3) Canonical payload `v2` → `v3`.** Fifteen keys added so the seal covers every field of the finding, the target clause and the patch — including `Clause.test_key`, which `reveal_answer_key` reads live and grades on. **Every proposal `sha256` recorded before this change is stale.** Full list in *`freeze_proposal` is append-only* above. **(4) Additive:** `PatchStagingRun.receipt_id` (`"S-F-C-001"`), backed by a new append-only `StagingReceipt` graph node. `PatchStagingRun.draft` now carries **the draft as drafted** — on a refused-draft run that is the *refused* draft, not the cached candidate that shipped — and `PatchDraftRun.agrees_with_staged` compares that independent record against the staged patch on all five fields including `rationale`, so it can legitimately be `false`. Repeat `stage_repair()` returns the recorded evidence verbatim. Render *drafted* and *staged* as two things. **No endpoint, field or enum value was renamed, removed or reordered.** Engine suite 41/41. |
| **~15:30, 26 Jul** | **Demo mode — additive behaviour, zero shape change.** New environment variable `TRAPDOOR_DRAFT_MODE`. Unset or `live` is the default and behaves exactly as every row above describes. `cached` makes no model call at all, on both the drafting path and the probe, while still running deterministic validation, staging, both regressions, the append-only `v3` freeze and the digest re-check. It reports itself through existing fields only — `origin` / `draft_status` `"FALLBACK_CACHED"`, `agent_status` `"FALLBACK_DETERMINISTIC"`, `tool_calls` `[]`, and `draft_note` / `agent_note` saying no model was called. `receipt_id` stays `"S-F-C-001"`, ids stay `NARROW_ELIGIBLE_540` / `BROAD_UNCONDITIONAL_540`, and the answer key grades `PARTIAL MATCH on 2 of 4`. **No endpoint, argument, return type, field or enum value was added, renamed, removed or reordered, and P2 needs no client change.** Full note in *Demo mode* above. Engine suite 47/47, identical under `TRAPDOOR_DRAFT_MODE` unset, `live` and `cached`. |
