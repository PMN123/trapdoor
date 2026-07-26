"""Trapdoor engine - the pinned 8 CFR 274a.13 snapshot and the seeded graph.

BLIND ZONE. Everything in this file describes the regulation **as it stood on
2022-01-01**. Nothing here may reference the May 2022 temporary final rule
(87 FR 26614), the December 2024 permanent rule, or the October 2025 removal.
Those are the answer key and belong only to the post-freeze Grader.

`ensure_graph()` is idempotent: it is safe to call on every import, every test,
and every request. `jac run` persists the root graph in `.jac/`, so a seeder
that appends unconditionally would double the clause ladder on every restart.
"""

import hashlib;
import from engine.policy {
    Applicant, CaseBook, Clause, Contains, Guards, Holds, Invariant,
    Ledger, Policy, Precedes, Source, Sourced, Verdict
}

glob EAD_POLICY_ID: str = "8cfr274a13";
glob EAD_SNAPSHOT_DATE: str = "2022-01-01";
glob EAD_CITATION: str = "8 CFR 274a.13";
glob EAD_SOURCE_URL: str = "https://www.ecfr.gov/api/versioner/v1/full/2022-01-01/title-8.xml";

# Hand-transcribed condensed extract of the operative conditions, taken from the
# 2022-01-01 text. It is a working extract, not a verbatim reproduction of the
# whole section - `Source.provenance_note` says so on screen, and P2's ingester
# replaces it with the sanitised eCFR body without any engine change.
glob EAD_SOURCE_BODY: str =
    "8 CFR 274a.13 - Application for employment authorization.\n"
    + "(d) Automatic extension of Employment Authorization Documents (EADs).\n"
    + "(1) An expiring EAD, and any employment authorization it evidences, is\n"
    + "    automatically extended for a period not to exceed 180 days from the\n"
    + "    date of expiration, provided that:\n"
    + "    (i)   the renewal request is filed under a category designated as\n"
    + "          eligible for the automatic extension;\n"
    + "    (ii)  the renewal request is filed under the same category shown on\n"
    + "          the face of the expiring EAD;\n"
    + "    (iii) the renewal request was properly filed before the EAD expired; and\n"
    + "    (iv)  the alien's eligibility for employment authorization continues\n"
    + "          beyond the expiration of the EAD and no independent adjudication\n"
    + "          of the underlying eligibility is a prerequisite.\n"
    + "(3) The automatic extension terminates on the earlier of: the date USCIS\n"
    + "    denies the renewal request, or the end of the 180-day period.\n";

glob EAD_PROVENANCE_NOTE: str =
    "Hand-transcribed condensed extract of the operative conditions, pinned at "
    + "2022-01-01 so the proposing agent cannot see any later amendment. "
    + "Ingest mode HAND_EXTRACT: the text carries no XML, so no XREF/EFFDNOTE/CITA "
    + "elements were present to strip and the stripped count is honestly 0. "
    + "When the sanitised ingester artifact lands, ingest_mode becomes INGESTED "
    + "and the real removal count is displayed here.";


"""Rebuild the SHA-256 of the pinned body. Shown on screen so the source can be checked, not trusted."""
def source_hash -> str {
    return hashlib.sha256(EAD_SOURCE_BODY.encode("utf-8")).hexdigest();
}


"""Seed the policy, its clause ladder, its invariants and the control pack. Idempotent."""
def ensure_graph -> Policy {
    for existing in [root --> [?:Policy]] {
        if existing.policy_id == EAD_POLICY_ID and existing.version == EAD_SNAPSHOT_DATE {
            return existing;
        }
    }

    policy = (root ++> Policy(
        policy_id=EAD_POLICY_ID,
        title="Automatic extension of Employment Authorization Documents",
        citation=EAD_CITATION,
        version=EAD_SNAPSHOT_DATE
    )) as Policy;

    policy +>:Sourced:+> Source(
        citation=EAD_CITATION,
        snapshot_date=EAD_SNAPSHOT_DATE,
        source_url=EAD_SOURCE_URL,
        body=EAD_SOURCE_BODY,
        ingest_mode="HAND_EXTRACT",
        stripped_elements=["XREF", "EFFDNOTE", "CITA"],
        stripped_count=0,
        provenance_note=EAD_PROVENANCE_NOTE,
        body_sha256=source_hash()
    );

    _ = _seed_clauses(policy);
    _ = _seed_invariants(policy);
    _ = _seed_control_pack();
    root ++> Ledger();

    return policy;
}


"""Create the five clauses in precedence order and chain them with `Precedes` edges."""
def _seed_clauses(policy: Policy) -> list[Clause] {
    made: list[Clause] = [];

    made.append(Clause(
        clause_id="C1",
        citation="8 CFR 274a.13(d)(1)(i)",
        heading="Category eligible for automatic extension",
        precedence=1,
        test_key="category_eligible",
        text="The renewal request must be filed under a category designated as eligible "
            + "for the automatic extension of the expiring EAD."
    ));
    made.append(Clause(
        clause_id="C2",
        citation="8 CFR 274a.13(d)(1)(ii)",
        heading="Renewal in the same category",
        precedence=2,
        test_key="same_category_renewal",
        text="The renewal request must be filed under the same category shown on the face "
            + "of the expiring Employment Authorization Document."
    ));
    made.append(Clause(
        clause_id="C3",
        citation="8 CFR 274a.13(d)(1)(iii)",
        heading="Timely filing before expiration",
        precedence=3,
        test_key="timely_filing",
        text="The renewal request must have been properly filed before the expiration date "
            + "printed on the expiring EAD."
    ));
    made.append(Clause(
        clause_id="C4",
        citation="8 CFR 274a.13(d)(1)(iv)",
        heading="Continuing underlying eligibility",
        precedence=4,
        test_key="continuing_eligibility",
        text="Eligibility for employment authorization must continue beyond the expiration "
            + "of the EAD, with no independent adjudication of the underlying eligibility "
            + "required as a prerequisite."
    ));
    made.append(Clause(
        clause_id="C5",
        citation="8 CFR 274a.13(d)(3)",
        heading="Bounded 180-day automatic extension",
        precedence=5,
        test_key="extension_window",
        param_days=180,
        text="The automatic extension runs for a period not to exceed 180 days from the "
            + "expiration date, and terminates on the earlier of a denial of the renewal "
            + "request or the end of that period."
    ));

    for clause in made {
        policy +>:Contains:+> clause;
    }
    for i in range(len(made) - 1) {
        made[i] +>:Precedes:+> made[i + 1];
    }
    return made;
}


"""Seed the properties any proposed repair has to preserve."""
def _seed_invariants(policy: Policy) -> list[Invariant] {
    made: list[Invariant] = [];

    made.append(Invariant(
        invariant_id="I1",
        kind="CONTINUITY",
        heading="Authorization must not lapse while a timely renewal is pending",
        statement="A worker who filed a timely renewal in an extension-eligible category, "
            + "and whose underlying eligibility continues, must not lose work authorization "
            + "solely because the agency has not finished adjudicating the renewal."
    ));
    made.append(Invariant(
        invariant_id="I2",
        kind="SATISFIABILITY",
        heading="Every clause must be passable by someone",
        statement="Each clause in the ladder must be satisfied by at least one applicant in "
            + "the control pack. A condition nobody can satisfy is a drafting defect, not a standard."
    ));
    made.append(Invariant(
        invariant_id="I3",
        kind="ANTI_FRAUD",
        heading="Untimely and ineligible filings stay denied",
        statement="An applicant who filed after expiration, or whose category is not eligible "
            + "for the automatic extension, must remain DENIED under every proposed repair."
    ));

    for inv in made {
        policy +>:Guards:+> inv;
    }
    return made;
}


"""Seed the deterministic control pack. Each case pins the historical outcome it must reproduce."""
def _seed_control_pack -> CaseBook {
    book = (root ++> CaseBook()) as CaseBook;

    cases: list[Applicant] = [
        # The defect. Filed early, fully eligible, renewal still pending on day 195 -
        # past the 180-day cap. The historical answer is DENIED, and that is the trapdoor.
        Applicant(
            case_id="C-001",
            label="Timely renewal still pending on day 195",
            category="c09",
            renewal_category="c09",
            ead_expires_on="2021-09-01",
            renewal_filed_on="2021-07-15",
            as_of="2022-03-15",
            control_kind="GAP_VICTIM",
            expected_verdict=Verdict.DENIED,
            notes="Did everything right and still lost work authorization while waiting on the agency."
        ),
        Applicant(
            case_id="C-002",
            label="Timely renewal pending on day 75",
            category="c09",
            renewal_category="c09",
            ead_expires_on="2021-11-01",
            renewal_filed_on="2021-09-10",
            as_of="2022-01-15",
            control_kind="INSIDE_WINDOW",
            expected_verdict=Verdict.ELIGIBLE,
            notes="Inside the 180-day extension - must stay eligible under any repair."
        ),
        Applicant(
            case_id="C-003",
            label="Renewal filed 19 days after expiration",
            category="c09",
            renewal_category="c09",
            ead_expires_on="2021-08-01",
            renewal_filed_on="2021-08-20",
            as_of="2021-10-01",
            control_kind="UNTIMELY_FILING",
            expected_verdict=Verdict.DENIED,
            notes="Anti-fraud control - must stay denied under any repair."
        ),
        Applicant(
            case_id="C-004",
            label="Category not eligible for automatic extension",
            category="c33",
            renewal_category="c33",
            ead_expires_on="2021-10-01",
            renewal_filed_on="2021-06-01",
            as_of="2021-11-15",
            control_kind="INELIGIBLE_CATEGORY",
            expected_verdict=Verdict.DENIED,
            notes="Anti-fraud control - must stay denied under any repair."
        ),
        Applicant(
            case_id="C-005",
            label="Renewal filed under a different category",
            category="c09",
            renewal_category="c08",
            ead_expires_on="2021-10-01",
            renewal_filed_on="2021-08-01",
            as_of="2021-11-15",
            control_kind="CATEGORY_SWITCH",
            expected_verdict=Verdict.DENIED,
            notes="Anti-fraud control - must stay denied under any repair."
        ),
        Applicant(
            case_id="C-006",
            label="Continuing eligibility not recorded",
            category="c09",
            renewal_category="c09",
            ead_expires_on="2021-12-01",
            renewal_filed_on="2021-10-01",
            as_of="2022-01-05",
            continuing_eligibility="unknown",
            control_kind="INDETERMINATE",
            expected_verdict=Verdict.NEEDS_REVIEW,
            notes="Unknown facts resolve to NEEDS_REVIEW - never to silent approval or denial."
        ),
        Applicant(
            case_id="C-007",
            label="EAD still inside its printed validity",
            category="c09",
            renewal_category="c09",
            ead_expires_on="2022-06-01",
            renewal_filed_on="2021-12-15",
            as_of="2022-01-10",
            control_kind="STILL_VALID",
            expected_verdict=Verdict.ELIGIBLE,
            notes="Baseline eligible case - must stay eligible under any repair."
        )
    ];

    for applicant in cases {
        book +>:Holds:+> applicant;
    }
    return book;
}
