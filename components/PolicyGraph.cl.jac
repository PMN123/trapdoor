import "./PolicyGraph.css";
sv import from ..main { CaseView, ClauseView, SourceView, StepView, TraceView }


"""The `StepView` the walker recorded for this clause, or None if it never got there."""
def step_for(steps: list[StepView], clause_id: str) -> StepView | None {
    for step in steps {
        if step.clause_id == clause_id {
            return step;
        }
    }
    return None;
}


"""One `Clause` node, plus the `Precedes` edge that reaches it.

Four states, not two. A clause the walker never reached has not passed
anything: the walker stops at the first failure, so `C-003` only ever produces
`["C1"]`. Each state carries a border style as well as a hue, and the state
word is in the markup, so the projection survives greyscale and a still frame.
"""
def:pub ClauseNode(
    clause: ClauseView,
    step: StepView | None,
    isFirstFailing: bool,
    showPrecedes: bool,
) -> JsxElement {
    state: str = str(step.status) if step is not None else "UNVISITED";
    state_class: str = "clause-node state-unvisited";
    if state == "PASS" {
        state_class = "clause-node state-pass";
    } elif state == "FAIL" {
        state_class = "clause-node state-fail";
    } elif state == "INDETERMINATE" {
        state_class = "clause-node state-review";
    }
    if isFirstFailing {
        state_class = state_class + " first-failing";
    }

    return <li className="clause-slot">
        {if showPrecedes {
            <span key="edge" className="edge-v edge-precedes" aria-label="Precedes edge">
                Precedes
            </span>
        }}
        <div className={state_class}>
            <div className="clause-head">
                <span className="clause-id">{clause.clause_id}</span>
                <span className="clause-heading">{clause.heading}</span>
                <span className="clause-state">{state}</span>
            </div>
            <code className="clause-citation">{clause.citation}</code>
            {if clause.param_days > 0 {
                <span key="param" className="clause-param">
                    param_days {str(clause.param_days)}
                </span>
            }}
            {if isFirstFailing {
                <span key="ff" className="clause-flag">FIRST FAILING CLAUSE</span>
            }}
            {if step is not None {
                <p key="reason" className="clause-reason">{step.reason}</p>
            }}
        </div>
    </li>;
}


"""The engine's own graph, projected: the nodes and edges `main.jac` actually declares.

Every relation drawn here is a real edge archetype from `engine/policy.jac` —
`Sourced`, `Contains`, `Precedes`, `Holds`, `Produced` — drawn in the direction
the engine declares it. Nothing is inferred and nothing decorative is added:
the walker path through `Contains`/`Precedes` is what the highlighting shows.
"""
def:pub PolicyGraph(
    ladder: list[ClauseView],
    source: SourceView | None,
    selectedCase: CaseView | None,
    trace: TraceView | None,
    selecting: str,
    error: str,
) -> JsxElement {
    steps: list[StepView] = trace.steps if trace is not None else [];
    first_failing: str = trace.first_failing_clause if trace is not None else "";
    applicant: str = selectedCase.case_id if selectedCase is not None else "None selected";

    return <section className="panel graph-panel" aria-labelledby="policy-graph-title">
        <header className="panel-heading">
            <h2 id="policy-graph-title">Jac policy graph</h2>
            {if trace is not None {
                <span key="v" className={"graph-verdict v-" + str(trace.verdict)}>
                    {str(trace.verdict)}
                </span>
            } else {
                <span key="nv" className="graph-verdict v-unrun">NOT EVALUATED</span>
            }}
        </header>

        {if error {
            <p key="err" className="graph-error" role="alert">{error}</p>
        }}

        <div className="graph-band">
            <div className="gnode node-policy">
                <small>Policy</small>
                <strong>{source.snapshot_date if source is not None else "…"}</strong>
            </div>
            <span className="edge-h" aria-label="Sourced edge">Sourced</span>
            <div className="gnode node-source">
                <small>Source</small>
                <strong>{source.citation if source is not None else "…"}</strong>
                {if source is not None {
                    <code key="sha">{source.body_sha256[:16]}</code>
                }}
            </div>
        </div>

        <span className="edge-v edge-contains" aria-label="Contains edge">Contains</span>

        <ol className="clause-column">
            {for (index, clause) in enumerate(ladder) {
                <ClauseNode
                    key={clause.clause_id}
                    clause={clause}
                    step={step_for(steps, clause.clause_id)}
                    isFirstFailing={clause.clause_id == first_failing}
                    showPrecedes={index > 0}
                />
            }}
        </ol>

        <div className="graph-band band-case">
            <div className="gnode node-casebook">
                <small>CaseBook</small>
                <strong>Control pack</strong>
            </div>
            <span className="edge-h" aria-label="Holds edge">Holds</span>
            <div className={"gnode node-applicant" + (" node-busy" if selecting else "")}>
                <small>Applicant</small>
                <strong>{selecting if selecting else applicant}</strong>
            </div>
            <span className="edge-h" aria-label="Produced edge">Produced</span>
            <div className="gnode node-outcome">
                <small>Outcome</small>
                {if trace is not None {
                    <code key="oid">{trace.outcome_id}</code>
                } else {
                    <strong key="none">None</strong>
                }}
            </div>
        </div>

        <p className={"graph-decision" if first_failing else "graph-decision held"}>
            {
                trace.reason
                if trace is not None
                else "Select a control to walk the graph and adjudicate it."
            }
        </p>
    </section>;
}
