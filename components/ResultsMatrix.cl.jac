import "./ResultsMatrix.css";
import from ..engine_client { MatrixRow, StageCount }
sv import from ..engine_core { CaseView, RegressionResult }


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


"""A readable boolean label for the selected applicant disclosure."""
def bool_label(value: bool) -> str {
    return "Yes" if value else "No";
}


"""The full selected applicant and the row evidence hidden from the compact table."""
def:pub SelectedCaseDisclosure(
    selectedCase: CaseView,
    selectedRow: MatrixRow,
) -> JsxElement {
    return <details
        className="case-detail selected-case-disclosure"
        aria-label="Selected applicant evidence"
    >
        <summary className="case-detail-summary">
            <span className="case-detail-id">{selectedCase.case_id}</span>
            <span className="case-detail-label">{selectedCase.label}</span>
            <span className="case-detail-action">View applicant and trace details</span>
        </summary>
        <div className="selected-case-body">
            <div className="selected-row-evidence">
                <CaseField
                    label="Trace"
                    value={" > ".join(selectedRow.trace)}
                />
                <CaseField
                    label="Expectation"
                    value={selectedRow.expectation}
                />
                <CaseField
                    label="Evaluation note"
                    value={selectedRow.note}
                />
            </div>
            <div className="case-fields">
                <CaseField label="Control kind" value={selectedCase.control_kind} />
                <CaseField
                    label="Expected verdict"
                    value={str(selectedCase.expected_verdict)}
                />
                <CaseField label="Category" value={selectedCase.category} />
                <CaseField
                    label="Renewal category"
                    value={selectedCase.renewal_category}
                />
                <CaseField label="EAD expires on" value={selectedCase.ead_expires_on} />
                <CaseField
                    label="Renewal filed on"
                    value={selectedCase.renewal_filed_on}
                />
                <CaseField label="Evaluated as of" value={selectedCase.as_of} />
                <CaseField
                    label="Renewal pending"
                    value={bool_label(selectedCase.renewal_pending)}
                />
                <CaseField
                    label="Renewal denied"
                    value={bool_label(selectedCase.renewal_denied)}
                />
                <CaseField
                    label="Continuing eligibility"
                    value={selectedCase.continuing_eligibility}
                />
            </div>
            <p className="case-notes">{selectedCase.notes}</p>
        </div>
    </details>;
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
    locked: bool,
    evaluating: bool,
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
                disabled={locked}
                aria-pressed={"true" if selected else "false"}
            >
                <span className="row-id">{row.case_id}</span>
                <span className="row-copy">
                    <span className="row-label">{row.label}</span>
                    <span className="row-kind">{row.control_kind}</span>
                </span>
                {if evaluating {
                    <span key="busy" className="row-marker row-busy">EVALUATING</span>
                } elif selected {
                    <span key="sel" className="row-marker">SELECTED</span>
                }}
            </button>
        </td>
        <td className="cell-before">
            <span className={verdict_class(row.before)}>{row.before}</span>
        </td>
        <td className="cell-after">
            {if row.evaluated {
                <span key="after" className={verdict_class(row.after)}>{row.after}</span>
            } else {
                <span key="unrun" className="verdict unrun">NOT RUN</span>
            }}
            {if row.changed {
                <span key="chg" className="changed-flag">CHANGED</span>
            }}
        </td>
        <td className="cell-first-fail">
            <span className="first-fail">
                {row.first_failing if row.first_failing else "None"}
            </span>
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
    selected_row: MatrixRow | None = None;
    for row in rows {
        if row.case_id == selected_id {
            selected_row = row;
        }
    }
    selection_locked: bool = selecting != "";
    selected_disclosure: JsxElement | None = None;
    if selectedCase is not None and selected_row is not None {
        selected_disclosure = <SelectedCaseDisclosure
            selectedCase={selectedCase}
            selectedRow={selected_row as MatrixRow}
        />;
    }

    return <section
        className="panel matrix-panel"
        aria-labelledby="results-matrix-title"
        aria-busy={"true" if selection_locked else "false"}
    >
        <header className="panel-heading">
            <h2 id="results-matrix-title">Control pack</h2>
            <span className={"matrix-count" if counts.known else "matrix-count unknown"}>
                {str(counts.passing) + " of " + str(counts.total) if counts.known else "Not run"}
            </span>
        </header>

        <p className="matrix-caption">{counts.caption}</p>
        <p className="synthetic-label">
            Seven rule-derived synthetic applicant controls. Not real people,
            filings, or legal cases.
        </p>

        {if patched is not None {
            <div
                key="patch"
                className="patch-summary patch-context"
                aria-label="Regression under test"
            >
                <div className="patch-summary-head">
                    <code className="patch-context-id">{patched.patch_id}</code>
                    <span
                        className={
                            "patch-status patch-context-status accepted"
                            if patched.accepted
                            else "patch-status patch-context-status rejected"
                        }
                    >
                        {str(patched.status)}
                    </span>
                </div>
                <div className="patch-summary-facts patch-context-facts">
                    <CaseField
                        label="Authoritative value"
                        value={str(patched.authoritative_param_days) + " days"}
                    />
                    <CaseField
                        label="Failures"
                        value={str(patched.failure_count)}
                    />
                    <CaseField
                        label="First escape"
                        value={patched.first_escaped_control}
                    />
                </div>
            </div>
        }}

        {if error {
            <p key="err" className="matrix-error" role="alert">{error}</p>
        }}

        <div
            className="table-wrap"
            tabIndex={0}
            aria-label="Seven rule-derived synthetic applicant controls"
            aria-busy={"true" if selection_locked else "false"}
        >
            <table className="control-table">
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
                            locked={selection_locked}
                            evaluating={selecting == row.case_id}
                            onSelect={onSelect}
                        />
                    }}
                </tbody>
            </table>

            {selected_disclosure}
        </div>
    </section>;
}
