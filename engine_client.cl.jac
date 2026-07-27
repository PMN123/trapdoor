"""The single seam between the Trapdoor client and the engine.

Every endpoint call the client makes goes through `EngineClient`. Panels take
typed contract objects as props and never call the server themselves, so a
contract move lands in one method here rather than in four components.

**Why the wire types are not re-exported from this module.** An
`sv import from engine_core { TraceView }` here, re-exported as
`import from .engine_client { TraceView }`, passes `jac check` and builds under
`jac build --client web`, then fails `jac start main.jac --dev` because the
sv-imported name has no client-side presence to export. Each client module
`sv import`s the wire types it names in a signature straight from `main`
(`..main` from `components/`). Only the calls are centralised.

Nothing in this file invents a value. Every number, id, date and verdict on
screen came back from an endpoint this session.
"""

sv import from engine_core {
    audit_counts,
    engine_status,
    evaluate_case,
    freeze_proposal,
    get_clause_ladder,
    get_source_provenance,
    list_cases,
    minimise_finding,
    replay_control_pack,
    reveal_answer_key,
    run_probe,
    run_regression,
    stage_repair,
    AnswerKeyView,
    AuditCounts,
    CaseView,
    ClauseView,
    EngineStatus,
    FindingView,
    PatchStagingRun,
    ProbeRun,
    ProposalView,
    RegressionResult,
    SourceView,
    TraceView,
}


"""The nine steps of the cycle. Each one is gated on the RPC below it landing."""
enum:pub DemoStage: str {
    OPENING = "OPENING",
    BASELINE = "BASELINE",
    AGENT_RUNNING = "AGENT_RUNNING",
    FINDING = "FINDING",
    MINIMISED = "MINIMISED",
    BROAD_REJECTED = "BROAD_REJECTED",
    NARROW_ACCEPTED = "NARROW_ACCEPTED",
    FROZEN = "FROZEN",
    ANSWER_REVEALED = "ANSWER_REVEALED"
}


"""One row of the results matrix, from either the baseline or a regression.

`before` and `after` are the two verdict columns. Which pair they hold depends
on the source, and the matrix header says which: on the baseline they are the
seeded expectation beside what the walker returned, and on a regression they
are the baseline verdict beside the patched one.
"""
obj:pub MatrixRow {
    has case_id: str;
    has label: str;
    has control_kind: str;
    has before: str;
    has after: str;
    has first_failing: str;
    has trace: list[str];
    has ok: bool;
    has evaluated: bool = False;
    has changed: bool = False;
    has expectation: str = "";
    has note: str = "";
}


"""The header count for the current stage. `known` is False before the run that produces it."""
obj:pub StageCount {
    has known: bool = False;
    has passing: int = 0;
    has total: int = 0;
    has caption: str = "";
}


obj:pub EngineClient {

    # ------------------------------------------------------------------
    # Reads taken at mount. `replay_control_pack` is deliberately not here:
    # it writes seven Outcome nodes and is the BASELINE stage's own work.
    # ------------------------------------------------------------------

    async def status -> EngineStatus {
        return await engine_status();
    }

    async def source -> SourceView {
        return await get_source_provenance();
    }

    async def ladder -> list[ClauseView] {
        return await get_clause_ladder();
    }

    async def cases -> list[CaseView] {
        return await list_cases();
    }

    # ---------------- the cycle, one method per stage ----------------

    async def baseline -> list[TraceView] {
        return await replay_control_pack();
    }

    async def evaluate(case_id: str) -> TraceView {
        return await evaluate_case(case_id);
    }

    async def probe(goal: str) -> ProbeRun {
        return await run_probe(goal);
    }

    async def minimise(case_id: str) -> FindingView {
        return await minimise_finding(case_id);
    }

    async def stage -> PatchStagingRun {
        return await stage_repair();
    }

    async def regress(patch_id: str) -> RegressionResult {
        return await run_regression(patch_id);
    }

    async def freeze(patch_id: str) -> ProposalView {
        return await freeze_proposal(patch_id);
    }

    async def reveal(patch_id: str) -> AnswerKeyView {
        return await reveal_answer_key(patch_id);
    }

    async def audit -> AuditCounts {
        return await audit_counts();
    }

    # ---------------- derived view helpers ----------------

    """Join the seeded cases to the baseline replay. Both are in seed order.

    `baseline` is empty until the BASELINE stage runs, and the rows come back
    unevaluated rather than absent - the seven controls stay selectable from
    the first paint.
    """
    def matrix(seeded: list[CaseView], baseline: list[TraceView]) -> list[MatrixRow] {
        rows: list[MatrixRow] = [];
        # `case` is a reserved word in JavaScript and jac2js emits identifiers
        # verbatim, so naming this loop variable `case` compiles clean under
        # `jac check` and then dies in the Vite bundle. Keep it `entry`.
        for (index, entry) in enumerate(seeded) {
            expected = str(entry.expected_verdict);
            if index >= len(baseline) {
                rows.append(MatrixRow(
                    case_id=entry.case_id,
                    label=entry.label,
                    control_kind=entry.control_kind,
                    before=expected,
                    after="",
                    first_failing="",
                    trace=[],
                    ok=False,
                    evaluated=False
                ));
                continue;
            }
            view = baseline[index];
            actual = str(view.verdict);
            rows.append(MatrixRow(
                case_id=entry.case_id,
                label=entry.label,
                control_kind=entry.control_kind,
                before=expected,
                after=actual,
                first_failing=view.first_failing_clause,
                trace=[step for step in view.trace],
                ok=expected == actual,
                evaluated=True
            ));
        }
        return rows;
    }

    """The same seven rows read off a RegressionResult instead of the baseline."""
    def patched_matrix(result: RegressionResult) -> list[MatrixRow] {
        rows: list[MatrixRow] = [];
        for row in result.rows {
            rows.append(MatrixRow(
                case_id=row.case_id,
                label=row.label,
                control_kind=row.control_kind,
                before=str(row.baseline_verdict),
                after=str(row.patched_verdict),
                first_failing=row.patched_first_failing,
                trace=[step for step in row.patched_trace],
                ok=row.ok,
                evaluated=True,
                changed=row.changed,
                expectation=row.expectation,
                note=row.note
            ));
        }
        return rows;
    }

    """The header count for the current stage. Never a constant."""
    def stage_count(rows: list[MatrixRow], patched: bool) -> StageCount {
        evaluated = [row for row in rows if row.evaluated];
        if len(evaluated) == 0 {
            return StageCount(known=False, caption="Control pack not replayed yet");
        }
        holding = len([row for row in evaluated if row.ok]);
        caption = "Controls holding under the patch"
            if patched
            else "Walker verdicts matching the seeded expectation";
        return StageCount(known=True, passing=holding, total=len(evaluated), caption=caption);
    }

    """The clause parameter a repair would change, read off the live ladder."""
    def authoritative_days(ladder: list[ClauseView]) -> int {
        best: int = 0;
        for clause in ladder {
            if clause.param_days > best {
                best = clause.param_days;
            }
        }
        return best;
    }

    def stages -> list[DemoStage] {
        return [
            DemoStage.OPENING,
            DemoStage.BASELINE,
            DemoStage.AGENT_RUNNING,
            DemoStage.FINDING,
            DemoStage.MINIMISED,
            DemoStage.BROAD_REJECTED,
            DemoStage.NARROW_ACCEPTED,
            DemoStage.FROZEN,
            DemoStage.ANSWER_REVEALED,
        ];
    }

    """What the advance button offers to do next."""
    def next_label(stage: DemoStage) -> str {
        if stage == DemoStage.OPENING { return "Run baseline"; }
        if stage == DemoStage.BASELINE { return "Run probe"; }
        if stage == DemoStage.AGENT_RUNNING { return "Show finding"; }
        if stage == DemoStage.FINDING { return "Minimise the defect"; }
        if stage == DemoStage.MINIMISED { return "Stage repair, test broad"; }
        if stage == DemoStage.BROAD_REJECTED { return "Test narrow repair"; }
        if stage == DemoStage.NARROW_ACCEPTED { return "Freeze proposal"; }
        if stage == DemoStage.FROZEN { return "Reveal answer key"; }
        return "Cycle complete";
    }

    """What is running, named by the endpoint doing the work."""
    def busy_label(stage: DemoStage) -> str {
        if stage == DemoStage.BASELINE { return "replay_control_pack"; }
        if stage == DemoStage.AGENT_RUNNING { return "run_probe"; }
        if stage == DemoStage.FINDING { return "reading the probe"; }
        if stage == DemoStage.MINIMISED { return "minimise_finding"; }
        if stage == DemoStage.BROAD_REJECTED { return "stage_repair, run_regression"; }
        if stage == DemoStage.NARROW_ACCEPTED { return "run_regression"; }
        if stage == DemoStage.FROZEN { return "freeze_proposal"; }
        if stage == DemoStage.ANSWER_REVEALED { return "reveal_answer_key"; }
        return "";
    }

    """Stage index, used for ordering comparisons in the panels."""
    def rank(stage: DemoStage) -> int {
        for (index, item) in enumerate(self.stages()) {
            if item == stage {
                return index;
            }
        }
        return 0;
    }

    """True once the cycle has reached `at_least`."""
    def reached(stage: DemoStage, at_least: DemoStage) -> bool {
        return self.rank(stage) >= self.rank(at_least);
    }
}
