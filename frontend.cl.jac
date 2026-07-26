"""The Trapdoor workbench: one stateful shell over four stateless panels.

All page state and every handler live here; the panels are pure functions of
props. The shell holds server objects as `T | None` because a shared archetype
cannot be constructed in the browser - `FindingView()` type-checks and then
throws `FindingView is not defined` at mount.

Wire types are `sv import`ed straight from `main` rather than through
`engine_client`, which cannot re-export them under `--dev`. Endpoint calls stay
in `EngineClient`; only the type names are imported here.
"""

import "./frontend.css";
sv import from main {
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
import from .engine_client { DemoStage, EngineClient, MatrixRow, StageCount }
import from .components.PolicyGraph { PolicyGraph }
import from .components.AgentActivity { AgentActivity }
import from .components.ResultsMatrix { ResultsMatrix }
import from .components.RepairEvidence { RepairEvidence }


glob ENGINE: EngineClient = EngineClient();

glob PROBE_GOAL: str =
    "Find a worker who filed on time but loses work authorization while the "
    "renewal is still pending.";

# The case the repair cycle is built around. The engine decides what happens to
# it; nothing about its verdict is assumed here.
glob FOCUS_CASE_ID: str = "C-001";


def:pub app -> JsxElement {
    has stage_index: int = 0;
    has loaded: bool = False;
    has load_error: str = "";
    has busy: str = "";
    has stage_error: str = "";

    has status: EngineStatus | None = None;
    has source: SourceView | None = None;
    has ladder: list[ClauseView] = [];
    has seeded: list[CaseView] = [];
    has baseline: list[TraceView] = [];

    has selected_case_id: str = FOCUS_CASE_ID;
    has selected_trace: TraceView | None = None;
    has selecting: str = "";
    has select_error: str = "";

    has probe: ProbeRun | None = None;
    has finding: FindingView | None = None;
    has staging: PatchStagingRun | None = None;
    has broad: RegressionResult | None = None;
    has narrow: RegressionResult | None = None;
    has proposal: ProposalView | None = None;
    has answer: AnswerKeyView | None = None;
    has audit_before: AuditCounts | None = None;
    has audit_after: AuditCounts | None = None;

    stages: list[DemoStage] = ENGINE.stages();
    stage: DemoStage = stages[stage_index];
    at_end: bool = stage_index == len(stages) - 1;

    # The matrix reads the baseline replay until a patch is under test, then
    # the rows of that patch's own regression.
    patched: RegressionResult | None = None;
    if stage == DemoStage.BROAD_REJECTED {
        patched = broad;
    } elif ENGINE.reached(stage, DemoStage.NARROW_ACCEPTED) {
        patched = narrow;
    }
    rows: list[MatrixRow] = ENGINE.matrix(seeded, baseline);
    if patched is not None {
        rows = ENGINE.patched_matrix(patched);
    }
    counts: StageCount = ENGINE.stage_count(rows, patched is not None);

    selected_case: CaseView | None = None;
    for entry in seeded {
        if entry.case_id == selected_case_id {
            selected_case = entry;
        }
    }

    async def load_engine {
        try {
            engine_view = await ENGINE.status();
            source_view = await ENGINE.source();
            ladder_view = await ENGINE.ladder();
            case_views = await ENGINE.cases();
            status = engine_view;
            source = source_view;
            ladder = ladder_view;
            seeded = case_views;
            loaded = True;
            load_error = "";
        } except Exception as err {
            loaded = False;
            load_error = str(err);
        }
    }

    async can with entry {
        await load_engine();
    }

    """Run the work the stage being entered requires. False leaves the stage where it was."""
    async def enter_stage(next_stage: DemoStage) -> bool {
        if next_stage == DemoStage.BASELINE {
            replay = await ENGINE.baseline();
            baseline = replay;
            for (index, entry) in enumerate(seeded) {
                if entry.case_id == selected_case_id and index < len(replay) {
                    selected_trace = replay[index];
                }
            }
            return True;
        }
        if next_stage == DemoStage.AGENT_RUNNING {
            probe = await ENGINE.probe(PROBE_GOAL);
            return True;
        }
        if next_stage == DemoStage.FINDING {
            if probe is None {
                stage_error = "No probe to read. Run the probe first.";
                return False;
            }
            return True;
        }
        if next_stage == DemoStage.MINIMISED {
            before = await ENGINE.audit();
            found = await ENGINE.minimise(FOCUS_CASE_ID);
            after = await ENGINE.audit();
            if not found.found {
                stage_error = "minimise_finding found no violation. " + found.note;
                return False;
            }
            audit_before = before;
            finding = found;
            audit_after = after;
            return True;
        }
        if next_stage == DemoStage.BROAD_REJECTED {
            run = staging;
            if run is None {
                run = await ENGINE.stage();
            }
            if not run.staged {
                errors = "; ".join(run.validation_errors);
                stage_error = "stage_repair staged nothing. " + run.note + " " + errors;
                return False;
            }
            staging = run;
            result = await ENGINE.regress(run.broad_patch_id);
            if len(result.rows) == 0 {
                stage_error = "run_regression returned no rows. " + result.rejected_because;
                return False;
            }
            broad = result;
            audit_after = await ENGINE.audit();
            return True;
        }
        if next_stage == DemoStage.NARROW_ACCEPTED {
            run = staging;
            if run is None {
                stage_error = "Nothing staged. Re-run the broad test first.";
                return False;
            }
            result = await ENGINE.regress(run.narrow_patch_id);
            if len(result.rows) == 0 {
                stage_error = "run_regression returned no rows. " + result.rejected_because;
                return False;
            }
            narrow = result;
            audit_after = await ENGINE.audit();
            return True;
        }
        if next_stage == DemoStage.FROZEN {
            run = staging;
            if run is None {
                stage_error = "Nothing staged. Re-run the broad test first.";
                return False;
            }
            view = await ENGINE.freeze(run.narrow_patch_id);  # jac:ignore[W6002] EngineClient's own method, not Object.freeze
            proposal = view;
            if not view.frozen {
                stage_error = "freeze_proposal refused to seal. " + view.note;
                return False;
            }
            return True;
        }
        if next_stage == DemoStage.ANSWER_REVEALED {
            run = staging;
            if run is None {
                stage_error = "Nothing staged. Re-run the broad test first.";
                return False;
            }
            # A locked key is a real answer, not a failure: the stage advances
            # and the panel renders `lock_reason`.
            answer = await ENGINE.reveal(run.narrow_patch_id);
            return True;
        }
        return True;
    }

    async def handle_advance(_event: MouseEvent) {
        if at_end or busy {
            return;
        }
        next_stage = stages[stage_index + 1];
        busy = ENGINE.busy_label(next_stage);
        stage_error = "";
        advanced: bool = False;
        try {
            advanced = await enter_stage(next_stage);
        } except Exception as err {
            stage_error = ENGINE.busy_label(next_stage) + " failed. " + str(err);
        }
        busy = "";
        if advanced {
            stage_index = stage_index + 1;
        }
    }

    """Selecting a control re-adjudicates it. The trace drives the policy graph."""
    async def select_case(case_id: str) -> None {
        if selecting {
            return;
        }
        selecting = case_id;
        select_error = "";
        try {
            view = await ENGINE.evaluate(case_id);
            selected_case_id = case_id;
            selected_trace = view;
        } except Exception as err {
            select_error = "evaluate_case(" + case_id + ") failed. " + str(err);
        }
        selecting = "";
    }

    """Return the client to the opening. Server records are left exactly as they are."""
    def reset_demo {
        stage_index = 0;
        baseline = [];
        selected_case_id = FOCUS_CASE_ID;
        selected_trace = None;
        selecting = "";
        select_error = "";
        probe = None;
        finding = None;
        staging = None;
        broad = None;
        narrow = None;
        proposal = None;
        answer = None;
        audit_before = None;
        audit_after = None;
        busy = "";
        stage_error = "";
        load_error = "";
    }

    def handle_reset(_event: MouseEvent) {
        reset_demo();
    }

    def handle_key(event: KeyboardEvent) {
        if event.key == "r" or event.key == "R" {
            reset_demo();
        }
    }

    # No matching `can with exit`: entry and exit compile to separate closures,
    # so an exit block could not see this handler and the removal would silently
    # no-op. `app` is the root component and never unmounts, so the listener is
    # meant to live for the lifetime of the page.
    can with entry {
        window.addEventListener("keydown", handle_key);
    }

    if not loaded {
        return <div className="trapdoor-demo">
            <main className="demo-shell boot">
                <h1 className="boot-title">TRAPDOOR</h1>
                {if load_error {
                    <div key="err" className="boot-error" role="alert">
                        <strong>Engine unreachable.</strong>
                        <code>{load_error}</code>
                        <p>Start it with <code>jac start app.jac</code> and reload.</p>
                    </div>
                } else {
                    <p key="wait" className="boot-wait">
                        Reading the pinned 2022-01-01 policy graph
                    </p>
                }}
            </main>
        </div>;
    }

    return <div className="trapdoor-demo">
      <main className="demo-shell">
        <header className="demo-header">
            <div className="identity-block">
                <div className="brand-line">
                    <span className="brand-mark">TRAPDOOR</span>
                    <span className="blind-chip">SOURCE-BLIND RETRODICTION</span>
                    <span className="stage-chip">{str(stage).replace("_", " ")}</span>
                </div>
                <h1>
                    A USCIS regulation writer testing whether a 180-day rule
                    harms someone who filed on time.
                </h1>
            </div>
            <div className="controls" aria-label="Cycle controls">
                <button className="reset-button" onClick={handle_reset}>
                    Reset <span className="keycap">R</span>
                </button>
                <button
                    className="advance-button"
                    onClick={handle_advance}
                    disabled={at_end or busy != ""}
                >
                    {"Running " + busy if busy else ENGINE.next_label(stage)}
                </button>
            </div>
        </header>

        {if stage_error {
            <p key="stage-err" className="stage-error" role="alert">
                <strong>Stage held at {str(stage).replace("_", " ")}.</strong>
                {stage_error}
                <span className="retry-hint">Press the same button to retry.</span>
            </p>
        }}

        {if source is not None {
            <section key="banner" className="source-banner" aria-label="Regulation source provenance">
                <strong className="banner-line">{source.citation}</strong>
                <span className="banner-snapshot">Snapshot {source.snapshot_date}</span>
                <span className="banner-strip">
                    ingest {source.ingest_mode}, stripped {str(source.stripped_count)} of
                    [{", ".join(source.stripped_elements)}]
                </span>
                <code className="banner-hash">body SHA-256 {source.body_sha256}</code>
                {if source.ingest_mode == "HAND_EXTRACT" {
                    <p key="note" className="banner-note">{source.provenance_note}</p>
                }}
            </section>
        }}

        {if status is not None {
            <section key="engine" className="engine-strip" aria-label="Engine status">
                <span>{str(status.clause_count)} clauses</span>
                <span>{str(status.case_count)} controls</span>
                <span>{str(status.invariant_count)} invariants</span>
                <span>model {status.llm_backend}</span>
                <span className="strip-hash">source {status.source_sha256[:16]}</span>
            </section>
        }}

        <nav className="stage-track" aria-label="Repair cycle sequence">
            {for (index, item) in enumerate(stages) {
                <span
                    key={str(item)}
                    aria-current={"step" if index == stage_index else "false"}
                    className={
                        "stage-step current"
                        if index == stage_index
                        else "stage-step complete"
                        if index < stage_index
                        else "stage-step upcoming"
                    }
                >
                    <span className="step-number">{str(index + 1)}</span>
                    {str(item).replace("_", " ")}
                </span>
            }}
        </nav>

        <section className="panel-grid">
            <PolicyGraph
                ladder={ladder}
                source={source}
                selectedCase={selected_case}
                trace={selected_trace}
                selecting={selecting}
                error={select_error}
            />
            <AgentActivity probe={probe} stage={stage} busy={busy} />
            <ResultsMatrix
                rows={rows}
                counts={counts}
                selectedCase={selected_case}
                selecting={selecting}
                error={select_error}
                patched={patched}
                onSelect={select_case}
            />
            <RepairEvidence
                ladderDays={ENGINE.authoritative_days(ladder)}
                finding={finding}
                staging={staging}
                broad={broad}
                narrow={narrow}
                proposal={proposal}
                answer={answer}
                auditBefore={audit_before}
                auditAfter={audit_after}
            />
        </section>
      </main>
    </div>;
}
