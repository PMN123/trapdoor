"""Trapdoor engine - the deterministic half of the repair cycle.

Everything in this module is pure and offline: no model, no network, no wall
clock, no randomness. Same graph in, same facts and same hash out, forever.
The walkers that drive it live in `engine_core.jac`, because a walker traversing the
graph is the thing worth putting on screen.

BLIND ZONE. This module knows nothing about any amendment later than
2022-01-01. `engine/answer_key.jac` is the only file in this repository
allowed to name what actually happened, and nothing here imports it.

Where the proposed number comes from, stated plainly. On the shipping path it
comes from the model: `stage_repair` in engine_core.jac calls a typed `by llm()`
draft, `validate_draft` below accepts or rejects it deterministically, and
`stage_pair` stages **that draft** as the candidate the regression runs and
the freeze seals. The `CACHED_EXTENSION_DAYS` constant further down is a
hand-written fallback used only when drafting stalls or fails validation; it
is a chosen candidate, not one derived from the counterexample, and every
surface that shows it also shows `origin = FALLBACK_CACHED` so the two are
never confused.
"""

import hashlib;
import from engine.ead_2022 { ensure_graph }
import from engine.policy {
    Applicant, Clause, ClauseCheck, ClauseStatus, Finding, Ledger,
    PatchCandidate, Patches, Proposes, Stages, Verdict
}

# The seeded control pack lives in this book. The minimiser evaluates
# *detached* probe applicants that are deliberately in no book at all, which
# is how `list_cases()` keeps returning exactly seven.
glob CANONICAL_CASEBOOK: str = "ead-cases";

# --------------------------------------------------------------------------
# The fact model.
#
# A fact is one field of an applicant record. "Removing" a fact does not
# delete the field - the type system would not allow that - it sets the field
# to the value a record carries when it does not assert that fact at all: ""
# for a string, False for a pending flag, "unknown" for class eligibility.
# Every predicate in engine/clauses.jac has an answer for those values, which
# is what makes one-at-a-time deletion safe.
#
# The order is fixed and is the order the fields are declared on `Applicant`.
# It is the whole reason the minimiser is reproducible: delta debugging is
# order-sensitive, so a set or a dict here would make the result depend on
# iteration order.
# --------------------------------------------------------------------------

glob EAD_FACT_ORDER: list[str] = [
    "label",
    "category",
    "renewal_category",
    "ead_expires_on",
    "renewal_filed_on",
    "as_of",
    "renewal_pending",
    "renewal_denied",
    "continuing_eligibility",
    "control_kind",
    "notes"
];


"""One fact's asserted value, as a string. Unknown ids read as empty."""
def fact_value(subject: Applicant, fact_id: str) -> str {
    if fact_id == "label" { return subject.label; }
    if fact_id == "category" { return subject.category; }
    if fact_id == "renewal_category" { return subject.renewal_category; }
    if fact_id == "ead_expires_on" { return subject.ead_expires_on; }
    if fact_id == "renewal_filed_on" { return subject.renewal_filed_on; }
    if fact_id == "as_of" { return subject.as_of; }
    if fact_id == "renewal_pending" { return "true" if subject.renewal_pending else "false"; }
    if fact_id == "renewal_denied" { return "true" if subject.renewal_denied else "false"; }
    if fact_id == "continuing_eligibility" { return subject.continuing_eligibility; }
    if fact_id == "control_kind" { return subject.control_kind; }
    if fact_id == "notes" { return subject.notes; }
    return "";
}


"""One fact as the stable `key=value` string that lands in the Finding."""
def fact_text(subject: Applicant, fact_id: str) -> str {
    value = fact_value(subject, fact_id);
    return f"{fact_id}={value}";
}


"""Every fact of a record, in the fixed removal order."""
def all_facts(subject: Applicant) -> list[str] {
    return [fact_text(subject, fact_id) for fact_id in EAD_FACT_ORDER];
}


"""A detached copy of an applicant with the named facts unasserted.

Detached is the point: the copy is never connected to `root`, so it is
unreachable from every traversal the rest of the engine makes. `list_cases()`
still returns seven, the control pack is untouched, and the minimiser can run
twenty evaluations without leaving a mark on the graph.
"""
def without_facts(source: Applicant, removed: list[str]) -> Applicant {
    probe = Applicant(
        case_id=source.case_id,
        label=source.label,
        category=source.category,
        renewal_category=source.renewal_category,
        ead_expires_on=source.ead_expires_on,
        renewal_filed_on=source.renewal_filed_on,
        as_of=source.as_of,
        renewal_pending=source.renewal_pending,
        renewal_denied=source.renewal_denied,
        continuing_eligibility=source.continuing_eligibility,
        control_kind=source.control_kind,
        expected_verdict=source.expected_verdict,
        notes=source.notes
    );
    for fact_id in removed {
        if fact_id == "label" { probe.label = ""; }
        if fact_id == "category" { probe.category = ""; }
        if fact_id == "renewal_category" { probe.renewal_category = ""; }
        if fact_id == "ead_expires_on" { probe.ead_expires_on = ""; }
        if fact_id == "renewal_filed_on" { probe.renewal_filed_on = ""; }
        if fact_id == "as_of" { probe.as_of = ""; }
        if fact_id == "renewal_pending" { probe.renewal_pending = False; }
        if fact_id == "renewal_denied" { probe.renewal_denied = False; }
        if fact_id == "continuing_eligibility" { probe.continuing_eligibility = "unknown"; }
        if fact_id == "control_kind" { probe.control_kind = "GENERATED"; }
        if fact_id == "notes" { probe.notes = ""; }
    }
    return probe;
}

# --------------------------------------------------------------------------
# What counts as the violation.
# --------------------------------------------------------------------------

glob CONTINUITY_INVARIANT: str = "I1";


"""Does this trace still show the continuity violation?

Invariant I1 says a worker who filed a timely renewal in a qualifying
category, and whose class eligibility continues, must not lose work
authorization purely because the agency has not finished adjudicating.

So the test is deliberately narrower than "DENIED", and narrower even than
"DENIED at the last rung". It is: denied at the last rung, with every earlier
rung passed, *and the denial caused by the cap running out*. Denied because
USCIS actually refused the renewal, or because the request stopped being
pending, is the rule working correctly - and if the minimiser accepted those
as the violation it would happily delete `renewal_pending` and report a
smaller, wrong answer.
"""
def violates_continuity(
    verdict: Verdict,
    first_failing_clause: str,
    steps: list[ClauseCheck],
    final_clause_id: str
) -> bool {
    if verdict != Verdict.DENIED {
        return False;
    }
    if first_failing_clause != final_clause_id {
        return False;
    }
    if len(steps) == 0 {
        return False;
    }
    if steps[len(steps) - 1].code != "CAP_ELAPSED" {
        return False;
    }
    for i in range(len(steps) - 1) {
        if steps[i].status != ClauseStatus.PASS {
            return False;
        }
    }
    return True;
}


"""The one-sentence version of a finding, built from what the minimiser found."""
def finding_summary(case_id: str, kept: int, dropped: int, reason: str) -> str {
    return f"{case_id} satisfies every condition of 8 CFR 274a.13(d)(1) and still loses "
        + f"work authorization: {reason} Of {kept + dropped} facts on the record, {kept} are "
        + f"load-bearing and {dropped} are not - removing any one of the {kept} ends the "
        + "violation, which is what makes this counterexample 1-minimal.";
}

# --------------------------------------------------------------------------
# Staging a drafted repair.
#
# The model drafts; this module decides whether the draft is even admissible,
# and then stages it. Nothing here can accept a patch - only the `Regress`
# walker in engine_core.jac may move a `PatchCandidate.status` - and nothing here
# writes to a `Clause`. Those two facts are what make it safe to let a model
# author the proposal that actually gets regressed.
#
# Two candidates are staged from one draft, and they differ in exactly one
# field: `bypasses_predecessors`. The narrow candidate IS the model's draft.
# The broad one is Jac's own strawman built from the same numbers - hand the
# extension to any pending renewal and waive the (d)(1) conditions on the way -
# and it exists to be rejected in front of the audience.
# --------------------------------------------------------------------------

# Only reached when drafting stalls or the draft fails validation below. A
# hand-chosen candidate, NOT one derived from the counterexample - which is
# why anything showing this number also shows origin = FALLBACK_CACHED.
glob CACHED_EXTENSION_DAYS: int = 540;

# The kind a model is allowed to propose. A draft that asks to waive earlier
# conditions is refused: the overbroad candidate is Jac's to construct, so a
# model can never author the patch that switches safeguards off.
glob DRAFTABLE_KIND: str = "NARROW_PARAM";

# A drafted cap must clear the counterexample without being absurd. Ten years
# is not a policy judgement, it is a sanity rail.
glob MAX_DRAFTABLE_DAYS: int = 3650;
glob MAX_DRAFTED_TEXT_CHARS: int = 2000;

glob ORIGIN_MODEL: str = "MODEL_DRAFT";
glob ORIGIN_DERIVED: str = "DERIVED_BROAD";
glob ORIGIN_CACHED: str = "FALLBACK_CACHED";


"""The staged ids for a drafted parameter.

Ids carry the number the draft actually proposed, so a candidate can never
advertise a parameter it does not hold. With the drafted cap at the cached
540 these are byte-identical to the v1 contract strings; read them off
`PatchStagingRun` rather than hardcoding them.
"""
def narrow_patch_id(days: int) -> str {
    return f"NARROW_ELIGIBLE_{days}";
}


def broad_patch_id(days: int) -> str {
    return f"BROAD_UNCONDITIONAL_{days}";
}


obj DraftValidation {
    """The deterministic verdict on a model's draft. Jac decides, not the model."""
    has ok: bool = False;
    has errors: list[str] = [];
}


"""Is this draft admissible as a staged candidate? Pure, offline, no model.

Every rule here exists to bound what a model is allowed to author. It may
choose the size of one number and the prose that describes it; it may not
choose which clause to amend, whether earlier conditions survive, or whether
anything is accepted.

Note what is deliberately NOT trusted: `proposed_text` is documentation and
hash material only. The executed effect of a NARROW_PARAM candidate is exactly
the parameter substitution the evaluator's overlay performs - a model cannot
smuggle behaviour in through prose, because no prose it writes is ever run.
"""
def validate_draft(
    finding: Finding,
    ladder: list[Clause],
    target_clause_id: str,
    kind: str,
    param_days: int,
    proposed_text: str
) -> DraftValidation {
    errors: list[str] = [];

    if not finding.one_minimal or len(finding.minimal_facts) == 0 {
        errors.append(
            f"finding {finding.finding_id} is not a completed 1-minimal counterexample, "
            + "so there is nothing a repair could be answering"
        );
    }
    if finding.first_failing_clause == "" {
        errors.append(f"finding {finding.finding_id} records no failing clause to repair");
    }

    targets = [clause for clause in ladder if clause.clause_id == target_clause_id];
    if len(targets) == 0 {
        errors.append(f"target_clause_id '{target_clause_id}' is not a rung of this ladder");
        return DraftValidation(ok=False, errors=errors);
    }
    target = targets[0];

    if finding.first_failing_clause != "" and target_clause_id != finding.first_failing_clause {
        errors.append(
            f"draft amends {target_clause_id}, but the counterexample failed at "
            + f"{finding.first_failing_clause} - a repair may only touch the rung the "
            + "evidence proves is broken"
        );
    }
    if kind != DRAFTABLE_KIND {
        errors.append(
            f"draft kind '{kind}' is not draftable - a model may propose {DRAFTABLE_KIND} "
            + "only, because waiving earlier conditions is not a change it may author"
        );
    }
    if param_days <= target.param_days {
        errors.append(
            f"proposed {param_days} days does not exceed the {target.param_days} days the "
            + "clause already allows, so it cannot resolve the counterexample"
        );
    }
    if param_days > MAX_DRAFTABLE_DAYS {
        errors.append(
            f"proposed {param_days} days exceeds the {MAX_DRAFTABLE_DAYS}-day sanity bound"
        );
    }
    if proposed_text == "" {
        errors.append("draft carries no replacement clause text");
    }
    if len(proposed_text) > MAX_DRAFTED_TEXT_CHARS {
        errors.append(
            f"replacement text is {len(proposed_text)} characters, over the "
            + f"{MAX_DRAFTED_TEXT_CHARS}-character bound"
        );
    }
    if proposed_text != "" and str(param_days) not in proposed_text {
        errors.append(
            f"replacement text does not state the {param_days}-day period it proposes, so "
            + "the text and the parameter disagree"
        );
    }

    return DraftValidation(ok=len(errors) == 0, errors=errors);
}


"""The hand-written fallback text. Used only when the model path is unavailable."""
def cached_draft_text(days: int) -> str {
    return "Employment authorization automatically extended under paragraph "
        + f"(d)(1) terminates on the earlier of up to {days} days "
        + "after the expiration date of the Employment Authorization Document, or the "
        + "date USCIS denies the request for renewal.";
}


def cached_draft_rationale -> str {
    return "The minimised counterexample says the only load-bearing failure is the "
        + "length of the (d)(3) cap: every (d)(1) condition was satisfied. So change "
        + "the cap and nothing else - the timely-filing, same-category, continuing-"
        + "eligibility and no-prerequisite-adjudication conditions all keep standing.";
}


"""Stage the drafted narrow candidate and the broad strawman derived from it.

Both are created STAGED and neither is active. The narrow candidate carries
the draft's own parameter, text and rationale verbatim - that is what makes
`stage_repair` honest when it says the thing being regressed IS the draft. The
broad candidate reuses the draft's target and parameter and rewrites only the
scope, so the negative control is a genuine sibling of the proposal rather
than an unrelated strawman picked to lose.
"""
def stage_pair(
    finding: Finding,
    target: Clause,
    param_days: int,
    proposed_text: str,
    rationale: str,
    origin: str
) -> list[PatchCandidate] {
    ledgers = [root --> [?:Ledger]];
    ledger = ledgers[0];

    narrow_id = narrow_patch_id(param_days);
    broad_id = broad_patch_id(param_days);

    made: list[PatchCandidate] = [];
    made.append(PatchCandidate(
        patch_id=broad_id,
        target_clause_id=target.clause_id,
        kind="BROAD_UNCONDITIONAL",
        proposed_param_days=param_days,
        bypasses_predecessors=True,
        origin=ORIGIN_DERIVED,
        finding_id=finding.finding_id,
        derived_from_patch_id=narrow_id,
        proposed_text="An expiring Employment Authorization Document is automatically "
            + f"extended for {param_days} days whenever a request for renewal "
            + "is pending, without regard to when the request was filed, the category it "
            + "was filed under, or whether the class remains eligible.",
        rationale="The blunt reading of the counterexample, derived by Jac from the same "
            + f"draft as {narrow_id}: nobody with a pending renewal should lose work "
            + "authorization, so give every pending renewal the longer window and stop "
            + "asking questions. Staged so the regression can show what that costs."
    ));
    made.append(PatchCandidate(
        patch_id=narrow_id,
        target_clause_id=target.clause_id,
        kind=DRAFTABLE_KIND,
        proposed_param_days=param_days,
        bypasses_predecessors=False,
        origin=origin,
        finding_id=finding.finding_id,
        proposed_text=proposed_text,
        rationale=rationale
    ));

    for patch in made {
        ledger +>:Stages:+> patch;
        patch +>:Patches:+> target;
        finding +>:Proposes:+> patch;
    }
    return made;
}


"""Every staged candidate, in creation order. Empty until a draft is staged.

This is a pure read. Staging is an explicit step with a gate in front of it -
a completed 1-minimal finding - so nothing here creates a candidate as a side
effect of somebody listing them.
"""
def staged_patches -> list[PatchCandidate] {
    _ = ensure_graph();
    ledgers = [root --> [?:Ledger]];
    if len(ledgers) == 0 {
        return [];
    }
    return [ledgers[0] ->:Stages:-> [?:PatchCandidate]];
}

# --------------------------------------------------------------------------
# Freezing.
# --------------------------------------------------------------------------


"""The exact bytes the proposal hash is taken over.

Field-labelled and newline-separated, so it is readable on screen and so two
different proposals cannot collide by reordering.

**v3 seals whole records, not a chosen subset.** Every field of the `Finding`,
every field of the target `Clause`, and every field of the `PatchCandidate`
except the seal itself is in here. v2 sealed nineteen fields picked by hand,
and the ones it left out were not harmless: `Clause.test_key` is read live by
`reveal_answer_key` and decides the answer key's `same_subject` grade, so
editing it after the freeze moved the reported comparison without moving the
digest. `PatchCandidate.finding_id` carries the patch-to-counterexample
association and `PatchCandidate.rationale` carries the model's stated reasoning
- both are claims the screen makes about a sealed proposal, and neither was
covered. Rather than extend the hand-picked list again, the rule is now
structural: if a field is on one of the three records, it is sealed.

Deliberately still absent: the `FrozenProposal` node's own fields. A seal
cannot cover itself.

`patch_origin` is in here on purpose. A run in which the model stalled and the
cached candidate shipped hashes differently from a run the model drafted, so
"the model proposed this" is a claim the digest can be checked against rather
than a caption anyone can add afterwards. `finding_one_minimal`,
`finding_evaluations`, `removal_order` and `minimality_checks` are here for the
same reason: they seal *how completely* the counterexample was reduced and the
proof of it, not just what survived.
"""
def canonical_payload(finding: Finding, clause: Clause, patch: PatchCandidate) -> str {
    facts = " | ".join(finding.minimal_facts);
    original = " | ".join(finding.original_facts);
    removed = " | ".join(finding.removed_facts);
    order = " | ".join(finding.removal_order);
    checks = " | ".join(finding.minimality_checks);
    return "trapdoor/proposal/v3\n"
        + f"finding_id: {finding.finding_id}\n"
        + f"finding_case_id: {finding.case_id}\n"
        + f"violated_invariant: {finding.violated_invariant}\n"
        + f"finding_first_failing_clause: {finding.first_failing_clause}\n"
        + f"finding_one_minimal: {finding.one_minimal}\n"
        + f"finding_evaluations: {finding.evaluations}\n"
        + f"finding_summary: {finding.summary}\n"
        + f"original_facts: {original}\n"
        + f"removed_facts: {removed}\n"
        + f"removal_order: {order}\n"
        + f"minimal_facts: {facts}\n"
        + f"minimality_checks: {checks}\n"
        + f"target_clause_id: {clause.clause_id}\n"
        + f"target_clause_citation: {clause.citation}\n"
        + f"target_clause_heading: {clause.heading}\n"
        + f"target_clause_precedence: {clause.precedence}\n"
        + f"target_clause_test_key: {clause.test_key}\n"
        + f"target_clause_param_days: {clause.param_days}\n"
        + f"target_clause_fail_verdict: {clause.fail_verdict}\n"
        + f"target_clause_text: {clause.text}\n"
        + f"patch_id: {patch.patch_id}\n"
        + f"patch_kind: {patch.kind}\n"
        + f"patch_origin: {patch.origin}\n"
        + f"patch_status: {patch.status}\n"
        + f"patch_finding_id: {patch.finding_id}\n"
        + f"patch_derived_from_patch_id: {patch.derived_from_patch_id}\n"
        + f"patch_bypasses_predecessors: {patch.bypasses_predecessors}\n"
        + f"patch_is_temporary: {patch.is_temporary}\n"
        + f"patch_filing_window: {patch.filing_window}\n"
        + f"patch_resumes_lapsed: {patch.resumes_lapsed_authorizations}\n"
        + f"patch_rejected_because: {patch.rejected_because}\n"
        + f"proposed_param_days: {patch.proposed_param_days}\n"
        + f"proposed_text: {patch.proposed_text}\n"
        + f"patch_rationale: {patch.rationale}\n";
}


"""SHA-256 of a canonical payload, hex."""
def payload_hash(payload: str) -> str {
    return hashlib.sha256(payload.encode("utf-8")).hexdigest();
}
