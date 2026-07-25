# Trapdoor Architecture

## Product contract

Trapdoor turns a small, synthetic emergency-aid policy into executable graph state, searches for the smallest legitimate applicant the policy wrongly rejects, proposes a narrow repair, and replays regression cases. Its core promise is:

> The LLM proposes; deterministic Jac walkers decide and explain.

The hackathon build is a planning and demonstration tool, not a legal decision-maker. The demo uses one curated fictional policy so every result is reproducible.

## Why Jac is essential

Jac is not a transport layer around an LLM. Persistent graph state represents the policy and cases; walkers execute and expose rule paths; `by llm()` performs bounded semantic work that would otherwise be impractical.

| Layer | Responsibility | Authoritative? |
|---|---|---|
| Jac graph | Policy clauses, precedence, evidence, applicants, cases, findings, and candidate patches | Yes, after validation |
| Deterministic walkers | Evaluate cases, record traces, minimize failures, and run regressions | Yes |
| `by llm()` planner | Select the next boundary condition worth testing | No |
| `by llm()` repair proposer | Draft the smallest exception or alternate-evidence rule | No |
| UI | Animate the visited path and compare before/after outcomes | Read-only |

Primary references: [Jac repository](https://github.com/jaseci-labs/jac), [Object-Spatial Programming](https://docs.jaseci.org/tutorials/language/osp/), and [`by llm()`](https://docs.jaseci.org/reference/plugins/byllm/).

## Graph model

| Node | Purpose |
|---|---|
| `Policy` | Versioned root for the fictional policy |
| `Clause` | Atomic, source-addressable rule |
| `EvidenceType` | Acceptable proof such as lease, utility bill, or attestation |
| `Applicant` | Synthetic facts only |
| `TestCase` | Expected eligibility and abuse-control expectation |
| `Outcome` | Pass/fail, reason, and ordered trace |
| `Finding` | Reproducible counterexample plus violated invariant |
| `PatchCandidate` | Staged change; never active on creation |

Typed relationships carry semantics: `CONTAINS`, `REQUIRES`, `SATISFIED_BY`, `OVERRIDES`, `CONTRADICTS`, `TESTS`, `PRODUCED`, and `PATCHES`. Every clause retains a source label so the UI can show exactly why an outcome occurred.

## Execution flow

```mermaid
flowchart LR
    P["Curated fictional policy"] --> G["Validated Jac policy graph"]
    G --> E["Deterministic evaluation walker"]
    L["by llm() red-team planner"] -->|bounded scenario proposal| V["Schema and invariant validator"]
    V -->|accepted synthetic case| E
    E --> T["Ordered rule trace"]
    T --> M["Deterministic counterexample minimizer"]
    M --> F["Replayable finding"]
    F --> R["by llm() repair proposal"]
    R --> S["Staged patch graph"]
    S --> X["Regression walker"]
    G --> X
    X -->|all invariants hold| A["Approved before/after comparison"]
    X -->|any invariant fails| Q["Rejected patch with trace"]
```

Planned walkers:

1. **Evaluate** traverses clause precedence and evidence relationships in a fixed order.
2. **Red-team** exposes bounded tools to the `by llm()` planner: create a schema-valid case, evaluate it, and inspect the trace.
3. **Minimize** removes facts one at a time while preserving the failure, yielding a minimal counterexample.
4. **Regress** evaluates all legitimate and abuse cases against the baseline and staged patch.
5. **Explain** serializes only facts already present in the trace; it does not invent reasons.

## Deterministic trust boundary

```mermaid
flowchart TB
    subgraph U["Untrusted / non-authoritative"]
        I["Policy text input"]
        BP["by llm() boundary-case proposal"]
        RP["by llm() repair proposal"]
    end

    subgraph B["Trust boundary"]
        SV["Strict schema validation"]
        WL["Allowed mutation and tool list"]
        IV["Policy invariants"]
    end

    subgraph A["Authoritative"]
        VG["Versioned Jac graph"]
        DW["Deterministic walkers"]
        RT["Replayable trace and regression result"]
    end

    I --> SV
    BP --> SV
    RP --> SV
    SV --> WL --> IV
    IV -->|accepted| VG --> DW --> RT
    IV -->|rejected| RJ["Visible rejection; no graph activation"]
```

Non-negotiable invariants:

- No LLM output directly activates, deletes, or rewrites an authoritative clause.
- The same graph version and case produce the same outcome and ordered trace.
- A repair is accepted only if the target legitimate case passes, all protected legitimate cases still pass, and every abuse-control case still fails.
- Unknown or contradictory facts resolve to `needs review`, never silent approval or denial.
- Every result names the graph version, test-case version, and visited clauses.

## Demo-sized system boundary

The winning slice is one seven-clause fictional disaster-relief policy, six synthetic applicants, one fairness invariant, one minimal counterexample, one rejected broad patch, and one accepted narrow patch. The only live generative actions are scenario selection and repair drafting; deterministic replay remains available if the model is slow.

Out of scope: PDF/OCR ingestion, real government policy, authentication, legal advice, arbitrary policy compilation, external case data, multilingual support, collaboration, and autonomous deployment.

