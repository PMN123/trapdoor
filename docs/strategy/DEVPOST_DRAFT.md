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

TRAPDOOR runs against **real federal regulation text**: `8 CFR 274a.13` (the automatic extension of
employment authorization), **pinned to the version in force on 2022-01-01** and ingested with every
amendment cross-reference stripped, so the engine cannot read forward from its own snapshot. The
regulation is real; the **seven applicant controls are synthetic** — constructed from the rule to pin
its behaviour, not real people and not real filings. The declared invariant: someone who filed on
time and remains eligible should not lose the legal right to work while the agency is still deciding.

It then:

1. represents the policy, source, clauses, applicants, attempts, findings, patches and outcomes as a
   typed graph (13 node types, 15 edge types);
2. lets a tool-using agent probe the rule and invoke deterministic walker-backed tools;
3. returns a **1-minimal** failing applicant with the exact clause path — 11 recorded facts reduced
   to the 7 that are load-bearing, proved by 19 real walker evaluations;
4. proposes a narrow repair, and derives a broad one for contrast;
5. reruns all seven controls against each candidate and **rejects the broad patch** because it lets
   three anti-fraud controls and one indeterminate control through;
6. freezes the accepted proposal under a SHA-256 seal before any answer key can be opened.

The central counterexample is deliberately human and legible: a worker filed the renewal early, stayed
in the same category, remained eligible — and was denied on **day 195 of a 180-day** automatic
extension, because the extension expired while the agency was still processing the paperwork.

Then the answer key opens: DHS really did address this, in **87 FR 26614** (4 May 2022). The engine
grades its own proposal against what was actually published, on four dimensions, and reports a
**partial match — 2 of 4** on the cached run (1 of 4 on the live local-model run). The parameter and
the eligibility mechanism agree; the drafting instrument and the temporal scope do not. **This is one
historical episode, not a hit rate, and not the same fix.**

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

_Measured on the integration branch, 26 July. Every number below was read off a command or the
running app — replace nothing here with an estimate._

- Built **13 typed node types** and **15 typed edge types**; the graph is the policy.
- Implemented **3 deterministic walkers** (`Evaluate`, `Minimise`, `Regress`) and **17 `def:pub`
  endpoints**, with no hand-written HTTP on either side.
- Tested **7 synthetic applicant controls** against **5 source-linked clauses** and **3 invariants**.
- Minimised the counterexample to a **1-minimal** 7-fact set from 11 recorded facts, using **19 real
  walker evaluations**.
- **Rejected** the broad repair automatically: 4 controls broken, `C-003` first to escape.
- **Accepted** the narrow repair: 0 controls broken, exactly 1 row changed, and the authoritative
  clause value stayed **180** because a staged patch is evaluated through an overlay and never
  written to the graph.
- **52 tests passing** (47 engine, 5 ingester) and **17 Jac modules** type-checking with 0 errors and
  0 warnings.

Do not invent metrics. Do not convert the answer-key comparison into a hit rate.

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

The demonstration **regulation is real** — `8 CFR 274a.13`, pinned to its 2022-01-01 text — and the
**seven applicant controls are synthetic**, constructed from that text to pin its behaviour. They are
not real people and not real filings. The comparison against 87 FR 26614 is **one historical
retrodiction, graded as a partial match**, not an accuracy figure, a hit rate, or evidence that the
method generalises. TRAPDOOR is a design and testing aid, not legal advice, an eligibility authority,
or an automated policy publisher.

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

