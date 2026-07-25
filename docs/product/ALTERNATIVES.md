# Product Alternatives and Decision

## Scoring method

This is an internal decision tool, not a claim about judging results. Each dimension is scored from 1–5 and weighted for a one-day Jac hackathon:

- **Jac leverage (30%)**: the graph/walker/`by llm()` design is indispensable.
- **Demo clarity (25%)**: the value is obvious within 90 seconds.
- **Originality (20%)**: the artifact avoids familiar copilot and routing patterns.
- **Build fit (15%)**: a polished vertical slice is realistic.
- **Impact (10%)**: the human or operational stakes are credible.

Weighted total is out of 100. Event constraints come from the [SF guide and rules](https://jachacks.org/sf-guide/#rules); novelty was pressure-tested against the official [Spring](https://jachacks.org/spring/) and [Winter](https://jachacks.org/winter/) showcases.

## Ranked matrix

| Rank | Concept | One-line artifact | Jac | Demo | Original | Build | Impact | Total |
|---:|---|---|---:|---:|---:|---:|---:|---:|
| 1 | **Trapdoor** | Minimal human counterexample plus regression-tested rule repair | 5 | 5 | 5 | 4 | 5 | **97** |
| 2 | Consent Compiler | Personal consent graph that tests proposed data use before an agent acts | 5 | 4 | 5 | 3 | 4 | **87** |
| 3 | Rumor Circuit Breaker | Provenance graph that finds the smallest unsupported claim chain | 5 | 4 | 4 | 3 | 4 | **83** |
| 4 | Ghost Shift | Incident-handoff graph that discovers missing assumptions before the next operator takes over | 4 | 4 | 4 | 4 | 4 | **80** |
| 5 | AccessLab | Counterexample generator for inaccessible routes and service instructions | 4 | 5 | 4 | 2 | 4 | **79** |
| 6 | CareChain | Caregiver handoff contradiction detector with replayable responsibility paths | 4 | 4 | 3 | 4 | 5 | **78** |
| 7 | Dependency Blast Radius | Supply-chain graph that stages an upgrade and walks affected guarantees | 5 | 5 | 1 | 4 | 3 | **77** |
| 8 | Shelter Swarm | Emergency-resource graph with agents negotiating assignments under constraints | 5 | 3 | 3 | 3 | 5 | **76** |

## Ruthless assessment

### 1. Trapdoor — choose

It produces a novel, inspectable object rather than advice: a minimized counterexample, the exact failing path, and a repair proven against regressions. The Jac graph is the policy; walkers are the execution engine; `by llm()` searches semantic edge cases without receiving decision authority. The before/after graph gives the pitch a natural reveal.

### 2. Consent Compiler — reserve

Excellent graph fit and a strong trust story, but a convincing demo needs realistic application permissions and a precise consent language. It risks becoming a privacy-policy parser, which is too much ingestion work.

### 3. Rumor Circuit Breaker — reserve

The provenance graph is visually strong, but evidence truth is externally contested. Without live retrieval it can feel synthetic; with retrieval it becomes brittle and distracts from Jac.

### 4. Ghost Shift — viable, less cinematic

It is feasible and commercially legible, but “missing institutional context” is harder to prove in a short demo than a red-to-green eligibility regression.

### 5. AccessLab — reject for build risk

The reveal is immediate, yet mapping, spatial data, accessibility assumptions, and route rendering create too many uncontrolled dependencies.

### 6. CareChain — reject for collision and safety

It has impact but sits near crowded healthcare-agent territory and introduces medical-safety expectations the prototype cannot satisfy.

### 7. Dependency Blast Radius — reject for originality

Technically clean and easy to demo, but code-security and dependency graphs are familiar hackathon territory. It is unlikely to own the room.

### 8. Shelter Swarm — reject for generic orchestration

It showcases walkers, but resource routing and “agents negotiating” are broad patterns. The audience may remember motion rather than a distinct artifact.

## Decision

Build **Trapdoor** and target the intersection of agentic AI, social impact, and deep Jac craftsmanship.

The pitch should not call it a policy simulator, benefits navigator, fairness chatbot, or fraud detector. Those labels collapse it into familiar categories. The category claim is:

> **Unit tests for rules that govern people.**

Success is one flawless proof:

1. A legitimate fire victim fails because required address evidence was destroyed.
2. A walker exposes the exact clause path.
3. Trapdoor minimizes the case.
4. A broad repair is rejected because a fixed abuse case passes.
5. A narrow alternate-evidence repair passes every regression.

If that loop is polished, additional policies, agents, integrations, and datasets reduce rather than increase the chance of winning.

