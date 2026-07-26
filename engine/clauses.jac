"""Trapdoor engine - the deterministic clause predicates.

This module is the authority on eligibility. It is pure: same `Clause` +
same `Applicant` fields in, same `ClauseCheck` out, every time, with no
model call, no clock read, and no network. The walker in `main.jac` supplies
the ordering; this file supplies the truth of each individual gate.

`Applicant.as_of` is the date the check is run *as of*. It is data, never
`date.today()` - a demo that reads the wall clock is not reproducible.
"""

import from datetime { date }
import from engine.policy { Applicant, Clause, ClauseCheck, ClauseStatus }

# The categories eligible for the automatic extension under the 2022-01-01
# text of 8 CFR 274a.13(d)(1). Hand-checked extract - see engine/ead_2022.jac
# for the provenance note that goes on screen.
glob EXTENSION_ELIGIBLE_CATEGORIES: list[str] = [
    "a03", "a05", "a07", "a08", "a10", "a12",
    "c08", "c09", "c10", "c16", "c19", "c20", "c22", "c24", "c31"
];


"""Whole days from `earlier` to `later`. Negative when `later` precedes it."""
def _days_between(later: str, earlier: str) -> int {
    return (date.fromisoformat(later) - date.fromisoformat(earlier)).days;
}


def _pass(clause_id: str, reason: str) -> ClauseCheck {
    return ClauseCheck(clause_id=clause_id, status=ClauseStatus.PASS, reason=reason);
}


def _fail(clause_id: str, reason: str) -> ClauseCheck {
    return ClauseCheck(clause_id=clause_id, status=ClauseStatus.FAIL, reason=reason);
}


def _unknown(clause_id: str, reason: str) -> ClauseCheck {
    return ClauseCheck(clause_id=clause_id, status=ClauseStatus.INDETERMINATE, reason=reason);
}


"""Apply one clause to one applicant. Dispatch is on `Clause.test_key`, which is graph data."""
def check_clause(clause: Clause, applicant: Applicant) -> ClauseCheck {
    cid = clause.clause_id;

    if clause.test_key == "category_eligible" {
        if applicant.category in EXTENSION_ELIGIBLE_CATEGORIES {
            return _pass(cid, f"Category {applicant.category} is on the automatic-extension list.");
        }
        return _fail(cid, f"Category {applicant.category} is not eligible for the automatic extension.");
    }

    if clause.test_key == "same_category_renewal" {
        if applicant.renewal_category == applicant.category {
            return _pass(cid, f"Renewal filed in the same category ({applicant.category}).");
        }
        return _fail(
            cid,
            f"Renewal filed under {applicant.renewal_category}, not the expiring category {applicant.category}."
        );
    }

    if clause.test_key == "timely_filing" {
        if applicant.renewal_filed_on == "" {
            return _fail(cid, "No renewal request was filed.");
        }
        lead = _days_between(applicant.ead_expires_on, applicant.renewal_filed_on);
        if lead >= 0 {
            return _pass(cid, f"Renewal filed {lead} days before the EAD expired.");
        }
        return _fail(cid, f"Renewal filed {-lead} days after the EAD expired - not timely.");
    }

    if clause.test_key == "continuing_eligibility" {
        if applicant.continuing_eligibility == "yes" {
            return _pass(cid, "Underlying eligibility continues past the expiration date.");
        }
        if applicant.continuing_eligibility == "no" {
            return _fail(cid, "Underlying eligibility ended on or before the expiration date.");
        }
        return _unknown(
            cid,
            "Continuing eligibility is unknown on this record - a human must resolve it."
        );
    }

    if clause.test_key == "extension_window" {
        elapsed = _days_between(applicant.as_of, applicant.ead_expires_on);
        if elapsed <= 0 {
            return _pass(cid, f"EAD has not expired yet ({-elapsed} days of face validity remain).");
        }
        if applicant.renewal_denied {
            return _fail(cid, "The automatic extension terminated when the renewal was denied.");
        }
        if not applicant.renewal_pending {
            return _fail(cid, "The renewal request is no longer pending, so no extension runs.");
        }
        if elapsed <= clause.param_days {
            return _pass(
                cid,
                f"Day {elapsed} of the {clause.param_days}-day automatic extension - still covered."
            );
        }
        return _fail(
            cid,
            f"Renewal still pending on day {elapsed}, but the automatic extension caps at "
            + f"{clause.param_days} days. Work authorization lapsed {elapsed - clause.param_days} days ago."
        );
    }

    return _unknown(cid, f"No deterministic test is registered for key '{clause.test_key}'.");
}
