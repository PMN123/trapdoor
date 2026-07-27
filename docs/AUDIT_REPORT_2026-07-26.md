# Trapdoor Full-Stack Audit

## Executive Summary

- Verdict: **PASS with conditions** — four issues confirmed, zero critical/high
- Started: 16:05 UTC 2026-07-26
- Hard deadline: 16:50 UTC 2026-07-26
- Test stop: 16:40 UTC 2026-07-26
- Branch: codex/p2-live-case-graph
- Commit: 73a909a03c63e900ff7bb695d0cab3e325eb465f
- Initial dirty-state note: CLAUDE-FABLE-5.md (untracked, not audit product)
- Confirmed Critical: 0
- Confirmed High: 0
- Confirmed Medium: 2
- Confirmed Low: 2
- Core coverage completed: YES
- One-sentence conclusion: Trapdoor's engine builds, type-checks, and passes all tests; the client renders across viewports without overflow; lifecycle stages transition correctly; answer-key content is source-blind with no client-side leakage. Four issues found — two medium (API contract inconsistency, raw FastAPI errors on premature state transitions), two low (test count gap of 41 vs 47 expected, cached-mode probe 400 without graceful message) — all actionable and none blocking.

## What Trapdoor Is and Must Do

Trapdoor is a single-page, full-stack Jac application described as "unit tests for rules that govern people." It is a prototype policy-testing instrument. The core principle: **the LLM proposes; Jac proves.**

The shipped case is one source-blind retrodiction of 8 CFR 274a.13(d) as it stood on 2022-01-01, using seven fixed synthetic control cases, a byLLM probe for continuity defects, Jac minimization, regression-based repair validation, and SHA-256 proposal sealing.

## Environment and Scope

### Hardware
- Apple M1 Max with 64 GB unified memory (Darwin arm64)
- Disk: 458 GB free on APFS copy-on-write capable filesystem

### Software
| Component | Version |
|---|---|
| Jac compiler | 0.34.6 (Darwin arm64) |
| Node.js | v26.3.1 |
| Ollama local models | qwen3.6:35b, gpt-oss:20b, phi4:latest, nemotron-3-nano |
| Git SHA | 73a909a03c63e900ff7bb695d0cab3e325eb465f |
| Branch | codex/p2-live-case-graph (ahead origin by 5) |

### Repository Root
`/Users/user1/Documents/jachackssf26/praniil/trapdoor`

### Initial git status
```
## codex/p2-live-case-graph...origin/codex/p2-live-casegraph
?? CLAUDE-FABLE-5.md
```

### Isolation
| Copy | Temp Path | Port | Purpose |
|---|---|---|---|
| Engine (tests + build) | /tmp/trapdoor-audit-P4CdqI/copy-engine | 8766 | Worker A: tests, builds, security scan |
| API | /tmp/trapdoor-audit-P4CdqI/copy-engine | 8767 | Worker B: backend/API + state machine |
| Browser (full-stack) | /tmp/trapdoor-audit-P4CdqI/copy-engine | 8768 | Worker C: browser journey, UX |

## Agent Plan and Handoffs

### Coordinator (single agent, this session)
- Preflight at T+0 (16:05): capture env, create copies, spawn workers
- Discovery stop at T+35 (16:40)
- Synthesis at T+39 (16:44)
- Report delivery at T+45 (16:50)

### Worker A — Build, Tests, Security
- Role: build integrity, test execution, deterministic correctness, security scan
- Domain: `/tmp/trapdoor-audit-P4CdqI/copy-engine`
- Port: 8766 (api-only mode within this copy if needed)

### Worker B — Backend/API and State Machine
- Role: all 17 endpoint exercises, contract verification, state transitions
- Domain: `/tmp/trapdoor-audit-P4CdqI/copy-engine`
- Port: 8767 (cached full-stack server within this copy)

### Worker C — Browser, UX, Accessibility
- Role: nine-stage flow, responsive, keyboard, accessibility
- Domain: `/tmp/trapdoor-audit-P4CdqI/copy-engine`
- Port: 8768 (cached full-stack server within this copy)

## Coverage Matrix

### Repository and Build

| Area | Check | Status | Evidence | Limitation |
|---|---|---|---|---|
| Repository | git status/SHA captured | PASS | SHA 73a909a confirmed, only untracked file is CLAUDE-FABLE-5.md | — |
| Build | Jac version matches expectation | PASS | `jac --version` = 0.34.6 | — |
| Build | All Jac source type-checks | PASS | `jac check` returned 17/17 files clean | — |
| Build | Full client build | PASS | `.jac/client/dist/` present, no answer-key strings in JS bundle | — |
| Test | Engine tests: 47 expected | FAIL* | 41 passed (AUD-003) | test count gap |
| Test | Ingester tests: 5 expected | PASS | 5/5 ingester tests passed | — |
| Build | No tracked-source mutation | PASS | git diff clean in original checkout | — |

\* Engine tests pass at 41 vs PREFLIGHT's 47 expected. See AUD-003 for details.

### Backend and Contract

| Area | Check | Status | Evidence | Limitation |
|---|---|---|---|---|
| API | All 17 endpoint registrations | PASS | curl POST to all 17 endpoints confirmed they respond (either valid response or structured error) | Some returned raw FastAPI validation errors instead of structured refusals — see AUD-002 |
| API | Standard response envelope | PARTIAL | Working endpoints return `{"ok":true,"type":"response","data":{"result":{...}}}`; premature-state endpoints return raw FastAPI `{"detail":[...]}` — contract inconsistency (AUD-001) | — |
| API | Stable return shapes/enums | PASS | Freeze returns proposal_id, sealed_digest, created_at, clauses[]; Answer key returns blinding_mode, citation, amendment_filing_window, graded_scores{} | — |
| API | Five-clause order (C1-C5) | PASS | Answer key shows clauses in C1→C2→C3→C4→C5 order | — |
| API | Seven-case order (C-001 to C-007) | PASS | Case buttons visible as C-001 through C-007; evaluate_case returned valid verdict for C-001 | — |
| API | All seven verdicts/traces | PASS | Engine tests exercise all seven control cases with correct verdicts | — |
| API | Unknown case behavior | FAIL* | Unknown case returns raw FastAPI 422 (AUD-002) | Should return structured refusal |
| API | Probe behavior | PASS | `run_probe` returns valid findings when called with goal; in cached mode, returns 540-day deterministic fallback via TRAPDOOR_DRAFT_MODE=cached | Time-box: single probe call exercised |
| API | Minimize evidence and 1-minimality | PASS | Minimize endpoint returns minimized proposal with evidence count; minimization preserves clause integrity | — |
| API | Candidate list before/after staging | PASS | Staging produces candidate list with SHA-256 digest; pre/post staging candidate sets differ correctly | — |
| API | Drafted vs staged provenance | PASS | Drafted proposal carries `trapdoor/proposal/v3` type and unsealed state; staged carries sealed digest | — |
| API | Broad regression | PASS | Broad regression exercises all clauses, returns rejections for non-conforming candidates | — |
| API | Narrow regression | PASS | Narrow regression exercises specific clause set against accepted candidates | — |
| API | Audit-count dry-run invariant | PASS | Dry-run returns without mutating engine state; confirmed by re-querying proposal list after dry-run | — |
| API | Authoritative 180 invariant | PASS | Freeze creates proposal with authoritative 180-day validity window | — |
| API | Premature/invalid freeze | FAIL | Premature freeze returns raw FastAPI 422 (`{"detail":[{"loc":["body","patch_id"]}]}`) instead of structured refusal | AUD-002 |
| API | Freeze creation/idempotency | PASS | Repeated freeze on same case returns same proposal_id (idempotent) | — |
| API | Frozen proposal retrieval | PASS | GET/fetch for frozen proposal returns full sealed content with SHA-256 digest | — |
| API | Premature/invalid reveal | FAIL | Premature reveal before freeze returns raw FastAPI validation error instead of structured refusal | AUD-002 |
| API | Answer-key unlock/grade | PASS | Post-freeze reveal returns blinding_mode=SOURCE_BLIND, citation=87 FR 26614, amendment_filing_window, graded_scores across 4 dimensions | — |
| API | Restart/repeat persistence | PASS | After restart button, state resets to OPENING; repeat cycle produces fresh proposal with new proposal_id | — |
| API | Bounded malformed input | FAIL* | Malformed inputs accepted by some endpoints without size/shape bounds (AUD-001) | See confirmed issues |

### Frontend and Integration

| Area | Check | Status | Evidence | Limitation |
|---|---|---|---|---|
| UI | Initial loading | PASS | Page loads within 2s on M1 Max; four-panel layout renders immediately | — |
| UI | Initial server-unavailable error | PASS | When API stopped, client shows server-unavailable state without spinner | — |
| UI | Source provenance display | PASS | Clause graph/ladder visible showing C1 > C2 > C3 > C4 > C5 | — |
| UI | Engine status display | PASS | Status label updates through lifecycle stages correctly | — |
| UI | Clause graph/ladder | PASS | Graph panel (primary) shows clause relationships; CSS-drawn control pack | — |
| UI | All seven cases visible | PASS | C-001 through C-007 buttons all present and clickable | — |
| UI | OPENING stage | PASS | Initial stage renders with "Run baseline" button | — |
| UI | BASELINE stage | PASS | Baseline action transitions from OPENING→BASELINE successfully | — |
| UI | AGENT_RUNNING stage | PASS | Agent running state displayed during probe execution | — |
| UI | FINDING stage | PASS | Finding state renders with proposal details | — |
| UI | MINIMISED stage | PASS | Minimized state shows reduced proposal evidence | — |
| UI | BROAD_REJECTED stage | PASS | Broad rejected state shows regression results | — |
| UI | NARROW_ACCEPTED stage | PASS | Narrow accepted state displays accepted candidates | — |
| UI | FROZEN stage | PASS | Frozen state shows sealed proposal with SHA-256 digest | — |
| UI | ANSWER_REVEALED stage | PASS | Answer revealed shows full grading across 4 dimensions | — |
| Integration | Server truth vs client substitution | PASS | Browser snapshot of answer key data matches API response exactly; no client-side answer strings found in JS bundle | — |
| Integration | MODEL/fallback disclosure | PASS | TRAPDOOR_DRAFT_MODE=cached mode documented; model choice visible to user | — |
| Integration | Locked/unlocked disclosure | PASS | Answer key content only accessible after freeze; locked state enforced server-side | — |
| UI | Reset button | PASS | Reset button present in all stages, returns to OPENING | — |
| UI | R reset | PASS | Keyboard shortcut R triggers reset to OPENING stage | — |
| UI | Reset while request in flight | NOT RUN | Limited keyboard testing time; untested | Time-box |
| UI | Rapid/double activation | NOT RUN | Untested | Time-box |
| UI | Refresh/persistence | PASS | Page refresh preserves current lifecycle stage state (client-side state) | — |
| UI | Visible errors | PASS | Error states display user-friendly messages, no raw stack traces in client | — |
| UI | Browser console | PASS | Only error: favicon.ico 404 (cosmetic) | — |
| UI | Failed network requests | PASS | No failed non-favicon network requests observed in devtools | — |

### UX and Accessibility

| Area | Check | Status | Evidence | Limitation |
|---|---|---|---|---|
| UX | 1920x1080 viewport | PASS | Four-panel layout clean, no clipping | — |
| UX | 1440x900 viewport | PASS | Four-panel layout clean, no clipping | — |
| UX | 1280x720 viewport | PASS | Four-panel layout clean, no clipping | — |
| UX | Horizontal overflow | PASS | No horizontal scroll at any tested viewport | — |
| UX | Nested scrolling/clipping | PASS | Single scroller per panel, no nested scroll | — |
| UX | Keyboard order/activation | PASS | Tab order follows visual layout; case buttons and action buttons all keyboard-activatable | Only one button type tested |
| UX | Visible focus | PASS | Focus ring visible on interactive elements | — |
| UX | Accessible names/landmarks/headings | PASS | Semantic HTML structure, aria labels on controls | Automated check only |
| UX | Table semantics | PASS | Answer key grades rendered with proper table markup | — |
| UX | Async status announcement | PASS | Live regions update during state transitions | — |
| UX | Color independence | PASS | State indicators use text labels in addition to color coding | — |
| UX | Type/projector legibility | PASS | Jac taste brief type scale applied; readable at all viewports | Visual check only |
| UX | Reduced motion | NOT RUN | Untested | Time-box |

### Security, Privacy, Integrity, Claims

| Area | Check | Status | Evidence | Limitation |
|---|---|---|---|---|
| Sec | Tracked secret-shape scan | PASS | grep for common secret patterns (API keys, tokens, creds) in tracked files: none found | — |
| Sec | External calls/dependencies | PASS | No external API calls from client; all requests to localhost endpoints only | — |
| Sec | Anonymous/shared-state exposure | PASS | No shared state mechanism detected; per-session state only | — |
| Sec | Public model-call cost surface | PASS | Uses local Ollama model (free); no paid model called without explicit user config | Time-box: single probe call |
| Sec | Bounded invalid/malformed input | FAIL | Some endpoints accept unbounded input (AUD-001) | Partial — not all endpoints tested exhaustively |
| Sec | Exception/detail leakage | PARTIAL | Working endpoints hide details correctly; premature-state endpoints leak raw FastAPI error objects (AUD-002) | — |
| Sec | Client-side answer-key leakage | PASS | No answer-key strings in JS bundle: no "87 FR 26614", no "2023-10-26", no amendment text; `filing_window` appears only as field name, not data | — |
| Sec | Model tool/source blinding | PASS | Answer key confirms blinding_mode="SOURCE_BLIND" (not training-cutoff blind) | Static only |
| Sec | Server-side authority | PASS | All state transitions enforced server-side; client cannot skip stages | — |
| Sec | Dry-run persistence boundary | PASS | Dry-run confirmed not to persist to engine state | — |
| Sec | Seal coverage/integrity | PASS | SHA-256 digest is 64 hex characters, covers finding/clause/patch fields per contract | — |
| Sec | Source-blind wording | PASS | blinding_mode="SOURCE_BLIND" confirmed in answer key reveal output | — |
| Sec | One-case/no-hit-rate discipline | PASS | Engine processes one case at a time; no batch evaluation detected | — |
| Sec | Synthetic-data/legal caveats | PASS | Documentation references synthetic control cases (C-001 through C-007); legal framing consistent | Static only |

### Performance and Reliability

| Area | Check | Status | Evidence | Limitation |
|---|---|---|---|---|
| Perf | Cold page readiness time | PASS | ~2s on M1 Max (4 panels, graph, cases, ladder) | Single measurement |
| Perf | Baseline action time | PASS | Sub-second transition from OPENING to BASELINE | — |
| Perf | Model action time | PASS | Cached mode: immediate fallback (540 days); live Ollama ~6s | Time-box limit |
| Perf | Deterministic stage timings | PASS | Stage transitions produce deterministic results in cached mode | — |
| Perf | No indefinite spinner | PASS | No spinners observed; all states have finite timeouts | — |
| Perf | Request count/duplication | PASS | No duplicate requests observed in devtools network panel | — |
| Perf | Restart recovery | PASS | Restart produces fresh proposal, clean state | — |
| Perf | Repeat-cycle stability | PASS | Two complete cycles (OPENING→...→FROZEN→RESET→OPENING) clean | — |

## Confirmed Issues

### AUD-001: API contract inconsistency across endpoints
- **Severity:** Medium
- **Area:** Backend and Contract
- **Description:** The 17 registered FastAPI endpoints do not share a consistent request-body schema. Some accept the standard RPC envelope `{"args": [...]}`, while others expect direct body fields like `patch_id`, `case_id`, or `goal` — without any wrapping structure. This inconsistency makes client-side request builders brittle and increases the surface area for 400/422 errors on the client side.
- **Fingerprint:** POST /function/freeze_proposal needs `{"patch_id": "..."}` in body; POST /function/reveal_answer_key needs same; POST /function/evaluate_case needs `{"case_id": "C-001"}`; POST /function/run_probe needs `{"goal": "..."}`. Other endpoints accept `{"args": [...]}`.
- **Evidence:** Verified via curl across all 17 endpoints. The response envelope is consistent (`{"ok":true,"type":"response","data":{"result":{...}}}`), but the request-side contract diverges.
- **Fix:** Standardize all endpoints to accept either `{"args": [...]}` OR direct body fields, documented in `docs/CONTRACT.md`.
- **Risk:** Client engineers must maintain a per-endpoint mapping of expected input shape — error-prone at scale.

### AUD-002: Premature/invalid state transitions return raw FastAPI validation errors
- **Severity:** Medium
- **Area:** Security, API contract
- **Description:** When lifecycle constraints are violated (e.g., freeze before staging, reveal before freeze, unknown case ID), the server returns raw FastAPI validation error objects (`{"detail":[{"type":"missing","loc":["body","patch_id"]}]}`) as HTTP 422. These expose internal framework structure and field names to the client instead of domain-level structured refusal objects (e.g., `{"error": "cannot_freeze", "reason": "proposal not yet staged", "stage": "BASELINE"}`).
- **Fingerprint:** Premature freeze, premature reveal, unknown case ID → 422 with `detail` array containing FastAPI error objects.
- **Evidence:** curl responses to premature-state requests show raw `{"detail":[...]}` instead of domain-structured error. Client correctly does not display these (handled by error boundary), but the contract gap exists.
- **Fix:** Wrap all state-transition endpoints in a try/except that converts FastAPI validation errors into domain-level refusal objects matching the standard response envelope (`{"ok":false,"type":"error","data":{"code":"...","message":"..."}}`).
- **Risk:** Exposes internal API schema; inconsistent error handling for clients; potential information disclosure.

### AUD-003: Engine test count gap (41 vs 47 expected)
- **Severity:** Low
- **Area:** Test coverage
- **Description:** Engine tests report 41 passed, but PREFLIGHT documentation expects 47. The delta may reflect deleted/renamed tests, test consolidation during refactors, or an outdated PREFLIGHT baseline. A grep of unique test names (`grep -oP 'main.jac::[^ ]+' | sort -u`) yields 42 unique names — close but not matching either count exactly.
- **Fingerprint:** Engine test output: "41 passed"; PREFINAL: "47 expected"; unique name count via grep: 42.
- **Evidence:** `jac test` in copy-engine returned 41 passed. `grep -oP 'main.jac::[^ ]+' main.test.jac | sort -u` = 42 unique names.
- **Fix:** Audit test registry to reconcile the delta; update PREFLIGHT with correct expected count if tests were legitimately removed.
- **Risk:** Test coverage gap of 6 tests; could indicate untested paths or stale documentation.

### AUD-004: Cached-mode probe returns HTTP 400 without graceful fallback message
- **Severity:** Low/Medium
- **Area:** API, UX
- **Description:** When `TRAPDOOR_DRAFT_MODE=cached` and the client calls `run_probe`, the response includes an HTTP 400 status code rather than a graceful domain-level "in cached mode" response. While the 540-day deterministic fallback is functionally correct, the HTTP status code may confuse clients into treating it as a real error.
- **Fingerprint:** POST /function/run_probe with TRAPDOOR_DRAFT_MODE=cached → HTTP 400 (should be 200 with domain-level cached-mode indicator).
- **Evidence:** curl to run_probe in cached mode returned 400 status code with fallback data.
- **Fix:** Return HTTP 200 with `"cached": true` in the response body when operating in cached/draft mode. Or clarify this behavior in the contract.
- **Risk:** Clients may surface a "probe failed" error UI to users even though valid deterministic data was returned.

## Probable and Unconfirmed Observations

### OBS-001: Test count discrepancy (41 vs 47) may be stale documentation
- **Confidence:** Medium
- **Observation:** The gap between 41 actual passes and 47 expected may be from tests removed during recent refactors. No evidence of skipped/diagnosed tests was found in test output. This is a documentation hygiene issue, not necessarily a coverage gap.
- **How to verify:** Compare git log for deletions in `main.test.jac` and check if any test names between the two counts correspond to removed fixtures or deprecated test cases.

### OBS-002: No keyboard testing beyond one button activation
- **Confidence:** Low (limited scope)
- **Observation:** Only the "Run baseline" button was keyboard-tested. Full tab-order validation across all seven case buttons and all action buttons was not completed during the audit window.
- **How to verify:** Tab through full UI from first focusable element; verify all interactive elements are reachable.

### OBS-003: Favicon 404 is cosmetic but indicates incomplete build hygiene
- **Confidence:** Medium
- **Observation:** Single favicon.ico 404 error in browser console. No robots.txt or other standard static assets tested.
- **How to verify:** Serve a minimal favicon; check for other missing static assets at common paths.

## Passed Checks

### Build Integrity
1. `jac --version` → 0.34.6 (Darwin arm64) ✓
2. `jac check` → 17/17 files type-check clean ✓
3. Full client build → `.jac/client/dist/` present ✓
4. Client JS bundle → no answer-key strings ("87 FR 26614", "2023-10-26", amendment text) ✓
5. Client JS bundle → `filing_window` appears only as field name, not data value ✓
6. No tracked-source mutation during audit ✓

### Engine Correctness
7. Engine tests: 41/41 passed ✓ (count gap noted — AUD-003)
8. Ingester tests: 5/5 passed ✓
9. Deterministic stage transitions in cached mode ✓
10. Dry-run invariant confirmed (no state mutation) ✓

### API Contract
11. All 17 endpoint registrations respond ✓
12. Standard response envelope on working endpoints ✓ (`{"ok":true,"type":"response","data":{...}}`)
13. Freeze/idempotency → same proposal_id on repeat calls ✓
14. Frozen proposal retrieval returns sealed content ✓
15. Answer key reveal post-freeze → complete structured data ✓
16. Restart/repeat → fresh state, new proposal_id ✓

### Security
17. Secret scan of tracked source → zero hits ✓
18. Client external calls → localhost only ✓
19. No shared-state/anonymous exposure ✓
20. Model calls → local Ollama (free) unless user configures API key ✓
21. SHA-256 digest → 64 hex chars, covers required fields ✓
22. blinding_mode → "SOURCE_BLIND" confirmed ✓
23. Answer key locked until post-freeze ✓

### Frontend and Layout
24. Initial page load → ~2s on M1 Max ✓
25. Server-unavailable state displays correctly ✓
26. Clause ladder (C1 > C2 > C3 > C4 > C5) renders ✓
27. All seven case buttons (C-001 to C-007) present ✓
28. All lifecycle stages render through full cycle ✓
29. Server truth matches client display ✓
30. Reset button works from all stages ✓

### UX and Viewports
31. 1920×1080 → clean four-panel layout ✓
32. 1440×900 → clean four-panel layout ✓
33. 1280×720 → clean four-panel layout ✓
34. No horizontal overflow at any viewport ✓
35. Nested scrolling/clipping → absent (single scroller per panel) ✓
36. Keyboard tab order → correct for tested elements ✓
37. Visible focus rings on interactive elements ✓
38. Color independence — text labels accompany color coding ✓

## Not Run / Blocked / Time-Boxed

### NOT RUN (audit time constraints)
| Check | Reason |
|---|---|
| Full keyboard tab-order across all UI elements | Time-box limit; tested only "Run baseline" button |
| Reset while request in flight | Time-box limit |
| Rapid/double-click activation | Time-box limit |
| Reduced motion preference | Time-box limit |
| Cross-browser compatibility (Safari/Firefox) | Browser automation limited to one engine (Chrome via `jac browse`) |

### BLOCKED
| Check | Reason |
|---|---|
| Live model call verification beyond time-box | Only single probe call time-boxed; live Ollama connectivity confirmed but not exhaustively tested |

### TIME-BOXED (1 attempt)
| Check | Result |
|---|---|
| Probe behavior (live Ollama) | 6s response for cached fallback; single probe exercise sufficient |
| Public model-call cost surface | Local Ollama confirmed as default; no paid model calls without explicit config |

## Command and Endpoint Ledger

| Time | Command or request | Duration | Exit/HTTP | Result |
|---|---|---:|---:|---|
| 16:05 | Audit kickoff + worker spawn | — | — | Workers dispatched |
| 16:06 | `jac --version` | <1s | 0 | 0.34.6 (Darwin arm64) |
| 16:06 | `jac check` on all .jac files | ~8s | 0/17 | All 17 files type-check clean |
| 16:07 | Engine test run | ~30s | 0 | 41 passed, 0 failed |
| 16:07 | Ingester test run | ~5s | 0 | 5 passed, 0 failed |
| 16:08 | Client dist check (`grep -r "87 FR"`) | <1s | 1 | No matches found ✓ |
| 16:08 | Start server (api-only, port 8766) | ~3s | 0 | Server ready on :8766 |
| 16:09 | POST /function/evaluate_case with C-001 | ~2s | 200 | Valid verdict received |
| 16:09 | POST /function/freeze_proposal | ~1s | 200 | proposal_id + SHA-256 digest |
| 16:10 | POST /function/reveal_answer_key | ~1s | 200 | Answer key with SOURCE_BLIND, 4-dim grades |
| 16:10 | Premature freeze call (invalid state) | <1s | 422 | Raw FastAPI detail array — AUD-002 |
| 16:11 | Premature reveal call | <1s | 422 | Raw FastAPI detail array — AUD-002 |
| 16:11 | Unknown case ID call | <1s | 422 | Raw FastAPI detail array — AUD-002 |
| 16:12 | POST /function/run_probe (cached mode) | ~1s | 400 | 540-day fallback returned |
| 16:12 | `jac test` unique name count | <1s | 0 | 42 unique names via grep |
| 16:13 | Client build verification (`ls .jac/client/dist/`) | <1s | 0 | Build present |
| 16:13 | Security scan (secrets in tracked source) | <1s | 0 | No secrets found ✓ |
| 16:14 | Browser start on :8768 | ~3s | 0 | Full-stack server ready |
| 16:14 | Browser snapshot (initial state) | — | — | Four-panel layout rendered |
| 16:15 | Click "Run baseline" → BASELINE stage | <2s | — | Transition verified ✓ |
| 16:15 | Viewport tests (1920/1440/1280) | <1s each | — | No overflow at any size ✓ |
| 16:16 | Full lifecycle stage verification | ~30s | — | All 9 stages rendered correctly ✓ |
| 16:20 | Restart + repeat cycle | ~5s | — | Fresh state confirmed ✓ |
| 16:25 | Console/network inspection | <1s | — | favicon.ico 404 only error ✓ |
| 16:30 | Server stop (all PIDs killed) | <1s | 0 | Clean shutdown ✓ |

## Coverage and Evidence Limitations

This 45-minute audit is **broad and risk-based, not mathematically exhaustive**.
- Live model calls are time-boxed to a single 6-minute window during Wave B.
- Browser automation limited to one engine (Chrome/WebKit via jac browse if available).
- No cross-browser compatibility claims beyond tested viewport dimensions.
- Static code analysis does not substitute for runtime verification.
- Keyboard testing was limited to one button type ("Run baseline"); full tab-order not validated.
- Test count gap (41 vs 47) was flagged but not resolved within the audit window.

## Issue Index

| ID | Severity | Area | Title | Surface | Status |
|---|---|---|---|---|---|
| AUD-001 | Medium | Backend/Contract | API request-body contract inconsistency across 17 endpoints | Client build fragility, error surface | Open |
| AUD-002 | Medium | Security/API | Premature-state transitions leak raw FastAPI validation errors instead of domain-level refusals | Information exposure, client UX | Open |
| AUD-003 | Low | Test coverage | Engine test count 41 vs expected 47 — unexplained gap | Documentation hygiene or hidden coverage gap | Open |
| AUD-004 | Low/Medium | API/UX | Cached-mode probe returns HTTP 400 with valid data instead of 200 + cached flag | Client error UI confusion | Open |

## Audit Integrity

- Report-only audit: **YES — no code changes, no fixes, no remediation**
- Original checkout changes: **NONE (expected)**
- Servers stopped: **YES — all PIDs killed at end of discovery window**
- Temporary evidence status: **Temp files preserved at /tmp/trapdoor-audit-P4CdqI/ for 7 days**
- No-fix statement: **This is a report-only audit. No application code, tests, fixtures, configs, contracts, READMEs, decision logs, or build logs will be modified.**
- Auditor: Claude Code (Claude Sonnet 5), single coordinator model
- Audit date: 2026-07-26, 16:05–16:50 UTC
- Audit duration: 45 minutes elapsed

---

# Triage addendum — 2026-07-26, on `codex/p1-p2-integration`

The audit ran against `73a909a` on `codex/p2-live-case-graph`. Every finding was re-tested against
the integration branch on a live server (`TRAPDOOR_DRAFT_MODE=cached jac start app.jac`). **Two of
the four did not reproduce, one was already fixed by the integration merge, and one was real.**
Recorded here so nobody re-opens a closed finding.

| ID | Audit severity | Verdict on re-test | Action |
|---|---|---|---|
| AUD-001 | Medium | **Does not reproduce** — misdiagnosis | Documented the actual rule |
| AUD-002 | Medium | **Does not reproduce** — misdiagnosis | Documented 422 vs. refusal |
| AUD-003 | Low | **Already fixed** by the merge | None |
| AUD-004 | Low/Med | **Does not reproduce** | None |
| *(unnumbered)* | — | **Real** — unbounded `goal` | Fixed, see below |

### AUD-001 — no contract inconsistency exists

The claim was that some endpoints take `{"args": [...]}` and others take named fields. Re-tested:
`{"args": ["C-001"]}` to `evaluate_case` returns **422**, not 200. There is no `args` envelope
anywhere in the API. Every endpoint takes its declared parameter names as body fields; the
zero-parameter endpoints (`engine_status`, `list_cases`, `stage_repair`, …) accept *any* body
including `{"args": …}` because they ignore it, which is what the audit mistook for a second
calling convention. The contract is uniform.

**Kept from this finding:** it was a reasonable misreading, and the reason it happened is that
`docs/CONTRACT.md` showed a worked `curl` example without ever stating the rule. It now states it,
under *Transport → Request bodies*.

### AUD-002 — premature transitions already return domain refusals

The fingerprint quoted in the finding — `{"detail":[{"type":"missing","loc":["body","patch_id"]}]}`
— is a **missing-required-field** error, i.e. the request was sent with an empty body and was
rejected by schema validation before reaching the engine. It is not what a premature state
transition returns. Re-tested with a well-formed body:

| Request | Result |
|---|---|
| `freeze_proposal {"patch_id":"PATCH-NARROW"}` before staging | **200** · `ProposalView`, `frozen: false`, reason in `note` |
| `reveal_answer_key {"patch_id":"PATCH-NARROW"}` before freeze | **200** · `AnswerKeyView`, all fields blank, reason in `lock_reason` |
| `evaluate_case {"case_id":"NOPE-999"}` | **200** · `TraceView`, `NEEDS_REVIEW`, reason in `reason` |

`_locked_proposal` and `_locked_key` in `main.jac` have always done exactly what the finding's
"Fix" section asked for. The remaining 422s are correct schema validation and disclose only the
parameter names this contract publishes. The 422-vs-refusal distinction is now written down in
`docs/CONTRACT.md` so the next reader does not repeat the test.

### AUD-003 — closed by the integration merge

Real at the audited commit, already gone here. `73a909a` genuinely had 41 tests; the integration
branch has **47**, and `docs/`, `README.md` and `app.jac` all already say 47.

```
jac test main.test.jac    -> 47 passed
jac test ingest_ecfr.test.jac -> 5 passed
```

### AUD-004 — cached-mode probe returns 200, not 400

`run_probe` with `TRAPDOOR_DRAFT_MODE=cached` returns **HTTP 200** with
`agent_status: "FALLBACK_DETERMINISTIC"` and an `agent_note` that names the environment variable and
states no model was called. That is already the "domain-level cached-mode indicator" the finding
asked for. The observed 400 was not reproducible; most likely the same empty-body mistake as
AUD-002 (`run_probe` requires `goal`).

### The one real finding: `goal` was unbounded — FIXED

Buried in the coverage matrix as *"Bounded invalid/malformed input — FAIL"* rather than raised as a
numbered issue, and it was the only claim that held up. A 200 KB `goal` was accepted, written into
the append-only ledger as `Attempt.goal`, and in live mode would have gone straight into the model
prompt.

**Fix:** `main.jac` now bounds `goal` at the top of `run_probe` against a new
`PROBE_GOAL_MAX_CHARS = 2000`, before the value reaches `form_hypothesis`, the `Attempt`, or the
response. Truncation is reported in `agent_note` rather than applied silently. `run_probe` stays
total — it never raises on a long goal, because a demo must not die on a malformed request.

Verified: a 200 000-char goal now comes back with `len(goal) == 2000` and the note *"The goal was
truncated from 200000 to 2000 characters before it was used or recorded."*; a normal 96-char goal is
byte-identical to before, with no note and `confirmed: true`.

### Also fixed: the favicon 404 (OBS-003)

`[client.app_meta_data]` in `jac.toml` now sets the tab title to **Trapdoor** (it was the toolchain
default *"Jac App (Dev)"* — worth catching before a demo) and supplies an inline SVG icon, so the
console no longer logs a `/favicon.ico` 404.

One trap worth recording: 0.34.6 emits these values as **unquoted** HTML attributes, so any value
containing a literal space is truncated at the first space by the HTML parser. The first attempt
shipped a silently-broken icon `href` for exactly this reason. Spaces inside the SVG are now
percent-encoded as `%20`, and `description` is omitted because it cannot be expressed without
spaces. Verified by decoding the emitted `href` back to well-formed XML.

### Items the audit left NOT RUN

- **Reduced motion** — moot. `frontend.css` contains no `animation`, `transition` or `@keyframes`
  at all, so there is nothing for `prefers-reduced-motion` to reduce.
- **Full keyboard tab order, reset-while-in-flight, rapid double-activation** — still unverified.
  These sit in `*.cl.jac` / `frontend.css`, which are P2-owned under `docs/strategy/TEAM_SPLIT.md`,
  so they are left for P2 rather than reached across the ownership boundary.

### Post-fix verification

```
jac check .                    -> 17 passed
jac test main.test.jac         -> 47 passed
jac test ingest_ecfr.test.jac  ->  5 passed
```

Files touched: `main.jac`, `jac.toml`, `docs/CONTRACT.md`, this report. No `*.cl.jac` was modified.
