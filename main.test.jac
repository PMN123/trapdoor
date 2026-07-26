"""Engine tests for the deterministic evaluator.

The load-bearing test in this file is `identical trace on a second run`. Every
credibility claim Trapdoor makes rests on the evaluator being an authority
rather than an opinion, and the only way to show that is to run the same
applicant twice and get the same ordered trace back both times.

Run with a clean graph: `jac clean --all --force && jac test main.jac -v`.
`jac run` persists the root graph in .jac/, so a stale graph is the first
thing to suspect if these go red without a source change.
"""

import from engine.policy { ClauseStatus, Verdict }
import from jaclang.byllm.lib { MockLLM }

# Every control, with the outcome the 2022-01-01 text historically produced.
# case_id, expected verdict, expected first failing clause ("" = none).
glob EXPECTED_CONTROLS: list[tuple] = [
    ("C-001", Verdict.DENIED, "C5"),
    ("C-002", Verdict.ELIGIBLE, ""),
    ("C-003", Verdict.DENIED, "C3"),
    ("C-004", Verdict.DENIED, "C1"),
    ("C-005", Verdict.DENIED, "C2"),
    ("C-006", Verdict.NEEDS_REVIEW, "C4"),
    ("C-007", Verdict.ELIGIBLE, "")
];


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
    # C-004 fails the very first gate, so nothing downstream is even visited.
    view = evaluate_case("C-004");
    assert view.trace == ["C1"];
    assert len(view.steps) == 1;
    # C-005 clears C1 and stops at C2.
    view_two = evaluate_case("C-005");
    assert view_two.trace == ["C1", "C2"];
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
