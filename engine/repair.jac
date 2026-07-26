"""Trapdoor engine - the deterministic half of the repair cycle.

Everything in this module is pure and offline: no model, no network, no wall
clock, no randomness. Same graph in, same facts and same hash out, forever.
The walkers that drive it live in `main.jac`, because a walker traversing the
graph is the thing worth putting on screen.

BLIND ZONE. This module knows nothing about any amendment later than
2022-01-01. The 540 in the narrow candidate below is the engine's *own*
proposal - it comes from the minimised counterexample, not from the answer
key. `engine/answer_key.jac` is the only file in this repository allowed to
name what actually happened, and nothing here imports it.
"""

import hashlib;
import from engine.ead_2022 { ensure_graph }
import from engine.policy {
    Applicant, Clause, ClauseCheck, ClauseStatus, Contains, Finding, Ledger,
    PatchCandidate, PatchStatus, Patches, Stages, Verdict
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
# The two staged candidates.
#
# Both are built deterministically and staged STAGED. Neither is active on
# creation, and nothing in this module can accept one - only the `Regress`
# walker in main.jac may move a `PatchCandidate.status`.
#
# They differ in exactly one field, and that field is the whole demo:
# `bypasses_predecessors`. The broad candidate hands the extension to any
# pending renewal and waives the (d)(1) conditions on the way; the narrow one
# retunes the (d)(3) cap and leaves all four earlier rungs standing.
# --------------------------------------------------------------------------

glob PROPOSED_EXTENSION_DAYS: int = 540;
glob BROAD_PATCH_ID: str = "BROAD_UNCONDITIONAL_540";
glob NARROW_PATCH_ID: str = "NARROW_ELIGIBLE_540";


"""Stage both candidates against the (d)(3) clause. Idempotent."""
def ensure_patches -> list[PatchCandidate] {
    policy = ensure_graph();
    ledgers = [root --> [?:Ledger]];
    ledger = ledgers[0];
    existing = [ledger ->:Stages:-> [?:PatchCandidate]];
    if len(existing) > 0 {
        return existing;
    }

    # Index rather than narrow: `Clause | None` does not survive an
    # intervening statement on 0.34.6 (E1099 / E1097), and indexing a
    # filtered list hands back a plain `Clause`.
    ladder = [policy ->:Contains:-> [?:Clause]];
    targets = [clause for clause in ladder if clause.test_key == "extension_window"];
    if len(targets) == 0 {
        return [];
    }
    target = targets[0];

    made: list[PatchCandidate] = [];
    made.append(PatchCandidate(
        patch_id=BROAD_PATCH_ID,
        target_clause_id=target.clause_id,
        kind="BROAD_UNCONDITIONAL",
        proposed_param_days=PROPOSED_EXTENSION_DAYS,
        bypasses_predecessors=True,
        proposed_text="An expiring Employment Authorization Document is automatically "
            + f"extended for {PROPOSED_EXTENSION_DAYS} days whenever a request for renewal "
            + "is pending, without regard to when the request was filed, the category it "
            + "was filed under, or whether the class remains eligible.",
        rationale="The blunt reading of the counterexample: nobody with a pending renewal "
            + "should lose work authorization, so give every pending renewal the longer "
            + "window and stop asking questions. Staged so the regression can show what "
            + "that costs."
    ));
    made.append(PatchCandidate(
        patch_id=NARROW_PATCH_ID,
        target_clause_id=target.clause_id,
        kind="NARROW_PARAM",
        proposed_param_days=PROPOSED_EXTENSION_DAYS,
        bypasses_predecessors=False,
        proposed_text="Employment authorization automatically extended under paragraph "
            + f"(d)(1) terminates on the earlier of up to {PROPOSED_EXTENSION_DAYS} days "
            + "after the expiration date of the Employment Authorization Document, or the "
            + "date USCIS denies the request for renewal.",
        rationale="The minimised counterexample says the only load-bearing failure is the "
            + "length of the (d)(3) cap: every (d)(1) condition was satisfied. So change "
            + "the cap and nothing else - the timely-filing, same-category, continuing-"
            + "eligibility and no-prerequisite-adjudication conditions all keep standing."
    ));

    for patch in made {
        ledger +>:Stages:+> patch;
        patch +>:Patches:+> target;
    }
    return made;
}


"""Every staged candidate, in creation order."""
def staged_patches -> list[PatchCandidate] {
    _ = ensure_patches();
    ledgers = [root --> [?:Ledger]];
    return [ledgers[0] ->:Stages:-> [?:PatchCandidate]];
}

# --------------------------------------------------------------------------
# Freezing.
# --------------------------------------------------------------------------


"""The exact bytes the proposal hash is taken over.

Field-labelled and newline-separated, so it is readable on screen and so two
different proposals cannot collide by reordering. It carries the finding the
repair answers, the clause it amends, the kind of change, the proposed text
and the proposed parameter - move any one of those and the hash moves with it.
"""
def canonical_payload(finding: Finding, clause: Clause, patch: PatchCandidate) -> str {
    facts = " | ".join(finding.minimal_facts);
    return "trapdoor/proposal/v1\n"
        + f"finding_id: {finding.finding_id}\n"
        + f"finding_case_id: {finding.case_id}\n"
        + f"violated_invariant: {finding.violated_invariant}\n"
        + f"minimal_facts: {facts}\n"
        + f"target_clause_id: {clause.clause_id}\n"
        + f"target_clause_citation: {clause.citation}\n"
        + f"target_clause_param_days: {clause.param_days}\n"
        + f"patch_kind: {patch.kind}\n"
        + f"proposed_param_days: {patch.proposed_param_days}\n"
        + f"proposed_text: {patch.proposed_text}\n";
}


"""SHA-256 of a canonical payload, hex."""
def payload_hash(payload: str) -> str {
    return hashlib.sha256(payload.encode("utf-8")).hexdigest();
}
