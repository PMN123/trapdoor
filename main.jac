"""Trapdoor - the full-stack entry point. P1-owned, and it contains no UI.

Two jobs, both structural:

1. **Register the engine's API surface.** Every `def:pub` in `engine_core.jac` is
   named in the import below, because the entry module's import list is what
   reliably registers an endpoint at `POST /function/<name>`. The names,
   arguments and return shapes are exactly the frozen contract in
   `docs/CONTRACT.md` - nothing here renames, wraps or filters anything.

2. **Mount P2's client.** `frontend.cl.jac` already declares `def:pub app`; this
   file re-exports it under the literal name `[serve] base_route_app` points at,
   so the compiled client entry finds an `app` export.

**Why this file has to be the one called `main.jac`.** `jac start`'s filename is
a positional argument with `default: main.jac`, and it does *not* fall back to
`entry-point` in `jac.toml`. Any host that runs a bare `jac start` - the Jac IDE
sandbox and the JacHammer preview both do - compiles `main.jac` as the client
entry no matter what `jac.toml` says. This entry lived in `app.jac` once, and the
result was a blank page everywhere except a local `jac start app.jac`: the
generated `_entry.js` did `import { app } from "./main.js"`, and the engine
module exports no `app`.

**Why the engine is not in here.** JSX anywhere in the engine module gives it a
client codespace, and three things break at once, all verified on 0.34.6:

  - `engine_core.test.jac` is an annex of `engine_core`, so it lowers into the
    client test harness. `jac test` then collects nothing, or collects all 47 and
    runs them under Bun with no graph, no `root` and no MockLLM swap.
  - `jac run` dies with `name 'Verdict' is not defined` - the server half of the
    split module loses the imports the walkers need.
  - the same happens with the mount in a `cl { }` block or in a variant annex,
    because both attach to the same logical module.

So the two modules are named for who loads them, not for what they hold: the
toolchain gets the `main.jac` it insists on, and the engine keeps a module of its
own with no client codespace, so it, its 47 tests and the byte-identical
`jac run engine_core.jac` demo all work exactly as they did before the client
existed.

`jac.toml` sets `entry-point = "main.jac"` and `kind = "web-app"` to match. The
engine demo is `jac run engine_core.jac`; the product is `jac start`.
"""

import from engine_core {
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
# Independent, stateless rule bench. The original repair contract is unchanged.
import from engine.overtime { overtime_lab }
import from .frontend { app as ClientApp }


"""The client entry. Lowercase `app` - the runtime mounts the literal name."""
def:pub app -> JsxElement {
    return <ClientApp />;
}
