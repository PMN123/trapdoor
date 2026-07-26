"""Trapdoor engine - the pinned 8 CFR 274a.13 snapshot and the seeded graph.

BLIND ZONE. Everything in this file describes the regulation **as it stood on
2022-01-01**. Nothing here may reference any later amendment to it - not the
2022 rule, not the 2024 one, not the 2025 removal - by citation, date, or
parameter. Those belong to `engine/answer_key.jac` and to nothing else, which
is why this warning does not name them either: a blind-zone file that spells
out the answer in its own docstring is still a blind-zone file with the answer
in it.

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
glob EAD_SOURCE_URL: str =
    "https://www.govinfo.gov/content/pkg/CFR-2022-title8-vol1/pdf/"
    + "CFR-2022-title8-vol1-part274a.pdf";

# Paragraph (d) transcribed from the official GPO print edition of 8 CFR
# revised as of 1 January 2022 (the URL above), which is the authoritative
# text for T = 2022-01-01. This is the operative paragraph in full, not a
# paraphrase: the subparagraph numbering below is the numbering the section
# actually carries, and it is what the clause ladder cites.
#
# Note for anyone checking the citations against the source: paragraph
# (d)(1) has exactly THREE subparagraphs, (i) through (iii). There is no
# (d)(1)(iv). Subparagraph (iii) states two independent conditions in one
# sentence - continuing class eligibility, and no prerequisite adjudication
# of an underlying application - which is why clauses C3 and C4 share it.
glob EAD_SOURCE_BODY: str =
    "8 CFR 274a.13 - Application for employment authorization.\n"
    + "\n"
    + "(d) Renewal application - (1) Automatic extension of Employment\n"
    + "Authorization Documents. Except as otherwise provided in this chapter or\n"
    + "by law, notwithstanding 8 CFR 274a.14(a)(1)(i), the validity period of an\n"
    + "expiring Employment Authorization Document (Form I-766) and, for aliens\n"
    + "who are not employment authorized incident to status, also the attendant\n"
    + "employment authorization, will be automatically extended for an additional\n"
    + "period not to exceed 180 days from the date of such document's and such\n"
    + "employment authorization's expiration if a request for renewal on a form\n"
    + "designated by USCIS is:\n"
    + "\n"
    + "    (i) Properly filed as provided by form instructions before the\n"
    + "    expiration date shown on the face of the Employment Authorization\n"
    + "    Document, or during the filing period described in the applicable\n"
    + "    Federal Register notice regarding procedures for obtaining Temporary\n"
    + "    Protected Status-related EADs;\n"
    + "\n"
    + "    (ii) Based on the same employment authorization category as shown on\n"
    + "    the face of the expiring Employment Authorization Document or is for\n"
    + "    an individual approved for Temporary Protected Status whose EAD was\n"
    + "    issued pursuant to 8 CFR 274a.12(c)(19); and\n"
    + "\n"
    + "    (iii) Based on a class of aliens whose eligibility to apply for\n"
    + "    employment authorization continues notwithstanding expiration of the\n"
    + "    Employment Authorization Document and is based on an employment\n"
    + "    authorization category that does not require adjudication of an\n"
    + "    underlying application or petition before adjudication of the renewal\n"
    + "    application, including aliens described in 8 CFR 274a.12(a)(12)\n"
    + "    granted Temporary Protected Status and pending applicants for\n"
    + "    Temporary Protected Status who are issued an EAD under 8 CFR\n"
    + "    274a.12(c)(19), as may be announced on the USCIS Web site.\n"
    + "\n"
    + "(2) Terms and conditions. Any extension authorized under this paragraph\n"
    + "(d) shall be subject to any conditions and limitations noted in the\n"
    + "immediately preceding employment authorization.\n"
    + "\n"
    + "(3) Termination. Employment authorization automatically extended pursuant\n"
    + "to paragraph (d)(1) of this section will automatically terminate the\n"
    + "earlier of up to 180 days after the expiration date of the Employment\n"
    + "Authorization Document (Form I-766), or on the date USCIS denies the\n"
    + "request for renewal. Employment authorization granted under 8 CFR\n"
    + "274a.12(c)(8) and automatically extended pursuant to paragraph (d)(1) of\n"
    + "this section is further subject to the termination provisions of 8 CFR\n"
    + "208.7(b)(2).\n"
    + "\n"
    + "(4) Unexpired Employment Authorization Documents. An Employment\n"
    + "Authorization Document (Form I-766) that has expired on its face is\n"
    + "considered unexpired when combined with a Notice of Action (Form I-797C),\n"
    + "which demonstrates that the requirements of paragraph (d)(1) of this\n"
    + "section have been met.\n";

glob EAD_PROVENANCE_NOTE: str =
    "Paragraph (d) of 8 CFR 274a.13, transcribed from the GPO print edition of "
    + "8 CFR revised as of 1 January 2022 (see source_url) and pinned at that "
    + "date so the proposing agent cannot see any later amendment. The operative "
    + "text is reproduced in full; en dashes and typographic apostrophes are "
    + "normalised to ASCII, which is why body_sha256 hashes this transcription "
    + "and not the PDF. Scoped by hand to paragraph (d): the print edition's "
    + "amendment-citation block and its editorial and effective-date notes were "
    + "not transcribed. The internal cross-references that survive (8 CFR "
    + "274a.14, 274a.12, 208.7) are operative text rather than provenance "
    + "markup, and every one of them resolves to material predating 2022-01-01. "
    + "Ingest mode HAND_EXTRACT: stripped_count reports what the XML ingester "
    + "removed programmatically, so on a print-edition transcription it is "
    + "honestly 0. When the sanitised ingester artifact lands, ingest_mode "
    + "becomes INGESTED and the real removal count is displayed here.";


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


"""Create the five clauses in precedence order and chain them with `Precedes` edges.

The ladder follows the order the source itself uses: (d)(1)(i), then (ii),
then the two conditions (iii) states, then the (d)(3) termination rule.
C3 and C4 deliberately share the citation (d)(1)(iii) - that one subparagraph
carries two independent conditions, and splitting them is what lets the trace
name which of the two a case actually failed.
"""
def _seed_clauses(policy: Policy) -> list[Clause] {
    made: list[Clause] = [];

    made.append(Clause(
        clause_id="C1",
        citation="8 CFR 274a.13(d)(1)(i)",
        heading="Timely, proper filing before expiration",
        precedence=1,
        test_key="timely_filing",
        text="The request for renewal must be properly filed as provided by form "
            + "instructions before the expiration date shown on the face of the "
            + "Employment Authorization Document."
    ));
    made.append(Clause(
        clause_id="C2",
        citation="8 CFR 274a.13(d)(1)(ii)",
        heading="Renewal in the same category",
        precedence=2,
        test_key="same_category_renewal",
        text="The request for renewal must be based on the same employment authorization "
            + "category as shown on the face of the expiring Employment Authorization "
            + "Document."
    ));
    made.append(Clause(
        clause_id="C3",
        citation="8 CFR 274a.13(d)(1)(iii)",
        heading="Class eligibility continues past expiration",
        precedence=3,
        test_key="continuing_eligibility",
        text="The request for renewal must be based on a class of aliens whose eligibility "
            + "to apply for employment authorization continues notwithstanding expiration "
            + "of the Employment Authorization Document."
    ));
    made.append(Clause(
        clause_id="C4",
        citation="8 CFR 274a.13(d)(1)(iii)",
        heading="No prerequisite adjudication of an underlying application",
        precedence=4,
        test_key="no_prerequisite_adjudication",
        text="The request for renewal must be based on an employment authorization category "
            + "that does not require adjudication of an underlying application or petition "
            + "before adjudication of the renewal application."
    ));
    made.append(Clause(
        clause_id="C5",
        citation="8 CFR 274a.13(d)(3)",
        heading="Extension terminates at denial or 180 days",
        precedence=5,
        test_key="extension_window",
        param_days=180,
        text="Employment authorization automatically extended under paragraph (d)(1) "
            + "terminates on the earlier of up to 180 days after the expiration date of "
            + "the Employment Authorization Document, or the date USCIS denies the "
            + "request for renewal."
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
            label="Category needs an underlying application adjudicated first",
            category="c33",
            renewal_category="c33",
            ead_expires_on="2021-10-01",
            renewal_filed_on="2021-06-01",
            as_of="2021-11-15",
            control_kind="INELIGIBLE_CATEGORY",
            expected_verdict=Verdict.DENIED,
            notes="Filed early and in the same category, but the category fails the "
                + "(d)(1)(iii) no-prerequisite-adjudication condition. Anti-fraud "
                + "control - must stay denied under any repair."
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
