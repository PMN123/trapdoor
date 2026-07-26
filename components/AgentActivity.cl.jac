import "./AgentActivity.css";
import from ..ui_fixtures {
    DemoStage,
    FixtureAdapter,
    ProbeFixture,
}


def:pub AgentActivity(
    adapter: FixtureAdapter,
    stage: DemoStage,
) -> JsxElement {
    probe: ProbeFixture = adapter.probe();
    visible_count: int = adapter.visible_tool_count(stage);
    finding_visible: bool = visible_count == len(probe.tool_calls);
    started: bool = visible_count > 0;

    return <section className="panel activity-panel" aria-labelledby="agent-activity-title">
        <header className="panel-heading">
            <div>
                <p className="eyebrow">PROBE RUN · A1</p>
                <h2 id="agent-activity-title">Agent activity</h2>
            </div>
            <span className={"status-badge status-fallback" if started else "status-badge status-waiting"}>
                {probe.agent_status if started else "NOT RUN"}
            </span>
        </header>
        <div className="status-legend" aria-label="Agent status legend">
            <span className="legend-model">MODEL</span>
            <span>LLM completed the tool loop</span>
            <span className="legend-fallback">FALLBACK</span>
            <span>walker-only evidence</span>
        </div>
        <p className="goal">{probe.goal}</p>
        <ol className="tool-log">
            {if visible_count == 0 {
                <li key="empty" className="tool-empty">Probe has not started.</li>
            }}
            {for (index, tool_call) in enumerate(probe.tool_calls) {
                if index < visible_count {
                    <li key={tool_call}>
                        <span>{str(index + 1)}</span>
                        <code>{tool_call}</code>
                    </li>
                }
            }}
        </ol>
        <div className="finding-grid">
            <div>
                <small>HYPOTHESIS · {probe.defect_pattern}</small>
                <p>{probe.hypothesis if finding_visible else "Pending tool evidence…"}</p>
            </div>
            <div>
                <small>SELECTED CASE</small>
                <p>
                    {
                        probe.selected_case_id + " · " + probe.selected_case_label
                        if finding_visible
                        else "Pending selection…"
                    }
                </p>
            </div>
        </div>
        <div className={"confirmation confirmed" if finding_visible else "confirmation pending"}>
            {
                "WALKER CONFIRMED · first failure C5"
                if finding_visible and probe.confirmed
                else "AWAITING WALKER CONFIRMATION"
            }
        </div>
        <p className="fallback-note">
            {
                probe.agent_note
                if started
                else "Probe status will declare MODEL or FALLBACK_DETERMINISTIC when execution begins."
            }
        </p>
    </section>;
}
