import "./AgentActivity.css";
import from ..engine_client { DemoStage }
sv import from ..main { ProbeRun }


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
    running: bool = busy != "";
    reveal_finding: bool = probe is not None and stage != DemoStage.AGENT_RUNNING;

    return <section className="panel activity-panel" aria-labelledby="agent-activity-title">
        <header className="panel-heading">
            <div className="activity-title">
                <h2 id="agent-activity-title">Agent activity</h2>
                {if probe is not None {
                    <span key="att" className="attempt-id">Attempt {probe.attempt_id}</span>
                }}
            </div>
            {if probe is not None {
                <span
                    key="badge"
                    className={
                        "status-badge status-model"
                        if probe.agent_status == "MODEL"
                        else "status-badge status-fallback"
                    }
                >
                    {probe.agent_status}
                </span>
            } else {
                <span key="idle" className="status-badge status-waiting">
                    {"RUNNING" if running else "NOT RUN"}
                </span>
            }}
        </header>

        <div className="status-legend" aria-label="Agent status legend">
            <span className="legend-model">MODEL</span>
            <span>the LLM completed the tool loop</span>
            <span className="legend-fallback">FALLBACK</span>
            <span>walker-only evidence</span>
        </div>

        {if probe is not None {
            <p key="goal" className="goal">{probe.goal}</p>
        } else {
            <p key="goal-idle" className="goal muted">
                The probe has not run. No hypothesis, no tool calls, no verdict.
            </p>
        }}

        <ol className="tool-log">
            {if probe is None {
                <li key="idle" className="tool-empty">
                    {"Calling walker tools…" if running else "Probe has not started."}
                </li>
            } elif len(probe.tool_calls) == 0 {
                <li key="none" className="tool-empty tool-warn">
                    No tool calls recorded — the model loop never reached a tool.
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

        <div className="finding-grid">
            <div>
                <small>
                    {
                        "HYPOTHESIS " + probe.hypothesis.defect_pattern
                        if probe is not None and reveal_finding
                        else "HYPOTHESIS"
                    }
                </small>
                <p>
                    {
                        probe.hypothesis.statement
                        if probe is not None and reveal_finding
                        else "Pending tool evidence…"
                    }
                </p>
            </div>
            <div>
                <small>WALKER RE-RAN</small>
                <p>
                    {
                        probe.trace.case_id + " " + str(probe.trace.verdict)
                            + " at " + probe.trace.first_failing_clause
                        if probe is not None and reveal_finding
                        else "Pending selection…"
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
                "WALKER CONFIRMED at " + probe.hypothesis.clause_id
                if probe is not None and reveal_finding and probe.confirmed
                else "WALKER DID NOT CONFIRM THE HYPOTHESIS"
                if probe is not None and reveal_finding
                else "AWAITING WALKER CONFIRMATION"
            }
        </div>

        {if probe is not None and probe.agent_note {
            <p key="note" className="fallback-note">{probe.agent_note}</p>
        }}
    </section>;
}
