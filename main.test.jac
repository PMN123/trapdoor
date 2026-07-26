"""Engine tests for the deterministic evaluator.

The load-bearing test in this file is `identical trace on a second run`. Every
credibility claim Trapdoor makes rests on the evaluator being an authority
rather than an opinion, and the only way to show that is to run the same
applicant twice and get the same ordered trace back both times.

Run with a clean graph: `jac clean --all --force && jac test main.jac -v`.
`jac run` persists the root graph in .jac/, so a stale graph is the first
thing to suspect if these go red without a source change.
"""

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


# ==========================================================================
# PHASE 3 - minimisation, the patch cycle, the freeze, and the blind boundary.
#
# One test owns the whole lifecycle. `PatchCandidate.status` is graph state,
# and each pytest worker seeds its own root, so the lifecycle test is the
# only test in this file allowed to call run_regression or freeze_proposal -
# everything else stays read-only and the ordering stops mattering.
# ==========================================================================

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


test "both repairs are staged, typed, and inactive until a regression runs" {
    patches = list_patch_candidates();
    assert len(patches) == 2;
    by_id = {patch.patch_id: patch for patch in patches};
    assert "BROAD_UNCONDITIONAL_540" in by_id;
    assert "NARROW_ELIGIBLE_540" in by_id;

    broad = by_id["BROAD_UNCONDITIONAL_540"];
    narrow = by_id["NARROW_ELIGIBLE_540"];
    assert broad.bypasses_predecessors;
    assert not narrow.bypasses_predecessors;
    assert broad.proposed_param_days == narrow.proposed_param_days == 540;
    assert broad.target_clause_id == narrow.target_clause_id == "C5";
    assert narrow.target_citation == "8 CFR 274a.13(d)(3)";
}


test "the broad repair is rejected, and it names the control that escaped" {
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
        f"expected C-003 to be the first invalid control that escapes, got "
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
    unknown = reveal_answer_key("NO_SUCH_PATCH");
    assert not unknown.unlocked;
    assert unknown.citation == "" and unknown.summary == "";

    _ = minimise_finding("C-001");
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
    assert key.parameter_match and key.scope_match;
    assert "540" in key.summary;
    assert key.proposal_sha256 == sealed.sha256;

    # The claim discipline is a test, not a convention.
    assert key.claim_label == "one historical retrodiction";
    for banned in ["hit rate", "accuracy rate", "% correct", "success rate"] {
        assert banned not in key.claim_label.lower();
    }
    assert "denominator" in key.caveat.lower();
    assert "not a hit rate" in key.caveat.lower();
}


test "no LLM-visible surface carries the answer key" {
    # The blind boundary as an assertion. Every string the model can reach -
    # its three tools, the pinned source, the clause ladder, the case list -
    # is scanned for anything that would tell it what actually happened.
    leaks = ["87 fr", "26614", "540", "2022-05-04", "temporary final rule",
             "temporary increase", "automatic extension period of employment"];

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


test "typed patch drafting returns a typed amendment and never decides anything" {
    llm = MockLLM(model_name="mockllm", config={"outputs": [
        PatchDraft(
            target_clause_id="C5",
            kind="NARROW_PARAM",
            proposed_param_days=540,
            proposed_text="The automatic extension runs for up to 540 days.",
            rationale="Only the cap is too short; every (d)(1) condition did its job."
        ),
        PatchDraft(
            target_clause_id="C5",
            kind="NARROW_PARAM",
            proposed_param_days=540,
            proposed_text="The automatic extension runs for up to 540 days.",
            rationale="Only the cap is too short; every (d)(1) condition did its job."
        )
    ]});

    run = draft_repair();
    # Typed object, not prose to be parsed.
    assert run.draft.target_clause_id == "C5";
    assert run.draft.proposed_param_days == 540;
    assert run.agrees_with_staged;
    assert run.staged_patch_id == "NARROW_ELIGIBLE_540";
    # Insist on the model path here. The cached fallback also returns 540 on
    # C5, so accepting either status would let a broken byLLM wiring pass this
    # test forever - the fallback leaves proposed_text empty, and that is the
    # tell.
    assert run.draft_status == "MODEL", f"drafting fell back: {run.draft_note}";
    assert run.draft.proposed_text != "";

    # And the draft is inert: it created no candidate and moved no status.
    assert len(list_patch_candidates()) == 2,
        "drafting staged a third candidate - a model must not be able to do that";
}
