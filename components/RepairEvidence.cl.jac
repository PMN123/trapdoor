import "./RepairEvidence.css";
sv import from ..main {
    AnswerKeyView,
    AuditCounts,
    FindingView,
    PatchStagingRun,
    PatchView,
    ProposalView,
    RegressionResult,
}


"""The staged candidate under an id, or None when staging refused."""
def patch_by_id(patches: list[PatchView], patch_id: str) -> PatchView | None {
    for patch in patches {
        if patch.patch_id == patch_id {
            return patch;
        }
    }
    return None;
}


"""One labelled value. Empty reads as `None`, never a dash."""
def:pub Datum(label: str, value: str) -> JsxElement {
    return <div className="datum">
        <small>{label}</small>
        <span>{value if value else "None"}</span>
    </div>;
}


"""A regression result rendered as its own verdict.

The status word comes off the server object; nothing here decides whether a
patch was accepted.
"""
def:pub RegressionCard(result: RegressionResult | None, kind: str, idle: str) -> JsxElement {
    if result is None {
        return <article className="evidence-card idle">
            <div className="card-head">
                <strong>{kind}</strong>
                <span className="card-status not-run">NOT RUN</span>
            </div>
            <p className="idle-note">{idle}</p>
        </article>;
    }

    return <article
        className={"evidence-card " + ("accepted" if result.accepted else "rejected")}
    >
        <div className="card-head">
            <strong>{kind}</strong>
            <span
                className={
                    "card-status accepted" if result.accepted else "card-status rejected"
                }
            >
                {str(result.status)}
            </span>
        </div>
        <code className="card-patch-id">{result.patch_id}</code>
        <div className="datum-row">
            <Datum label="Controls broken" value={str(result.failure_count)} />
            <Datum label="First escaped control" value={result.first_escaped_control} />
            <Datum
                label="Authoritative clause value"
                value={str(result.authoritative_param_days) + " days"}
            />
        </div>
        {if result.rejected_because {
            <p key="why" className="card-reject">{result.rejected_because}</p>
        }}
    </article>;
}


"""Minimise, stage, regress, freeze, reveal — every value read off the wire.

Nothing in this panel is computed in the browser. The minimiser's evaluation
count, the audit totals either side of it, the drafted and staged parameters,
the seal and the grade all arrive from an endpoint, and each block says which
endpoint produced it. A blank answer key is `lock_reason`, never a spinner.
"""
def:pub RepairEvidence(   # jac:ignore[W3030] the panel is the join of eight endpoints; splitting the props only moves the fan-in
    ladderDays: int,
    finding: FindingView | None,
    staging: PatchStagingRun | None,
    broad: RegressionResult | None,
    narrow: RegressionResult | None,
    proposal: ProposalView | None,
    answer: AnswerKeyView | None,
    auditBefore: AuditCounts | None,
    auditAfter: AuditCounts | None,
) -> JsxElement {
    staged_narrow: PatchView | None = None;
    if staging is not None {
        staged_narrow = patch_by_id(staging.patches, staging.narrow_patch_id);
    }
    dry_run_held: bool = (
        auditBefore is not None
        and auditAfter is not None
        and auditBefore.outcomes == auditAfter.outcomes
    );

    return <section className="panel repair-panel" aria-labelledby="repair-evidence-title">
        <header className="panel-heading">
            <h2 id="repair-evidence-title">Repair and evidence</h2>
            <span className="authoritative-chip">
                Clause holds {str(ladderDays)} days
            </span>
        </header>

        {if finding is None {
            <p key="idle" className="stage-idle">
                No finding yet. `minimise_finding` has not run, so there is no
                counterexample to repair.
            </p>
        }}

        {if finding is not None {
            <article key="finding" className="evidence-card finding">
                <div className="card-head">
                    <strong>Minimised counterexample</strong>
                    <span className={"card-status " + ("accepted" if finding.one_minimal else "review")}>
                        {"1-MINIMAL" if finding.one_minimal else "NOT MINIMAL"}
                    </span>
                </div>
                <p className="finding-summary">{finding.summary}</p>
                <div className="datum-row">
                    <Datum label="Finding" value={finding.finding_id} />
                    <Datum label="Violated invariant" value={finding.violated_invariant} />
                    <Datum label="First failing clause" value={finding.first_failing_clause} />
                    <Datum label="Real walker evaluations" value={str(finding.evaluations)} />
                </div>
                <ol className="fact-list">
                    {for fact in finding.facts {
                        <li
                            key={fact.fact_id}
                            className={"fact kept" if fact.kept else "fact dropped"}
                        >
                            <span className="fact-key">{fact.fact_id}</span>
                            <span className="fact-value">{fact.value}</span>
                            <span className="fact-role">
                                {"LOAD-BEARING" if fact.kept else "REMOVED"}
                            </span>
                            <small className="fact-why">{fact.verdict_without_it}</small>
                        </li>
                    }}
                </ol>
            </article>
        }}

        {if auditBefore is not None and auditAfter is not None {
            <article
                key="audit"
                className={"evidence-card audit " + ("accepted" if dry_run_held else "rejected")}
            >
                <div className="card-head">
                    <strong>Audit ledger</strong>
                    <span className={"card-status " + ("accepted" if dry_run_held else "rejected")}>
                        {"OUTCOMES UNCHANGED" if dry_run_held else "OUTCOMES MOVED"}
                    </span>
                </div>
                <div className="datum-row">
                    <Datum label="Outcomes before" value={str(auditBefore.outcomes)} />
                    <Datum label="Outcomes after" value={str(auditAfter.outcomes)} />
                    <Datum label="Findings" value={str(auditAfter.findings)} />
                    <Datum label="Frozen proposals" value={str(auditAfter.frozen_proposals)} />
                </div>
                <p className="audit-note">
                    Minimisation and regression are dry runs. They spawn the walker
                    and write no Outcome node, so this count must not move.
                </p>
            </article>
        }}

        {if staging is not None {
            <article key="staging" className="evidence-card staging">
                <div className="card-head">
                    <strong>Drafted, then staged</strong>
                    <span
                        className={
                            "card-status accepted"
                            if staging.draft_status == "MODEL"
                            else "card-status fallback"
                        }
                    >
                        {staging.draft_status}
                    </span>
                </div>
                {if staging.draft_note {
                    <p key="dn" className="fallback-note">{staging.draft_note}</p>
                }}
                <div className="draft-vs-staged">
                    <div className="side drafted">
                        <small className="side-head">AS DRAFTED</small>
                        <Datum label="Target clause" value={staging.draft.target_clause_id} />
                        <Datum label="Kind" value={staging.draft.kind} />
                        <Datum
                            label="Proposed parameter"
                            value={str(staging.draft.proposed_param_days) + " days"}
                        />
                        <p className="side-text">{staging.draft.rationale}</p>
                    </div>
                    <div className="side staged">
                        <small className="side-head">AS STAGED</small>
                        {if staged_narrow is not None {
                            <div key="sn" className="side-body">
                                <Datum label="Patch id" value={staged_narrow.patch_id} />
                                <Datum label="Origin" value={staged_narrow.origin} />
                                <Datum
                                    label="Proposed parameter"
                                    value={str(staged_narrow.proposed_param_days) + " days"}
                                />
                                <p className="side-text">{staged_narrow.proposed_text}</p>
                            </div>
                        } else {
                            <p key="ns" className="idle-note">Nothing staged under that id.</p>
                        }}
                    </div>
                </div>
                <div className="datum-row">
                    <Datum label="Staging receipt" value={staging.receipt_id} />
                    <Datum label="Narrow candidate" value={staging.narrow_patch_id} />
                    <Datum label="Broad candidate" value={staging.broad_patch_id} />
                </div>
                {if len(staging.validation_errors) > 0 {
                    <ul key="ve" className="validation-errors">
                        {for (index, problem) in enumerate(staging.validation_errors) {
                            <li key={str(index)}>{problem}</li>
                        }}
                    </ul>
                }}
            </article>
        }}

        <RegressionCard
            result={broad}
            kind="Broad candidate"
            idle="Stage the repair to test the unconditional rewrite."
        />
        <RegressionCard
            result={narrow}
            kind="Narrow candidate"
            idle="Tested after the broad candidate is rejected."
        />

        {if proposal is not None {
            <article
                key="seal"
                className={"evidence-card " + ("accepted" if proposal.frozen else "rejected")}
            >
                <div className="card-head">
                    <strong>Frozen proposal</strong>
                    <span
                        className={
                            "card-status accepted" if proposal.frozen else "card-status rejected"
                        }
                    >
                        {"SEALED" if proposal.frozen else "REFUSED"}
                    </span>
                </div>
                {if proposal.frozen {
                    <div key="sha" className="seal-body">
                        <small className="seal-label">
                            SHA-256, {str(len(proposal.sha256))} characters, minted by the engine
                        </small>
                        <code className="seal-hash">{proposal.sha256}</code>
                        <details className="payload">
                            <summary>Canonical payload, the exact bytes that were hashed</summary>
                            <pre>{proposal.canonical_payload}</pre>
                        </details>
                    </div>
                }}
                {if proposal.note {
                    <p key="note" className="card-reject">{proposal.note}</p>
                }}
            </article>
        }}

        {if answer is not None {
            <article
                key="key"
                className={"evidence-card " + ("revealed" if answer.unlocked else "locked")}
            >
                <div className="card-head">
                    <strong>Answer key</strong>
                    <span
                        className={
                            "card-status accepted" if answer.unlocked else "card-status locked"
                        }
                    >
                        {"REVEALED" if answer.unlocked else "LOCKED"}
                    </span>
                </div>
                {if not answer.unlocked {
                    <p key="lock" className="lock-reason">{answer.lock_reason}</p>
                }}
                {if answer.unlocked {
                    <div key="body" className="key-body">
                        <p className="key-claim">{answer.claim_label}</p>
                        <div className="datum-row">
                            <Datum label="Citation" value={answer.citation} />
                            <Datum label="Published" value={answer.published_on} />
                            <Datum label="Proposal origin" value={answer.proposal_origin} />
                            <Datum label="Blinding mode" value={answer.blinding_mode} />
                        </div>
                        <p className="key-comparison">{answer.comparison}</p>
                        <div className="grade-columns">
                            <div className="grade matched">
                                <small className="side-head">MATCHED</small>
                                <ul>
                                    {for (index, line) in enumerate(answer.matched) {
                                        <li key={str(index)}>{line}</li>
                                    }}
                                </ul>
                            </div>
                            <div className="grade missed">
                                <small className="side-head">MISSED</small>
                                <ul>
                                    {for (index, line) in enumerate(answer.missed) {
                                        <li key={str(index)}>{line}</li>
                                    }}
                                </ul>
                            </div>
                        </div>
                        <div className="datum-row">
                            <Datum label="Amended paragraph" value={answer.amended_paragraph} />
                            <Datum label="Proposed paragraph" value={answer.proposed_paragraph} />
                            <Datum
                                label="Amendment filing window"
                                value={answer.amendment_filing_window}
                            />
                            <Datum
                                label="Amended parameter"
                                value={str(answer.amended_param_days) + " days"}
                            />
                        </div>
                        <p className="key-caveat">{answer.caveat}</p>
                    </div>
                }}
            </article>
        }}
    </section>;
}
