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
sv import from engine_core {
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
import from .components.StoryRail { StoryRail }
import from .components.RuleLab { RuleLab }


glob ENGINE: EngineClient = EngineClient();

glob PROBE_GOAL: str =
    "Find a worker who filed on time but loses work authorization while the "
    "renewal is still pending.";

# The case the repair cycle is built around. The engine decides what happens to
# it; nothing about its verdict is assumed here.
glob FOCUS_CASE_ID: str = "C-001";


def:pub app -> JsxElement {
    # The lab can load independently, without seeding the walkthrough graph.
    if window.location.search == "?lab=overtime" {
        return <RuleLab />;
    }
    return <Walkthrough />;
}


def Walkthrough -> JsxElement {
    has stage_index: int = 0;
    has loaded: bool = False;
    has load_error: str = "";
    has busy: str = "";
    has stage_error: str = "";
    has active_tab: str = "graph";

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
            active_tab = "controls";
            return True;
        }
        if next_stage == DemoStage.AGENT_RUNNING {
            probe_run = await ENGINE.probe(PROBE_GOAL);
            probe = probe_run;
            active_tab = "probe";
            return True;
        }
        if next_stage == DemoStage.FINDING {
            if probe is None {
                stage_error = "No probe to read. Run the probe first.";
                return False;
            }
            # The finding stage selects the walker's independently returned
            # trace. The graph and probe panel now point at the same evidence.
            selected_case_id = probe.trace.case_id;
            selected_trace = probe.trace;
            active_tab = "graph";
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
            active_tab = "evidence";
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
            active_tab = "evidence";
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
            active_tab = "evidence";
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
            active_tab = "evidence";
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
            active_tab = "evidence";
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
        if next_stage == DemoStage.AGENT_RUNNING {
            # Move to the live probe view before awaiting the endpoint so a
            # real model wait is visible and other RPCs never impersonate it.
            active_tab = "probe";
        }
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
        active_tab = "graph";
    }

    def handle_reset(_event: MouseEvent) {
        reset_demo();
    }

    def show_graph(_event: MouseEvent) {
        active_tab = "graph";
    }

    def show_controls(_event: MouseEvent) {
        active_tab = "controls";
    }

    def show_probe(_event: MouseEvent) {
        active_tab = "probe";
    }

    def show_evidence(_event: MouseEvent) {
        active_tab = "evidence";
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
                        <p>Start it with <code>jac start main.jac</code> and reload.</p>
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
                    <span className="brand-lockup">
                        <span className="brand-symbol" aria-hidden="true">T</span>
                        <span className="brand-name">Trapdoor</span>
                    </span>
                    <a className="lab-link" href="?lab=overtime">Overtime rule lab ↗</a>
                    <span className="stage-label" aria-live="polite">
                        {str(stage).replace("_", " ")}
                    </span>
                </div>
                <h1>
                    Can this rule survive its edge cases?
                </h1>
                <p className="story-copy">
                    Seven synthetic applicant controls move through the same policy graph.
                    A model may propose; Jac walkers verify every verdict, regression, and seal.
                </p>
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
                    {"Working" if busy else ENGINE.next_label(stage)}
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

        <StoryRail
            status={status}
            selectedTrace={selected_trace}
            probe={probe}
            staging={staging}
            broad={broad}
            narrow={narrow}
            proposal={proposal}
            answer={answer}
            stage={stage}
            busy={busy}
        />

        <ol className="stage-track" aria-label="Repair cycle sequence">
            {for (index, item) in enumerate(stages) {
                <li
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
                    <span className="step-label">{str(item).replace("_", " ")}</span>
                </li>
            }}
        </ol>

        <div className="sr-only" aria-live="polite">
            {
                "Running " + busy
                if busy
                else "Current stage " + str(stage).replace("_", " ")
            }
        </div>

        <section
            className="workspace"
            aria-label="Trapdoor evidence workbench"
            aria-busy={"true" if busy else "false"}
        >
            <div className="workspace-tabs" role="tablist" aria-label="Evidence views">
                <button
                    id="tab-graph"
                    type="button"
                    role="tab"
                    aria-selected={"true" if active_tab == "graph" else "false"}
                    aria-controls="panel-graph"
                    onClick={show_graph}
                >
                    Policy graph
                </button>
                <button
                    id="tab-controls"
                    type="button"
                    role="tab"
                    aria-selected={"true" if active_tab == "controls" else "false"}
                    aria-controls="panel-controls"
                    onClick={show_controls}
                >
                    Controls <span className="tab-count">{str(len(seeded))}</span>
                </button>
                <button
                    id="tab-probe"
                    type="button"
                    role="tab"
                    aria-selected={"true" if active_tab == "probe" else "false"}
                    aria-controls="panel-probe"
                    onClick={show_probe}
                >
                    Probe run
                </button>
                <button
                    id="tab-evidence"
                    type="button"
                    role="tab"
                    aria-selected={"true" if active_tab == "evidence" else "false"}
                    aria-controls="panel-evidence"
                    onClick={show_evidence}
                >
                    Repair evidence
                </button>
            </div>

            {if active_tab == "graph" {
                <div
                    key="graph"
                    className="workspace-panel"
                    id="panel-graph"
                    role="tabpanel"
                    aria-labelledby="tab-graph"
                >
                    <PolicyGraph
                        ladder={ladder}
                        source={source}
                        selectedCase={selected_case}
                        trace={selected_trace}
                        selecting={selecting}
                        error={select_error}
                    />
                </div>
            } elif active_tab == "controls" {
                <div
                    key="controls"
                    className="workspace-panel"
                    id="panel-controls"
                    role="tabpanel"
                    aria-labelledby="tab-controls"
                >
                    <ResultsMatrix
                        rows={rows}
                        counts={counts}
                        selectedCase={selected_case}
                        selecting={selecting}
                        error={select_error}
                        patched={patched}
                        onSelect={select_case}
                    />
                </div>
            } elif active_tab == "probe" {
                <div
                    key="probe"
                    className="workspace-panel"
                    id="panel-probe"
                    role="tabpanel"
                    aria-labelledby="tab-probe"
                >
                    <AgentActivity probe={probe} stage={stage} busy={busy} />
                </div>
            } else {
                <div
                    key="evidence"
                    className="workspace-panel"
                    id="panel-evidence"
                    role="tabpanel"
                    aria-labelledby="tab-evidence"
                >
                    <RepairEvidence
                        stage={stage}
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
                </div>
            }}
        </section>
      </main>
    </div>;
}
