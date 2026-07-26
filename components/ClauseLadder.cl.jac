import "./ClauseLadder.css";
import from ..engine_client { ClauseView, DemoStage }


"""The ladder rendered straight from `get_clause_ladder()` and one live trace.

Three states, never two: a rung the walker reached and passed, the rung it
failed on, and rungs it never visited. An unvisited rung is not a pass - the
walker stops at the first failure, so C-004 only ever produces `["C1"]`.
"""
def:pub ClauseLadder(
    ladder: list[ClauseView],
    stage: DemoStage,
    caseId: str,
    trace: list[str],
    firstFailing: str,
) -> JsxElement {
    evaluated: bool = stage != DemoStage.OPENING and len(trace) > 0;

    return <section className="panel ladder-panel" aria-labelledby="clause-ladder-title">
        <header className="panel-heading">
            <div>
                <p className="eyebrow">DETERMINISTIC WALKER</p>
                <h2 id="clause-ladder-title">Clause ladder</h2>
            </div>
            <span className="case-chip">{caseId}</span>
        </header>
        <p className="trace-caption">
            {" → ".join(trace) if evaluated else "Awaiting baseline evaluation"}
        </p>
        <ol className="ladder">
            {for clause in ladder {
                <li
                    key={clause.clause_id}
                    className={
                        "rung rung-fail"
                        if evaluated and clause.clause_id == firstFailing
                        else "rung rung-pass"
                        if evaluated and clause.clause_id in trace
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
                            if evaluated and clause.clause_id == firstFailing
                            else "PASS"
                            if evaluated and clause.clause_id in trace
                            else "UNVISITED"
                        }
                    </span>
                    {if clause.param_days > 0 {
                        <span key="param" className="rung-param">
                            param_days {str(clause.param_days)}
                        </span>
                    }}
                </li>
            }}
        </ol>
        <p className="failure-callout">
            {
                "First failure: " + firstFailing
                if evaluated and firstFailing
                else "No clause failed - every rung held."
                if evaluated
                else "Run the baseline to expose the first failing clause."
            }
        </p>
    </section>;
}
