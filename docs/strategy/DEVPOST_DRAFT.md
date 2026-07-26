# Devpost Draft

_This is pre-event copy planning. Rewrite it after the build so every claim exactly matches the working project._

## Project name

TRAPDOOR

## Tagline

Unit tests for rules that govern people.

## One-line description

TRAPDOOR turns policies into executable Jac graphs, finds reproducible human counterexamples, proposes narrow repairs, and reruns the graph to prove whether those repairs work.

## Inspiration

Software is tested against edge cases before release. Policies controlling aid and access are often discovered to have edge cases only after a real person falls through them.

TRAPDOOR asks a software-engineering question about policy design:

> What if every harmful edge case became a failing regression test before the rule shipped?

## What it does

For the hackathon demonstration, TRAPDOOR loads a fictional emergency-relief policy and a declared invariant: a verified resident displaced by the fire should have a valid path to relief.

It then:

1. represents clauses, evidence, applicants, exceptions, and decisions as a typed graph;
2. lets an autonomous red-team choose boundary cases and invoke deterministic walker tools;
3. returns a minimal failing applicant with the exact clause path;
4. proposes a narrow policy repair;
5. reruns legitimate and adversarial cases;
6. visualizes the before/after execution trace.

The central counterexample is deliberately human and legible: a displaced resident cannot provide the proof-of-address documents the fire destroyed.

## How we built it

_Replace this section with the shipped architecture._

Planned Jac-native components:

- typed nodes and edges for the policy topology;
- deterministic walkers for applicant evaluation and audit;
- `by llm()` typed extraction and red-team planning;
- walker-backed tools in an observable agent loop;
- graph-rooted persistence;
- compiler-generated full-stack communication;
- an interface that animates the actual visited node IDs.

The safety boundary is intentional: the LLM proposes structured drafts, test cases, and repairs; deterministic Jac walkers compute and verify policy outcomes.

## Challenges

_Use only challenges actually encountered. Likely candidates:_

- keeping LLM extraction within a strict typed schema;
- minimizing a generated failure into a simple reproducible case;
- making traversal visible without overwhelming the viewer;
- preserving deterministic demo behavior under model latency;
- adapting to current Jac syntax and fast-moving releases.

## Accomplishments

_Replace with measured facts. Examples of acceptable formats:_

- Built `[N]` typed node types and `[N]` edge types.
- Implemented `[N]` deterministic walkers.
- Tested `[N]` synthetic applicants.
- Found a counterexample in `[N]` agent iterations.
- Produced a source-linked trace of `[N]` clauses.
- Reran the complete regression suite in `[N]` milliseconds.

Do not invent metrics.

## What we learned

Possible conclusion, if supported:

> Jac's graph is not merely storage or visualization here. The graph is the policy, and walkers are its execution semantics. That makes every decision inspectable and every counterexample replayable.

## What’s next

- human confirmation of policy extraction;
- additional invariant types;
- versioned policy regression suites;
- representative, institution-approved scenario data;
- exportable audit reports;
- human approval workflows for all proposed repairs.

## Safety and scope statement

The demonstration policy and applicants are fictional. TRAPDOOR is a design and testing aid, not legal advice, an eligibility authority, or an automated policy publisher.

## Intended tracks

Confirmed 26 July: **pick one main track**, then select any special awards the project also fits.
Special awards are judged separately, so both can be won.

**Main track — Agentic AI** ($2,000 / $1,000). The only main-track selection. Depth of Agentic
Behavior is the criterion Trapdoor maximises: an unbounded generated case space, `Attempt` nodes as
memory across iterations, `by llm(tools=[...])` driving a real planning loop, and a branch that
**rejects** the model's own proposed patch.

**Special awards**

- **Best Use of Jac** ($400) — *"the team that hammers hardest on Jac."* Genuine: the OSP graph *is*
  the domain model, walkers *are* the decision logic, the UI is `.cl.jac`, and there is no TypeScript
  in the repo. Delete the graph and there is no product.
- **AI for Defense** ($500, must use Jac) — genuine, framed honestly. Trapdoor tests whether a rule
  set is satisfiable *before* it governs anyone. Defense is among the most regulation-dense domains
  that exists, and **the FAR and DFARS live in CFR Title 48 — the same eCFR API this project already
  ingests.** Point the ingester at a different title and the engine is unchanged. That is the entire
  claim: no invented weapons angle, nothing reskinned, one concrete extension a judge can check.
- **Best JacHammer** ($400) — **select.** The official rubric states the highest Use of Jac score
  also wins this award, so it follows directly from the 40% criterion. (The track page describes it
  instead as a jachammer.ai tool award; the rubric is later and more specific, and the required
  action is the same either way.)

Not selected: **Social Impact** and **Fintech/Open**. Only one main track is permitted, Agentic AI is
both the highest prize and the closest fit, and Trapdoor's user is institutional (agency rulemakers,
legislative staff) — a weaker Social Impact frame than that track deserves.

Apply the load-bearing test before selecting anything: if the feature backing a track claim could be
removed without breaking the demo, the claim is decoration and does not get made.

## Required links checklist

- [ ] Public implementation GitHub repository
- [ ] Exactly 1:30 demo video
- [ ] Project description
- [ ] Explanation of meaningful Jac/Jaseci usage
- [ ] Accurate team list — **both members added on Devpost**, both registered on Luma, both checked in
- [ ] Genuine track selection — one main track (Agentic AI), special awards per the section above
- [ ] Jac repository starred

## Final claim audit

Before submission, challenge every sentence:

- Does the live build demonstrably do this?
- Can the judges reproduce it?
- Does the repository contain the claimed Jac implementation?
- Is every metric measured?
- Is every limitation stated honestly?

