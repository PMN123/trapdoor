# Trapdoor Architecture

> The LLM proposes; deterministic Jac walkers decide and explain.

A prototype policy-testing instrument, not a legal decision-maker. One curated fictional policy so
every result is reproducible; an unbounded generated case space so nothing is planted.

Verified Jac syntax for everything below: `../JAC_GROUND_TRUTH.md`.

---

## Stack — one language, top to bottom

| Layer | Implementation | Authoritative? |
|---|---|---|
| UI | `.cl.jac` components (jac-client → React), Tailwind | No — read-only |
| Transport | `walker:pub` endpoints, auto-generated | — |
| Domain state | Persistent Jac graph rooted at `root` | **Yes**, after validation |
| Decision logic | Deterministic walkers | **Yes** |
| Case generation | `by llm(tools=[...])` red-team | No |
| Repair drafting | `by llm()` → typed `PatchCandidate` | No |

**Everything is Jac.** No React/TS files, no FastAPI, no hand-written fetch calls. This satisfies
rule 07 (≥40% Jac) with enormous margin and directly targets the rubric line rewarding *"single-file
full-stack development."*

**No graph-visualisation library.** A CSS/SVG clause ladder is more legible on a projector than a
force-directed layout and removes an integration risk on a day with no slack.

---

## Graph model

| Node | Purpose |
|---|---|
| `Policy` | Versioned root for the fictional policy |
| `Clause` | Atomic, source-addressable rule |
| `EvidenceType` | Lease, deed, utility bill, inspection report, attestation |
| `Applicant` | Synthetic facts only — generated or seeded |
| `Invariant` | I1 access, I2 satisfiability, I3 anti-fraud |
| `Attempt` | One red-team iteration; forms the agent's memory |
| `Outcome` | Verdict, ordered trace, first failing clause, reason |
| `Finding` | Minimised counterexample + violated invariant |
| `PatchCandidate` | Staged change — **never active on creation** |

Edges carry semantics: `CONTAINS`, `REQUIRES`, `SATISFIED_BY`, `OVERRIDES`, `TOLLS`, `TESTS`,
`PRODUCED`, `PATCHES`. Every clause keeps a source label so the UI can show exactly why an outcome
occurred.

`root` persistence is the point — attempts and outcomes accumulate across the demo, so the agent has
real memory rather than a fresh context each call.

---

## Walkers

1. **`Evaluate`** — carries an `Applicant` through clauses in fixed precedence order, reports an
   `Outcome` with the ordered trace and first failing clause. Deterministic: same input, same trace.
2. **`CheckInvariants`** — tests an `Outcome` against I1/I2/I3.
3. **`Minimise`** — delta-debugging. Removes one fact at a time, keeps the removal if the violation
   survives. **No LLM in this loop** — it's a real algorithm and it should look like one.
4. **`Regress`** — replays every stored case against baseline and staged patch.
5. **`Explain`** — serialises only facts already present in the trace. Never invents a reason.

---

## The agent loop

```
red_team(goal) by llm(tools=[evaluate_applicant, check_invariants, list_prior_attempts])
     │
     ├─ proposes a typed Applicant  ──►  schema validation  ──►  reject if malformed
     │                                                            or unknown evidence ID
     ├─ calls Evaluate  ──►  ordered trace
     ├─ calls CheckInvariants
     │
     ├─ no violation  ──►  persist Attempt, read trace, probe a different boundary
     └─ violation     ──►  Minimise (deterministic)  ──►  Finding
                                    │
                       propose_patch by llm()  ──►  PatchCandidate (staged, inactive)
                                    │
                              Regress  ──┬── all invariants hold  ──►  accepted, activate
                                         └── any fraud case passes ──►  REJECTED, show trace
```

Capped at 20 iterations. Every `Attempt` persists. The search space is unbounded, so repeated runs
may find different counterexamples — say that out loud in the demo, it's evidence the search is real.

---

## Trust boundary — non-negotiable

- No LLM output activates, deletes, or rewrites an authoritative `Clause`.
- Same graph version + same case ⇒ same outcome and same ordered trace.
- A repair is accepted only if: the target case flips to eligible, **all** previously-eligible cases
  remain eligible, and **all** fraud controls remain denied.
- Unknown or contradictory facts resolve to `NEEDS_REVIEW` — never silent approval or denial.
- Every result names the graph version, case version, and visited clause IDs.

The rejected broad patch exists to make this boundary visible. Build it deliberately.

---

## Failure semantics

| Condition | Behaviour |
|---|---|
| Invalid LLM schema | Reject, log a concise reason, offer the cached candidate |
| Unknown clause/evidence ID | Reject without mutating the active graph |
| Contradictory applicant facts | `NEEDS_REVIEW`, show the conflicting nodes |
| Traversal cycle without terminal | Stop at bounded depth, mark policy invalid |
| Regression disagreement | Keep baseline active, show first failing trace |
| Missing model or network | Continue deterministic replay, disclose the proposal is cached |

---

## Out of scope

PDF/OCR ingestion, real government policy, authentication, legal advice, arbitrary policy
compilation, external case data, multilingual support, collaboration, autonomous deployment, and any
graph-rendering dependency.
