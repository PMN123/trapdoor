import "./frontend.css";
import from .engine_client {
    CaseView,
    ClauseView,
    DemoStage,
    EngineClient,
    EngineStatus,
    FreezeResult,
    Live,
    MatrixRow,
    MinimalFactSet,
    ProbeRun,
    RegressionResult,
    RevealResult,
    SourceView,
    StageCount,
    TraceView,
}
import from .components.ClauseLadder { ClauseLadder }
import from .components.AgentActivity { AgentActivity }
import from .components.ResultsMatrix { ResultsMatrix }
import from .components.RepairEvidence { RepairEvidence }


glob ENGINE: EngineClient = EngineClient();

glob PROBE_GOAL: str =
    "Find a worker who filed on time but loses work authorization while the "
    "renewal is still pending.";

# The case the demo drives the ladder with. The engine decides what happens to
# it; nothing about its verdict is assumed here.
glob FOCUS_CASE_ID: str = "C-001";


def:pub app -> JsxElement {
    has stage_index: int = 0;
    has loaded: bool = False;
    has load_error: str = "";
    has busy: str = "";

    has status: EngineStatus | None = None;
    has source: SourceView | None = None;
    has ladder: list[ClauseView] = [];
    has rows: list[MatrixRow] = [];

    has probe: ProbeRun | None = None;
    has facts: MinimalFactSet = MinimalFactSet();
    has broad: RegressionResult = RegressionResult();
    has narrow: RegressionResult = RegressionResult();
    has frozen: FreezeResult = FreezeResult();
    has revealed: RevealResult = RevealResult();

    stages: list[DemoStage] = ENGINE.stages();
    stage: DemoStage = stages[stage_index];
    at_end: bool = stage_index == len(stages) - 1;
    authoritative_days: int = ENGINE.authoritative_days(ladder);
    counts: StageCount = ENGINE.stage_count(stage, rows, broad, narrow);

    focus_trace: list[str] = [];
    focus_failing: str = "";
    for row in rows {
        if row.case_id == FOCUS_CASE_ID {
            focus_trace = row.trace;
            focus_failing = row.first_failing_clause;
        }
    }

    async def load_engine {
        try {
            engine_status_view = await ENGINE.status();
            source_view = await ENGINE.source();
            ladder_view = await ENGINE.ladder();
            case_views: list[CaseView] = await ENGINE.cases();
            baseline_views: list[TraceView] = await ENGINE.baseline();
            status = engine_status_view;
            source = source_view;
            ladder = ladder_view;
            rows = ENGINE.matrix(case_views, baseline_views);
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

    """Run whatever engine work the stage we are entering requires."""
    async def enter_stage(next_stage: DemoStage) {
        if next_stage == DemoStage.AGENT_RUNNING {
            busy = "Probing - the model is calling walker tools…";
            try {
                probe = await ENGINE.probe(PROBE_GOAL);
            } except Exception as err {
                load_error = "Probe failed: " + str(err);
            }
            busy = "";
        } elif next_stage == DemoStage.MINIMISED {
            facts = await ENGINE.minimise(FOCUS_CASE_ID);
        } elif next_stage == DemoStage.BROAD_REJECTED {
            broad = await ENGINE.broad_regression();
        } elif next_stage == DemoStage.NARROW_ACCEPTED {
            narrow = await ENGINE.narrow_regression();
        } elif next_stage == DemoStage.FROZEN {
            current_status = status;
            current_source = source;
            if current_status and current_source {
                frozen = await ENGINE.freeze_proposal(
                    current_status, current_source, authoritative_days
                );
            }
        } elif next_stage == DemoStage.ANSWER_REVEALED {
            revealed = await ENGINE.reveal();
        }
    }

    async def handle_advance(_event: MouseEvent) {
        if at_end or busy {
            return;
        }
        next_index = stage_index + 1;
        stage_index = next_index;
        await enter_stage(stages[next_index]);
    }

    """R rewinds the demo to the opening and drops every derived result."""
    def reset_demo {
        stage_index = 0;
        probe = None;
        facts = MinimalFactSet();
        broad = RegressionResult();
        narrow = RegressionResult();
        frozen = FreezeResult();
        revealed = RevealResult();
        busy = "";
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
                    <div key="err" className="boot-error">
                        <strong>Engine unreachable.</strong>
                        <code>{load_error}</code>
                        <p>Start it with <code>jac start main.jac</code> and reload.</p>
                    </div>
                } else {
                    <p key="wait" className="boot-wait">Reading the pinned 2022-01-01 policy graph…</p>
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
                    <span className="blind-chip">BLINDED RETRODICTION</span>
                    <span className="stage-chip">{str(stage)}</span>
                </div>
                <h1>
                    A USCIS regulation writer testing whether a 180-day rule
                    harms someone who filed on time.
                </h1>
            </div>
            <div className="controls" aria-label="Demo controls">
                <button className="reset-button" onClick={handle_reset}>
                    Reset <span className="keycap">R</span>
                </button>
                <button
                    className="advance-button"
                    onClick={handle_advance}
                    disabled={at_end or busy != ""}
                >
                    {busy if busy else ENGINE.next_label(stage)}
                    <span aria-hidden="true">→</span>
                </button>
            </div>
        </header>

        {if source is not None {
            <section key="banner" className="source-banner" aria-label="Regulation source provenance">
                <strong className="banner-line">
                    {source.citation} · Snapshot {source.snapshot_date} · ingest {source.ingest_mode}
                </strong>
                <span className="banner-strip">
                    stripped {str(source.stripped_count)} of [{", ".join(source.stripped_elements)}]
                </span>
                <code className="banner-hash">live body SHA-256 · {source.body_sha256}</code>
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
                <span>model · {status.llm_backend}</span>
                <span>source SHA-256 · {status.source_sha256[:16]}…</span>
            </section>
        }}

        <nav className="stage-track" aria-label="Demo sequence">
            {for (index, item) in enumerate(stages) {
                <span
                    key={str(item)}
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
            <ClauseLadder
                ladder={ladder}
                stage={stage}
                caseId={FOCUS_CASE_ID}
                trace={focus_trace}
                firstFailing={focus_failing}
            />
            <AgentActivity probe={probe} stage={stage} busy={busy} />
            <ResultsMatrix rows={rows} stage={stage} counts={counts} />
            <RepairEvidence
                stage={stage}
                facts={facts}
                broad={broad}
                narrow={narrow}
                frozen={frozen}
                revealed={revealed}
                authoritativeDays={authoritative_days}
            />
        </section>
      </main>
    </div>;
}
