"""Trapdoor - the post-2022 answer key. POST-FREEZE ONLY.

This is the only module in the repository that knows what happened after
2022-01-01, and that is the entire point of it existing separately.

The isolation rule, stated plainly: **nothing in the blind zone imports this
file.** Not `engine/ead_2022.jac`, not `engine/clauses.jac`, not
`engine/repair.jac`, and none of the walker-backed tools handed to the model
in `main.jac`. `main.jac` imports exactly one symbol from here - `reveal` -
and the view type it returns, so no answer-key string appears anywhere in
the file that defines the agent's tool grant. `main.test.jac` greps every
LLM-visible surface for these strings, so the boundary is checked rather
than promised.

`reveal` is also the gate. Called locked, it returns a view with every
answer-key field blank and a reason - a refusal must not leak the thing it
is refusing to show.
"""

# --------------------------------------------------------------------------
# The wire shape. Declared here rather than in main.jac so that main.jac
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
glob AK_SUMMARY: str =
    "On 4 May 2022 the Department of Homeland Security published a temporary "
    + "final rule increasing the automatic extension period under 8 CFR 274a.13(d) "
    + "from up to 180 days to up to 540 days from the expiration date printed on "
    + "the Employment Authorization Document. It reached renewal applicants whose "
    + "applications were already pending on the effective date as well as those "
    + "filed during the covered window. The eligibility conditions in (d)(1) were "
    + "left standing: the renewal still had to be properly filed before "
    + "expiration, in the same category, by a class whose eligibility continues "
    + "and whose category needs no prerequisite adjudication. DHS gave the reason "
    + "directly - renewal processing times had grown long enough that people who "
    + "had complied were losing their work authorization while they waited.";

glob AK_CLAIM_LABEL: str = "one historical retrodiction";
glob AK_CAVEAT: str =
    "This is one case. There is no denominator behind it, so it is not an "
    + "accuracy figure, not a hit rate, and not evidence that the method "
    + "generalises. Trapdoor was blinded to every source later than 2022-01-01, "
    + "derived a parameter from a minimised counterexample, and the proposal was "
    + "frozen and hashed before this text was reachable. What that supports is a "
    + "single statement: on this rule, the engine proposed the change the agency "
    + "later made. Read it as one retrodiction and nothing wider.";


"""Open the answer key, or refuse without leaking it.

Every answer-key field is left blank when `unlocked` is False. A refusal that
quietly filled in the citation would defeat the freeze it is enforcing.
"""
def reveal(
    unlocked: bool,
    lock_reason: str,
    proposed_param_days: int,
    proposed_clause_id: str,
    proposed_clause_test_key: str,
    bypasses_predecessors: bool,
    proposal_sha256: str
) -> AnswerKeyView {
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
            proposal_sha256=""
        );
    }

    parameter_match = proposed_param_days == AK_PARAM_DAYS;
    # Scope matches when the proposal moved the same rule the amendment moved -
    # the termination cap - and left the (d)(1) conditions standing, which is
    # exactly what `bypasses_predecessors` being False means.
    scope_match = proposed_clause_test_key == AK_TARGET_CLAUSE_TEST_KEY
        and not bypasses_predecessors;

    if parameter_match and scope_match {
        comparison = f"Trapdoor proposed {proposed_param_days} days on "
            + f"{proposed_clause_id} with every (d)(1) condition left in force. The "
            + f"published rule set {AK_PARAM_DAYS} days on the same provision, also "
            + "leaving (d)(1) in force. Parameter and scope both agree.";
    } elif parameter_match {
        comparison = f"Trapdoor proposed the same {proposed_param_days}-day period the "
            + "published rule adopted, but not the same scope - the accepted patch does "
            + "not confine itself to the termination provision the amendment changed.";
    } else {
        comparison = f"Trapdoor proposed {proposed_param_days} days; the published rule "
            + f"adopted {AK_PARAM_DAYS}. The parameters differ, so this is a miss on the "
            + "number whatever else lines up.";
    }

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
        caveat=AK_CAVEAT,
        proposal_sha256=proposal_sha256
    );
}
