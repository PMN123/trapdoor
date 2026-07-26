import "./RepairEvidence.css";
import from ..engine_client {
    DemoStage,
    FreezeResult,
    Live,
    MinimalFactSet,
    RegressionResult,
    RevealResult,
    STAGED_EXTENSION_DAYS,
}


"""Minimise → regress → freeze → reveal, with pending states rendered as pending.

Every block here is one of two things and says which: a value the engine
returned, or an explicit note that the endpoint does not exist yet. There is no
third category - a number is never shown unless an endpoint produced it.
"""
def:pub RepairEvidence(
    stage: DemoStage,
    facts: MinimalFactSet,
    broad: RegressionResult,
    narrow: RegressionResult,
    frozen: FreezeResult,
    revealed: RevealResult,
    authoritativeDays: int,
) -> JsxElement {
    minimising: bool = stage == DemoStage.MINIMISED;

    return <section
        className={"panel repair-panel minimising" if minimising else "panel repair-panel"}
        aria-labelledby="repair-evidence-title"
    >
        <header className="panel-heading">
            <div>
                <p className="eyebrow">MINIMISE · REGRESS · FREEZE</p>
                <h2 id="repair-evidence-title">Repair and evidence</h2>
            </div>
        </header>

        <div className="param-compare">
            <div className="param authoritative">
                <small>AUTHORITATIVE · live from the ladder</small>
                <strong>{str(authoritativeDays)} days</strong>
            </div>
            <span className="param-arrow" aria-hidden="true">→</span>
            <div className="param staged">
                <small>STAGED · proposed in this client</small>
                <strong>{str(STAGED_EXTENSION_DAYS)} days</strong>
            </div>
        </div>

        {if facts.requested {
            <article key="min" className="repair-card minimal visible">
                <div className="repair-title">
                    <strong>{"Minimal facts · " + facts.case_id}</strong>
                    <span>
                        {
                            str(len(facts.facts)) + " facts · "
                                + str(facts.evaluation_count) + " evaluations"
                            if facts.state == Live.OK
                            else "PENDING"
                        }
                    </span>
                </div>
                {if facts.state == Live.OK {
                    <ol key="facts" className="fact-list">
                        {for (index, fact) in enumerate(facts.facts) {
                            <li key={str(index)}>{fact}</li>
                        }}
                    </ol>
                } else {
                    <p key="pending" className="pending-note">{facts.note}</p>
                }}
            </article>
        }}

        <article
            className={
                "repair-card broad visible" if broad.requested else "repair-card broad muted"
            }
        >
            <div className="repair-title">
                <strong>{broad.label if broad.label else "Broad repair"}</strong>
                <span>
                    {
                        ("REJECTED" if not broad.accepted else "ACCEPTED")
                        if broad.state == Live.OK
                        else "PENDING" if broad.requested else "NOT RUN"
                    }
                </span>
            </div>
            {if broad.state == Live.OK {
                <strong key="ev" className="repair-evidence">
                    {
                        str(len(broad.failing_case_ids)) + " controls break · first "
                            + broad.failing_case_ids[0]
                        if len(broad.failing_case_ids) > 0
                        else "No control broke."
                    }
                </strong>
            } elif broad.requested {
                <p key="pend" className="pending-note">{broad.note}</p>
            } else {
                <p key="idle" className="muted-note">Awaiting regression replay.</p>
            }}
        </article>

        <article
            className={
                "repair-card narrow visible" if narrow.requested else "repair-card narrow muted"
            }
        >
            <div className="repair-title">
                <strong>{narrow.label if narrow.label else "Narrow repair"}</strong>
                <span>
                    {
                        ("ACCEPTED" if narrow.accepted else "REJECTED")
                        if narrow.state == Live.OK
                        else "PENDING" if narrow.requested else "NOT RUN"
                    }
                </span>
            </div>
            {if narrow.rule_text {
                <p key="rule">{narrow.rule_text}</p>
            }}
            {if narrow.state == Live.OK {
                <strong key="ev" className="repair-evidence">
                    {str(narrow.passing) + " / " + str(narrow.total) + " controls hold"}
                </strong>
            } elif narrow.requested {
                <p key="pend" className="pending-note">{narrow.note}</p>
            } else {
                <p key="idle" className="muted-note">Awaiting seven-case replay.</p>
            }}
        </article>

        <div className="hash-area">
            <span>PROPOSAL SHA-256</span>
            {if frozen.state == Live.OK {
                <code key="hash" className="live-hash">{frozen.sha256}</code>
            } else {
                <code key="nohash">Not frozen · nothing hashed</code>
            }}
        </div>
        {if frozen.state == Live.OK {
            <details key="payload" className="payload">
                <summary>Canonical payload</summary>
                <pre>{frozen.canonical_payload}</pre>
            </details>
        }}

        <div
            className={
                "answer-key revealed" if revealed.unlocked
                else "answer-key pending" if revealed.requested
                else "answer-key locked"
            }
        >
            <span>
                {
                    "ANSWER KEY · REVEALED" if revealed.unlocked
                    else "ANSWER KEY · REVEAL PENDING" if revealed.requested
                    else "ANSWER KEY · LOCKED UNTIL PROPOSAL FREEZE"
                }
            </span>
            {if revealed.unlocked {
                <div key="key" className="key-body">
                    <p className="key-claim">{revealed.claim_label}</p>
                    <p className="key-citation">{revealed.citation}</p>
                    <ul className="key-dims">
                        {for (index, dimension) in enumerate(revealed.match_dimensions) {
                            <li key={str(index)}>{dimension}</li>
                        }}
                    </ul>
                    <p className="key-caveat">{revealed.caveat}</p>
                </div>
            } elif revealed.requested {
                <p key="pend" className="pending-note">{revealed.note}</p>
            } else {
                <p key="locked" className="muted-note">
                    Nothing about the historical amendment is in this bundle.
                </p>
            }}
        </div>
    </section>;
}
