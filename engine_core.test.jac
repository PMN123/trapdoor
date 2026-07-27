"""Engine tests for the deterministic evaluator.

The load-bearing test in this file is `identical trace on a second run`. Every
credibility claim Trapdoor makes rests on the evaluator being an authority
rather than an opinion, and the only way to show that is to run the same
applicant twice and get the same ordered trace back both times.

Run with a clean graph: `jac clean --all --force && jac test engine_core.jac -v`.
`jac run` persists the root graph in .jac/, so a stale graph is the first
thing to suspect if these go red without a source change.
"""

import os;
import from engine.policy { ClauseStatus, PatchStatus, Verdict }
import from jaclang.byllm.lib { MockLLM }

# Every control, with the outcome the 2022-01-01 text historically produced.
# case_id, expected verdict, expected first failing clause ("" = none).
#
# These first-failure ids are keyed to the ladder as the SOURCE orders it -
# (d)(1)(i) timely filing, (d)(1)(ii) same category, (d)(1)(iii) continuing
# class eligibility, (d)(1)(iii) no prerequisite adjudication, (d)(3)
# termination. An earlier draft of this engine had the first four rungs in the
# wrong order and cited a (d)(1)(iv) that does not exist in the section.
glob EXPECTED_CONTROLS: list[tuple] = [
    ("C-001", Verdict.DENIED, "C5"),
    ("C-002", Verdict.ELIGIBLE, ""),
    ("C-003", Verdict.DENIED, "C1"),
    ("C-004", Verdict.DENIED, "C4"),
    ("C-005", Verdict.DENIED, "C2"),
    ("C-006", Verdict.NEEDS_REVIEW, "C3"),
    ("C-007", Verdict.ELIGIBLE, "")
];

# The ladder as 8 CFR 274a.13 actually numbers it, verified against the GPO
# print edition of 8 CFR revised as of 1 January 2022. C3 and C4 share
# (d)(1)(iii) because that subparagraph states two independent conditions.
glob EXPECTED_CITATIONS: list[tuple] = [
    ("C1", "8 CFR 274a.13(d)(1)(i)", "timely_filing"),
    ("C2", "8 CFR 274a.13(d)(1)(ii)", "same_category_renewal"),
    ("C3", "8 CFR 274a.13(d)(1)(iii)", "continuing_eligibility"),
    ("C4", "8 CFR 274a.13(d)(1)(iii)", "no_prerequisite_adjudication"),
    ("C5", "8 CFR 274a.13(d)(3)", "extension_window")
];


# --------------------------------------------------------------------------
# Demo mode is an environment variable, so this suite has to control the
# environment rather than inherit it. `TRAPDOOR_DRAFT_MODE=cached jac test
# engine_core.jac` is exactly what someone rehearsing the demo would type; before the
# mode existed the suite was hermetic against the shell by construction, and
# these two helpers are what keep it that way. Every test whose MEANING depends
# on the model path pins it; the demo-mode tests at the bottom of this file opt
# in and restore in a `finally`.
#
# Tests that are genuinely mode-agnostic - the regressions, the freeze, the
# audit trail - pin nothing on purpose. The cached candidate is also 540 on C5,
# so those assertions hold on either path, and a suite that passes in both
# modes is the strongest statement that only provenance changed.
# --------------------------------------------------------------------------

"""Select a draft mode for the rest of one test. Returns what was there before.

`""` means unset, which is a state a test genuinely needs: proving the live path
is untouched is only worth something if the variable is actually absent.
"""
def _set_draft_mode(mode: str) -> str {
    prior = os.environ.get(DRAFT_MODE_ENV, "");
    if mode == "" {
        _ = os.environ.pop(DRAFT_MODE_ENV, None);
    } else {
        os.environ[DRAFT_MODE_ENV] = mode;
    }
    return prior;
}


"""Insist on the live model path for the rest of this test, whatever the shell said."""
def _pin_live_draft_mode {
    _ = _set_draft_mode("");
}


test "the clause ladder cites the section as the section is actually numbered" {
    ladder = get_clause_ladder();
    assert len(ladder) == len(EXPECTED_CITATIONS);
    for i in range(len(ladder)) {
        row = EXPECTED_CITATIONS[i];
        assert ladder[i].clause_id == row[0],
            f"rung {i}: expected {row[0]}, got {ladder[i].clause_id}";
        assert ladder[i].citation == row[1],
            f"{row[0]}: expected citation {row[1]!r}, got {ladder[i].citation!r}";
        assert ladder[i].precedence == i + 1;
    }
    # 8 CFR 274a.13(d)(1) has exactly three subparagraphs. A citation to a
    # fourth is a fabrication, and this engine shipped one once.
    for view in ladder {
        assert "(d)(1)(iv)" not in view.citation,
            f"{view.clause_id} cites (d)(1)(iv), which does not exist in the section";
    }
    # The two halves of (d)(1)(iii) are split across C3 and C4 on purpose, so
    # the trace can say which of the two conditions a case actually failed.
    shared = [v.clause_id for v in ladder if v.citation == "8 CFR 274a.13(d)(1)(iii)"];
    assert shared == ["C3", "C4"], f"expected (d)(1)(iii) to cover C3 and C4, got {shared}";
}


test "the pinned source body carries the subparagraphs the ladder cites" {
    body = get_source_provenance().body;
    for marker in ["(d) Renewal application", "(i) Properly filed", "(ii) Based on the same",
                   "(iii) Based on a class", "(3) Termination"] {
        assert marker in body, f"pinned source body is missing {marker!r}";
    }
    assert "(iv)" not in body,
        "the pinned body invented a (d)(1)(iv) - 274a.13(d)(1) stops at (iii)";
    assert "180 days" in body;
}


test "the category list is disclosed as an evaluator classification, not section text" {
    # The section states the no-prerequisite-adjudication condition
    # qualitatively and defers the category list to USCIS publication. If the
    # UI ever implies the codes are quoted from 274a.13, this test is the
    # thing that should have stopped it.
    body = get_source_provenance().body;
    for code in ["c09", "c33", "a12"] {
        assert code not in body.lower(),
            f"category code {code!r} is not in the section text - do not imply it is";
    }
    view = evaluate_case("C-004");
    assert view.first_failing_clause == "C4";
    assert "evaluator classification" in view.reason.lower(),
        f"C4 must label its category call as a classification, got: {view.reason}";
}


test "control pack reproduces every historical verdict and first failure" {
    for row in EXPECTED_CONTROLS {
        view = evaluate_case(row[0]);
        assert view.verdict == row[1],
            f"{row[0]}: expected {row[1]}, got {view.verdict}";
        assert view.first_failing_clause == row[2],
            f"{row[0]}: expected first failure {row[2]!r}, got {view.first_failing_clause!r}";
    }
}


test "seeded expectations agree with the evaluator" {
    cases = list_cases();
    traces = replay_control_pack();
    assert len(cases) == len(traces);
    for i in range(len(cases)) {
        assert cases[i].case_id == traces[i].case_id;
        assert traces[i].verdict == cases[i].expected_verdict,
            f"{cases[i].case_id} ({cases[i].control_kind}): seeded expectation "
            + f"{cases[i].expected_verdict} but evaluator said {traces[i].verdict}";
    }
}


test "the EAD gap is a day-195 failure at the bounded extension clause" {
    view = evaluate_case("C-001");
    assert view.verdict == Verdict.DENIED;
    assert view.trace == ["C1", "C2", "C3", "C4", "C5"];
    assert view.first_failing_clause == "C5";
    assert "180" in view.reason;
    assert "195" in view.reason;
    # The whole defect in one assertion: every earlier clause passed. This
    # worker filed early, in the right category, and stayed eligible - and
    # still lost work authorization waiting on the agency.
    for step in view.steps[:4] {
        assert step.status == ClauseStatus.PASS,
            f"{step.clause_id} should pass for the gap victim, got {step.status}";
    }
    assert view.steps[4].status == ClauseStatus.FAIL;
}


test "evaluating the same applicant twice yields an identical verdict and trace" {
    first = evaluate_case("C-001");
    second = evaluate_case("C-001");
    assert first.verdict == second.verdict;
    assert first.trace == second.trace;
    assert first.first_failing_clause == second.first_failing_clause;
    assert first.reason == second.reason;
    assert [s.status for s in first.steps] == [s.status for s in second.steps];
    assert [s.clause_id for s in first.steps] == [s.clause_id for s in second.steps];
    # Distinct persisted Outcome nodes - the audit trail grows, the answer does not move.
    assert first.outcome_id != second.outcome_id;
}


test "every control replays identically on a second full pass" {
    pass_one = replay_control_pack();
    pass_two = replay_control_pack();
    assert len(pass_one) == len(pass_two);
    for i in range(len(pass_one)) {
        assert pass_one[i].case_id == pass_two[i].case_id;
        assert pass_one[i].verdict == pass_two[i].verdict;
        assert pass_one[i].trace == pass_two[i].trace;
        assert pass_one[i].first_failing_clause == pass_two[i].first_failing_clause;
        assert pass_one[i].reason == pass_two[i].reason;
    }
}


test "the walker stops at the first failing clause" {
    # C-003 filed late, so it fails (d)(1)(i) and nothing downstream is visited.
    view = evaluate_case("C-003");
    assert view.trace == ["C1"];
    assert len(view.steps) == 1;
    # C-005 clears the filing date and stops at the same-category rung.
    view_two = evaluate_case("C-005");
    assert view_two.trace == ["C1", "C2"];
    # C-004 clears the first three and stops at the second half of (d)(1)(iii).
    view_three = evaluate_case("C-004");
    assert view_three.trace == ["C1", "C2", "C3", "C4"];
    assert view_three.steps[3].citation == "8 CFR 274a.13(d)(1)(iii)";
}


test "unknown facts resolve to NEEDS_REVIEW, never to silent approval" {
    view = evaluate_case("C-006");
    assert view.verdict == Verdict.NEEDS_REVIEW;
    assert view.steps[-1].status == ClauseStatus.INDETERMINATE;
}


test "an unknown case id does not fabricate a verdict" {
    view = evaluate_case("C-does-not-exist");
    assert view.verdict == Verdict.NEEDS_REVIEW;
    assert view.trace == [];
    assert view.first_failing_clause == "";
}


test "clause ladder is seeded in precedence order" {
    ladder = get_clause_ladder();
    assert len(ladder) == 5;
    assert [c.clause_id for c in ladder] == ["C1", "C2", "C3", "C4", "C5"];
    assert [c.precedence for c in ladder] == [1, 2, 3, 4, 5];
    assert ladder[4].param_days == 180;
}


test "the graph seeder is idempotent" {
    before = engine_status();
    ladder_before = len(get_clause_ladder());
    after = engine_status();
    assert before.clause_count == after.clause_count == ladder_before == 5;
    assert before.case_count == after.case_count == 7;
    assert before.invariant_count == 3;
}


test "the blind source carries no post-T amendment reference" {
    # Blinding enforced as a test, not as a convention. If any of these strings
    # ever appear in the body the proposing agent can see the answer key.
    src = get_source_provenance();
    assert src.snapshot_date == "2022-01-01";
    leaks = ["540", "26614", "2024-28584", "2025-19702", "temporary final rule", "87 FR"];
    for leak in leaks {
        assert leak.lower() not in src.body.lower(),
            f"answer-key leak in the blind source body: {leak!r}";
    }
    assert src.body_sha256 == engine_status().source_sha256;
    assert len(src.body_sha256) == 64;
}


# --------------------------------------------------------------------------
# The composed path: by llm(tools=[...]) -> walker -> typed trace.
#
# MockLLM stands in for the model so `jac test` never touches a live backend.
# It exercises the plumbing that matters: a typed Hypothesis comes back, the
# deterministic walker is spawned against the persisted graph, and a typed
# TraceView comes out. The live tool-calling loop is proved separately against
# local Qwen - see engine/live_probe.jac.
# --------------------------------------------------------------------------

"""One canned hypothesis, queued three times.

Verified on 0.34.6: a `by llm(tools=[...])` call consumes more than one MockLLM
output per invocation (the ReAct wrapper dispatches before the typed answer), so
a single-element `outputs` list fails with `IndexError: pop from empty list`.
Queueing the same object covers the loop without changing what is asserted.
"""
def _mock_hypothesis(defect_pattern: str, clause_id: str, statement: str) -> list[Hypothesis] {
    one = Hypothesis(
        defect_pattern=defect_pattern,
        clause_id=clause_id,
        statement=statement,
        probe_case_id="C-001"
    );
    return [one, one, one];
}


test "a typed hypothesis is handed to the deterministic walker and comes back as a trace" {
    _pin_live_draft_mode();
    llm = MockLLM(model_name="mockllm", config={"outputs": _mock_hypothesis(
        "TEMPORAL_DEADLOCK",
        "C5",
        "A worker who filed a timely renewal loses authorization on day 181 while the "
            + "agency is still adjudicating."
    )});

    run = run_probe("Find someone who complied and still lost work authorization.");

    # The model's side of the boundary: a typed object, never free text.
    assert run.hypothesis.defect_pattern == "TEMPORAL_DEADLOCK";
    assert run.hypothesis.probe_case_id == "C-001";

    # The walker's side: a real traversal of the persisted graph.
    assert run.trace.verdict == Verdict.DENIED;
    assert run.trace.trace == ["C1", "C2", "C3", "C4", "C5"];
    assert run.trace.first_failing_clause == "C5";
    assert len(run.trace.steps) == 5;
    assert run.confirmed;

    # And the attempt is persisted, so the agent has memory across the demo.
    assert run.attempt_id.startswith("A");
}


test "the walker overrules the model when the hypothesis is wrong" {
    _pin_live_draft_mode();
    # Same case, but the model claims the wrong clause fails. The trace is
    # unchanged - C5 still fails - and the run is simply not confirmed.
    # No LLM output is allowed to move a verdict.
    llm = MockLLM(model_name="mockllm", config={"outputs": _mock_hypothesis(
        "UNSATISFIABLE_CONJUNCTION",
        "C2",
        "Wrong on purpose: claims the same-category rule is what fails."
    )});

    run = run_probe("Deliberately wrong hypothesis.");

    assert run.trace.first_failing_clause == "C5";
    assert run.trace.verdict == Verdict.DENIED;
    assert not run.confirmed,
        "a hypothesis naming the wrong clause must not be reported as confirmed";
}


# ==========================================================================
# PHASE 3 - minimisation, the patch cycle, the freeze, and the blind boundary.
#
# `PatchCandidate.status` is graph state and each pytest worker seeds its own
# root, so any test that stages or regresses owns that graph for its own
# lifecycle. Everything else stays read-only and the ordering stops mattering.
#
# Staging now calls a model, so every test that needs candidates on the graph
# installs its own MockLLM first and then calls stage_repair(). That is the
# point of the Phase 3 correction: there is no path to a staged candidate that
# does not go through a draft.
# ==========================================================================

"""One canned draft, queued three times.

Same MockLLM consumption caveat as `_mock_hypothesis`: queue more outputs than
calls so a wrapper that dispatches twice cannot empty the list mid-test.
"""
def _mock_draft(days: int, clause_id: str, text: str, kind: str) -> list[PatchDraft] {
    one = PatchDraft(
        target_clause_id=clause_id,
        kind=kind,
        proposed_param_days=days,
        proposed_text=text,
        rationale="Only the cap is too short; every (d)(1) condition did its job."
    );
    return [one, one, one];
}


"""The draft the demo ships: 540 days on C5, narrow, with the number in the text."""
def _good_draft -> list[PatchDraft] {
    return _mock_draft(
        540, "C5",
        "Employment authorization automatically extended under paragraph (d)(1) "
            + "terminates on the earlier of up to 540 days after the expiration date of "
            + "the Employment Authorization Document, or the date USCIS denies the "
            + "request for renewal.",
        "NARROW_PARAM"
    );
}

"""The 240-day draft the local model actually produces. Narrow, on C5, in range."""
def _live_240_draft -> list[PatchDraft] {
    return _mock_draft(
        240, "C5",
        "Employment authorization automatically extended under paragraph (d)(1) "
            + "terminates on the earlier of up to 240 days after the expiration date of "
            + "the Employment Authorization Document, or the date USCIS denies the "
            + "request for renewal.",
        "NARROW_PARAM"
    );
}


"""Join dimension names the way English does. Re-derived here on purpose.

This is an independent implementation of the joining `engine/answer_key.jac`
does. A test that imported the module's own helper would agree with it by
construction and would have caught nothing.
"""
def _join_names(labels: list[str]) -> str {
    if len(labels) == 0 {
        return "";
    }
    if len(labels) == 1 {
        return labels[0];
    }
    if len(labels) == 2 {
        return f"{labels[0]} and {labels[1]}";
    }
    return ", ".join(labels[:len(labels) - 1]) + f" and {labels[len(labels) - 1]}";
}


"""Every rendered sentence must agree with the four computed booleans.

The bug this exists to stop: the comparison and the caveat used to state flatly
that "the parameter and the eligibility mechanism agree" regardless of what was
computed. With the local model drafting 240 days that sentence was false on the
same screen as the boolean contradicting it.

Nothing here hardcodes which dimensions matched - the expectation is derived
from the booleans on the view, so this holds for 240, for 540, and for any
parameter a future draft proposes.
"""
def _assert_grading_is_self_consistent(key: AnswerKeyView) {
    assert key.unlocked, "consistency can only be graded on an unlocked key";

    prose_names: list[str] = [
        "the parameter", "the eligibility mechanism",
        "the drafting instrument", "the temporal scope"
    ];
    line_labels: list[str] = [
        "parameter", "eligibility mechanism", "codification", "temporal scope"
    ];
    flags: list[bool] = [
        key.parameter_match, key.eligibility_mechanism_match,
        key.codification_match, key.temporal_scope_match
    ];

    agreed: list[str] = [];
    differed: list[str] = [];
    agreed_labels: list[str] = [];
    differed_labels: list[str] = [];
    for i in range(4) {
        if flags[i] {
            agreed.append(prose_names[i]);
            agreed_labels.append(line_labels[i]);
        } else {
            differed.append(prose_names[i]);
            differed_labels.append(line_labels[i]);
        }
    }

    # 1. The two rendered columns are exactly the two boolean partitions.
    assert len(key.matched) == len(agreed),
        f"{len(agreed)} booleans are True but {len(key.matched)} matched lines rendered";
    assert len(key.missed) == len(differed),
        f"{len(differed)} booleans are False but {len(key.missed)} missed lines rendered";
    assert [line.split(":")[0] for line in key.matched] == agreed_labels,
        f"matched lines name the wrong dimensions: {key.matched}";
    assert [line.split(":")[0] for line in key.missed] == differed_labels,
        f"missed lines name the wrong dimensions: {key.missed}";

    # 2. scope_match is the conjunction of the last three, never the headline.
    assert key.scope_match == (key.eligibility_mechanism_match
        and key.codification_match and key.temporal_scope_match);

    # 3. The headline counts what actually matched.
    headline = "PARTIAL MATCH";
    if len(differed) == 0 {
        headline = "MATCH";
    } elif len(agreed) == 0 {
        headline = "MISS";
    }
    assert key.comparison.startswith(f"{headline} on {len(agreed)} of 4 graded dimensions."),
        f"headline disagrees with the booleans: {key.comparison[:80]!r}";

    # 4. Every dimension is accounted for in both surfaces, on the right side.
    lowered_comparison = key.comparison.lower();
    lowered_caveat = key.caveat.lower();
    for name in prose_names {
        assert name in lowered_comparison, f"{name!r} is missing from the comparison";
        assert name in lowered_caveat, f"{name!r} is missing from the caveat";
    }
    # 5. The load-bearing negative: a dimension that did NOT match may never be
    #    described as agreeing, on either surface.
    for name in differed {
        for claim in [f"{name} agrees", f"{name} agree ", f"{name} matched"] {
            assert claim not in lowered_comparison,
                f"the comparison claims {name!r} agreed while its boolean is False";
            assert claim not in lowered_caveat,
                f"the caveat claims {name!r} agreed while its boolean is False";
        }
    }
    # 6. And when something did match and something did not, both derived
    #    clauses appear verbatim - so the prose is assembled, not pasted.
    if len(agreed) > 0 and len(differed) > 0 {
        agreed_verb = "agrees" if len(agreed) == 1 else "agree";
        differed_verb = "does" if len(differed) == 1 else "do";
        agreed_clause = f"{_join_names(agreed)} {agreed_verb}";
        differed_clause = f"{_join_names(differed)} {differed_verb} not";
        assert agreed_clause in lowered_comparison,
            f"expected {agreed_clause!r} in the comparison: {key.comparison}";
        assert differed_clause in lowered_comparison,
            f"expected {differed_clause!r} in the comparison: {key.comparison}";
        assert agreed_clause in lowered_caveat,
            f"expected {agreed_clause!r} in the caveat";
        assert differed_clause in lowered_caveat,
            f"expected {differed_clause!r} in the caveat";
    }

    # 7. The exact sentence this correction removed must never come back.
    banned = "the number and the eligibility mechanism agree";
    assert banned not in lowered_comparison, "the fixed agreement claim is back in the comparison";
    assert banned not in lowered_caveat, "the fixed agreement claim is back in the caveat";
}


glob EXPECTED_MINIMAL_FACTS: list[str] = [
    "category=c09",
    "renewal_category=c09",
    "ead_expires_on=2021-09-01",
    "renewal_filed_on=2021-07-15",
    "as_of=2022-03-15",
    "renewal_pending=true",
    "continuing_eligibility=yes"
];

glob EXPECTED_REMOVED_FACT_IDS: list[str] = [
    "label", "renewal_denied", "control_kind", "notes"
];

# What the narrow repair must do to every control, in seed order.
glob EXPECTED_NARROW_MATRIX: list[tuple] = [
    ("C-001", Verdict.DENIED, Verdict.ELIGIBLE),
    ("C-002", Verdict.ELIGIBLE, Verdict.ELIGIBLE),
    ("C-003", Verdict.DENIED, Verdict.DENIED),
    ("C-004", Verdict.DENIED, Verdict.DENIED),
    ("C-005", Verdict.DENIED, Verdict.DENIED),
    ("C-006", Verdict.NEEDS_REVIEW, Verdict.NEEDS_REVIEW),
    ("C-007", Verdict.ELIGIBLE, Verdict.ELIGIBLE)
];


test "the minimiser reduces the counterexample to a 1-minimal fact set" {
    finding = minimise_finding("C-001");
    assert finding.found;
    assert finding.violated_invariant == "I1";
    assert len(finding.original_facts) == 11;
    assert finding.minimal_facts == EXPECTED_MINIMAL_FACTS,
        f"minimal set drifted: {finding.minimal_facts}";
    assert len(finding.removed_facts) == 4;
    dropped_ids = [entry.split("=")[0] for entry in finding.removed_facts];
    assert dropped_ids == EXPECTED_REMOVED_FACT_IDS, f"removed set drifted: {dropped_ids}";

    # 1-minimality is the claim, so it gets asserted directly rather than
    # inferred from the greedy pass: every surviving fact was deleted once
    # more against the final set and the violation died each time.
    assert finding.one_minimal;
    assert len(finding.minimality_checks) == len(EXPECTED_MINIMAL_FACTS);
    for line in finding.minimality_checks {
        assert line.endswith("violation gone"),
            f"a fact in the minimal set is not load-bearing: {line}";
    }

    # 1 baseline + 11 greedy deletions + 7 minimality re-checks.
    assert finding.evaluations == 19, f"expected 19 evaluations, got {finding.evaluations}";
}


test "the minimiser leaves no trace on the graph it minimised" {
    before = engine_status();
    _ = minimise_finding("C-001");
    _ = minimise_finding("C-001");
    after = engine_status();
    # Nineteen evaluations per call, all against detached probe applicants.
    # If any of them had been connected to root, case_count would have moved.
    assert after.case_count == before.case_count == 7;
    assert after.clause_count == before.clause_count == 5;
    assert len(list_cases()) == 7;
}


test "the minimiser returns the identical finding on a second run" {
    first = minimise_finding("C-001");
    second = minimise_finding("C-001");
    assert first.finding_id == second.finding_id;
    assert first.minimal_facts == second.minimal_facts;
    assert first.removed_facts == second.removed_facts;
    assert first.removal_order == second.removal_order;
    assert first.minimality_checks == second.minimality_checks;
    assert first.evaluations == second.evaluations;
    assert first.summary == second.summary;
}


test "the minimiser refuses to invent a finding where there is no violation" {
    # C-002 is inside the window and C-007 has not expired. Neither shows the
    # continuity violation, and a minimiser that returned something anyway
    # would be the most damaging bug this engine could have.
    for case_id in ["C-002", "C-007", "C-003", "C-nonexistent"] {
        view = minimise_finding(case_id);
        assert not view.found, f"{case_id} is not a counterexample but produced a finding";
        assert view.minimal_facts == [];
    }
}


test "nothing is staged until a repair is drafted, and drafting needs a finding" {
    # The order is a property of the engine, not of the click path.
    assert list_patch_candidates() == [],
        "candidates existed before anything was drafted";
    refused = stage_repair();
    assert not refused.staged, "staging succeeded with no minimised finding behind it";
    assert "minimise_finding" in refused.note;
    assert list_patch_candidates() == [];

    # And a regression against an unstaged id refuses rather than inventing one.
    orphan = run_regression("NARROW_ELIGIBLE_540");
    assert not orphan.accepted;
    assert "No staged patch" in orphan.rejected_because;
    assert orphan.rows == [];
}


test "the staged candidate IS the model's draft, byte for byte" {
    _pin_live_draft_mode();
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});

    _ = minimise_finding("C-001");
    run = stage_repair();
    assert run.staged;
    assert run.origin == "MODEL_DRAFT",
        f"drafting fell back instead of shipping the model's draft: {run.draft_note}";
    assert run.finding_id == "F-C-001";

    # Identity, not agreement. The regression reads this node.
    staged = [p for p in list_patch_candidates() if p.patch_id == run.narrow_patch_id][0];
    assert staged.origin == "MODEL_DRAFT";
    assert staged.proposed_param_days == run.draft.proposed_param_days == 540;
    assert staged.proposed_text == run.draft.proposed_text;
    assert staged.rationale == run.draft.rationale;
    assert staged.kind == run.draft.kind == "NARROW_PARAM";
    assert staged.target_clause_id == run.draft.target_clause_id == "C5";
    assert staged.status == PatchStatus.STAGED, "a draft must not arrive active";
    assert staged.finding_id == "F-C-001";

    # The broad candidate is derived from the same draft, by Jac, not drafted.
    broad = [p for p in list_patch_candidates() if p.patch_id == run.broad_patch_id][0];
    assert broad.origin == "DERIVED_BROAD";
    assert broad.derived_from_patch_id == run.narrow_patch_id;
    assert broad.proposed_param_days == staged.proposed_param_days;
    assert broad.target_clause_id == staged.target_clause_id;
    assert broad.bypasses_predecessors and not staged.bypasses_predecessors;

    # Contract ids at the shipped parameter.
    assert run.narrow_patch_id == "NARROW_ELIGIBLE_540";
    assert run.broad_patch_id == "BROAD_UNCONDITIONAL_540";
    assert staged.target_citation == "8 CFR 274a.13(d)(3)";

    # Idempotent: a second call re-drafts nothing and changes nothing.
    again = stage_repair();
    assert again.narrow_patch_id == run.narrow_patch_id;
    assert again.draft.proposed_text == run.draft.proposed_text;
    assert len(list_patch_candidates()) == 2;

    # And draft_repair reports the same run rather than drafting a second time.
    shown = draft_repair();
    assert shown.agrees_with_staged;
    assert shown.staged_patch_id == run.narrow_patch_id;
    assert shown.draft.proposed_text == run.draft.proposed_text;
    assert shown.draft_status == "MODEL";
}


test "the accepted draft is recorded independently of the patch it became" {
    _pin_live_draft_mode();
    # agrees_with_staged used to rebuild the draft FROM the staged candidate
    # and compare the two, which agrees by construction and cannot fail. The
    # left side now comes from an append-only StagingReceipt written when the
    # draft arrived, so moving the patch underneath it makes the claim drop.
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});
    _ = minimise_finding("C-001");
    run = stage_repair();

    assert run.staged;
    assert run.receipt_id == "S-F-C-001", f"no staging receipt was written: {run.receipt_id!r}";
    assert run.origin == "MODEL_DRAFT";
    assert run.draft_status == "MODEL";
    assert run.validation_errors == [], f"a clean draft recorded errors: {run.validation_errors}";
    assert run.draft.proposed_param_days == 540;

    shown = draft_repair();
    assert shown.agrees_with_staged;
    assert shown.staged_patch_id == "NARROW_ELIGIBLE_540";

    # The independence proof. Move the staged candidate's rationale - a field
    # the old comparison never looked at - and the receipt does not follow it.
    patch = [p for p in staged_patches() if p.patch_id == "NARROW_ELIGIBLE_540"][0];
    keep = patch.rationale;
    patch.rationale = "Rewritten after staging.";
    assert not draft_repair().agrees_with_staged,
        "agrees_with_staged survived the staged patch changing under it - the two sides "
        + "are still being read from the same place";
    patch.rationale = keep;
    assert draft_repair().agrees_with_staged, "restoring the rationale did not restore identity";

    # And the recorded draft is byte-identical to what shipped, on all five fields.
    recorded = draft_repair().draft;
    assert recorded.target_clause_id == patch.target_clause_id;
    assert recorded.kind == patch.kind;
    assert recorded.proposed_param_days == patch.proposed_param_days;
    assert recorded.proposed_text == patch.proposed_text;
    assert recorded.rationale == patch.rationale;
}


test "a refused draft is kept verbatim and never presented as what shipped" {
    _pin_live_draft_mode();
    # The model asks to waive the earlier conditions on the wrong rung. The
    # cached candidate ships - and the refused draft survives on the receipt
    # instead of being quietly replaced by the one that was allowed.
    llm = MockLLM(model_name="mockllm", config={"outputs": _mock_draft(
        540, "C1", "Waive everything for up to 540 days.", "BROAD_UNCONDITIONAL"
    )});
    _ = minimise_finding("C-001");
    run = stage_repair();

    assert run.staged;
    assert run.origin == "FALLBACK_CACHED";
    assert run.draft_status == "FALLBACK_CACHED";
    assert run.receipt_id == "S-F-C-001";

    # The evidence is what the model asked for, not what Jac allowed.
    assert run.draft.target_clause_id == "C1", f"the refused draft was lost: {run.draft}";
    assert run.draft.kind == "BROAD_UNCONDITIONAL";
    assert run.draft.proposed_text == "Waive everything for up to 540 days.";
    assert len(run.validation_errors) >= 2;
    assert run.draft_note != "", "a fallback with no explanation is not evidence";

    # What actually shipped is the cached narrow candidate, and the two do not
    # agree - which is the honest answer, not a defect.
    staged = [p for p in list_patch_candidates() if p.patch_id == run.narrow_patch_id][0];
    assert staged.target_clause_id == "C5";
    assert staged.kind == "NARROW_PARAM";
    assert not staged.bypasses_predecessors;
    assert not draft_repair().agrees_with_staged,
        "a refused draft was reported as identical to the candidate that replaced it";
}


test "a drafting exception is recorded as a fallback, never as a model draft" {
    _pin_live_draft_mode();
    # An empty MockLLM queue is how a stalled byLLM call looks from here: the
    # typed draft raises before it returns. The cycle continues on the cached
    # candidate and the receipt says why, in the model's absence.
    llm = MockLLM(model_name="mockllm", config={"outputs": []});
    _ = minimise_finding("C-001");
    run = stage_repair();

    assert run.staged, "a stalled draft must not stall the cycle";
    assert run.origin == "FALLBACK_CACHED";
    assert run.draft_status == "FALLBACK_CACHED";
    assert run.receipt_id == "S-F-C-001";
    assert "did not settle" in run.draft_note,
        f"the exception was not recorded as the reason: {run.draft_note!r}";

    # No model produced anything, so the recorded draft is the cached one - and
    # it is the one that shipped, which agrees_with_staged reports honestly
    # while draft_status keeps saying nobody drafted it.
    assert run.draft.target_clause_id == "C5";
    assert run.draft.proposed_param_days == 540;
    assert run.validation_errors == [];
    shown = draft_repair();
    assert shown.agrees_with_staged;
    assert shown.draft_status == "FALLBACK_CACHED",
        "a stalled model must never read as a model success";

    staged = [p for p in list_patch_candidates() if p.patch_id == run.narrow_patch_id][0];
    assert staged.origin == "FALLBACK_CACHED";
}


test "repeating stage_repair returns the original evidence verbatim" {
    _pin_live_draft_mode();
    # Idempotence is not just "does not stage twice". The second call must hand
    # back the run that happened - including a draft that was refused - rather
    # than a tidier reconstruction from whatever survived onto the graph.
    llm = MockLLM(model_name="mockllm", config={"outputs": _mock_draft(
        540, "C1", "Waive everything for up to 540 days.", "BROAD_UNCONDITIONAL"
    )});
    _ = minimise_finding("C-001");
    first = stage_repair();
    assert first.staged;
    assert first.origin == "FALLBACK_CACHED";

    # A different model is installed before the repeat. If anything re-drafted,
    # the evidence below would move.
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});
    second = stage_repair();

    assert second.staged;
    assert second.receipt_id == first.receipt_id;
    assert second.origin == first.origin;
    assert second.draft_status == first.draft_status;
    assert second.draft_note == first.draft_note;
    assert second.validation_errors == first.validation_errors;
    assert second.finding_id == first.finding_id;
    assert second.narrow_patch_id == first.narrow_patch_id;
    assert second.broad_patch_id == first.broad_patch_id;
    assert second.draft.target_clause_id == first.draft.target_clause_id == "C1";
    assert second.draft.kind == first.draft.kind == "BROAD_UNCONDITIONAL";
    assert second.draft.proposed_param_days == first.draft.proposed_param_days;
    assert second.draft.proposed_text == first.draft.proposed_text;
    assert second.draft.rationale == first.draft.rationale;
    assert "verbatim" in second.note, f"the repeat call did not say where it read from: {second.note}";

    # One receipt, two candidates, nothing re-drafted.
    assert len(list_patch_candidates()) == 2;
}


test "a draft the validator refuses never becomes the staged proposal" {
    _pin_live_draft_mode();
    # The model asks to waive the earlier conditions and to amend the wrong
    # rung. Both are refusals: a model may not author the patch that switches
    # safeguards off, and it may only touch the rung the evidence names.
    llm = MockLLM(model_name="mockllm", config={"outputs": _mock_draft(
        540, "C1", "Waive everything for up to 540 days.", "BROAD_UNCONDITIONAL"
    )});

    _ = minimise_finding("C-001");
    run = stage_repair();

    assert run.staged, "the cycle must continue on the cached candidate, not stall";
    assert run.origin == "FALLBACK_CACHED",
        "a refused draft was staged as if the model had authored it";
    assert run.draft_status == "FALLBACK_CACHED";
    assert len(run.validation_errors) >= 2, f"errors: {run.validation_errors}";
    joined = " ".join(run.validation_errors);
    assert "C1" in joined and "C5" in joined, f"the wrong-rung refusal is missing: {joined}";
    assert "BROAD_UNCONDITIONAL" in joined, f"the kind refusal is missing: {joined}";

    # The refused values are nowhere on the graph.
    staged = [p for p in list_patch_candidates() if p.patch_id == run.narrow_patch_id][0];
    assert staged.target_clause_id == "C5";
    assert not staged.bypasses_predecessors;
    assert staged.origin == "FALLBACK_CACHED";
}


test "the broad repair is rejected, and it names the control that escaped" {
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});
    _ = minimise_finding("C-001");
    assert stage_repair().staged;

    # A staged patch opens nothing.
    staged_lock = reveal_answer_key("BROAD_UNCONDITIONAL_540");
    assert not staged_lock.unlocked, "a STAGED patch must not unlock the answer key";
    assert "STAGED" in staged_lock.lock_reason;
    assert staged_lock.citation == "";
    assert not freeze_proposal("BROAD_UNCONDITIONAL_540").frozen,
        "a patch that has not passed the regression must not be freezable";

    broad = run_regression("BROAD_UNCONDITIONAL_540");
    assert not broad.accepted;
    assert broad.status == PatchStatus.REJECTED;
    assert broad.target_flipped, "the broad patch does fix C-001 - that is why it is tempting";
    assert broad.first_escaped_control == "C-003",
        "expected C-003 to be the first invalid control that escapes, got "
        + f"{broad.first_escaped_control!r}";
    assert "C-003" in broad.rejected_because;
    assert broad.failure_count == 4;
    escaped = [row.case_id for row in broad.rows if not row.ok];
    assert escaped == ["C-003", "C-004", "C-005", "C-006"], f"escapes drifted: {escaped}";

    # The waived rungs are still walked and still visible, so a broad repair
    # has to show the safeguards it switched off rather than skip them.
    c003 = [row for row in broad.rows if row.case_id == "C-003"][0];
    assert c003.baseline_trace == ["C1"];
    assert c003.patched_trace == ["C1", "C2", "C3", "C4", "C5"];

    # And a rejected patch stays sealed.
    assert not freeze_proposal("BROAD_UNCONDITIONAL_540").frozen;
    rejected_lock = reveal_answer_key("BROAD_UNCONDITIONAL_540");
    assert not rejected_lock.unlocked;
    assert rejected_lock.citation == "" and rejected_lock.summary == "";
    assert "REJECTED" in rejected_lock.lock_reason;
}


test "the narrow repair is accepted and every one of the seven controls holds" {
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});
    _ = minimise_finding("C-001");
    assert stage_repair().staged;

    narrow = run_regression("NARROW_ELIGIBLE_540");
    assert narrow.accepted;
    assert narrow.status == PatchStatus.ACCEPTED;
    assert narrow.failure_count == 0;
    assert narrow.first_escaped_control == "";
    assert len(narrow.rows) == 7;
    for i in range(len(EXPECTED_NARROW_MATRIX)) {
        row = narrow.rows[i];
        want = EXPECTED_NARROW_MATRIX[i];
        assert row.case_id == want[0];
        assert row.baseline_verdict == want[1],
            f"{row.case_id}: baseline expected {want[1]}, got {row.baseline_verdict}";
        assert row.patched_verdict == want[2],
            f"{row.case_id}: patched expected {want[2]}, got {row.patched_verdict}";
        assert row.ok;
    }
    changed = [row.case_id for row in narrow.rows if row.changed];
    assert changed == ["C-001"], f"the narrow repair moved more than C-001: {changed}";

    # The flip is a movement, not a destination: DENIED before, ELIGIBLE after.
    target = [row for row in narrow.rows if row.case_id == "C-001"][0];
    assert target.expectation == "TARGET_MUST_FLIP";
    assert target.baseline_verdict == Verdict.DENIED;
    assert target.patched_verdict == Verdict.ELIGIBLE;
    assert narrow.target_flipped;

    # The law itself never moved. This is the assertion the whole overlay
    # mechanism exists to make true.
    assert narrow.authoritative_param_days == 180;
    ladder = get_clause_ladder();
    assert ladder[4].param_days == 180,
        "a regression run wrote 540 onto the authoritative clause - the one thing "
        + "that must never happen";
    assert [view.citation for view in ladder] == [row[1] for row in EXPECTED_CITATIONS],
        "the source clause graph changed under a regression run";
}


test "the accepted proposal freezes, and only then does the answer key open" {
    _pin_live_draft_mode();
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});

    unknown = reveal_answer_key("NO_SUCH_PATCH");
    assert not unknown.unlocked;
    assert unknown.citation == "" and unknown.summary == "";

    _ = minimise_finding("C-001");
    assert stage_repair().staged;
    narrow = run_regression("NARROW_ELIGIBLE_540");
    assert narrow.accepted;

    # Accepted but unhashed is still locked.
    unhashed_lock = reveal_answer_key("NARROW_ELIGIBLE_540");
    assert not unhashed_lock.unlocked,
        "an accepted-but-unfrozen proposal must not open the answer key";
    assert "never frozen" in unhashed_lock.lock_reason;
    assert unhashed_lock.citation == "";

    sealed = freeze_proposal("NARROW_ELIGIBLE_540");
    assert sealed.frozen;
    assert len(sealed.sha256) == 64;
    assert sealed.finding_id == "F-C-001";
    for marker in ["finding_id:", "minimal_facts:", "target_clause_id:", "patch_kind:",
                   "proposed_text:", "proposed_param_days:"] {
        assert marker in sealed.canonical_payload,
            f"the canonical payload is missing {marker!r}";
    }
    # Re-freezing must reproduce the digest exactly.
    again = freeze_proposal("NARROW_ELIGIBLE_540");
    assert again.sha256 == sealed.sha256, "the proposal hash is not stable across runs";
    assert again.canonical_payload == sealed.canonical_payload;
    assert get_frozen_proposal("NARROW_ELIGIBLE_540").sha256 == sealed.sha256;

    key = reveal_answer_key("NARROW_ELIGIBLE_540");
    assert key.unlocked;
    assert key.lock_reason == "";
    assert key.citation == "87 FR 26614";
    assert key.published_on == "2022-05-04";
    assert key.amended_param_days == 540;
    assert key.proposed_param_days == 540;
    assert "540" in key.summary;
    assert key.proposal_sha256 == sealed.sha256;
    assert key.proposal_origin == "MODEL_DRAFT";

    # The claim discipline is a test, not a convention.
    assert key.claim_label == "one historical retrodiction";
    for banned in ["hit rate", "accuracy rate", "% correct", "success rate"] {
        assert banned not in key.claim_label.lower();
    }
    assert "denominator" in key.caveat.lower();
    assert "not a hit rate" in key.caveat.lower();
}


test "the answer key grades the temporary (d)(5) mismatch instead of claiming a hit" {
    # 87 FR 26614 did NOT raise the 180 in (d)(1) or (d)(3). It added a new
    # temporary (d)(5) that overrode them, kept (d)(1) standing, gated the
    # increase behind a filing window, and resumed authorization for people
    # whose extension had already lapsed. Trapdoor proposed a permanent
    # in-place rewrite of (d)(3). Two of those four line up, and an earlier
    # version of this engine reported all of it as a scope match.
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});
    _ = minimise_finding("C-001");
    assert stage_repair().staged;
    assert run_regression("NARROW_ELIGIBLE_540").accepted;
    assert freeze_proposal("NARROW_ELIGIBLE_540").frozen;

    key = reveal_answer_key("NARROW_ELIGIBLE_540");
    assert key.unlocked;

    # What agrees.
    assert key.parameter_match, "540 vs 540 is a genuine match and must stay one";
    assert key.eligibility_mechanism_match,
        "the proposal left (d)(1) in force and so did the rule";

    # What does not, and must not be rounded up.
    assert not key.codification_match,
        "DHS added a temporary (d)(5); the proposal rewrites (d)(3) in place";
    assert not key.temporal_scope_match,
        "DHS's increase was temporary, filing-window-gated and revived lapsed grants";
    assert not key.scope_match,
        "scope_match must be the conjunction, not the eligibility mechanism alone";

    assert key.amended_paragraph == "8 CFR 274a.13(d)(5)";
    assert key.proposed_paragraph == "8 CFR 274a.13(d)(3)";
    assert key.amendment_resumes_lapsed;
    # The 18-month window closed on 26 October 2023, not 2022. Read off the GPO
    # print of 87 FR 26614; the engine encoded 2022 until this assertion moved.
    assert "2023-10-26" in key.amendment_filing_window,
        f"the filing window must end 2023-10-26: {key.amendment_filing_window!r}";
    assert "2022-10-26" not in key.amendment_filing_window;
    assert "2023" in key.summary,
        "the summary must carry the 2023 end of the filing window";
    assert "(d)(5)" in key.summary and "(d)(5)" in key.amendment_mechanism;
    assert "resumed" in key.summary.lower();

    # Both columns are populated and the headline is honest.
    assert len(key.matched) == 2, f"matched drifted: {key.matched}";
    assert len(key.missed) == 2, f"missed drifted: {key.missed}";
    assert "PARTIAL MATCH" in key.comparison;
    assert "2 of 4" in key.comparison;

    # And the blinding is described as source-blind, never training-cutoff-blind.
    assert key.blinding_mode == "SOURCE_BLIND";
    assert "source-blind" in key.caveat.lower();
    assert "training" in key.caveat.lower(),
        "the caveat must say the model's training data is not controlled";

    # And every sentence of prose is assembled from those booleans, not pasted.
    _assert_grading_is_self_consistent(key);
    assert "2 of 4" in key.comparison;
    assert "the parameter and the eligibility mechanism agree" in key.comparison.lower();
}


test "a 240-day proposal is graded one of four, and the prose says so" {
    _pin_live_draft_mode();
    # The live local model drafts 240, not 540. Under the old fixed prose the
    # comparison and the caveat both announced that the parameter agreed while
    # parameter_match was False three lines above them. This is that regression.
    llm = MockLLM(model_name="mockllm", config={"outputs": _live_240_draft()});
    _ = minimise_finding("C-001");
    run = stage_repair();
    assert run.staged;
    assert run.origin == "MODEL_DRAFT", f"the 240 draft was refused: {run.draft_note}";
    assert run.narrow_patch_id == "NARROW_ELIGIBLE_240";
    assert run.broad_patch_id == "BROAD_UNCONDITIONAL_240";

    # 240 still clears C-001's 195-day gap, so the cycle is a real one.
    narrow = run_regression("NARROW_ELIGIBLE_240");
    assert narrow.accepted;
    assert narrow.target_flipped;
    assert narrow.authoritative_param_days == 180;
    assert freeze_proposal("NARROW_ELIGIBLE_240").frozen;

    key = reveal_answer_key("NARROW_ELIGIBLE_240");
    assert key.unlocked;
    assert key.proposed_param_days == 240;
    assert key.amended_param_days == 540;

    # One of four: the eligibility mechanism, and nothing else.
    assert not key.parameter_match, "240 is not 540 and must not grade as a match";
    assert key.eligibility_mechanism_match;
    assert not key.codification_match;
    assert not key.temporal_scope_match;
    assert not key.scope_match;
    assert len(key.matched) == 1, f"matched drifted: {key.matched}";
    assert len(key.missed) == 3, f"missed drifted: {key.missed}";
    assert key.matched[0].startswith("eligibility mechanism:");

    assert key.comparison.startswith("PARTIAL MATCH on 1 of 4 graded dimensions.");
    assert "240" in key.comparison and "540" in key.comparison;
    assert "the eligibility mechanism agrees." in key.comparison.lower();

    # The caveat must not claim the number agreed, on any run.
    assert "does not match the published one" in key.caveat.lower();
    assert "the match is partial" in key.caveat.lower();

    _assert_grading_is_self_consistent(key);
}


test "the cached 540 fallback is graded two of four, with the same derived prose" {
    _pin_live_draft_mode();
    # The model asks for something the validator refuses, so the hand-written
    # 540 candidate ships instead. The grade must follow the candidate that was
    # actually staged - and it is a different grade from the 240 run above,
    # from the same code path and the same sentences.
    llm = MockLLM(model_name="mockllm", config={"outputs": _mock_draft(
        900, "C1", "Waive everything for up to 900 days.", "BROAD_UNCONDITIONAL"
    )});
    _ = minimise_finding("C-001");
    run = stage_repair();
    assert run.staged;
    assert run.origin == "FALLBACK_CACHED", "the refused draft was staged as the model's";
    assert run.narrow_patch_id == "NARROW_ELIGIBLE_540";

    assert run_regression("NARROW_ELIGIBLE_540").accepted;
    assert freeze_proposal("NARROW_ELIGIBLE_540").frozen;

    key = reveal_answer_key("NARROW_ELIGIBLE_540");
    assert key.unlocked;
    assert key.proposal_origin == "FALLBACK_CACHED",
        "a cached fallback must never be presented as a model-drafted retrodiction";
    assert key.proposed_param_days == 540;

    # Two of four: the parameter and the eligibility mechanism.
    assert key.parameter_match;
    assert key.eligibility_mechanism_match;
    assert not key.codification_match;
    assert not key.temporal_scope_match;
    assert not key.scope_match;
    assert len(key.matched) == 2, f"matched drifted: {key.matched}";
    assert len(key.missed) == 2, f"missed drifted: {key.missed}";

    assert key.comparison.startswith("PARTIAL MATCH on 2 of 4 graded dimensions.");
    assert "the parameter and the eligibility mechanism agree." in key.comparison.lower();
    assert "does match the published one" in key.caveat.lower();

    _assert_grading_is_self_consistent(key);
}


test "the freeze is append-only and tampering shuts the answer key" {
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});
    _ = minimise_finding("C-001");
    assert stage_repair().staged;
    assert run_regression("NARROW_ELIGIBLE_540").accepted;

    sealed = freeze_proposal("NARROW_ELIGIBLE_540");
    assert sealed.frozen;
    original = sealed.sha256;

    # Re-freezing identical data returns the existing receipt, unchanged.
    again = freeze_proposal("NARROW_ELIGIBLE_540");
    assert again.frozen;
    assert again.sha256 == original;
    assert again.canonical_payload == sealed.canonical_payload;

    # Now move the sealed data underneath the seal. The payload covers the
    # patch's proposed parameter, so this is exactly the edit the freeze
    # exists to catch.
    patch = [p for p in staged_patches() if p.patch_id == "NARROW_ELIGIBLE_540"][0];
    patch.proposed_param_days = 900;

    refused = freeze_proposal("NARROW_ELIGIBLE_540");
    assert not refused.frozen, "a changed proposal was re-sealed instead of refused";
    assert "REFUSED" in refused.note;
    assert original in refused.note, "the refusal must name the digest it is protecting";

    # The stored receipt was not overwritten.
    stored = get_frozen_proposal("NARROW_ELIGIBLE_540");
    assert stored.sha256 == original, "the append-only seal was rewritten";
    assert stored.canonical_payload == sealed.canonical_payload;

    # And reveal recomputes rather than trusting the receipt it holds.
    key = reveal_answer_key("NARROW_ELIGIBLE_540");
    assert not key.unlocked, "the answer key opened over a proposal that had moved";
    assert "INTEGRITY FAILURE" in key.lock_reason;
    assert key.citation == "" and key.summary == "" and key.comparison == "";

    # Put it back and the key opens again - the check is on the data, not a flag.
    patch.proposed_param_days = 540;
    assert reveal_answer_key("NARROW_ELIGIBLE_540").unlocked;
}


"""Both gates must refuse, and the stored seal must survive untouched.

`expect_integrity` distinguishes the two refusal shapes. Most tampering is
caught by the recomputed digest, so the freeze says REFUSED and reveal says
INTEGRITY FAILURE. Moving `PatchCandidate.status` is caught earlier, by the
lifecycle gate in front of both - still a refusal, but a different one, and
pretending otherwise would be testing the message rather than the property.
"""
def _assert_tamper_is_caught(
    patch_id: str, original: str, payload: str, what: str, expect_integrity: bool
) {
    refused = freeze_proposal(patch_id);
    assert not refused.frozen, f"re-freeze accepted a changed {what}";
    key = reveal_answer_key(patch_id);
    assert not key.unlocked, f"the answer key opened over a changed {what}";
    assert key.citation == "" and key.summary == "" and key.comparison == "",
        f"a refusal leaked answer-key content after {what} was changed";
    assert key.lock_reason != "";

    if expect_integrity {
        assert "REFUSED" in refused.note, f"{what}: {refused.note}";
        assert original in refused.note,
            f"{what}: the refusal must name the digest it is protecting";
        assert "INTEGRITY FAILURE" in key.lock_reason, f"{what}: {key.lock_reason}";
    }

    stored = get_frozen_proposal(patch_id);
    assert stored.sha256 == original, f"the append-only seal was rewritten after {what}";
    assert stored.canonical_payload == payload,
        f"the sealed payload was rewritten after {what}";
}


test "the seal covers every grading and provenance field, not a chosen subset" {
    # v2 sealed nineteen hand-picked fields. Clause.test_key was not one of
    # them, and reveal reads it live to decide the answer key's same_subject
    # grade - so the reported comparison could be changed after the freeze
    # without moving the digest. Patch rationale and the patch-to-finding
    # association were claims the screen made and the seal did not cover.
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});
    _ = minimise_finding("C-001");
    assert stage_repair().staged;
    assert run_regression("NARROW_ELIGIBLE_540").accepted;

    sealed = freeze_proposal("NARROW_ELIGIBLE_540");
    assert sealed.frozen;
    original = sealed.sha256;
    payload = sealed.canonical_payload;

    # The bytes carry every record, and say which version they are.
    assert payload.startswith("trapdoor/proposal/v3\n"),
        f"the payload version was not bumped: {payload[:40]!r}";
    for marker in ["finding_summary:", "original_facts:", "removed_facts:",
                   "removal_order:", "minimality_checks:", "target_clause_heading:",
                   "target_clause_precedence:", "target_clause_test_key:",
                   "target_clause_param_days:", "target_clause_fail_verdict:",
                   "target_clause_text:", "patch_status:", "patch_finding_id:",
                   "patch_derived_from_patch_id:", "patch_rejected_because:",
                   "patch_rationale:", "patch_origin:"] {
        assert marker in payload, f"payload v3 is missing {marker!r}";
    }

    patch = [p for p in staged_patches() if p.patch_id == "NARROW_ELIGIBLE_540"][0];
    finding = _stored_finding("C-001")[0];
    clause = [c for c in _ordered_clauses() if c.clause_id == "C5"][0];

    # --- Clause.test_key: the one the review found. It decides same_subject.
    keep_test_key = clause.test_key;
    clause.test_key = "something_else";
    _assert_tamper_is_caught("NARROW_ELIGIBLE_540", original, payload, "Clause.test_key", True);
    clause.test_key = keep_test_key;
    assert reveal_answer_key("NARROW_ELIGIBLE_540").unlocked;

    # --- PatchCandidate.finding_id: which counterexample this answers.
    keep_finding_id = patch.finding_id;
    patch.finding_id = "F-C-999";
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "PatchCandidate.finding_id", True
    );
    patch.finding_id = keep_finding_id;
    assert reveal_answer_key("NARROW_ELIGIBLE_540").unlocked;

    # --- PatchCandidate.rationale: the model's stated reasoning.
    keep_rationale = patch.rationale;
    patch.rationale = "Rewritten after the fact.";
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "PatchCandidate.rationale", True
    );
    patch.rationale = keep_rationale;
    assert reveal_answer_key("NARROW_ELIGIBLE_540").unlocked;

    # --- PatchCandidate.derived_from_patch_id: the sibling-derivation claim.
    keep_derived = patch.derived_from_patch_id;
    patch.derived_from_patch_id = "SOMETHING_ELSE";
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "PatchCandidate.derived_from_patch_id", True
    );
    patch.derived_from_patch_id = keep_derived;
    assert reveal_answer_key("NARROW_ELIGIBLE_540").unlocked;

    # --- PatchCandidate.rejected_because: a planted rejection reason.
    keep_reason = patch.rejected_because;
    patch.rejected_because = "planted";
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "PatchCandidate.rejected_because", True
    );
    patch.rejected_because = keep_reason;
    assert reveal_answer_key("NARROW_ELIGIBLE_540").unlocked;

    # --- The rest of the target clause.
    keep_heading = clause.heading;
    clause.heading = "Retitled after sealing";
    _assert_tamper_is_caught("NARROW_ELIGIBLE_540", original, payload, "Clause.heading", True);
    clause.heading = keep_heading;

    keep_text = clause.text;
    clause.text = "The clause said something else all along.";
    _assert_tamper_is_caught("NARROW_ELIGIBLE_540", original, payload, "Clause.text", True);
    clause.text = keep_text;

    keep_precedence = clause.precedence;
    clause.precedence = 9;
    _assert_tamper_is_caught("NARROW_ELIGIBLE_540", original, payload, "Clause.precedence", True);
    clause.precedence = keep_precedence;

    keep_fail = clause.fail_verdict;
    clause.fail_verdict = Verdict.NEEDS_REVIEW;
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "Clause.fail_verdict", True
    );
    clause.fail_verdict = keep_fail;
    assert reveal_answer_key("NARROW_ELIGIBLE_540").unlocked;

    # --- The minimisation record and its 1-minimality proof.
    keep_summary = finding.summary;
    finding.summary = "A different counterexample entirely.";
    _assert_tamper_is_caught("NARROW_ELIGIBLE_540", original, payload, "Finding.summary", True);
    finding.summary = keep_summary;

    keep_original = finding.original_facts;
    finding.original_facts = ["label=tampered"];
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "Finding.original_facts", True
    );
    finding.original_facts = keep_original;

    keep_removed = finding.removed_facts;
    finding.removed_facts = [];
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "Finding.removed_facts", True
    );
    finding.removed_facts = keep_removed;

    keep_order = finding.removal_order;
    finding.removal_order = ["notes"];
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "Finding.removal_order", True
    );
    finding.removal_order = keep_order;

    keep_checks = finding.minimality_checks;
    finding.minimality_checks = ["renewal_pending: violation gone"];
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "Finding.minimality_checks", True
    );
    finding.minimality_checks = keep_checks;
    assert reveal_answer_key("NARROW_ELIGIBLE_540").unlocked;

    # --- PatchCandidate.status is caught one gate earlier, by the lifecycle
    #     check in front of both entry points. Still a refusal, still no
    #     rewrite of the seal, and the answer key still comes back blank.
    keep_status = patch.status;
    patch.status = PatchStatus.REJECTED;
    _assert_tamper_is_caught(
        "NARROW_ELIGIBLE_540", original, payload, "PatchCandidate.status", False
    );
    patch.status = keep_status;

    # Everything restored, and the key opens on the original seal.
    reopened = reveal_answer_key("NARROW_ELIGIBLE_540");
    assert reopened.unlocked, "restoring every field did not reopen the key";
    assert reopened.proposal_sha256 == original;
    assert get_frozen_proposal("NARROW_ELIGIBLE_540").canonical_payload == payload;
}


test "minimisation and regression grow the audit trail by exactly nothing" {
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});

    # Seed the finding and the candidates first, then measure. Those two steps
    # are allowed to write - a Finding and two PatchCandidates are the record
    # of what was proposed. What must not write is evaluation.
    _ = minimise_finding("C-001");
    assert stage_repair().staged;

    before = audit_counts();
    assert before.outcomes >= 0;

    # 19 probe evaluations.
    _ = minimise_finding("C-001");
    # 7 controls x 2 traversals x 2 patches = 28 more.
    _ = run_regression("BROAD_UNCONDITIONAL_540");
    _ = run_regression("NARROW_ELIGIBLE_540");

    after = audit_counts();
    assert after.outcomes == before.outcomes,
        f"47 dry-run evaluations wrote {after.outcomes - before.outcomes} Outcome nodes";
    assert after.findings == before.findings, "the finding was duplicated rather than reused";
    assert after.patches == before.patches == 2;
    assert after.attempts == before.attempts;

    # The control pack is untouched, and so is the law.
    assert len(list_cases()) == 7;
    assert get_clause_ladder()[4].param_days == 180;

    # An authoritative evaluation still DOES write - the trail is dry, not dead.
    _ = evaluate_case("C-001");
    assert audit_counts().outcomes == before.outcomes + 1,
        "a real adjudication must still be recorded";
}


test "a repair only counts as fixing the target if the target actually moved" {
    # C-002 is ELIGIBLE under the pinned rule. Pointing the regression at it
    # means there is no denial to undo, so no flip may be claimed and nothing
    # may be accepted - even though the patched verdict lands on ELIGIBLE,
    # which is what the old check tested for.
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});
    _ = minimise_finding("C-001");
    assert stage_repair().staged;

    walk = root spawn Regress(patch_id="NARROW_ELIGIBLE_540", target_case_id="C-002");
    result = walk.reports[0];

    row = [r for r in result.rows if r.case_id == "C-002"][0];
    assert row.expectation == "TARGET_MUST_FLIP";
    assert row.baseline_verdict == Verdict.ELIGIBLE;
    assert row.patched_verdict == Verdict.ELIGIBLE;
    assert not row.ok, "landing on ELIGIBLE was accepted as a flip";
    assert not result.target_flipped;
    assert not result.accepted;
    assert result.status == PatchStatus.REJECTED;
    assert "no flip to claim" in row.note;

    # A target that is not in the pack at all is also not a flip.
    absent = root spawn Regress(patch_id="NARROW_ELIGIBLE_540", target_case_id="C-nope");
    missing = absent.reports[0];
    assert not missing.accepted;
    assert not missing.target_flipped;
    assert "not in the control pack" in missing.rejected_because;
}


test "no LLM-visible surface carries the answer key" {
    # The blind boundary as an assertion. Every string the model can reach -
    # its three tools, the pinned source, the clause ladder, the case list -
    # is scanned for anything that would tell it what actually happened.
    leaks = ["87 fr", "26614", "540", "2022-05-04", "2023-10-26", "temporary final rule",
             "temporary increase", "automatic extension period of employment",
             "(d)(5)", "resumed"];

    visible: list[str] = [];
    visible.append(get_source_provenance().body);
    visible = visible + list_seeded_cases();
    for clause_id in ["C1", "C2", "C3", "C4", "C5", "C6"] {
        visible.append(read_clause(clause_id));
    }
    for case_id in ["C-001", "C-002", "C-003", "C-004", "C-005", "C-006", "C-007"] {
        view = evaluate_case_tool(case_id);
        visible.append(view.reason);
        visible = visible + [step.reason for step in view.steps];
        visible = visible + [step.citation for step in view.steps];
    }
    for view in get_clause_ladder() {
        visible = visible + [view.text, view.heading, view.citation];
    }
    for view in list_cases() {
        visible = visible + [view.label, view.notes, view.category];
    }

    for chunk in visible {
        for leak in leaks {
            assert leak not in chunk.lower(),
                f"answer-key leak {leak!r} is reachable from an LLM tool: {chunk[:120]!r}";
        }
    }
}


test "the blind source file never names the amendment" {
    # Belt and braces on the file itself, not just the served text: the only
    # module allowed to contain these strings is engine/answer_key.jac.
    src = get_source_provenance();
    assert src.snapshot_date == "2022-01-01";
    for leak in ["540", "26614", "87 FR", "temporary final rule"] {
        assert leak.lower() not in src.body.lower();
        assert leak.lower() not in src.provenance_note.lower();
    }
}


test "a rejected patch can never be frozen and never unlocks the key" {
    # Independent of the lifecycle test: whatever state the graph is in,
    # asking for the answer key on a patch that has not been accepted AND
    # frozen must come back empty rather than partially filled.
    for patch_id in ["", "BROAD_UNCONDITIONAL_540", "made-up-id"] {
        view = reveal_answer_key(patch_id);
        if not view.unlocked {
            assert view.citation == "";
            assert view.summary == "";
            assert view.comparison == "";
            assert view.caveat == "";
            assert view.amended_param_days == 0;
            assert view.lock_reason != "", "a refusal must say why";
        }
    }
}


test "typed patch drafting returns a typed amendment and still decides nothing" {
    _pin_live_draft_mode();
    llm = MockLLM(model_name="mockllm", config={"outputs": _good_draft()});
    _ = minimise_finding("C-001");

    run = draft_repair();
    # Typed object, not prose to be parsed.
    assert run.draft.target_clause_id == "C5";
    assert run.draft.proposed_param_days == 540;
    assert run.agrees_with_staged;
    assert run.staged_patch_id == "NARROW_ELIGIBLE_540";
    # Insist on the model path. The cached fallback also returns 540 on C5, so
    # accepting either status would let broken byLLM wiring pass forever.
    assert run.draft_status == "MODEL", f"drafting fell back: {run.draft_note}";
    assert run.draft.proposed_text != "";

    # The draft is now load-bearing - it IS the staged candidate - and that is
    # exactly why the limits on it have to hold. It staged the pair and no
    # more, it activated nothing, and it did not touch the law.
    patches = list_patch_candidates();
    assert len(patches) == 2,
        "drafting staged something other than the candidate and its derived sibling";
    for patch in patches {
        assert patch.status == PatchStatus.STAGED,
            f"{patch.patch_id} arrived {patch.status} - a model must not be able to do that";
    }
    assert get_clause_ladder()[4].param_days == 180,
        "drafting wrote to the authoritative clause";
}


# ==========================================================================
# DEMO MODE - the opt-in deterministic path, and the guarantee that opting out
# of it changes nothing.
#
# Two claims are being tested here and they pull in opposite directions:
#
#   1. With TRAPDOOR_DRAFT_MODE unset or "live", nothing about this engine
#      moved. The live tests above already cover that, and the first test
#      below pins it explicitly against an environment that may have the
#      variable set - which is the state the whole suite runs in when someone
#      runs `TRAPDOOR_DRAFT_MODE=cached jac test engine_core.jac`.
#   2. With it set to "cached", no model is called - and the rest of the
#      engine still runs, gate for gate, so the demo demonstrates something.
#
# Claim 2 is the one that is easy to fake, so it is measured rather than
# asserted about: the MockLLM queue is a live list that byLLM pops from, and
# these tests count what is left in it. The live test consumes an output and
# the cached test does not, from the same helper, so neither assertion can be
# vacuous.
# ==========================================================================

test "only the exact cached string selects demo mode, and nothing else does" {
    # The failure this guards is a typo silently switching the model off. Every
    # value that is not exactly "cached" has to resolve to the live path.
    prior = _set_draft_mode("");
    try {
        assert _draft_mode() == "live", "an unset variable must mean the live model path";
        for value in ["live", "LIVE", " live ", "cache", "cached-mode", "1", "true", "off", ""] {
            _ = _set_draft_mode(value);
            assert _draft_mode() == "live",
                f"{value!r} selected demo mode - only the exact string 'cached' may";
        }
        # And the spellings that must work, because a demo runs from a shell.
        for value in ["cached", "CACHED", " cached ", "Cached"] {
            _ = _set_draft_mode(value);
            assert _draft_mode() == "cached", f"{value!r} did not select demo mode";
        }
    } finally {
        _ = _set_draft_mode(prior);
    }
}


test "with no draft mode set the live drafting path is exactly what it was" {
    # The control for the test below, and the proof that the queue counter is
    # not vacuous: the live path consumes a queued output, so a cached run that
    # leaves the queue untouched has genuinely not called anything.
    prior = _set_draft_mode("");
    try {
        queued = _good_draft();
        before = len(queued);
        llm = MockLLM(model_name="mockllm", config={"outputs": queued});

        _ = minimise_finding("C-001");
        run = stage_repair();

        assert run.staged;
        assert run.origin == "MODEL_DRAFT",
            f"an unset draft mode fell back instead of drafting: {run.draft_note}";
        assert run.draft_status == "MODEL";
        assert run.draft_note == "", f"the live path invented a note: {run.draft_note!r}";
        assert run.validation_errors == [];
        assert run.receipt_id == "S-F-C-001";
        assert run.narrow_patch_id == "NARROW_ELIGIBLE_540";
        assert run.broad_patch_id == "BROAD_UNCONDITIONAL_540";
        assert run.draft.proposed_param_days == 540;
        assert len(queued) < before,
            "the live path did not consume a queued model output - the counter these tests "
            + "rely on is not measuring anything";

        shown = draft_repair();
        assert shown.draft_status == "MODEL";
        assert shown.agrees_with_staged;

        staged = [p for p in list_patch_candidates() if p.patch_id == run.narrow_patch_id][0];
        assert staged.origin == "MODEL_DRAFT";
        assert get_clause_ladder()[4].param_days == 180;
    } finally {
        _ = _set_draft_mode(prior);
    }
}


test "cached demo mode stages the 540-day fallback without calling a model" {
    # A 240-day draft is queued on purpose. If anything consumed it the staged
    # parameter would be 240 and the ids would say so, so this test cannot pass
    # by accident on a run that did reach the model.
    prior = _set_draft_mode("cached");
    try {
        queued = _live_240_draft();
        before = len(queued);
        llm = MockLLM(model_name="mockllm", config={"outputs": queued});

        _ = minimise_finding("C-001");
        run = stage_repair();

        # 1. No model output was consumed, from either direction.
        assert len(queued) == before,
            f"cached mode consumed {before - len(queued)} MockLLM output(s)";
        assert run.draft.proposed_param_days == 540,
            f"a queued 240-day draft reached the staging path: {run.draft}";
        assert "240" not in run.draft.proposed_text;
        assert "did not settle" not in run.draft_note,
            "cached mode attempted a model call and caught the failure, rather than not "
            + "calling at all";

        # 2. It is honest about where the candidate came from, on every surface.
        assert run.staged;
        assert run.origin == "FALLBACK_CACHED";
        assert run.draft_status == "FALLBACK_CACHED";
        assert run.receipt_id == "S-F-C-001";
        for phrase in ["cached demo mode", "no model call was made", "TRAPDOOR_DRAFT_MODE=cached"] {
            assert phrase in run.draft_note,
                f"draft_note does not say {phrase!r}: {run.draft_note!r}";
        }
        assert "deterministic demo mode" in run.note.lower(),
            f"the staging note hides the mode: {run.note!r}";
        assert "which is not what shipped" not in run.note,
            "cached mode reused the refused-draft wording, which is false here - nothing "
            + "was drafted and the cached candidate is what shipped";

        # 3. Deterministic validation ran; it was not bypassed.
        assert run.validation_errors == [],
            f"the cached candidate failed validation: {run.validation_errors}";
        checked = validate_draft(
            _stored_finding("C-001")[0], _ordered_clauses(),
            run.draft.target_clause_id, run.draft.kind,
            run.draft.proposed_param_days, run.draft.proposed_text
        );
        assert checked.ok, "the staged cached draft does not actually pass the validator";

        # 4. The staged pair is the contract's, at the cached parameter.
        assert run.narrow_patch_id == "NARROW_ELIGIBLE_540";
        assert run.broad_patch_id == "BROAD_UNCONDITIONAL_540";
        patches = list_patch_candidates();
        assert len(patches) == 2;
        narrow = [p for p in patches if p.patch_id == run.narrow_patch_id][0];
        broad = [p for p in patches if p.patch_id == run.broad_patch_id][0];
        assert narrow.origin == "FALLBACK_CACHED",
            "a cached candidate was labelled as a model draft on the wire";
        assert broad.origin == "DERIVED_BROAD";
        assert broad.derived_from_patch_id == run.narrow_patch_id;
        assert narrow.status == PatchStatus.STAGED and broad.status == PatchStatus.STAGED;
        assert narrow.target_clause_id == "C5";
        assert narrow.kind == "NARROW_PARAM";
        assert not narrow.bypasses_predecessors and broad.bypasses_predecessors;
        assert get_clause_ladder()[4].param_days == 180,
            "cached staging wrote 540 onto the authoritative clause";

        # 5. Drafted and staged remain two records read from two places. Move
        #    the staged patch and the receipt does not follow it.
        shown = draft_repair();
        assert shown.draft_status == "FALLBACK_CACHED";
        assert shown.staged_patch_id == "NARROW_ELIGIBLE_540";
        assert shown.agrees_with_staged,
            "the cached draft and the candidate it became must agree on all five fields";
        keep = narrow.rationale;
        patch = [p for p in staged_patches() if p.patch_id == "NARROW_ELIGIBLE_540"][0];
        patch.rationale = "Rewritten after staging.";
        assert not draft_repair().agrees_with_staged,
            "the recorded draft is still being read off the patch it produced";
        patch.rationale = keep;
        assert draft_repair().agrees_with_staged;

        # 6. Idempotent, and the evidence comes back verbatim.
        again = stage_repair();
        assert again.narrow_patch_id == run.narrow_patch_id;
        assert again.origin == "FALLBACK_CACHED";
        assert again.draft_status == "FALLBACK_CACHED";
        assert again.draft_note == run.draft_note;
        assert again.receipt_id == "S-F-C-001";
        assert len(list_patch_candidates()) == 2;
        assert len(queued) == before, "a repeat cached staging call reached the model";
    } finally {
        _ = _set_draft_mode(prior);
    }
}


test "cached demo mode runs the whole patch cycle on the same gates" {
    # The point of the mode: the model is gone, and nothing else is. Both
    # regressions, the append-only freeze, the digest re-check and the four
    # graded dimensions all behave exactly as the live 540 run does.
    prior = _set_draft_mode("cached");
    try {
        queued = _live_240_draft();
        llm = MockLLM(model_name="mockllm", config={"outputs": queued});

        _ = minimise_finding("C-001");
        run = stage_repair();
        assert run.staged and run.narrow_patch_id == "NARROW_ELIGIBLE_540";

        # The broad strawman is rejected, and it names the control that escaped.
        broad = run_regression("BROAD_UNCONDITIONAL_540");
        assert not broad.accepted;
        assert broad.status == PatchStatus.REJECTED;
        assert broad.failure_count == 4, f"failure count drifted: {broad.failure_count}";
        assert broad.first_escaped_control == "C-003",
            f"expected C-003 first, got {broad.first_escaped_control!r}";
        assert "C-003" in broad.rejected_because;
        escaped = [row.case_id for row in broad.rows if not row.ok];
        assert escaped == ["C-003", "C-004", "C-005", "C-006"], f"escapes drifted: {escaped}";
        assert broad.authoritative_param_days == 180;

        # The narrow one is accepted, and it moves exactly one row.
        narrow = run_regression("NARROW_ELIGIBLE_540");
        assert narrow.accepted;
        assert narrow.status == PatchStatus.ACCEPTED;
        assert narrow.failure_count == 0;
        assert narrow.first_escaped_control == "";
        assert len(narrow.rows) == 7;
        assert narrow.target_flipped;
        changed = [row.case_id for row in narrow.rows if row.changed];
        assert changed == ["C-001"], f"the cached repair moved more than C-001: {changed}";
        for i in range(len(EXPECTED_NARROW_MATRIX)) {
            row = narrow.rows[i];
            want = EXPECTED_NARROW_MATRIX[i];
            assert row.case_id == want[0];
            assert row.baseline_verdict == want[1];
            assert row.patched_verdict == want[2];
            assert row.ok;
        }

        # The law never moved, on either run.
        assert narrow.authoritative_param_days == 180;
        assert get_clause_ladder()[4].param_days == 180,
            "a cached regression wrote 540 onto the authoritative clause";

        # Accepted but unsealed still opens nothing.
        locked = reveal_answer_key("NARROW_ELIGIBLE_540");
        assert not locked.unlocked;
        assert "never frozen" in locked.lock_reason;
        assert locked.citation == "" and locked.summary == "";

        # The freeze is idempotent and still v3.
        sealed = freeze_proposal("NARROW_ELIGIBLE_540");
        assert sealed.frozen;
        assert len(sealed.sha256) == 64;
        assert sealed.canonical_payload.startswith("trapdoor/proposal/v3"),
            f"the payload version moved: {sealed.canonical_payload[:40]!r}";
        for marker in ["patch_rationale:", "target_clause_test_key:", "minimal_facts:"] {
            assert marker in sealed.canonical_payload, f"v3 lost {marker!r}";
        }
        again = freeze_proposal("NARROW_ELIGIBLE_540");
        assert again.frozen;
        assert again.sha256 == sealed.sha256, "the second freeze minted a different digest";
        assert again.canonical_payload == sealed.canonical_payload;
        assert get_frozen_proposal("NARROW_ELIGIBLE_540").sha256 == sealed.sha256;
        assert audit_counts().frozen_proposals == 1,
            "the idempotent freeze appended a second receipt";

        # And only now does the key open - on the cached 540, two of four.
        key = reveal_answer_key("NARROW_ELIGIBLE_540");
        assert key.unlocked;
        assert key.lock_reason == "";
        assert key.proposal_sha256 == sealed.sha256;
        assert key.proposal_origin == "FALLBACK_CACHED",
            "a cached demo run was presented as a model-drafted retrodiction";
        assert key.proposed_param_days == 540;
        assert key.amended_param_days == 540;
        assert key.parameter_match and key.eligibility_mechanism_match;
        assert not key.codification_match and not key.temporal_scope_match;
        assert not key.scope_match;
        assert key.comparison.startswith("PARTIAL MATCH on 2 of 4 graded dimensions."),
            f"the cached grade drifted: {key.comparison[:80]!r}";
        assert len(key.matched) == 2 and len(key.missed) == 2;
        assert "2023-10-26" in key.amendment_filing_window,
            f"the filing window must end 2023-10-26: {key.amendment_filing_window!r}";
        assert "2022-10-26" not in key.amendment_filing_window;
        assert key.claim_label == "one historical retrodiction";
        assert key.blinding_mode == "SOURCE_BLIND";
        _assert_grading_is_self_consistent(key);
    } finally {
        _ = _set_draft_mode(prior);
    }
}


test "cached demo mode dry runs still write nothing to the audit trail" {
    prior = _set_draft_mode("cached");
    try {
        llm = MockLLM(model_name="mockllm", config={"outputs": []});
        _ = minimise_finding("C-001");
        assert stage_repair().staged;

        before = audit_counts();
        _ = minimise_finding("C-001");
        _ = run_regression("BROAD_UNCONDITIONAL_540");
        _ = run_regression("NARROW_ELIGIBLE_540");
        after = audit_counts();

        assert after.outcomes == before.outcomes,
            f"47 dry-run evaluations wrote {after.outcomes - before.outcomes} Outcome nodes";
        assert after.findings == before.findings;
        assert after.patches == before.patches == 2;
        assert after.attempts == before.attempts;
        assert len(list_cases()) == 7;
        assert get_clause_ladder()[4].param_days == 180;

        # Dry, not dead: a real adjudication is still recorded.
        _ = evaluate_case("C-001");
        assert audit_counts().outcomes == before.outcomes + 1;
    } finally {
        _ = _set_draft_mode(prior);
    }
}


test "cached demo mode answers the probe from the scan and never claims a model" {
    # An empty MockLLM queue would raise if anything reached byLLM, and the
    # note would then read "did not settle". It has to say the mode instead.
    prior = _set_draft_mode("cached");
    try {
        llm = MockLLM(model_name="mockllm", config={"outputs": []});
        run = run_probe("Find a structural defect that harms someone who complied.");

        assert run.agent_status == "FALLBACK_DETERMINISTIC",
            "a run with no model call reported itself as a model success";
        assert "no model call was made" in run.agent_note;
        assert "TRAPDOOR_DRAFT_MODE=cached" in run.agent_note;
        assert "did not settle" not in run.agent_note,
            "cached mode attempted the ReAct loop rather than skipping it";
        assert run.tool_calls == [],
            f"a skipped ReAct loop logged tool calls: {run.tool_calls}";

        # And the deterministic scan still finds the real defect.
        assert run.hypothesis.defect_pattern == "TEMPORAL_DEADLOCK";
        assert run.hypothesis.clause_id == "C5";
        assert run.hypothesis.probe_case_id == "C-001";
        assert run.confirmed;
        assert run.trace.verdict == Verdict.DENIED;
        assert run.trace.first_failing_clause == "C5";
        assert run.attempt_id != "";
    } finally {
        _ = _set_draft_mode(prior);
    }
}
