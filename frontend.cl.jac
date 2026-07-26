import "./frontend.css";
import from .ui_fixtures {
    DemoStage,
    FixtureAdapter,
    SourceFixture,
}
import from .components.ClauseLadder { ClauseLadder }
import from .components.AgentActivity { AgentActivity }
import from .components.ResultsMatrix { ResultsMatrix }
import from .components.RepairEvidence { RepairEvidence }


glob DEMO_FIXTURES: FixtureAdapter = FixtureAdapter();


def:pub app -> JsxElement {
    has stage_index: int = 0;

    stages: list[DemoStage] = DEMO_FIXTURES.stages();
    stage: DemoStage = stages[stage_index];
    source: SourceFixture = DEMO_FIXTURES.source();
    at_end: bool = stage_index == len(stages) - 1;

    def handle_advance(_event: MouseEvent) {
        if not at_end {
            stage_index = stage_index + 1;
        }
    }

    def handle_reset(_event: MouseEvent) {
        stage_index = 0;
    }

    def handle_key(event: KeyboardEvent) {
        if event.key == "r" or event.key == "R" {
            stage_index = 0;
        }
    }

    can with entry {
        window.addEventListener("keydown", handle_key);
    }

    can with exit {
        window.removeEventListener("keydown", handle_key);
    }

    return <div className="trapdoor-demo">
      <main className="demo-shell">
        <header className="demo-header">
            <div className="identity-block">
                <div className="brand-line">
                    <span className="brand-mark">TRAPDOOR</span>
                    <span className="blind-chip">BLINDED RETRODICTION</span>
                    <span className="stage-chip">{stage}</span>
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
                    disabled={at_end}
                >
                    {DEMO_FIXTURES.next_label(stage)}
                    <span aria-hidden="true">→</span>
                </button>
            </div>
        </header>

        <section className="source-banner" aria-label="Regulation source provenance">
            <strong>
                {source.citation} · Snapshot {source.snapshot_date} · {source.ingest_note}
            </strong>
            <span>stripped_count {str(source.stripped_count)}</span>
            <code>body SHA-256 · {source.body_sha256}</code>
        </section>

        <nav className="stage-track" aria-label="Demo sequence">
            {for (index, item) in enumerate(stages) {
                <span
                    key={item}
                    className={
                        "stage-step current"
                        if index == stage_index
                        else "stage-step complete"
                        if index < stage_index
                        else "stage-step upcoming"
                    }
                >
                    <span className="step-number">{str(index + 1)}</span>
                    {item.replace("_", " ")}
                </span>
            }}
        </nav>

        <section className="panel-grid">
            <ClauseLadder adapter={DEMO_FIXTURES} stage={stage} />
            <AgentActivity adapter={DEMO_FIXTURES} stage={stage} />
            <ResultsMatrix adapter={DEMO_FIXTURES} stage={stage} />
            <RepairEvidence adapter={DEMO_FIXTURES} stage={stage} />
        </section>
      </main>
    </div>;
}
