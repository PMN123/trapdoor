"""Trapdoor engine - the deterministic clause predicates.

This module is the authority on eligibility. It is pure: same `Clause` +
same `Applicant` fields in, same `ClauseCheck` out, every time, with no
model call, no clock read, and no network. The walker in `engine_core.jac` supplies
the ordering; this file supplies the truth of each individual gate.

`Applicant.as_of` is the date the check is run *as of*. It is data, never
`date.today()` - a demo that reads the wall clock is not reproducible.
"""

import from datetime { date }
import from engine.policy { Applicant, Clause, ClauseCheck, ClauseStatus }

# ==========================================================================
# EVALUATOR CLASSIFICATION - NOT REGULATORY TEXT.
#
# 8 CFR 274a.13(d)(1)(iii) states its condition qualitatively: the category
# must be one "that does not require adjudication of an underlying
# application or petition before adjudication of the renewal application".
# The section itself lists no categories; it defers to what USCIS publishes
# ("as may be announced on the USCIS Web site" - the subparagraph's own
# closing words).
#
# So this list is **Trapdoor's classification** of which categories satisfy
# that condition, not a verbatim quotation from the section. It is data, it
# is auditable, and it is exactly the kind of thing a reviewer should
# challenge. Do not let any UI or narration claim these codes appear in
# 274a.13 - they do not.
# ==========================================================================
glob NO_PREREQUISITE_ADJUDICATION_CATEGORIES: list[str] = [
    "a03", "a05", "a07", "a08", "a10", "a12",
    "c08", "c09", "c10", "c16", "c19", "c20", "c22", "c24", "c31"
];

glob CATEGORY_CLASSIFICATION_NOTE: str =
    "Evaluator classification, not section text: 8 CFR 274a.13(d)(1)(iii) states "
    + "the no-prerequisite-adjudication condition qualitatively and defers the "
    + "category list to USCIS publication. This list is Trapdoor's reading of it.";


"""Whole days from `earlier` to `later`. Negative when `later` precedes it."""
def _days_between(later: str, earlier: str) -> int {
    return (date.fromisoformat(later) - date.fromisoformat(earlier)).days;
}


def _pass(clause_id: str, code: str, reason: str) -> ClauseCheck {
    return ClauseCheck(clause_id=clause_id, status=ClauseStatus.PASS, code=code, reason=reason);
}


def _fail(clause_id: str, code: str, reason: str) -> ClauseCheck {
    return ClauseCheck(clause_id=clause_id, status=ClauseStatus.FAIL, code=code, reason=reason);
}


def _unknown(clause_id: str, code: str, reason: str) -> ClauseCheck {
    return ClauseCheck(
        clause_id=clause_id, status=ClauseStatus.INDETERMINATE, code=code, reason=reason
    );
}


"""Apply one clause to one applicant. Dispatch is on `Clause.test_key`, which is graph data.

The branches appear in the order the section states them: (d)(1)(i) timely
filing, (d)(1)(ii) same category, then the two independent conditions
(d)(1)(iii) carries, then the (d)(3) termination rule.

`param_days` is passed in rather than read off the clause so a staged patch
can be evaluated against an overlay without anyone writing to the
authoritative `Clause` node. Callers that want the real rule pass
`clause.param_days`.

Facts can be absent. An applicant record with a missing date or a missing
category resolves to INDETERMINATE rather than crashing or guessing - which
is what makes it safe for the minimiser to delete facts one at a time.
"""
def check_clause(clause: Clause, applicant: Applicant, param_days: int) -> ClauseCheck {
    cid = clause.clause_id;

    if clause.test_key == "timely_filing" {
        if applicant.renewal_filed_on == "" {
            return _fail(cid, "NOT_FILED", "No renewal request was filed.");
        }
        if applicant.ead_expires_on == "" {
            return _unknown(
                cid,
                "NO_EXPIRY_DATE",
                "No EAD expiration date is recorded, so timeliness cannot be determined."
            );
        }
        lead = _days_between(applicant.ead_expires_on, applicant.renewal_filed_on);
        if lead >= 0 {
            return _pass(
                cid,
                "FILED_BEFORE_EXPIRY",
                f"Renewal properly filed {lead} days before the EAD expired."
            );
        }
        return _fail(
            cid, "FILED_LATE", f"Renewal filed {-lead} days after the EAD expired - not timely."
        );
    }

    if clause.test_key == "same_category_renewal" {
        if applicant.category == "" or applicant.renewal_category == "" {
            return _unknown(
                cid,
                "CATEGORY_UNKNOWN",
                "The expiring or the renewal category is not recorded, so they cannot be compared."
            );
        }
        if applicant.renewal_category == applicant.category {
            return _pass(
                cid, "SAME_CATEGORY", f"Renewal filed in the same category ({applicant.category})."
            );
        }
        return _fail(
            cid,
            "CATEGORY_SWITCH",
            f"Renewal filed under {applicant.renewal_category}, not the expiring category {applicant.category}."
        );
    }

    if clause.test_key == "continuing_eligibility" {
        if applicant.continuing_eligibility == "yes" {
            return _pass(
                cid,
                "CLASS_CONTINUES",
                "Eligibility to apply for employment authorization continues notwithstanding expiration."
            );
        }
        if applicant.continuing_eligibility == "no" {
            return _fail(
                cid, "CLASS_ENDED", "Eligibility to apply ended on or before the expiration date."
            );
        }
        return _unknown(
            cid,
            "CLASS_UNKNOWN",
            "Continuing class eligibility is unknown on this record - a human must resolve it."
        );
    }

    if clause.test_key == "no_prerequisite_adjudication" {
        if applicant.category == "" {
            return _unknown(
                cid,
                "CATEGORY_UNKNOWN",
                "No employment authorization category is recorded, so the prerequisite-adjudication "
                    + "condition cannot be evaluated."
            );
        }
        if applicant.category in NO_PREREQUISITE_ADJUDICATION_CATEGORIES {
            return _pass(
                cid,
                "NO_PREREQUISITE",
                f"Category {applicant.category} does not require adjudication of an underlying "
                    + "application or petition first. (Evaluator classification - see the "
                    + "category note; the section does not list categories.)"
            );
        }
        return _fail(
            cid,
            "PREREQUISITE_ADJUDICATION",
            f"Category {applicant.category} requires an underlying application or petition to be "
                + "adjudicated before the renewal, so no automatic extension runs. (Evaluator "
                + "classification - see the category note; the section does not list categories.)"
        );
    }

    if clause.test_key == "extension_window" {
        if applicant.ead_expires_on == "" {
            return _unknown(
                cid,
                "NO_EXPIRY_DATE",
                "No EAD expiration date is recorded, so the extension window cannot be measured."
            );
        }
        if applicant.as_of == "" {
            return _unknown(
                cid,
                "NO_AS_OF_DATE",
                "No as-of date is recorded, so the extension window cannot be measured."
            );
        }
        elapsed = _days_between(applicant.as_of, applicant.ead_expires_on);
        if elapsed <= 0 {
            return _pass(
                cid,
                "NOT_YET_EXPIRED",
                f"EAD has not expired yet ({-elapsed} days of face validity remain)."
            );
        }
        if applicant.renewal_denied {
            return _fail(
                cid,
                "RENEWAL_DENIED",
                "The automatic extension terminated when USCIS denied the renewal request."
            );
        }
        if not applicant.renewal_pending {
            return _fail(
                cid,
                "PENDING_ENDED",
                "The renewal request is no longer pending, so no automatic extension runs."
            );
        }
        if elapsed <= param_days {
            return _pass(
                cid,
                "WITHIN_CAP",
                f"Day {elapsed} of the {param_days}-day automatic extension - still covered."
            );
        }
        return _fail(
            cid,
            "CAP_ELAPSED",
            f"Renewal still pending on day {elapsed}, but the automatic extension caps at "
                + f"{param_days} days. Work authorization lapsed {elapsed - param_days} days ago."
        );
    }

    return _unknown(
        cid, "NO_TEST", f"No deterministic test is registered for key '{clause.test_key}'."
    );
}
