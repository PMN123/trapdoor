import "./ClauseLadder.css";
import from ..ui_fixtures {
    ClauseFixture,
    DemoStage,
    FixtureAdapter,
}


def:pub ClauseLadder(
    adapter: FixtureAdapter,
    stage: DemoStage,
) -> JsxElement {
    clauses: list[ClauseFixture] = adapter.clauses();
    trace_visible: bool = stage != DemoStage.OPENING;

    return <section className="panel ladder-panel" aria-labelledby="clause-ladder-title">
        <header className="panel-heading">
            <div>
                <p className="eyebrow">DETERMINISTIC WALKER</p>
                <h2 id="clause-ladder-title">Clause ladder</h2>
            </div>
            <span className="case-chip">C-001</span>
        </header>
        <p className="trace-caption">
            {"C1 → C2 → C3 → C4 → C5" if trace_visible else "Awaiting baseline evaluation"}
        </p>
        <ol className="ladder">
            {for clause in clauses {
                <li
                    key={clause.clause_id}
                    className={
                        "rung rung-fail"
                        if trace_visible and clause.clause_id == "C5"
                        else "rung rung-pass"
                        if trace_visible
                        else "rung rung-neutral"
                    }
                >
                    <span className="rung-id">{clause.clause_id}</span>
                    <span className="rung-copy">
                        <strong>{clause.heading}</strong>
                        <small>{clause.citation}</small>
                    </span>
                    <span className="rung-status">
                        {
                            "FAIL"
                            if trace_visible and clause.clause_id == "C5"
                            else "PASS"
                            if trace_visible
                            else "UNVISITED"
                        }
                    </span>
                </li>
            }}
        </ol>
        <p className="failure-callout">
            {
                "First failure: C5 · authorization terminates on day 180"
                if trace_visible
                else "Run the baseline to expose the first failing clause."
            }
        </p>
    </section>;
}
