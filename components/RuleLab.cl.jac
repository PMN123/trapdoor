"""A stateless server comparison with a local, editable draft.

The original walker narrative and the synthetic FLSA tests have separate
entry paths. Only the server computes outcomes, controls and reductions.
"""

import "./RuleLab.css";
sv import from ..engine.overtime { overtime_lab }

glob USC: str = "https://uscode.house.gov/us/usc/119-134/t29/s207/";
glob HOSPITAL: str = "https://www.ecfr.gov/current/title-29/subtitle-B/chapter-V/subchapter-B/part-778/subpart-G/section-778.601";
glob WEEKLY: str = "https://www.ecfr.gov/current/title-29/subtitle-B/chapter-V/subchapter-B/part-778/subpart-B/section-778.104";
glob EXAMPLE: str = "https://www.dol.gov/agencies/whd/fact-sheets/54-healthcare-overtime";


# Read-only JSON shapes, never instantiated in the browser.
obj ScheduleResult {
    has id: str, name: str, days: list[int], system: str,
        first: int, second: int, weekly: int, daily: int, period: int,
        credit: int, actual: int, expected: int;
}

obj Comparison {
    has result: ScheduleResult, witness: ScheduleResult | None,
        suite: list[ScheduleResult];
}


def signed(delta: int) -> str {
    return ("+" if delta > 0 else "") + str(delta);
}


def method_label(system: str) -> str {
    return "8/80" if system == "hospital" else "Weekly";
}


def rationale(row: ScheduleResult, candidate: str) -> str {
    hospital = row.system == "hospital";
    if candidate == "reference" {
        return "The corrected calculation uses the larger of daily and period excess."
            if hospital else "The corrected calculation keeps each workweek separate.";
    }
    if candidate == "average" {
        return "Averaging lets a short week cancel hours above 40 in another week."
            if not hospital and row.expected != row.actual
            else "Both methods give the same total on these weeks."
            if not hospital else "The averaging mutation targets weekly tests only.";
    }
    if not hospital { return "This mutation targets hospital tests only."; }
    if candidate == "stack" {
        return "The candidate adds both premiums. The model credits qualifying daily premiums against the period amount.";
    }
    if candidate == "period" {
        return "A period-only test ignores the daily threshold. A long shift can trigger a premium even below 80 hours.";
    }
    return "The candidate applies two weekly limits despite the assumed prior 8/80 agreement.";
}


def Decision(row: ScheduleResult, candidate: str) -> JsxElement {
    delta = int(row.actual) - int(row.expected);
    total = int(row.first) + int(row.second);
    hospital = row.system == "hospital";
    return <section className="decision" aria-label="Comparison" aria-live="polite">
        <div className="lab-title">
            <h2>Rule comparison</h2>
            <strong className={"bad" if delta else "good"}>
                {"Conflict" if delta else "Match"}
            </strong>
        </div>
        <div className="comparison">
            <div>Reference<strong>{row.expected}</strong></div>
            <div>Candidate<strong>{row.actual}</strong></div>
            <div>Difference<strong className={"bad" if delta else "good"}>{signed(delta)}</strong></div>
        </div>
        <p className="units">Premium-hour equivalents at one constant rate</p>
        <p className="why">{rationale(row, candidate)}</p>
        {if hospital {
            <div key="h" className="trace">
                <a href={USC} target="_blank" rel="noreferrer">29 USC § 207(j) ↗</a>
                <div><span>Daily hours above 8</span><strong>{row.daily}</strong></div>
                <div><span>{"Excess over 80 h (" + str(total) + " total)"}</span><strong>{row.period}</strong></div>
                <div>
                    <a href={HOSPITAL} target="_blank" rel="noreferrer">Daily credit, § 778.601(d) ↗</a>
                    <strong>{"−" + str(row.credit) if row.credit else "0"}</strong>
                </div>
                <div className="equation">
                    <span>{str(row.daily) + " + " + str(row.period) + " − " + str(row.credit)}</span>
                    <strong>{str(row.expected) + " h"}</strong>
                </div>
            </div>
        } else {
            <div key="w" className="trace">
                <a href={USC} target="_blank" rel="noreferrer">29 USC § 207(a)(1) ↗</a>
                <div><span>Week 1 above 40</span><strong>{max(0, int(row.first) - 40)}</strong></div>
                <div><span>Week 2 above 40</span><strong>{max(0, int(row.second) - 40)}</strong></div>
                <div className="equation">
                    <a href={WEEKLY} target="_blank" rel="noreferrer">Separate weeks, § 778.104 ↗</a>
                    <strong>{str(row.weekly) + " h"}</strong>
                </div>
            </div>
        }}
    </section>;
}


def Sources -> JsxElement {
    return <details className="lab-sources">
        <summary>Sources and assumptions</summary>
        <p>Assume covered, nonexempt work, a constant regular rate and two aligned workweeks.
            One unit represents the extra half-rate premium for one hour. This simulation
            excludes wage amounts, bonuses, state rules and other exceptions.</p>
        <p><a href={USC} target="_blank" rel="noreferrer">29 USC § 207(a)(1), (j), (e)(5), (h)(2) ↗</a>
            {" "}sets the weekly baseline, hospital alternative and premium credit framework.</p>
        <p><a href={HOSPITAL} target="_blank" rel="noreferrer">29 CFR § 778.601(b)–(e) ↗</a>
            {" "}informs the hospital model. Assume an eligible hospital and a prior understanding
            for a recurring 14-day period. We apply full available credit for daily premiums paid.
            A higher payment alone does not imply a violation.</p>
        <p><a href={WEEKLY} target="_blank" rel="noreferrer">29 CFR § 778.104 ↗</a>
            {" "}illustrates the 30 and 50 hour split in W01. H06 tests the same hours under
            different agreed terms. The system is fixed before work.</p>
        <p><a href={EXAMPLE} target="_blank" rel="noreferrer">WHD Fact Sheet 54 ↗</a>
            {" "}provides the 56 and 56 hour totals behind H01. The daily schedule is synthetic.
            We omit the attendance bonus calculation.</p>
    </details>;
}


def:pub RuleLab -> JsxElement {
    has hours: list[str] = ["16","16","8","8","8","0","0","16","16","8","8","8","0","0"];
    has mode: str = "hospital";
    has variant: str = "stack";
    has title: str = "Double shifts";
    has selected: str = "H01";
    has busy: bool = False;
    has error: str = "";
    has comparison: Comparison | None = None;
    has controls: list[ScheduleResult] = [];
    has only_conflicts: bool = False;
    has prior_variant: str = "";
    has prior_failures: list[str] = [];

    choices = [str(i) for i in range(25)];
    differences = [item for item in controls if item.expected != item.actual];
    visible = differences if only_conflicts else controls;
    resolved = [item.id for item in controls if item.id in prior_failures and item.expected == item.actual];
    introduced = [item.id for item in differences if item.id not in prior_failures];

    async def compare(values: list[str], system: str, candidate: str) -> None {
        comparison = None;
        error = "";
        for (i, value) in enumerate(values) {
            if value not in choices {
                error = "Day " + str(i + 1) + " needs a whole number from 0 to 24.";
                return;
            }
        }
        days = [int(x) for x in values];
        busy = True;
        try {
            response = await overtime_lab(days, system, candidate);
            if response["error"] {
                error = str(response["error"]);
            } else {
                comparison = response as Comparison;
                controls = response["suite"] as list[ScheduleResult];
            }
        } except Exception {
            error = "The server did not return a comparison. Check the local server and run again.";
        }
        busy = False;
    }

    async can with entry {
        await compare(hours, mode, variant);
    }

    def edit(e: ChangeEvent) {
        position = int(e.target.name);
        updated = [v for v in hours];
        updated[position] = e.target.value;
        hours = updated;
        selected = "";
        title = "Custom schedule";
        comparison = None;
        error = "";
    }

    async def submit(e: FormEvent) {
        e.preventDefault();
        await compare(hours, mode, variant);
    }

    async def change_mode(e: ChangeEvent) {
        value = e.target.value;
        mode = value;
        selected = "";
        title = "Custom schedule";
        await compare(hours, value, variant);
    }

    async def switch_candidate(value: str) {
        # Compare fixture ids, not just counts. A new failure can hide behind
        # a correction if the total number of passing tests happens to stay flat.
        prior_variant = variant if value == "reference" and len(controls) > 0 else "";
        prior_failures = [item.id for item in differences] if value == "reference" else [];
        controls = [];
        only_conflicts = False;
        variant = value;
        await compare(hours, mode, value);
    }

    async def choose(e: ChangeEvent) { await switch_candidate(e.target.value); }

    async def load_row(item: ScheduleResult) {
        values = [str(x) for x in item.days];
        hours = values;
        mode = item.system;
        selected = item.id;
        title = item.name;
        await compare(values, item.system, variant);
        document.getElementById("schedule").focus();  # jac:ignore[E1030,W1051] DOM focus
    }

    async def replay(_e: MouseEvent) {
        if comparison and comparison.witness {
            await load_row(comparison.witness);
        }
    }

    def toggle(_e: ChangeEvent) { only_conflicts = not only_conflicts; }

    def receipt(data: Comparison) -> str {
        payload = {
            "schema": "trapdoor.overtime.v1",
            "input": {"days": data.result.days, "system": mode, "candidate": variant},
            "assumptions": "Synthetic nonexempt work, fixed system, constant rate, full daily credit. Premium-hour equivalents only. No legal advice.",
            "sources": [USC, HOSPITAL, WEEKLY, EXAMPLE], "comparison": data
        };
        return "data:application/json;charset=utf-8," + encodeURIComponent(JSON.stringify(payload, None, 2));  # jac:ignore[W6002] browser download
    }

    return <div className="lab">
        <header className="lab-mast">
            <div className="lab-wrap">
                <a href="./" className="lab-brand"><strong>T</strong> Trapdoor</a>
                <nav aria-label="Workbenches">
                    <a href="./">Policy walkthrough</a>
                    <span aria-current="page">Rule lab</span>
                </nav>
            </div>
        </header>
        <main className="lab-wrap">
            <div className="lab-intro">
                <div>
                    <h1>Overtime rule lab</h1>
                    <p>Compare a sample calculation with a simplified federal overtime model.</p>
                </div>
                <span>Synthetic schedules only. No legal advice.</span>
            </div>
            <div className="lab-grid">
                <div className="editor">
                    <form onSubmit={submit} noValidate={True}>
                        <div className="lab-title">
                            <h2 id="schedule" tabIndex={-1}>{title}</h2>
                            <button type="submit" className="action" disabled={busy}>
                                {"Running…" if busy else "Run tests"}
                            </button>
                        </div>
                        <div className="selectors">
                            <label>Agreed system
                                <select value={mode} onChange={change_mode} disabled={busy}>
                                    <option value="hospital">Hospital 8/80</option>
                                    <option value="weekly">Standard weekly</option>
                                </select>
                            </label>
                            <label>Candidate calculation
                                <select value={variant} onChange={choose} disabled={busy}>
                                    <option value="stack">Stack both premiums</option>
                                    <option value="period">Ignore the daily limit</option>
                                    <option value="weekly">Force weekly limits</option>
                                    <option value="average">Average two weeks</option>
                                    <option value="reference">Corrected calculation</option>
                                </select>
                            </label>
                        </div>
                        <p className="assume">
                            {"Assume an eligible hospital and a fixed 14-day agreement made before work."
                            if mode == "hospital" else "Each workweek stands alone. Hours cannot move between weeks."}
                        </p>
                        <div className="weeks">
                            {for week in range(2) {
                                <div className="week" key={str(week)}>
                                    <div className="week-total">
                                        <strong>{"Week " + str(week + 1)}</strong>
                                        {if comparison {
                                            <span>{str(comparison.result.first if week == 0 else comparison.result.second) + " h"}</span>
                                        }}
                                    </div>
                                    <div className="days">
                                        {for i in range(week * 7, week * 7 + 7) {
                                            <label key={str(i)}>
                                                <span className="bar" aria-hidden="true">
                                                    <span className="worked" style={{"height": str(int(hours[i]) * 100 / 24 if hours[i] in choices else 0) + "%"}}></span>
                                                    {if mode == "hospital" {
                                                        <span className="excess" style={{"height": str(max(0, int(hours[i]) - 8) * 100 / 24 if hours[i] in choices else 0) + "%"}}></span>
                                                    }}
                                                </span>
                                                <span>{str(i + 1)}</span>
                                                <input type="text" inputMode="numeric" name={str(i)}
                                                    value={hours[i]} onChange={edit} disabled={busy}
                                                    aria-label={"Day " + str(i + 1) + " hours"}
                                                    aria-invalid={"false" if hours[i] in choices else "true"} />
                                            </label>
                                        }}
                                    </div>
                                </div>
                            }}
                        </div>
                        <div className="legend">
                            <span>Whole hours per day, 0 to 24</span>
                            {if mode == "hospital" { <span className="key">Above 8 h</span> }}
                        </div>
                        {if error { <p className="bad" role="alert">{error}</p> }}
                    </form>
                </div>
                <aside className="results">
                    {if comparison {
                        <div key="ready">
                            <Decision row={comparison.result} candidate={variant} />
                            <div className="lab-actions">
                                {if variant != "reference" {
                                    <button key="fix" disabled={busy} onClick={lambda { switch_candidate("reference"); }}>
                                        Test correction
                                    </button>
                                } elif prior_variant {
                                    <button key="restore" disabled={busy} onClick={lambda { switch_candidate(prior_variant); }}>
                                        Restore candidate
                                    </button>
                                }}
                                <a href={receipt(comparison)} download="trapdoor-overtime.json">Export JSON ↓</a>
                            </div>
                        </div>
                    } else {
                        <div key="waiting" role="status">
                            <h2>{"Running comparison…" if busy else "Schedule awaiting a test"}</h2>
                            <p>{"Review all 14 days and run tests to see the new comparison." if not busy else "Replaying the control suite."}</p>
                        </div>
                    }}
                </aside>
                <section className="suite" aria-label="Regression suite">
                    <div className="lab-title">
                        <h2>Regression suite</h2>
                        <label><input type="checkbox" checked={only_conflicts} onChange={toggle} /> Conflicts only</label>
                    </div>
                    {if len(controls) > 0 {
                        <p className="suite-count" role="status">
                            {str(len(controls) - len(differences)) + " of " + str(len(controls)) + " match. Select a test to inspect its schedule."}
                        </p>
                        if prior_variant {
                            <div className="repair-delta" role="status">
                                <strong>{"Resolved " + (", ".join(resolved) if len(resolved) else "none")}</strong>
                                <span>{"New conflicts " + (", ".join(introduced) if len(introduced) else "0")}</span>
                            </div>
                        }
                        if len(visible) == 0 {
                            <p className="good" key="empty">No conflicts in this suite.</p>
                        } else {
                            <table key="table">
                                <thead><tr>
                                    <th>Test</th><th>System</th><th>Ref.</th><th>Candidate</th><th>Diff.</th>
                                </tr></thead>
                                <tbody>
                                    {for item in visible {
                                        <tr key={item.id} className={"chosen" if selected == item.id else ""}>
                                            <th scope="row">
                                                <button onClick={lambda { load_row(item); }} disabled={busy}>
                                                    <code>{item.id}</code>{" "}{item.name}
                                                </button>
                                            </th>
                                            <td>{method_label(item.system)}</td>
                                            <td>{item.expected}</td><td>{item.actual}</td>
                                            <td className={"bad" if item.actual != item.expected else "good"}>
                                                {signed(item.actual - item.expected) if item.actual != item.expected else "OK"}
                                            </td>
                                        </tr>
                                    }}
                                </tbody>
                            </table>
                        }
                    } else {
                        <p>Run a valid schedule to load the controls.</p>
                    }}
                </section>
                <div className="evidence">
                    {if comparison and comparison.witness {
                        <section className="reduction">
                            <h2>Reduced counterexample</h2>
                            <strong>{str(comparison.result.first + comparison.result.second) + " h → " + str(comparison.witness.first + comparison.witness.second) + " h"}</strong>
                            <p>Remove one more hour from any worked day and the conflict disappears.</p>
                            <div className="witness" aria-label="Reduced hours by day">
                                {for (index, value) in enumerate(comparison.witness.days) {
                                    <span key={str(index)}>{value}</span>
                                }}
                            </div>
                            <p>{"Reference " + str(comparison.witness.expected) + " h, candidate " + str(comparison.witness.actual) + " h."}</p>
                            {if selected != "MIN" {
                                <button onClick={replay} disabled={busy}>Replay counterexample</button>
                            }}
                        </section>
                    }}
                    <Sources />
                </div>
            </div>
        </main>
    </div>;
}
