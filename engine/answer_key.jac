"""Trapdoor - the post-2022 answer key. POST-FREEZE ONLY.

This is the only module in the repository that knows what happened after
2022-01-01, and that is the entire point of it existing separately.

The isolation rule, stated plainly: **nothing in the blind zone imports this
file.** Not `engine/ead_2022.jac`, not `engine/clauses.jac`, not
`engine/repair.jac`, and none of the walker-backed tools handed to the model
in `engine_core.jac`. `engine_core.jac` imports exactly one function from here - `reveal` -
and the view type it returns, so no answer-key string appears anywhere in
the file that defines the agent's tool grant. `engine_core.test.jac` greps every
LLM-visible surface for these strings, so the boundary is checked rather
than promised.

Ground truth is the published rule itself, not a recollection of it. Every value
below was read off the GPO print of 87 FR 26614:
https://www.govinfo.gov/content/pkg/FR-2022-05-04/pdf/2022-09539.pdf
The filing window in particular runs to **26 October 2023** - the last day of the
18-month period beginning 4 May 2022 - and an earlier version of this file said
2022, understating the reach of the rule by a full year.

`reveal` is also the gate. Called locked, it returns a view with every
answer-key field blank and a reason - a refusal must not leak the thing it
is refusing to show. It takes the sealed proposal as a `ProposalFacts`
declared over in `engine/policy.jac`, which is a blind-zone module: every
field on it is a fact about Trapdoor's own candidate, so the carrier type can
be imported from the blind side without anything travelling the wrong way.

**Grading is four-dimensional and it is not a pass.** An earlier version of
this file compared one number, found 540 on both sides, and reported a scope
match as well. That was wrong about what DHS actually did. The published rule
did not raise the 180 in (d)(1) or (d)(3). It added a *new temporary*
paragraph (d)(5) that overrode them for a bounded set of applicants, retained
(d)(1) in full, gated the increase behind a filing window, and reached
backwards to resume authorization for people whose extension had already
lapsed. Trapdoor proposed none of the last three. The parameter and the
eligibility mechanism agree; the codification and the temporal scope do not,
and this module says so on every surface rather than rounding a partial match
up to a hit.
"""

import from engine.policy { ProposalFacts }

# --------------------------------------------------------------------------
# The wire shape. Declared here rather than in engine_core.jac so that engine_core.jac
# never has to spell out a single one of the values below.
# --------------------------------------------------------------------------

obj AnswerKeyView {
    has unlocked: bool;
    has lock_reason: str;
    has citation: str;
    has published_on: str;
    has title: str;
    has summary: str;
    has amended_param_days: int;
    has proposed_param_days: int;
    has proposed_clause_id: str;
    has parameter_match: bool;
    has scope_match: bool;
    has comparison: str;
    has claim_label: str;
    has caveat: str;
    has proposal_sha256: str;
    # --- The four graded dimensions, reported separately so nobody has to
    # --- infer a partial match from a single boolean.
    has eligibility_mechanism_match: bool;
    has codification_match: bool;
    has temporal_scope_match: bool;
    has matched: list[str];
    has missed: list[str];
    # --- What each side actually did, so the grade can be checked.
    has amended_paragraph: str;
    has proposed_paragraph: str;
    has amendment_mechanism: str;
    has amendment_filing_window: str;
    has amendment_resumes_lapsed: bool;
    has proposal_origin: str;
    has blinding_mode: str;
}

# --------------------------------------------------------------------------
# What actually happened. Sealed until a proposal is accepted and hashed.
# --------------------------------------------------------------------------

glob AK_CITATION: str = "87 FR 26614";
glob AK_PUBLISHED_ON: str = "2022-05-04";
glob AK_TITLE: str =
    "Temporary Increase of the Automatic Extension Period of Employment "
    + "Authorization and Documentation for Certain Renewal Applicants";
glob AK_PARAM_DAYS: int = 540;
glob AK_TARGET_CLAUSE_TEST_KEY: str = "extension_window";

# The structural facts the comparison is graded against. Each one is a thing
# DHS did that Trapdoor either did or did not do.
glob AK_AMENDED_PARAGRAPH: str = "8 CFR 274a.13(d)(5)";
glob AK_MECHANISM: str =
    "Added a new temporary paragraph (d)(5) which, notwithstanding (d)(1) and "
    + "(d)(3), increased the automatic extension by up to a further 360 days to a "
    + "total of up to 540 days. The 180-day figure in (d)(1) and (d)(3) was left "
    + "standing in the text - the increase overrode it rather than replacing it.";
glob AK_RETAINED_D1: bool = True;
glob AK_IS_TEMPORARY: bool = True;
glob AK_FILING_WINDOW: str =
    "Renewal applications properly filed on or before 2023-10-26 - the last day of "
    + "the 18-month period that began on 2022-05-04 - including applications filed "
    + "before 2022-05-04 that were still pending on that date.";
glob AK_RESUMES_LAPSED: bool = True;

glob AK_SUMMARY: str =
    "On 4 May 2022 the Department of Homeland Security published a temporary "
    + "final rule. It did not change the 180-day figure in 8 CFR 274a.13(d)(1) or "
    + "(d)(3). Instead it added a new temporary paragraph (d)(5) which, "
    + "notwithstanding those paragraphs, increased the automatic extension by up "
    + "to a further 360 days - a total of up to 540 days from the expiration date "
    + "printed on the Employment Authorization Document. The increase was bounded "
    + "by a filing window rather than granted generally: it reached every eligible "
    + "renewal applicant who properly filed a renewal application on or before 26 "
    + "October 2023 - the last day of the 18-month period that began on 4 May 2022 "
    + "- including applications filed before 4 May 2022 that were still pending on "
    + "that date. The eligibility conditions of (d)(1) were retained in full - "
    + "the renewal still had to be properly filed before expiration, in the same "
    + "category, by a class whose eligibility continues and whose category needs "
    + "no prerequisite adjudication. DHS also reached backwards: for renewal "
    + "applicants whose 180-day extension had already run out, employment "
    + "authorization and documentation resumed on 4 May 2022 and ran for the "
    + "remainder of the up-to-540-day period. DHS gave the reason directly - "
    + "renewal processing times had grown long enough that people who had "
    + "complied were losing their work authorization while they waited.";

glob AK_CLAIM_LABEL: str = "one historical retrodiction";
glob AK_BLINDING_MODE: str = "SOURCE_BLIND";

# --------------------------------------------------------------------------
# The caveat, in fixed paragraphs plus two derived ones.
#
# The fixed paragraphs are true of the experiment's *design* and hold whatever
# the grade turns out to be. The two derived paragraphs are assembled in
# `reveal` from the four computed booleans, because a caveat that hardcodes
# which dimensions agreed is a caption, not a finding - and it goes stale the
# moment the model drafts a different number. An earlier version of this file
# stated flatly that "the parameter and the eligibility mechanism agree" while
# the live 240-day draft made that false on the very same screen.
# --------------------------------------------------------------------------

glob AK_CAVEAT_OPENING: str =
    "This is one case. There is no denominator behind it, so it is not an "
    + "accuracy figure, not a hit rate, and not evidence that the method "
    + "generalises.";

glob AK_CAVEAT_BLINDING_HEAD: str =
    "Read the blinding precisely: this is a SOURCE-BLIND experiment, not a "
    + "training-cutoff-blind one. What is controlled is the corpus and the tool "
    + "grant - the pinned text is 8 CFR 274a.13 as it stood on 2022-01-01, and no "
    + "tool the proposing agent holds can reach the Federal Register, the eCFR, or "
    + "any material later than that date. What is NOT controlled is the language "
    + "model's training data, which very likely already contains the 2022 rule.";

glob AK_CAVEAT_BLINDING_TAIL: str =
    "No claim made here depends on the answer to that. Check proposal_origin: it "
    + "says whether the staged proposal came from the model or from the "
    + "hand-written cached fallback, and the freeze digest covers that field.";

glob AK_CAVEAT_DETERMINISTIC: str =
    "The deterministic half is what carries weight, and no model touched it: the "
    + "counterexample, its 1-minimal reduction, the regression that rejects the "
    + "overbroad repair by naming the control it lets through, and the freeze taken "
    + "before this text was reachable.";


"""One graded line, ready to render."""
def _line(label: str, detail: str) -> str {
    return f"{label}: {detail}";
}


"""A list of dimension names as one English clause: 'a', 'a and b', 'a, b and c'."""
def _names(labels: list[str]) -> str {
    if len(labels) == 0 {
        return "";
    }
    if len(labels) == 1 {
        return labels[0];
    }
    if len(labels) == 2 {
        return f"{labels[0]} and {labels[1]}";
    }
    head = ", ".join(labels[:len(labels) - 1]);
    return f"{head} and {labels[len(labels) - 1]}";
}


"""'agrees' for one dimension, 'agree' for several. Grammar is not decoration here."""
def _agrees(labels: list[str]) -> str {
    return "agrees" if len(labels) == 1 else "agree";
}


"""'does' for one dimension, 'do' for several."""
def _does(labels: list[str]) -> str {
    return "does" if len(labels) == 1 else "do";
}


"""Open a sentence with a clause that begins on a lowercase dimension name."""
def _open(text: str) -> str {
    if text == "" {
        return "";
    }
    return text[0].upper() + text[1:];
}


"""Open the answer key, or refuse without leaking it.

**Pinned `sv`, and that is a blinding rule rather than a build detail.** Once
`engine_core.jac` carries a client codespace the compiler starts placing declarations,
and reference propagation would happily pull this module's globals into the
JavaScript bundle - which would ship 87 FR 26614, its summary and its filing
window to the browser, readable in devtools before anything is frozen. `sv`
says this function and everything it reaches stay on the server. Only
`AnswerKeyView` crosses the wire, and only as the return value of the gated
`reveal_answer_key` endpoint: the shape travels, the strings do not.

Every answer-key field is left blank when `unlocked` is False. A refusal that
quietly filled in the citation would defeat the freeze it is enforcing.

The proposal's own structural facts are passed in rather than assumed, so the
grade is computed from what was actually staged and frozen. If a future
candidate did carry a sunset and a filing window, `temporal_scope_match` would
move on its own - it is a comparison, not a constant.
"""
sv def reveal(unlocked: bool, lock_reason: str, proposal: ProposalFacts) -> AnswerKeyView {
    if not unlocked {
        return AnswerKeyView(
            unlocked=False,
            lock_reason=lock_reason,
            citation="",
            published_on="",
            title="",
            summary="",
            amended_param_days=0,
            proposed_param_days=0,
            proposed_clause_id="",
            parameter_match=False,
            scope_match=False,
            comparison="",
            claim_label="",
            caveat="",
            proposal_sha256="",
            eligibility_mechanism_match=False,
            codification_match=False,
            temporal_scope_match=False,
            matched=[],
            missed=[],
            amended_paragraph="",
            proposed_paragraph="",
            amendment_mechanism="",
            amendment_filing_window="",
            amendment_resumes_lapsed=False,
            proposal_origin="",
            blinding_mode=""
        );
    }

    proposed_param_days = proposal.param_days;
    proposed_clause_id = proposal.clause_id;
    proposed_clause_citation = proposal.clause_citation;
    proposed_filing_window = proposal.filing_window;

    # 1. The number itself.
    parameter_match = proposed_param_days == AK_PARAM_DAYS;

    # 2. The eligibility mechanism: did the proposal leave the (d)(1)
    #    conditions in force, as the published rule did? `bypasses_predecessors`
    #    being False is exactly that, and it is the field the evaluator's
    #    overlay reads - so this is graded against executed behaviour rather
    #    than against what the proposed text says about itself.
    eligibility_mechanism_match = AK_RETAINED_D1 and not proposal.bypasses_predecessors;

    # 3. Codification: DHS added a new temporary paragraph and left the old
    #    text standing. A proposal that rewrites the termination paragraph in
    #    place reaches a similar result by a different instrument, and that is
    #    a miss - the drafting move is part of the answer, not decoration.
    #    `same_subject` is tracked separately because it is the part that DOES
    #    line up: both changes are about the automatic-extension window.
    same_subject = proposal.clause_test_key == AK_TARGET_CLAUSE_TEST_KEY;
    codification_match = same_subject and proposed_clause_citation == AK_AMENDED_PARAGRAPH;

    # 4. Temporal scope: temporary vs permanent, bounded by a filing window vs
    #    not, and reviving already-lapsed authorizations vs not.
    window_match = (proposed_filing_window != "") == (AK_FILING_WINDOW != "");
    temporal_scope_match = proposal.is_temporary == AK_IS_TEMPORARY
        and window_match
        and proposal.resumes_lapsed_authorizations == AK_RESUMES_LAPSED;

    # The single legacy boolean now means what its name says: the whole scope,
    # not just the mechanism. It is False here, and that is the honest answer.
    scope_match = eligibility_mechanism_match and codification_match and temporal_scope_match;

    matched: list[str] = [];
    missed: list[str] = [];
    # The same four dimensions as short names, kept in step with the rendered
    # lines above. Every sentence of prose below is assembled from these two
    # lists, so the headline, the comparison and the caveat cannot disagree
    # with the booleans they are describing.
    matched_names: list[str] = [];
    missed_names: list[str] = [];

    if parameter_match {
        matched_names.append("the parameter");
        matched.append(_line(
            "parameter",
            f"proposed {proposed_param_days} days; the published rule reached the same "
                + f"total of up to {AK_PARAM_DAYS} days."
        ));
    } else {
        missed_names.append("the parameter");
        missed.append(_line(
            "parameter",
            f"proposed {proposed_param_days} days; the published rule reached up to "
                + f"{AK_PARAM_DAYS}."
        ));
    }

    if eligibility_mechanism_match {
        matched_names.append("the eligibility mechanism");
        matched.append(_line(
            "eligibility mechanism",
            "every (d)(1) condition was left in force by the proposal, and the published "
                + "rule retained (d)(1) in full."
        ));
    } else {
        missed_names.append("the eligibility mechanism");
        missed.append(_line(
            "eligibility mechanism",
            "the proposal waives conditions the published rule retained - (d)(1) stayed "
                + "in force under the real amendment."
        ));
    }

    if codification_match {
        matched_names.append("the drafting instrument");
        matched.append(_line("codification", f"both changes land in {AK_AMENDED_PARAGRAPH}."));
    } else {
        missed_names.append("the drafting instrument");
        subject_note = "Both changes address the same rule - the automatic-extension window "
            + "- so the miss is the drafting instrument, not the subject matter."
            if same_subject
            else "The proposal does not even address the automatic-extension window.";
        missed.append(_line(
            "codification",
            f"the proposal amends {proposed_clause_citation} in place; DHS left that "
                + f"paragraph standing and added a new temporary {AK_AMENDED_PARAGRAPH} "
                + f"that overrode it. {subject_note}"
        ));
    }

    if temporal_scope_match {
        matched_names.append("the temporal scope");
        matched.append(_line(
            "temporal scope",
            "temporary provision, filing window and treatment of already-lapsed "
                + "authorizations all line up."
        ));
    } else {
        missed_names.append("the temporal scope");
        proposal_shape = "temporary" if proposal.is_temporary else "permanent and open-ended";
        window_note = proposed_filing_window if proposed_filing_window != "" else "no filing window";
        lapsed_note = "revives already-lapsed authorizations"
            if proposal.resumes_lapsed_authorizations
            else "does not revive already-lapsed authorizations";
        missed.append(_line(
            "temporal scope",
            f"the proposal is {proposal_shape}, has {window_note}, and {lapsed_note}. The "
                + f"published rule was temporary, bounded by a filing window ({AK_FILING_WINDOW}) "
                + "and expressly resumed authorization for renewal applicants whose 180-day "
                + "extension had already run out."
        ));
    }

    headline = "PARTIAL MATCH";
    if len(missed) == 0 {
        headline = "MATCH";
    } elif len(matched) == 0 {
        headline = "MISS";
    }

    # The verdict sentence, and the caveat's closing paragraph, are both built
    # from the two name lists. Nothing below asserts that any particular
    # dimension agreed - that is exactly the bug this replaces.
    verdict_note: str = "";
    grading_note: str = "";
    attribution_note: str = "";
    if len(missed) == 0 {
        verdict_note = f"{_open(_names(matched_names))} all agree, and it is still one case "
            + "with no denominator behind it.";
        grading_note = f"Every graded dimension agrees: {_names(matched_names)}. Read them "
            + "one at a time rather than as a headline number - four dimensions lining up "
            + "on a single case is still a single case.";
    } elif len(matched) == 0 {
        verdict_note = f"{_open(_names(missed_names))} {_does(missed_names)} not agree, so "
            + "this is a miss rather than a near-hit.";
        grading_note = "And nothing agrees. Read the four graded dimensions, not the headline "
            + f"number: {_names(missed_names)} {_does(missed_names)} not line up.";
    } else {
        verdict_note = f"{_open(_names(matched_names))} {_agrees(matched_names)}. "
            + f"{_open(_names(missed_names))} {_does(missed_names)} not, and calling this a "
            + "hit would overstate what happened.";
        grading_note = "And the match is partial. Read the four graded dimensions, not the "
            + f"headline number: {_names(matched_names)} {_agrees(matched_names)}, "
            + f"{_names(missed_names)} {_does(missed_names)} not.";
    }

    # The attribution sentence is conditional on the parameter grade for the
    # same reason: on a run where the number did not match there is no
    # coincidence to attribute, and saying otherwise would be a fixed claim.
    if parameter_match {
        attribution_note = "The proposed parameter does match the published one, and that "
            + "match may be reasoning from the counterexample or may be recall - this "
            + "experiment cannot tell those two apart.";
    } else {
        attribution_note = "On this run the proposed parameter does not match the published "
            + "one, so there is no coincidence to attribute; had it matched, this experiment "
            + "still could not have told reasoning from recall.";
    }

    proposal_shape_note = "temporary" if proposal.is_temporary else "permanent";
    conditions_note = "every (d)(1) condition left in force"
        if eligibility_mechanism_match
        else "earlier (d)(1) conditions waived";

    comparison = f"{headline} on {len(matched)} of 4 graded dimensions. "
        + f"Trapdoor proposed up to {proposed_param_days} days on {proposed_clause_id} "
        + f"({proposed_clause_citation}), as a {proposal_shape_note} change with "
        + f"{conditions_note}. DHS reached up to {AK_PARAM_DAYS} days by a different "
        + f"instrument: a temporary {AK_AMENDED_PARAGRAPH} that overrode the existing "
        + "paragraphs for a bounded set of applicants and revived authorization for people "
        + f"whose extension had already lapsed. {verdict_note}";

    caveat = AK_CAVEAT_OPENING + "\n\n"
        + AK_CAVEAT_BLINDING_HEAD + " " + attribution_note + " " + AK_CAVEAT_BLINDING_TAIL
        + "\n\n"
        + AK_CAVEAT_DETERMINISTIC + "\n\n"
        + grading_note;

    return AnswerKeyView(
        unlocked=True,
        lock_reason="",
        citation=AK_CITATION,
        published_on=AK_PUBLISHED_ON,
        title=AK_TITLE,
        summary=AK_SUMMARY,
        amended_param_days=AK_PARAM_DAYS,
        proposed_param_days=proposed_param_days,
        proposed_clause_id=proposed_clause_id,
        parameter_match=parameter_match,
        scope_match=scope_match,
        comparison=comparison,
        claim_label=AK_CLAIM_LABEL,
        caveat=caveat,
        proposal_sha256=proposal.sha256,
        eligibility_mechanism_match=eligibility_mechanism_match,
        codification_match=codification_match,
        temporal_scope_match=temporal_scope_match,
        matched=matched,
        missed=missed,
        amended_paragraph=AK_AMENDED_PARAGRAPH,
        proposed_paragraph=proposed_clause_citation,
        amendment_mechanism=AK_MECHANISM,
        amendment_filing_window=AK_FILING_WINDOW,
        amendment_resumes_lapsed=AK_RESUMES_LAPSED,
        proposal_origin=proposal.origin,
        blinding_mode=AK_BLINDING_MODE
    );
}
