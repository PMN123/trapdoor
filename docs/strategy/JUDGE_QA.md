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

- The LLM may extract typed draft facts from the pinned regulation text.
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

**The regulation is real. The applicants are not.**

- **Real:** `8 CFR 274a.13`, the automatic-extension rule, pinned to the text in force on
  **2022-01-01** and displayed on screen with its citation and `body_sha256`. Amendment
  cross-references are stripped at ingest, so the engine cannot read forward from its snapshot.
- **Synthetic:** the **seven applicant controls**. They are constructed from the regulation to pin
  its behaviour — not real people, not real filings, not real case law. **There are no legal cases
  in this build**, real or otherwise; there are seven fabricated applicants and one real rule.
- **One real historical regulatory episode:** DHS published **87 FR 26614** on 2022-05-04, addressing
  the same failure mode the engine found. The engine grades its own blind proposal against that
  publication on four dimensions and reports a **partial match — 2 of 4** in cached mode, **1 of 4**
  on the live local model.

What that does **not** license: it is not legal advice, not an accuracy figure, not a hit rate, and
not a claim that the engine produced the same fix. DHS added a temporary `(d)(5)` with a filing
window closing 2023-10-26 and revived already-lapsed authorizations; Trapdoor proposed a permanent
in-place rewrite of `(d)(3)`. The blinding is **source-blind, not training-cutoff-blind** — the
model's training data very likely contains the 2022 rule, which is exactly why the proposal's origin
is printed on screen.

The product thesis generalizes; the shipped evidence is **one graded episode** and stays narrow.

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

> During hacking hours we built the Jac graph model, deterministic walkers, the agent tool loop, the client UI, the eCFR ingester, the seven synthetic controls against the real pinned regulation text, the minimiser, the regression and freeze pipeline, and the demo. Before the event we only researched and planned; the private planning repository contains no implementation.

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
- “We tested it on seven real legal cases.” — there are **seven synthetic applicant controls** and
  **one real regulatory episode**. Never merge those two numbers into one claim.
- “It proposed the same fix the government did.” — it is a **partial match, 2 of 4** (1 of 4 live).
- “Our hit rate is …” / “It’s right N% of the time.” — one episode, no denominator, no rate exists.
- “The AI understands the law.”
- “This eliminates bias.”
- “The model guarantees fairness.”
- “It works on any policy.”
- “The graph is mainly for visualization.”
- “We will integrate real data later” as the only proof of impact.

