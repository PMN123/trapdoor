# Judge Q&A Battlecard

_Prepared before the event as pitch planning. Replace every placeholder with what the team actually ships._

## One-sentence answer

TRAPDOOR converts a policy into an executable Jac graph, autonomously finds a minimal human counterexample, proposes a narrow repair, and deterministically reruns the same graph to prove whether the repair works.

## “Isn’t this just a policy simulator?”

No. A simulator produces projected outcomes. TRAPDOOR produces a **minimal reproducible counterexample**:

- the exact applicant facts;
- the exact clauses traversed;
- the smallest fact change that triggers failure;
- the exact graph diff for a proposed repair;
- a repeatable regression result before and after that repair.

Its core artifact is a failing test with an execution trace, not a forecast.

## “Isn’t this the same as CivicMesh?”

CivicMesh helps a person navigate existing aid programs. TRAPDOOR helps the institution test and repair the rules themselves before those rules harm a person.

The distinction:

- CivicMesh asks, “How can this person navigate the current system?”
- TRAPDOOR asks, “Can we prove the current system violates its own intended outcome?”

## “Why does this need Jac?”

The product's central model is a persistent topology:

- policies, clauses, applicants, evidence, tests, and outcomes are typed nodes;
- requirements, exceptions, overrides, and support are typed edges;
- walkers are both the policy execution engine and the inspectable trace;
- `by llm()` supplies typed semantic extraction and tool-using test generation;
- public walkers become APIs for the same full-stack application.

In a conventional stack, the team would separately maintain an LLM schema, graph store, traversal engine, API layer, persistence layer, and UI contracts. In Jac, the demo's graph and its computation share one language model.

## “Where is the genuine agentic behavior?”

The red-team agent:

1. inspects uncovered policy regions;
2. chooses the next boundary condition to test;
3. calls deterministic tools that spawn graph walkers;
4. observes the returned trace;
5. remembers tested cases;
6. iterates until it finds a counterexample or exhausts its budget.

Show the tool calls and iteration log. Do not call a fixed sequence of deterministic walkers “AI agents.”

## “Is an LLM deciding who receives aid?”

No.

- The LLM may extract typed draft facts from the fictional policy.
- The LLM may propose test cases or a repair.
- Deterministic Jac traversal computes all decisions.
- A deterministic auditor accepts or rejects every proposed repair.

The trust boundary is deliberate: **the LLM proposes; Jac proves.**

## “How do you know the repair is safe?”

TRAPDOOR does not claim universal safety. It provides bounded evidence:

- the original failing case now passes;
- existing legitimate cases continue to pass;
- defined adversarial controls continue to fail;
- the changed clause and all affected paths are visible.

The honest claim is “this patch passes this explicit regression suite,” not “AI solved policy.”

## “Is this real law?”

No. The hackathon demonstration uses a clearly labeled fictional emergency-relief policy and synthetic applicants. This avoids legal advice, false accuracy claims, and dependency on changing regulations.

The product thesis generalizes; the shipped evidence remains narrow.

## “What is technically hard here?”

Good answer, if actually shipped:

- converting semantic clauses into a typed and source-linked graph;
- separating nondeterministic test generation from deterministic policy execution;
- finding and minimizing a counterexample rather than merely generating one;
- preserving an exact path trace across patch and rerun;
- presenting graph execution clearly within the demo latency budget.

Never answer “we called several models.”

## “Who would use this?”

Initial users:

- city and county program designers;
- nonprofit aid administrators;
- benefits operations teams;
- auditors and public-interest technologists;
- policy teams testing a change before rollout.

The immediate job is pre-release rule QA, not automated policy authorship.

## “What is the business?”

Possible wedge:

- charge institutions per policy workspace or audit;
- integrate with rule-management and case-management workflows;
- maintain a regression suite as policies change;
- provide review exports with clause provenance and tested invariants.

Do not spend live-demo time on a speculative market-size slide unless asked.

## “What did you build during the event?”

Answer only with what the commit history proves. A strong factual format:

> During hacking hours we built the Jac graph model, deterministic walkers, agent tool loop, UI, synthetic policy, regression cases, and demo. Before the event we only researched and planned; the private planning repository contains no implementation.

## “What happens next?”

Credible sequence:

1. policy-author confirmation of the parsed graph;
2. richer invariants and property-based test generation;
3. versioned policy diffs with permanent regression cases;
4. institution-approved data and representative test cohorts;
5. human approval gates for every proposed rule change.

Do not lead with automatic deployment of policy changes.

## Answers that lose

- “We have seven agents.”
- “The AI understands the law.”
- “This eliminates bias.”
- “The model guarantees fairness.”
- “It works on any policy.”
- “The graph is mainly for visualization.”
- “We will integrate real data later” as the only proof of impact.

