# Research Summary and Decision

_Research snapshot: July 24, 2026._

## Executive decision

Build **TRAPDOOR**, a policy red-team and regression system whose output is not an opinion but a reproducible counterexample:

> Given a policy, a declared invariant, and a small set of legitimate and adversarial cases, find the smallest rule path that violates the invariant; propose the narrowest repair; rerun the same cases and show proof.

The fictional emergency-relief scenario is deliberately narrow:

- Intended policy outcome: a verified resident displaced by the declared fire has a path to emergency relief.
- Hidden trapdoor: the policy requires proof-of-address documents that the fire destroyed.
- Proposed repair: a narrow alternate-proof route.
- Regression condition: the legitimate resident must pass while a nonresident fraud control still fails.

## Evidence behind the decision

### The rubric favors visible Jac depth

The [JacHacks SF Devpost page](https://jachacks-sf.devpost.com/) names six judging dimensions:

1. Technical execution
2. Use of Jac and Jaseci
3. Creativity and innovation
4. Presentation and demo
5. Impact and novelty
6. Depth of agentic behavior

Its Jac criterion explicitly favors meaningful use of `by llm()`, walkers, graph-native data, and single-file full-stack development. Its agentic criterion asks for planning, memory, tool use, or multi-agent coordination and says an API wrapper does not count.

### Past winners favor closed loops, graphs, and proof

The [Spring](https://jachacks.org/spring/) and [Winter](https://jachacks.org/winter/) results show repeated success for systems that:

- model a naturally relational domain as a graph;
- let walkers visibly traverse it;
- perform an action rather than merely answer;
- present a crisp high-stakes story;
- show a measurable or inspectable transformation.

They also reveal crowded territory: healthcare, fraud, dependency security, personal agents, benefits navigation, and generic multi-agent orchestration.

### Jac is unusually native to this problem

Jac combines:

- typed nodes and edges;
- spatial graph queries;
- mobile computation through walkers;
- persistence rooted in the object graph;
- typed `by llm()` outputs;
- agent tool calling and iteration;
- compiler-generated walker APIs and full-stack integration.

Primary references:

- [Object-Spatial Programming](https://docs.jaseci.org/tutorials/language/osp/)
- [Agentic AI tutorial](https://docs.jaseci.org/tutorials/ai/agentic/)
- [byLLM reference](https://docs.jaseci.org/reference/plugins/byllm/)
- [Jac repository](https://github.com/jaseci-labs/jac)

## The strategic wedge

TRAPDOOR must not be pitched as:

- a policy chatbot;
- a generic policy simulator;
- an eligibility calculator;
- an LLM that decides whether a person deserves aid;
- several personas debating each other.

The wedge is:

> **A minimal, executable human counterexample with a source-linked clause path and a regression-tested repair.**

Existing policy simulators often forecast reactions or calculate outcomes for configured rules. TRAPDOOR instead borrows the mental model of fuzz testing and regression testing:

1. Declare a policy invariant.
2. Search boundary conditions.
3. Produce the smallest failing witness.
4. Patch the rule graph.
5. Reuse the same witness as a permanent regression test.

## What must be visible in the demo

- The policy becoming a graph.
- A real agent selecting and calling deterministic tools.
- Walkers moving through exact clause and evidence nodes.
- The minimal failing applicant and causal path.
- A proposed patch shown as a graph diff.
- The same test suite rerunning.
- One legitimate case changing from red to green.
- One adversarial control remaining red.

## Ruthless MVP

Ship:

- one fictional seven-clause policy;
- one invariant;
- six synthetic applicants;
- one autonomous red-team loop;
- deterministic policy execution;
- one narrow repair operation;
- one regression report;
- one polished graph screen.

Cut:

- PDF/OCR ingestion;
- arbitrary law support;
- real legal or government databases;
- accounts and collaboration;
- broad RAG;
- multilingual support;
- automatic policy publication;
- Kubernetes deployment;
- more than one demo domain.

## Operational constraints

All code must be written during the official hacking period. The build therefore needs a working vertical slice early, a feature freeze well before submission, and an offline-safe deterministic demo path.

The public pages disagree on whether the live presentation is three or four minutes. The complete narrative should land in three minutes; minute four is reserved for technical proof or questions. A separate **1:30 demo video** is required.

See:

- [Hacker guide](https://jachacks.org/sf-guide/)
- [Devpost overview](https://jachacks-sf.devpost.com/)
- [Devpost rules](https://jachacks-sf.devpost.com/rules)

