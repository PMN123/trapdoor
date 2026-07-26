import "./ResultsMatrix.css";
import from ..engine_client { DemoStage, Live, MatrixRow, StageCount }


def verdict_class(verdict: str) -> str {
    if verdict == "ELIGIBLE" { return "verdict eligible"; }
    if verdict == "DENIED" { return "verdict denied"; }
    return "verdict review";
}


"""The control pack: what each case was seeded to expect, beside what the walker returned.

The header count comes from `StageCount` and changes with the stage. It is
never a literal - during the opening there is no count at all, and during a
regression stage it reports that run, not the baseline.
"""
def:pub ResultsMatrix(
    rows: list[MatrixRow],
    stage: DemoStage,
    counts: StageCount,
) -> JsxElement {
    show_results: bool = stage != DemoStage.OPENING;

    return <section className="panel matrix-panel" aria-labelledby="results-matrix-title">
        <header className="panel-heading">
            <div>
                <p className="eyebrow">{str(len(rows)) + " FIXED CONTROLS"}</p>
                <h2 id="results-matrix-title">Results matrix</h2>
            </div>
            <span className={"matrix-count" if counts.known else "matrix-count unknown"}>
                {str(counts.passing) + " / " + str(counts.total) if counts.known else "—"}
            </span>
        </header>
        <p className="matrix-caption">{counts.caption}</p>
        <div className="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Case · control kind</th>
                        <th>Seeded expectation</th>
                        <th>Walker returned</th>
                        <th>First fail</th>
                    </tr>
                </thead>
                <tbody>
                    {for row in rows {
                        <tr key={row.case_id} className={"agrees" if row.agrees else "disagrees"}>
                            <td>
                                <strong>{row.case_id}</strong>
                                <span>{row.label}</span>
                                <em>{row.control_kind}</em>
                            </td>
                            <td>
                                <span className={verdict_class(row.expected_verdict)}>
                                    {row.expected_verdict}
                                </span>
                            </td>
                            <td>
                                {if show_results {
                                    <span
                                        key={row.case_id + "-actual"}
                                        className={verdict_class(row.actual_verdict)}
                                    >
                                        {row.actual_verdict}
                                    </span>
                                } else {
                                    <span key={row.case_id + "-locked"} className="locked-result">
                                        NOT RUN
                                    </span>
                                }}
                            </td>
                            <td>
                                <small>
                                    {
                                        (row.first_failing_clause if row.first_failing_clause else "—")
                                        if show_results
                                        else "—"
                                    }
                                </small>
                                {if show_results {
                                    <small key={row.case_id + "-trace"} className="trace-cell">
                                        {"·".join(row.trace)}
                                    </small>
                                }}
                            </td>
                        </tr>
                    }}
                </tbody>
            </table>
        </div>
    </section>;
}
