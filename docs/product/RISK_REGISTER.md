# Trapdoor Risk Register

## Release gates

The demo is shippable only when:

1. A saved test case replays to the same outcome and clause order.
2. The showcased counterexample can be minimized and reproduced without an LLM call.
3. A broad repair visibly fails an abuse regression.
4. The accepted repair passes the complete fixed regression pack.
5. The experience still completes with cached LLM proposals.

## Ranked risks

| Priority | Failure mode | Early signal | Mitigation and demo proof |
|---|---|---|---|
| P0 | Judges see an LLM wrapper rather than Jac-native work | Most screen time is chat or generated prose | Lead with the live graph, walker path, typed relationships, and deterministic replay; explain exactly what `by llm()` may and may not do |
| P0 | Model invents a clause, fact, or legal conclusion | Output cannot cite an existing node ID | Reject unknown IDs at the boundary; use a curated fictional policy; display source-addressed traces only |
| P0 | A repair helps the victim by opening a fraud path | Target case turns green but abuse cases also turn green | Require full regression before activation; deliberately demo a rejected broad patch |
| P0 | Live model latency, quota, or network failure breaks the story | Tool call exceeds the rehearsal budget | Cache one valid scenario and two repair candidates; deterministic walkers and graph animation remain live |
| P1 | Graph traversal order changes the outcome | Identical cases produce different traces | Define explicit precedence and stable ordering; snapshot expected paths for all six cases |
| P1 | Policy translation becomes the entire project | Team is debugging free-form ingestion after the core evaluator deadline | Ship a curated graph first; cut arbitrary paste/compilation before touching the evaluator |
| P1 | Jac or `by llm()` syntax changes underneath the build | Tutorial snippets fail against the installed toolchain | Pin an exact tested Jac release or commit; verify one vertical slice before expanding; record the known-good command |
| P1 | Frontend graph is unreadable or visually noisy | Judge cannot identify the failing clause in five seconds | Render only the active neighborhood; dim unvisited nodes; reserve color for before/after outcomes |
| P1 | “Fairness” claim is vague or unverifiable | Finding is persuasive prose but lacks an expected result | Encode one explicit invariant and expected outcomes in fixed test nodes |
| P2 | Concept is mistaken for legal advice or real eligibility automation | Copy suggests production decisions about real people | Use fictional policy and synthetic applicants; label the product a pre-deployment testing instrument |
| P2 | Scope expands into multi-agent theater | More agents exist than meaningful deterministic tests | Keep two bounded LLM roles; spend remaining time on traces, regressions, and rehearsal |
| P2 | Past-winner collision weakens originality | Pitch sounds like benefits navigation, fraud scoring, or generic agent orchestration | Frame the artifact as a minimal human counterexample plus regression-tested rule repair, not applicant assistance |

Competition framing and constraints should be checked against the [SF guide and rules](https://jachacks.org/sf-guide/#rules), with collision checks against the official [Spring showcase](https://jachacks.org/spring/) and [Winter showcase](https://jachacks.org/winter/).

## Version-risk policy

Jac is active software, so architecture notes must not assume an unverified API surface.

- Pin the exact locally proven version or repository commit; do not develop against a floating latest release.
- Prove the smallest vertical slice first: one graph, one deterministic walker, one `by llm()` tool call, one UI trace.
- Keep model responses behind one strict schema and a tiny allowed-tool surface.
- Save the expected graph fixture and six regression outcomes independently of model-generated text.
- Rehearse from a clean environment before feature freeze.
- If a desired Jac feature is unstable, simplify the experience while retaining graph state and walkers; do not replace them with an unrelated framework.

Primary version sources: [Jac repository](https://github.com/jaseci-labs/jac) and [Jac releases](https://github.com/jaseci-labs/jac/releases).

## Ruthless cut order

Cut from the top of this list at the first schedule warning:

1. Animated transitions and decorative graph physics.
2. Live arbitrary policy ingestion.
3. Automatic clause extraction.
4. More than six applicants or one policy.
5. Multiple repair rounds.
6. Additional invariants.
7. User accounts, persistence across teams, exports, and deployment polish.

Never cut the deterministic evaluator, visited-clause trace, minimal counterexample, abuse regression, accepted/rejected patch distinction, or visible Jac graph. Those are the product and the technical proof.

## Failure semantics

| Condition | Product behavior |
|---|---|
| Invalid LLM schema | Reject, log a concise reason, and offer the cached candidate |
| Unknown clause/evidence ID | Reject without mutating the active graph |
| Contradictory applicant facts | Return `needs review` and show the conflicting nodes |
| Traversal cycle without an explicit terminal | Stop at a bounded depth and mark the policy invalid |
| Regression disagreement | Keep the baseline active and show the first failing trace |
| Missing model/network | Continue deterministic replay and disclose that the proposal is cached |

