# Competitive and Adjacent Landscape

_Research snapshot: July 24, 2026. This is strategic orientation, not a comprehensive market survey._

## Bottom line

TRAPDOOR should not compete as another:

- benefits calculator;
- policy impact forecast;
- synthetic public-opinion panel;
- business rule debugger;
- eligibility navigator;
- LLM document explainer.

Those categories already exist. The product's defensible hackathon wedge is narrower:

> **Convert a policy into an executable graph, autonomously find a minimal human counterexample, show the exact clause path, propose a narrow graph patch, and deterministically rerun the same case as a regression test.**

## Benefits-cliff tools

### PolicyEngine

[PolicyEngine](https://www.policyengine.org/us/research/how-would-reforms-affect-cliffs) models how tax and benefit reforms affect individual households and populations, including benefit cliffs. Its work proves that “a small income increase can reduce total resources” is an established and important problem.

Strategic implication:

- A simple benefit-cliff calculator is not novel.
- TRAPDOOR must emphasize automatic counterexample discovery, clause provenance, policy-graph execution, and repair verification.

### Federal Reserve Bank of Atlanta CLIFF

The [Atlanta Fed CLIFF tools](https://www.atlantafed.org/research-and-data/data/cliff-tool) model the interaction of public benefits, taxes, and career advancement so individuals and advisers can make informed decisions.

Strategic implication:

- Do not position TRAPDOOR primarily as personal financial guidance.
- Position it as pre-release quality assurance for the institution authoring or administering a rule.

### U.S. HHS/ASPE

The U.S. Department of Health and Human Services describes benefit cliffs as situations where benefit reductions equal or exceed the earnings increase that triggered them. Its [effective marginal tax rate and benefit-cliff research](https://aspe.hhs.gov/topics/poverty-economic-mobility/marginal-tax-rate-series) establishes the policy-design stakes.

Strategic implication:

- Benefit cliffs are a credible future invariant type.
- They are not the safest one-day demo because accurate public-benefit modeling is complex and existing tools are strong.
- The fictional emergency-relief documentation trap is more distinctive and easier to prove honestly.

## Synthetic population and policy simulation

### CivicSim

UC Berkeley's [CivicSim](https://www.ischool.berkeley.edu/projects/2026/civicsim-synthetic-personas-inclusive-policy-testing) uses statistically grounded synthetic personas and LLM-conditioned responses to estimate how opinions vary across demographic groups.

Strategic implication:

- Do not claim TRAPDOOR predicts public reaction.
- Synthetic applicants are test inputs, not simulated evidence of what real communities believe.
- TRAPDOOR's result must be deterministic under declared facts and rules.

### General actor and policy simulators

Several contemporary systems market multi-agent scenario modeling, stakeholder simulations, or policy-impact exploration.

Strategic implication:

- “Many agents simulate stakeholders” is neither unique nor easy to validate.
- The demo should never depend on plausible-sounding agent dialogue.
- The output should be a replayable failing case with an inspectable graph trace.

## Decision and business-rule operations

Tools such as [LexQ](https://lexq.io/en) focus on testing and understanding changes to business decision logic against production traffic.

Strategic implication:

- The concept of regression-testing rules is commercially validated.
- TRAPDOOR's hackathon novelty comes from human counterexample generation, source-linked policy graphs, and Jac walkers—not from claiming rule testing itself is new.

## Automated red-teaming

Apple's [PersonaTeaming research](https://machinelearning.apple.com/research/ai-red-teaming) explores how persona diversity improves automated AI red-teaming.

Strategic implication:

- Personas can widen a search space, but invented identity narratives can reproduce stereotypes.
- TRAPDOOR should mutate explicit case facts and boundary conditions, not ask an LLM to impersonate demographic groups.
- The deterministic auditor must validate the resulting case.

## Adjacent past winner: CivicMesh

[CivicMesh](https://devpost.com/software/civicmesh-0ctxl5), the JacHacks Spring Agentic AI winner, navigates people through existing aid programs using walkers and a graph.

The clean distinction:

| CivicMesh | TRAPDOOR |
|---|---|
| Helps a person navigate existing rules | Helps an institution test and repair rules |
| Finds qualifying programs and action paths | Finds invariant violations and minimal counterexamples |
| Optimizes within the current policy | Changes a candidate policy and reruns regressions |
| User is an aid seeker | User is a program designer, administrator, or auditor |

If this distinction is not obvious within the first 30 seconds, the pitch is too vague.

## Category map

| Category | Existing strength | TRAPDOOR response |
|---|---|---|
| Benefit calculators | Strong and data-rich | Do not compete on personal calculation |
| Policy forecasting | Broad scenario narratives | Produce deterministic failing witnesses |
| Synthetic opinion panels | Population-scale attitude estimates | Never present synthetic applicants as evidence of public opinion |
| Rule engines | Reliable execution | Add autonomous boundary-case discovery and human-readable provenance |
| Document explainers | Easy LLM summarization | Compile source-linked clauses into executable topology |
| Eligibility navigators | Strong end-user utility | Test the institution's rules before deployment |
| AI red-team tools | Mature for model behavior | Red-team explicit policies with auditable tools and graph traces |

## Claims discipline

Safe claims:

- “TRAPDOOR found a failing case under this fictional policy.”
- “This applicant followed this exact graph path.”
- “This proposed change passes this explicit regression suite.”
- “The LLM proposed the test; deterministic walkers verified it.”

Unsafe claims:

- “TRAPDOOR proves the policy is fair.”
- “The synthetic applicants represent real communities.”
- “The repair is legally compliant.”
- “The system eliminates bias.”
- “The policy is now safe.”

## Product wedge after the hackathon

A credible expansion path:

1. Author declares an invariant.
2. Human confirms the parsed policy graph.
3. TRAPDOOR generates and minimizes counterexamples.
4. Every confirmed failure becomes a permanent regression.
5. Policy versions rerun the entire suite before approval.
6. Human reviewers approve or reject changes.

The durable asset is not an agent conversation. It is a growing, versioned suite of source-linked human counterexamples.

