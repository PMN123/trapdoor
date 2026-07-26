# The walker contract — v1, FROZEN

**P1 owns this file. P2 reads it and never edits it.** It is the single source of truth for the
seam between the engine and the client. `TEAM_SPLIT.md` requires it to exist before 11:30; it was
frozen at **11:20 on 26 July 2026** and has moved once since (see the changelog at the bottom).

The canonical copy lives in the docstring at the top of [`main.jac`](../main.jac#L10). This file is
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
| `list_patch_candidates()` | — | `list[PatchView]`, staging order: broad then narrow |
| `run_regression(patch_id: str)` | `patch_id` | `RegressionResult` |
| `replay_patch_cycle()` | — | `list[RegressionResult]`, broad then narrow |
| `freeze_proposal(patch_id: str)` | `patch_id` | `ProposalView` |
| `get_frozen_proposal(patch_id: str)` | `patch_id` | `ProposalView` |
| `reveal_answer_key(patch_id: str)` | `patch_id` | `AnswerKeyView` |
| `draft_repair()` | — | `PatchDraftRun` |

The eight below the line are **Phase 3, added ~13:55 on 26 July. Everything above them is
untouched** — no v1 name, argument or field was renamed or removed.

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
}

obj PatchView {
    has patch_id: str;                    # "BROAD_UNCONDITIONAL_540" | "NARROW_ELIGIBLE_540"
    has kind: str;                        # "BROAD_UNCONDITIONAL" | "NARROW_PARAM"
    has target_clause_id: str;            # "C5" on both
    has target_citation: str;             # "8 CFR 274a.13(d)(3)"
    has proposed_text: str;
    has proposed_param_days: int;         # 540 on both
    has bypasses_predecessors: bool;      # True only on the broad one
    has rationale: str;
    has status: PatchStatus;
    has rejected_because: str;            # "" unless REJECTED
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
    has proposed_param_days: int;         # 540
    has proposed_clause_id: str;          # "C5"
    has parameter_match: bool;
    has scope_match: bool;
    has comparison: str;
    has claim_label: str;                 # "one historical retrodiction" — quote it exactly
    has caveat: str;                      # render in full, do not truncate
    has proposal_sha256: str;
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

Both are asserted in `main.test.jac`. If the UI shows anything else, the UI is wrong.

| patch | result | `first_escaped_control` | rows not ok |
|---|---|---|---|
| `BROAD_UNCONDITIONAL_540` | **REJECTED** | **`C-003`** | `C-003`, `C-004`, `C-005`, `C-006` |
| `NARROW_ELIGIBLE_540` | **ACCEPTED** | `""` | none — only `C-001` changes |

Under the broad patch the waived rungs are **still walked and still returned**, marked as passing
with a reason naming the patch — so `C-003.patched_trace` is `["C1","C2","C3","C4","C5"]` where its
baseline was `["C1"]`. Render those rungs as *waived*, not as genuinely satisfied.

`authoritative_param_days` is `180` on **both** results. That is the point: a staged patch is
evaluated through an overlay and never written to the `Clause` node. Show the number.

### The order the demo runs, and the gates between the steps

```
minimise_finding("C-001")
  -> run_regression("BROAD_UNCONDITIONAL_540")   REJECTED, names C-003
  -> run_regression("NARROW_ELIGIBLE_540")       ACCEPTED
  -> freeze_proposal("NARROW_ELIGIBLE_540")      SHA-256
  -> reveal_answer_key("NARROW_ELIGIBLE_540")    unlocked
```

`reveal_answer_key` refuses in four situations, and a refusal returns **every answer-key field
blank** with `lock_reason` set:

| situation | `lock_reason` says |
|---|---|
| unknown `patch_id` | no staged patch under that id |
| status `STAGED` | run the regression first |
| status `REJECTED` | why the regression rejected it |
| `ACCEPTED` but not frozen | call `freeze_proposal` first |

**A blank `citation` means locked, not loading.** Render `lock_reason`.

`freeze_proposal` refuses on anything not `ACCEPTED`, and on an accepted patch with no minimised
finding behind it. It is idempotent — calling it twice returns the identical `sha256`.

### Claim discipline is part of the contract

`AnswerKeyView.claim_label` is the string `"one historical retrodiction"`. Render it verbatim and
render `caveat` in full. **Do not caption this as a hit rate, an accuracy figure, or a success
rate** — there is one case and no denominator, and `main.test.jac` asserts those words never appear
in the claim label.

`PatchDraftRun` is decorative: the model drafts a typed amendment, but `run_regression` always runs
the deterministic staged candidates. If `draft_status != "MODEL"`, show `draft_note` — a fallback
must never read as a model success, same rule as `ProbeRun.agent_status`.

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
them is asserted in `main.test.jac`, so if the UI shows something different, the UI is wrong.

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
string ever contains `(d)(1)(iv)`, it is a bug — `main.test.jac` asserts against it.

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
| **Minimised finding** | `minimise_finding("C-001")` | Render `facts` in order; `kept=false` rows are the ones the minimiser deleted. `summary` and each `verdict_without_it` are pre-formatted. Put `evaluations` on screen — 19 real walker runs is the claim. |
| **Patch diff** | `list_patch_candidates()` then `run_regression(id)` | Rejected (broad) in red above accepted (narrow) in green, per the Phase 5 brief. `rejected_because` names `C-003`. |
| **Results matrix, after** | `RegressionResult.rows` | Index-aligned with `list_cases()`. `changed` marks the one row that moved. Show `authoritative_param_days` (180) beside it. |
| **Frozen proposal** | `freeze_proposal(id)` | Show `sha256` at 12-foot size. `canonical_payload` is the receipt — offer it, do not hide it. |
| **Answer key** | `reveal_answer_key(id)` | Locked until accepted **and** frozen. `unlocked=false` → render `lock_reason`; a blank `citation` is not "loading". When unlocked, put `claim_label` and `caveat` on screen unedited. |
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
jac start main.jac --no-client        # note the hyphen; --no_client is not a flag
```

---

## Changelog

| When | Change |
|---|---|
| 11:20, 26 Jul | **v1 frozen.** Six deterministic endpoints and their shapes. `run_probe` listed as PROVISIONAL. |
| ~12:00, 26 Jul | `run_probe` promoted from provisional to frozen. `ProbeRun` gained **`agent_status`** and **`agent_note`** so a stalled ReAct loop is visible on screen instead of silently reading as an agent success. **Additive only — nothing was renamed or removed.** |
| ~13:55, 26 Jul | **Phase 3 — additive only.** Eight new `def:pub` endpoints and their view shapes (`FindingView`, `FactView`, `PatchView`, `RegressionRow`, `RegressionResult`, `ProposalView`, `AnswerKeyView`, `PatchDraft`, `PatchDraftRun`), plus one new string enum `PatchStatus` (`"STAGED"`/`"ACCEPTED"`/`"REJECTED"`) and `draft_status` (`"MODEL"`/`"FALLBACK_CACHED"`). **No v1 endpoint, field or enum value was renamed, removed or reordered** — `TraceView`, `ClauseView`, `CaseView`, `StepView`, `SourceView`, `EngineStatus` and `ProbeRun` are byte-identical to v1. Existing `fixtures/api/*` for the v1 endpoints stay valid apart from the 13:40 value changes below. |
| ~13:40, 26 Jul | **Source-fidelity correction. No shape changed; five field *values* did.** The clause ladder was checked against the GPO print edition of 8 CFR revised as of 1 January 2022 and was wrong in two ways: the first four rungs were in the wrong order, and `C4` cited **`8 CFR 274a.13(d)(1)(iv)`, a subparagraph that does not exist**. Corrected per the table above. **What P2 must re-render:** the `first failing` column of the control table (`C-003` `C3`→**`C1`**, `C-004` `C1`→**`C4`**, `C-006` `C4`→**`C3`**; `C-001`, `C-002`, `C-005`, `C-007` unchanged), and the trace lengths (`C-003` is now the one-rung trace, `C-004` is four rungs). `ClauseView.citation`, `.heading` and `.text` changed for `C1`–`C5`; `C3` and `C4` now share `(d)(1)(iii)` on purpose. `SourceView.body` is now the full operative paragraph (d) transcribed from the print edition, so `body_sha256` / `EngineStatus.source_sha256` moved to `b6a65334…`, and `source_url` now points at the govinfo PDF rather than the eCFR versioner API. `CaseView.label` and `.notes` for `C-004` were reworded. **Regenerate `fixtures/api/*`.** |
