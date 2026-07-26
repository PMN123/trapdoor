import "./ResultsMatrix.css";
import from ..ui_fixtures {
    CaseResultFixture,
    DemoStage,
    FixtureAdapter,
}


def verdict_class(verdict: str) -> str {
    if verdict == "ELIGIBLE" { return "verdict eligible"; }
    if verdict == "DENIED" { return "verdict denied"; }
    return "verdict review";
}


def:pub ResultsMatrix(
    adapter: FixtureAdapter,
    stage: DemoStage,
) -> JsxElement {
    results: list[CaseResultFixture] = adapter.results();
    patched_visible: bool = (
        stage == DemoStage.NARROW_ACCEPTED
        or stage == DemoStage.FROZEN
        or stage == DemoStage.ANSWER_REVEALED
    );

    return <section className="panel matrix-panel" aria-labelledby="results-matrix-title">
        <header className="panel-heading">
            <div>
                <p className="eyebrow">SEVEN FIXED CONTROLS</p>
                <h2 id="results-matrix-title">Results matrix</h2>
            </div>
            <span className="matrix-count">7 / 7</span>
        </header>
        <div className="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Case · readable label</th>
                        <th>Baseline</th>
                        <th>Narrow 540-day repair</th>
                    </tr>
                </thead>
                <tbody>
                    {for result in results {
                        <tr key={result.case_id}>
                            <td>
                                <strong>{result.case_id}</strong>
                                <span>{result.label}</span>
                            </td>
                            <td>
                                <span className={verdict_class(result.baseline_verdict)}>
                                    {result.baseline_verdict}
                                </span>
                                <small>{result.baseline_clause}</small>
                            </td>
                            <td>
                                {if patched_visible {
                                    <span
                                        key={result.case_id + "-verdict"}
                                        className={verdict_class(result.patched_verdict)}
                                    >
                                        {result.patched_verdict}
                                    </span>
                                    <small key={result.case_id + "-clause"}>
                                        {result.patched_clause}
                                    </small>
                                } else {
                                    <span
                                        key={result.case_id + "-locked"}
                                        className="locked-result"
                                    >
                                        LOCKED
                                    </span>
                                }}
                            </td>
                        </tr>
                    }}
                </tbody>
            </table>
        </div>
    </section>;
}
