import "./RepairEvidence.css";
import from ..ui_fixtures {
    DemoStage,
    FixtureAdapter,
    ProposalFixture,
    RepairFixture,
}


def:pub RepairEvidence(
    adapter: FixtureAdapter,
    stage: DemoStage,
) -> JsxElement {
    broad: RepairFixture = adapter.broad_repair();
    narrow: RepairFixture = adapter.narrow_repair();
    proposal: ProposalFixture = adapter.proposal();
    broad_visible: bool = (
        stage == DemoStage.BROAD_REJECTED
        or stage == DemoStage.NARROW_ACCEPTED
        or stage == DemoStage.FROZEN
        or stage == DemoStage.ANSWER_REVEALED
    );
    narrow_visible: bool = (
        stage == DemoStage.NARROW_ACCEPTED
        or stage == DemoStage.FROZEN
        or stage == DemoStage.ANSWER_REVEALED
    );
    frozen: bool = (
        stage == DemoStage.FROZEN
        or stage == DemoStage.ANSWER_REVEALED
    );
    revealed: bool = stage == DemoStage.ANSWER_REVEALED;

    return <section className="panel repair-panel" aria-labelledby="repair-evidence-title">
        <header className="panel-heading">
            <div>
                <p className="eyebrow">MINIMISE · REGRESS · FREEZE</p>
                <h2 id="repair-evidence-title">Repair and evidence</h2>
            </div>
        </header>
        <article className={"repair-card broad visible" if broad_visible else "repair-card broad muted"}>
            <div className="repair-title">
                <strong>{broad.title}</strong>
                <span>{broad.verdict if broad_visible else "PENDING"}</span>
            </div>
            <p>{broad.rule_text}</p>
            <strong className="repair-evidence">
                {broad.evidence if broad_visible else "Awaiting regression replay."}
            </strong>
        </article>
        <article className={"repair-card narrow visible" if narrow_visible else "repair-card narrow muted"}>
            <div className="repair-title">
                <strong>{narrow.title}</strong>
                <span>{narrow.verdict if narrow_visible else "PENDING"}</span>
            </div>
            <p>{narrow.rule_text}</p>
            <strong className="repair-evidence">
                {narrow.evidence if narrow_visible else "Awaiting seven-case replay."}
            </strong>
        </article>
        <div className="hash-area">
            <span>PROPOSAL SHA-256</span>
            <code>{proposal.proposal_hash if frozen else "Not frozen · hash withheld"}</code>
        </div>
        <div className={"answer-key revealed" if revealed else "answer-key locked"}>
            <span>
                {
                    "ANSWER KEY · REVEALED"
                    if revealed
                    else "ANSWER KEY · UNLOCKED"
                    if frozen
                    else "ANSWER KEY · LOCKED UNTIL PROPOSAL FREEZE"
                }
            </span>
            <p>
                {
                    proposal.answer_key
                    if revealed
                    else "Proposal frozen. Advance once to compare with the historical amendment."
                    if frozen
                    else "Historical outcome remains blinded."
                }
            </p>
        </div>
    </section>;
}
