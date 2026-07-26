import "./ResultsMatrix.css";
import from ..engine_client { MatrixRow, StageCount }
sv import from ..main { CaseView, RegressionResult }


def verdict_class(verdict: str) -> str {
    if verdict == "ELIGIBLE" { return "verdict eligible"; }
    if verdict == "DENIED" { return "verdict denied"; }
    if verdict == "NEEDS_REVIEW" { return "verdict review"; }
    return "verdict unrun";
}


"""One labelled field of the selected control. Empty reads as `None`, never a dash."""
def:pub CaseField(label: str, value: str) -> JsxElement {
    return <div className="case-field">
        <small>{label}</small>
        <span>{value if value else "None"}</span>
    </div>;
}


"""One control, selectable.

The selection affordance is a real `<button>` in the first cell rather than a
click handler on the `<tr>`, so it is tab-reachable and gets the demo-wide focus
ring without re-implementing grid semantics in ARIA. `aria-pressed` carries the
selected state to a screen reader; the outline and the `SELECTED` marker carry
it to everyone else.
"""
def:pub ControlRow(
    row: MatrixRow,
    selected: bool,
    busy: bool,
    onSelect: Callable[[str], None],
) -> JsxElement {
    def handle_select(_event: MouseEvent) {
        onSelect(row.case_id);
    }

    row_class: str = "control-row";
    if selected {
        row_class = row_class + " selected";
    }
    if row.changed {
        row_class = row_class + " changed";
    }
    if row.evaluated and not row.ok {
        row_class = row_class + " breach";
    }

    return <tr className={row_class}>
        <td className="cell-select">
            <button
                type="button"
                className="row-select"
                onClick={handle_select}
                disabled={busy}
                aria-pressed={"true" if selected else "false"}
            >
                <span className="row-id">{row.case_id}</span>
                <span className="row-label">{row.label}</span>
                <span className="row-kind">{row.control_kind}</span>
                {if selected {
                    <span key="sel" className="row-marker">SELECTED</span>
                }}
                {if busy {
                    <span key="busy" className="row-marker row-busy">EVALUATING</span>
                }}
            </button>
        </td>
        <td><span className={verdict_class(row.before)}>{row.before}</span></td>
        <td>
            {if row.evaluated {
                <span key="after" className={verdict_class(row.after)}>{row.after}</span>
            } else {
                <span key="unrun" className="verdict unrun">NOT RUN</span>
            }}
            {if row.changed {
                <span key="chg" className="changed-flag">CHANGED</span>
            }}
        </td>
        <td className="cell-trace">
            <span className="first-fail">
                {row.first_failing if row.first_failing else "None"}
            </span>
            {if len(row.trace) > 0 {
                <code key="tr" className="trace-cell">{" > ".join(row.trace)}</code>
            }}
            {if row.expectation {
                <small key="exp" className="row-expectation">{row.expectation}</small>
            }}
            {if row.note {
                <small key="note" className="row-note">{row.note}</small>
            }}
        </td>
    </tr>;
}


"""The seven seeded controls, every one of them selectable.

Selecting a control re-adjudicates it through `evaluate_case` and drives the
policy graph. The verdict columns change meaning with the stage and the header
says which: on the baseline they are the seeded expectation beside what the
walker returned, and under a patch they are the baseline verdict beside the
patched one.
"""
def:pub ResultsMatrix(
    rows: list[MatrixRow],
    counts: StageCount,
    selectedCase: CaseView | None,
    selecting: str,
    error: str,
    patched: RegressionResult | None,
    onSelect: Callable[[str], None],
) -> JsxElement {
    before_head: str = "Baseline" if patched is not None else "Seeded expectation";
    after_head: str = "Under patch" if patched is not None else "Walker returned";
    # Both the rows and the selected record are read off the same `list_cases()`
    # order, so the id never has to be passed alongside the record.
    selected_id: str = selectedCase.case_id if selectedCase is not None else "";

    return <section className="panel matrix-panel" aria-labelledby="results-matrix-title">
        <header className="panel-heading">
            <h2 id="results-matrix-title">Control pack</h2>
            <span className={"matrix-count" if counts.known else "matrix-count unknown"}>
                {str(counts.passing) + " of " + str(counts.total) if counts.known else "Not run"}
            </span>
        </header>

        <p className="matrix-caption">{counts.caption}</p>
        <p className="synthetic-label">
            Source-backed synthetic control cases. Constructed from the pinned
            regulation to pin its behaviour. Not real people and not real filings.
        </p>

        {if patched is not None {
            <div key="patch" className="patch-summary" aria-label="Regression under test">
                <div className="patch-summary-head">
                    <code>{patched.patch_id}</code>
                    <span
                        className={
                            "patch-status accepted"
                            if patched.accepted
                            else "patch-status rejected"
                        }
                    >
                        {str(patched.status)}
                    </span>
                </div>
                <div className="patch-summary-facts">
                    <CaseField
                        label="Authoritative clause value"
                        value={str(patched.authoritative_param_days) + " days"}
                    />
                    <CaseField
                        label="Controls that broke"
                        value={str(patched.failure_count)}
                    />
                    <CaseField
                        label="First escaped control"
                        value={patched.first_escaped_control}
                    />
                </div>
                {if patched.rejected_because {
                    <p key="why" className="patch-reject">{patched.rejected_because}</p>
                }}
            </div>
        }}

        {if error {
            <p key="err" className="matrix-error" role="alert">{error}</p>
        }}

        <div className="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th scope="col">Control</th>
                        <th scope="col">{before_head}</th>
                        <th scope="col">{after_head}</th>
                        <th scope="col">First failing clause</th>
                    </tr>
                </thead>
                <tbody>
                    {for row in rows {
                        <ControlRow
                            key={row.case_id}
                            row={row}
                            selected={row.case_id == selected_id}
                            busy={selecting == row.case_id}
                            onSelect={onSelect}
                        />
                    }}
                </tbody>
            </table>
        </div>

        {if selectedCase is not None {
            <div key="detail" className="case-detail" aria-label="Selected control record">
                <div className="case-detail-head">
                    <span className="case-detail-id">{selectedCase.case_id}</span>
                    <span className="case-detail-label">{selectedCase.label}</span>
                </div>
                <div className="case-fields">
                    <CaseField label="Control kind" value={selectedCase.control_kind} />
                    <CaseField label="Category" value={selectedCase.category} />
                    <CaseField label="Renewal category" value={selectedCase.renewal_category} />
                    <CaseField label="EAD expires on" value={selectedCase.ead_expires_on} />
                    <CaseField label="Renewal filed on" value={selectedCase.renewal_filed_on} />
                    <CaseField label="Evaluated as of" value={selectedCase.as_of} />
                    <CaseField
                        label="Continuing eligibility"
                        value={selectedCase.continuing_eligibility}
                    />
                </div>
                <p className="case-notes">{selectedCase.notes}</p>
            </div>
        }}
    </section>;
}
