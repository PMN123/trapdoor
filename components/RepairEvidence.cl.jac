import "./RepairEvidence.css";
import from ..engine_client { DemoStage }
sv import from ..engine_core {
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


"""The first sentence of a returned narrative, for a scannable lead."""
def opening_sentence(text: str) -> str {
    parts: list[str] = text.split(".");
    if len(parts) == 0 or not parts[0] {
        return text;
    }
    return parts[0] + ".";
}


"""One labelled value. Empty reads as `None`, never as punctuation."""
def:pub Datum(label: str, value: str) -> JsxElement {
    return <div className="datum">
        <small>{label}</small>
        <span>{value if value else "None"}</span>
    </div>;
}


"""Concise current-stage copy shown before evidence exists for this panel."""
def:pub RepairStageMessage(label: str, title: str, body: str) -> JsxElement {
    return <div className="repair-stage-message" role="status">
        <span className="repair-stage-label">{label}</span>
        <strong className="repair-stage-title">{title}</strong>
        <p className="repair-stage-copy">{body}</p>
    </div>;
}


"""A regression result rendered from the server's own status and counts."""
def:pub RegressionCard(
    result: RegressionResult | None,
    kind: str,
    idle: str,
    prominence: str,
) -> JsxElement {
    card_class: str = "evidence-card regression-card regression-" + prominence;
    if result is None {
        return <article className={card_class + " idle"}>
            <div className="card-head">
                <strong>{kind}</strong>
                <span className="card-status not-run">NOT AVAILABLE</span>
            </div>
            <p className="idle-note">{idle}</p>
        </article>;
    }

    return <article
        className={card_class + " " + ("accepted" if result.accepted else "rejected")}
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
        <div className="datum-row regression-facts">
            <Datum label="Controls broken" value={str(result.failure_count)} />
            <Datum label="First escaped control" value={result.first_escaped_control} />
            <Datum
                label="Authoritative clause value"
                value={str(result.authoritative_param_days) + " days"}
            />
        </div>
        {if result.rejected_because {
            <p key="why" className="card-reject regression-reason">
                {result.rejected_because}
            </p>
        }}
    </article>;
}


"""The minimised counterexample, with its full fact audit behind native disclosure."""
def:pub FindingEvidence(finding: FindingView) -> JsxElement {
    return <article className="evidence-card finding finding-card">
        <div className="card-head">
            <strong>Minimised counterexample</strong>
            <span className={"card-status " + ("accepted" if finding.one_minimal else "review")}>
                {"1-MINIMAL" if finding.one_minimal else "NOT MINIMAL"}
            </span>
        </div>
        <p className="finding-summary">{finding.summary}</p>
        <div className="datum-row finding-facts">
            <Datum label="Finding" value={finding.finding_id} />
            <Datum label="Violated invariant" value={finding.violated_invariant} />
            <Datum label="First failing clause" value={finding.first_failing_clause} />
            <Datum label="Real walker evaluations" value={str(finding.evaluations)} />
        </div>
        {if finding.note {
            <p key="note" className="idle-note finding-note">{finding.note}</p>
        }}
        <details className="finding-facts-disclosure">
            <summary>
                Full fact audit, {str(len(finding.facts))} rows
            </summary>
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
        </details>
    </article>;
}


"""The dry-run ledger before and after minimisation."""
def:pub AuditEvidence(
    auditBefore: AuditCounts,
    auditAfter: AuditCounts,
) -> JsxElement {
    dry_run_held: bool = auditBefore.outcomes == auditAfter.outcomes;
    return <article
        className={
            "evidence-card audit audit-card "
            + ("accepted" if dry_run_held else "rejected")
        }
    >
        <div className="card-head">
            <strong>Audit ledger</strong>
            <span className={"card-status " + ("accepted" if dry_run_held else "rejected")}>
                {"OUTCOMES UNCHANGED" if dry_run_held else "OUTCOMES MOVED"}
            </span>
        </div>
        <div className="datum-row audit-counts">
            <Datum label="Outcomes before" value={str(auditBefore.outcomes)} />
            <Datum label="Outcomes after" value={str(auditAfter.outcomes)} />
            <Datum label="Findings" value={str(auditAfter.findings)} />
            <Datum label="Frozen proposals" value={str(auditAfter.frozen_proposals)} />
        </div>
        <p className="audit-note">
            Minimisation and regression are dry runs. They spawn the walker and
            write no Outcome node, so this count must not move.
        </p>
    </article>;
}


"""Draft provenance plus the independent staged candidate."""
def:pub StagingEvidence(
    staging: PatchStagingRun,
    stagedNarrow: PatchView | None,
) -> JsxElement {
    cached: bool = staging.draft_status == "FALLBACK_CACHED";
    heading: str = (
        "Deterministic demo draft provenance"
        if cached
        else "Model draft provenance"
    );

    return <article className="evidence-card staging staging-provenance">
        <div className="card-head">
            <strong className="staging-origin-heading">{heading}</strong>
            <span
                className={
                    "card-status fallback"
                    if cached
                    else "card-status accepted"
                }
            >
                {staging.draft_status}
            </span>
        </div>
        {if cached {
            <p key="cached" className="cached-mode-disclosure">
                No model was called; deterministic demo draft used.
            </p>
        }}
        {if staging.draft_note {
            <p key="draft-note" className="fallback-note draft-note">
                {staging.draft_note}
            </p>
        }}
        {if staging.note {
            <p key="stage-note" className="staging-note">{staging.note}</p>
        }}
        <div className="datum-row staging-receipt-row">
            <Datum label="Staging receipt" value={staging.receipt_id} />
            <Datum label="Narrow candidate" value={staging.narrow_patch_id} />
            <Datum label="Broad candidate" value={staging.broad_patch_id} />
        </div>
        <details className="staging-evidence-disclosure">
            <summary>Drafted record and staged candidate</summary>
            <div className="draft-vs-staged">
                <div className="side drafted drafted-record">
                    <small className="side-head">
                        {"DETERMINISTIC DRAFT RECORD" if cached else "MODEL DRAFT RECORD"}
                    </small>
                    <Datum label="Target clause" value={staging.draft.target_clause_id} />
                    <Datum label="Kind" value={staging.draft.kind} />
                    <Datum
                        label="Proposed parameter"
                        value={str(staging.draft.proposed_param_days) + " days"}
                    />
                    <p className="side-text draft-proposed-text">
                        {staging.draft.proposed_text}
                    </p>
                    <p className="side-text draft-rationale">
                        {staging.draft.rationale}
                    </p>
                </div>
                <div className="side staged staged-record">
                    <small className="side-head">STAGED CANDIDATE</small>
                    {if stagedNarrow is not None {
                        <div key="staged" className="side-body">
                            <Datum label="Patch id" value={stagedNarrow.patch_id} />
                            <Datum label="Target clause" value={stagedNarrow.target_clause_id} />
                            <Datum label="Kind" value={stagedNarrow.kind} />
                            <Datum label="Origin" value={stagedNarrow.origin} />
                            <Datum
                                label="Proposed parameter"
                                value={str(stagedNarrow.proposed_param_days) + " days"}
                            />
                            <p className="side-text staged-proposed-text">
                                {stagedNarrow.proposed_text}
                            </p>
                            <p className="side-text staged-rationale">
                                {stagedNarrow.rationale}
                            </p>
                        </div>
                    } else {
                        <p key="missing" className="idle-note">
                            Nothing staged under the returned narrow id.
                        </p>
                    }}
                </div>
            </div>
        </details>
        {if len(staging.validation_errors) > 0 {
            <ul key="errors" className="validation-errors">
                {for (index, problem) in enumerate(staging.validation_errors) {
                    <li key={str(index)}>{problem}</li>
                }}
            </ul>
        }}
    </article>;
}


"""The append-only proposal receipt and exact canonical payload."""
def:pub ProposalEvidence(
    proposal: ProposalView,
    prominence: str,
) -> JsxElement {
    return <article
        className={
            "evidence-card proposal-card proposal-" + prominence + " "
            + ("accepted" if proposal.frozen else "rejected")
        }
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
            <div key="sha" className="seal-body proposal-seal">
                <small className="seal-label">
                    SHA-256, {str(len(proposal.sha256))} characters, minted by the engine
                </small>
                <code className="seal-hash proposal-sha">{proposal.sha256}</code>
                <details className="payload proposal-payload-disclosure">
                    <summary>Canonical payload, the exact bytes that were hashed</summary>
                    <pre>{proposal.canonical_payload}</pre>
                </details>
            </div>
        }}
        {if proposal.note {
            <p key="note" className="card-reject proposal-note">{proposal.note}</p>
        }}
    </article>;
}


"""The historical answer, blank while locked and complete after reveal."""
def:pub AnswerEvidence(answer: AnswerKeyView) -> JsxElement {
    comparison_lead: str = opening_sentence(answer.comparison);
    return <article
        className={
            "evidence-card answer-card "
            + ("revealed" if answer.unlocked else "locked")
        }
    >
        <div className="card-head">
            <strong>Historical answer key</strong>
            <span
                className={
                    "card-status accepted" if answer.unlocked else "card-status locked"
                }
            >
                {"REVEALED" if answer.unlocked else "LOCKED"}
            </span>
        </div>
        {if not answer.unlocked {
            <p key="lock" className="lock-reason answer-lock-reason">
                {answer.lock_reason}
            </p>
        }}
        {if answer.unlocked {
            <div key="body" className="key-body answer-body">
                <div className="answer-history">
                    <h3 className="answer-title">{answer.title}</h3>
                    <p className="answer-summary">{answer.summary}</p>
                </div>
                <p className="key-claim answer-claim">{answer.claim_label}</p>
                <div className="datum-row answer-metadata">
                    <Datum label="Citation" value={answer.citation} />
                    <Datum label="Published" value={answer.published_on} />
                    <Datum label="Proposal origin" value={answer.proposal_origin} />
                    <Datum label="Blinding mode" value={answer.blinding_mode} />
                    <Datum label="Graded proposal SHA-256" value={answer.proposal_sha256} />
                </div>
                <p className="key-comparison answer-comparison">
                    {comparison_lead}
                </p>
                <details className="answer-comparison-disclosure">
                    <summary>Read the full historical comparison</summary>
                    <p className="answer-comparison-full">{answer.comparison}</p>
                </details>
                <div className="grade-columns answer-grade-columns">
                    <div className="grade matched answer-matched">
                        <small className="side-head">MATCHED</small>
                        <ul>
                            {for (index, line) in enumerate(answer.matched) {
                                <li key={str(index)}>{line}</li>
                            }}
                        </ul>
                    </div>
                    <div className="grade missed answer-missed">
                        <small className="side-head">MISSED</small>
                        <ul>
                            {for (index, line) in enumerate(answer.missed) {
                                <li key={str(index)}>{line}</li>
                            }}
                        </ul>
                    </div>
                </div>
                <div className="datum-row answer-amendment-fields">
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
                    <Datum
                        label="Proposed parameter"
                        value={str(answer.proposed_param_days) + " days"}
                    />
                    <Datum
                        label="Resumes lapsed authorizations"
                        value={str(answer.amendment_resumes_lapsed)}
                    />
                </div>
                <p className="answer-mechanism">{answer.amendment_mechanism}</p>
                <details className="answer-caveat-disclosure">
                    <summary>Method, blinding, and limitations</summary>
                    <p className="key-caveat answer-caveat">{answer.caveat}</p>
                </details>
            </div>
        }}
    </article>;
}


"""Stage-aware repair evidence using only values returned by frozen endpoints."""
def:pub RepairEvidence(   # jac:ignore[W3030] the panel joins one stage enum and eight endpoint views
    stage: DemoStage,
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

    return <section
        className="panel repair-panel repair-progressive"
        aria-labelledby="repair-evidence-title"
    >
        <header className="panel-heading repair-panel-heading">
            <h2 id="repair-evidence-title">Repair and evidence</h2>
            <span className="authoritative-chip">
                Clause holds {str(ladderDays)} days
            </span>
        </header>

        {if stage == DemoStage.OPENING {
            <div key="opening" className="repair-stage repair-stage-pending repair-stage-opening">
                <RepairStageMessage
                    label="OPENING"
                    title="No repair has been proposed."
                    body="Replay the synthetic control pack before probing the defect."
                />
            </div>
        }}

        {if stage == DemoStage.BASELINE {
            <div key="baseline" className="repair-stage repair-stage-pending repair-stage-baseline">
                <RepairStageMessage
                    label="BASELINE"
                    title="The baseline control replay is complete."
                    body="Run the probe before a finding can be minimised or repaired."
                />
            </div>
        }}

        {if stage == DemoStage.AGENT_RUNNING {
            <div key="probe" className="repair-stage repair-stage-pending repair-stage-probe">
                <RepairStageMessage
                    label="PROBE"
                    title="The probe record is ready."
                    body="Advance to inspect the finding before minimisation begins."
                />
            </div>
        }}

        {if stage == DemoStage.FINDING {
            <div key="finding-pending" className="repair-stage repair-stage-pending repair-stage-finding">
                <RepairStageMessage
                    label="FINDING"
                    title="The probe finding is ready to minimise."
                    body="No repair candidate exists until the counterexample is 1-minimal."
                />
            </div>
        }}

        {if stage == DemoStage.MINIMISED {
            <div key="minimised" className="repair-stage repair-stage-minimised">
                {if finding is not None {
                    <FindingEvidence key="finding" finding={finding} />
                } else {
                    <RepairStageMessage
                        key="missing-finding"
                        label="MINIMISED"
                        title="The minimised finding is unavailable."
                        body="The staging gate cannot run without the returned finding."
                    />
                }}
                {if auditBefore is not None and auditAfter is not None {
                    <AuditEvidence
                        key="audit"
                        auditBefore={auditBefore}
                        auditAfter={auditAfter}
                    />
                }}
            </div>
        }}

        {if stage == DemoStage.BROAD_REJECTED {
            <div key="broad" className="repair-stage repair-stage-broad">
                <RegressionCard
                    result={broad}
                    kind="Broad candidate"
                    idle="The broad regression result is unavailable."
                    prominence="primary"
                />
                {if staging is not None {
                    <StagingEvidence
                        key="staging"
                        staging={staging}
                        stagedNarrow={staged_narrow}
                    />
                } else {
                    <RepairStageMessage
                        key="missing-staging"
                        label="STAGING"
                        title="Draft provenance is unavailable."
                        body="No staged repair record was returned for this stage."
                    />
                }}
            </div>
        }}

        {if stage == DemoStage.NARROW_ACCEPTED {
            <div key="narrow" className="repair-stage repair-stage-narrow">
                <RegressionCard
                    result={narrow}
                    kind="Narrow candidate"
                    idle="The narrow regression result is unavailable."
                    prominence="primary"
                />
                <details className="regression-secondary-disclosure">
                    <summary>Broad rejection and draft provenance</summary>
                    <div className="regression-secondary-content">
                        <RegressionCard
                            result={broad}
                            kind="Broad candidate"
                            idle="The broad regression result is unavailable."
                            prominence="secondary"
                        />
                        {if staging is not None {
                            <StagingEvidence
                                key="staging"
                                staging={staging}
                                stagedNarrow={staged_narrow}
                            />
                        }}
                    </div>
                </details>
            </div>
        }}

        {if stage == DemoStage.FROZEN {
            <div key="frozen" className="repair-stage repair-stage-frozen">
                {if proposal is not None {
                    <ProposalEvidence
                        key="proposal"
                        proposal={proposal}
                        prominence="primary"
                    />
                } else {
                    <RepairStageMessage
                        key="missing-proposal"
                        label="FREEZE"
                        title="The proposal receipt is unavailable."
                        body="No hash can be shown until freeze_proposal returns."
                    />
                }}
                <RegressionCard
                    result={narrow}
                    kind="Accepted narrow regression"
                    idle="The accepted narrow regression is unavailable."
                    prominence="supporting"
                />
            </div>
        }}

        {if stage == DemoStage.ANSWER_REVEALED {
            <div key="answer" className="repair-stage repair-stage-answer">
                {if answer is not None {
                    <AnswerEvidence key="answer-key" answer={answer} />
                } else {
                    <RepairStageMessage
                        key="missing-answer"
                        label="ANSWER KEY"
                        title="The answer-key response is unavailable."
                        body="No historical fields can be shown without the returned view."
                    />
                }}
                {if proposal is not None {
                    <details key="receipt" className="proposal-receipt-disclosure">
                        <summary>Proposal receipt</summary>
                        <div className="proposal-receipt-content">
                            <ProposalEvidence
                                proposal={proposal}
                                prominence="receipt"
                            />
                        </div>
                    </details>
                }}
            </div>
        }}
    </section>;
}
