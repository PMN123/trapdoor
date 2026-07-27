import "./AgentActivity.css";
import from ..engine_client { DemoStage }
sv import from ..engine_core { ProbeRun }


"""The probe panel: whatever `run_probe()` actually did, including failing.

The tool log is `ProbeRun.tool_calls` verbatim - the calls the model really
made, in order. An empty log after a FALLBACK_DETERMINISTIC run is the honest
result and is rendered as such: a fallback must never read as an agent success.
"""
def:pub AgentActivity(
    probe: ProbeRun | None,
    stage: DemoStage,
    busy: str,
) -> JsxElement {
    # Only run_probe is probe activity. Baseline, minimisation, regression,
    # freeze, and reveal must never make this panel look like a model is active.
    running: bool = busy == "run_probe";
    reveal_finding: bool = probe is not None and stage != DemoStage.AGENT_RUNNING;
    execution_label: str = "Not run";
    execution_detail: str = (
        "Advance to run the probe. Its returned record will identify the origin."
    );
    if running {
        execution_label = "Origin pending";
        execution_detail = (
            "The probe request is running. No model claim is made until it returns."
        );
    } elif probe is not None and probe.agent_status == "MODEL" {
        execution_label = "Model-backed probe";
        execution_detail = (
            "The returned probe record reports a model run and lists its tool calls."
        );
    } elif probe is not None {
        execution_label = "Deterministic probe";
        execution_detail = (
            "No model was called; deterministic demo draft used."
        );
    }

    return <section
        className="panel activity-panel"
        aria-labelledby="agent-activity-title"
        aria-busy={"true" if running else "false"}
    >
        <header className="panel-heading">
            <div className="activity-title">
                <h2 id="agent-activity-title">Probe run</h2>
                {if probe is not None {
                    <span key="att" className="attempt-id">Attempt {probe.attempt_id}</span>
                }}
            </div>
            <span
                className={
                    "status-badge status-model"
                    if probe is not None and probe.agent_status == "MODEL"
                    else "status-badge status-fallback"
                    if probe is not None
                    else "status-badge status-waiting"
                }
            >
                {execution_label}
            </span>
        </header>

        <p className="execution-detail">{execution_detail}</p>

        <div className="probe-goal">
            <h3>Question sent to the probe</h3>
            <p className={"goal" if probe is not None else "goal muted"}>
                {probe.goal if probe is not None else "Not sent yet."}
            </p>
        </div>

        <div className="tool-record">
            <h3>
                Recorded tool calls
                {if probe is not None {
                    <span key="count">{str(len(probe.tool_calls))}</span>
                }}
            </h3>
            <ol className="tool-log">
                {if probe is None {
                    <li key="idle" className="tool-empty">
                        {
                            "Waiting for the returned probe record."
                            if running
                            else "No probe record yet."
                        }
                    </li>
                } elif len(probe.tool_calls) == 0 {
                    <li key="none" className="tool-empty">
                        No tool calls were recorded.
                    </li>
                } else {
                    for (index, tool_call) in enumerate(probe.tool_calls) {
                        <li key={str(index) + tool_call}>
                            <span>{str(index + 1)}</span>
                            <code>{tool_call}</code>
                        </li>
                    }
                }}
            </ol>
        </div>

        <div className="finding-grid">
            <div>
                <h3>
                    {
                        "Hypothesis: " + probe.hypothesis.defect_pattern
                        if probe is not None and reveal_finding
                        else "Hypothesis"
                    }
                </h3>
                <p>
                    {
                        probe.hypothesis.statement
                        if probe is not None and reveal_finding
                        else "Pending tool evidence."
                    }
                </p>
            </div>
            <div>
                <h3>Independent walker result</h3>
                <p>
                    {
                        probe.trace.case_id + " " + str(probe.trace.verdict)
                            + " at " + probe.trace.first_failing_clause
                        if probe is not None and reveal_finding
                        else "Pending selection."
                    }
                </p>
            </div>
        </div>

        <div
            className={
                "confirmation confirmed"
                if probe is not None and reveal_finding and probe.confirmed
                else "confirmation refuted"
                if probe is not None and reveal_finding
                else "confirmation pending"
            }
        >
            {
                "Walker confirmed the hypothesis at " + probe.hypothesis.clause_id
                if probe is not None and reveal_finding and probe.confirmed
                else "Walker did not confirm the hypothesis"
                if probe is not None and reveal_finding
                else "Walker confirmation pending"
            }
        </div>

        {if probe is not None and probe.agent_note {
            <p key="note" className="fallback-note">{probe.agent_note}</p>
        }}
    </section>;
}
