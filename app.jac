"""Trapdoor - the full-stack entry point. P1-owned, and it contains no UI.

Two jobs, both structural:

1. **Register the engine's API surface.** Every `def:pub` in `main.jac` is named
   in the import below, because the entry module's import list is what reliably
   registers an endpoint at `POST /function/<name>`. The names, arguments and
   return shapes are exactly the frozen contract in `docs/CONTRACT.md` - nothing
   here renames, wraps or filters anything.

2. **Mount P2's client.** `frontend.cl.jac` already declares `def:pub app`; this
   file re-exports it under the literal name `[serve] base_route_app` points at,
   so the compiled client entry finds an `app` export.

**Why this is not in `main.jac`.** JSX anywhere in `main.jac` gives that module a
client codespace, and three things break at once, all verified on 0.34.6:

  - `main.test.jac` is an annex of `main`, so it lowers into the client test
    harness. `jac test main.jac` then collects nothing, or collects all 47 and
    runs them under Bun with no graph, no `root` and no MockLLM swap.
  - `jac run main.jac` dies with `name 'Verdict' is not defined` - the server
    half of the split module loses the imports the walkers need.
  - the same happens with the mount in a `cl { }` block or in a `main.cl.jac`
    variant annex, because both attach to the same logical module.

Keeping the mount in its own module leaves `main.jac` entirely server-side, so
the deterministic engine, its 47 tests and the byte-identical `jac run main.jac`
demo all keep working exactly as they did before the client existed.

`jac.toml` sets `entry-point = "app.jac"` and `kind = "web-app"` to match. The
engine demo is still `jac run main.jac`; the product is `jac start app.jac`.
"""

import from main {
    audit_counts,
    draft_repair,
    engine_status,
    evaluate_case,
    freeze_proposal,
    get_clause_ladder,
    get_frozen_proposal,
    get_source_provenance,
    list_cases,
    list_patch_candidates,
    minimise_finding,
    replay_control_pack,
    replay_patch_cycle,
    reveal_answer_key,
    run_probe,
    run_regression,
    stage_repair,
    AuditCounts, CaseView, ClauseView, EngineStatus, FactView, FindingView,
    Hypothesis, PatchDraft, PatchDraftRun, PatchStagingRun, PatchView, ProbeRun,
    ProposalView, RegressionResult, RegressionRow, SourceView, StepView, TraceView
}
import from analysis.intake {
    analyze_document_chunk,
    get_intake_document,
    ingest_ecfr_rule,
    ingest_pdf,
    search_ecfr_rules,
    CandidateFinding,
    ChunkAnalysis,
    IntakeReceipt,
    RuleSearchResult
}
import from .frontend { app as ClientApp }


"""The client entry. Lowercase `app` - the runtime mounts the literal name."""
def:pub app -> JsxElement {
    return <ClientApp />;
}
