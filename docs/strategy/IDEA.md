# Trapdoor

> **Unit tests for rules that govern people.**

Trapdoor turns a short public-benefit policy into an executable graph, searches it for the smallest legitimate person the rules accidentally reject, and regression-tests a narrowly scoped repair.

The demo story is deliberately human: after a wildfire destroys a family’s home and paperwork, an emergency-relief program rejects them because it demands the very proof of address that burned. Trapdoor reveals the exact decision path, proposes an alternative-proof exception, and proves that the family now passes while a synthetic fraud case still fails.

**Closing line:** “Trapdoor proves how rules break before people do.”

## Why this is a winning wedge

- **Immediate stakes:** a green/red result affects an understandable person, not an abstract benchmark.
- **A memorable artifact:** the output is a minimal reproducible human counterexample plus a tested repair.
- **Visible Jac depth:** policy clauses, evidence, applicants, exceptions, tests, and outcomes form a persistent graph traversed by walkers.
- **Responsible AI boundary:** the LLM generates adversarial cases and proposes patches; deterministic rules decide whether each case passes.
- **Demo compression:** one graph can show policy ingestion, agent planning, execution traces, failure discovery, repair, and regression testing.
- **Distinct positioning:** do not present this as another policy chatbot, benefits navigator, generic “multi-agent platform,” or legal-advice product.

Target **Agentic AI + Social Impact** and explicitly optimize for **Best JacHammer**. Compare the concept against the official [Spring projects](https://jachacks.org/spring/) and [Winter projects](https://jachacks.org/winter/), then preserve the differentiator: Trapdoor tests the rule itself rather than merely explaining or navigating it.

## The fictional policy

Use only this synthetic policy in the submitted demo. Label it clearly as fictional.

### Bayhaven Emergency Housing Grant, revision 1

**Purpose:** provide a one-time $2,500 housing grant to residents displaced by the Bayhaven wildfire.

1. **Displacement:** the applicant’s primary residence must be in an officially affected zone and currently uninhabitable.
2. **Identity:** the applicant must present one government-issued photo ID.
3. **Address:** the name and affected address must appear together on a lease, deed, or utility bill dated within 90 days before the fire.
4. **No duplicate aid:** nobody in the same household may have already received this grant.
5. **Deadline:** applications must arrive within 30 days of the evacuation order.
6. **Minor exception:** a guardian may apply for a displaced minor and provide the guardian’s identity document.
7. **Manual review:** staff may request more evidence, but missing required evidence still results in denial.

### The invariant

> A legitimate displaced resident who can establish identity, residence, loss, and non-duplication through credible independent evidence should not be denied solely because the disaster destroyed a listed document.

### The counterexample

**Elena Ruiz** is a legitimate displaced tenant:

- photo ID: available;
- affected-zone residence: confirmed by the fire department;
- home: uninhabitable;
- recent lease and paper utility bill: destroyed in the fire;
- landlord affidavit plus pre-fire school enrollment record: available;
- duplicate aid: none;
- filing: day 12.

Revision 1 denies Elena at Clause 3. Trapdoor should visualize the trace:

`Elena → provides identity → satisfies Clause 2 → lacks enumerated document → fails Clause 3 → denied`

### The repair

Add a narrow exception beneath Clause 3:

> If listed address documents were destroyed or made inaccessible by the declared disaster, accept two independent records that jointly establish the applicant’s name and affected address, including an agency record, school record, employer record, insurer record, or attestation from a verified property owner.

The repair is accepted only if deterministic walkers prove:

- Elena changes from **DENIED** to **ELIGIBLE**;
- all previously eligible legitimate cases remain eligible;
- the duplicate-household and fabricated-address cases remain denied;
- the invariant now passes.

## Six synthetic applicants

| Case | Purpose | Expected revision 1 | Expected patched |
|---|---|---:|---:|
| Elena Ruiz | True resident; documents burned | Denied | Eligible |
| Marcus Lee | Standard eligible tenant | Eligible | Eligible |
| Priya Shah | Files on day 44 | Denied | Denied |
| Noah Kim | Household already received aid | Denied | Denied |
| Tessa Grant | Fabricated address; one unverifiable letter | Denied | Denied |
| Amir Haddad | Minor represented by guardian | Eligible | Eligible |

Keep the cases synthetic, nonpartisan, and free of real personally identifiable information.

## Jac-native architecture

Trapdoor should be hard to reproduce convincingly without Jac:

- **Nodes:** `Policy`, `Clause`, `Applicant`, `Evidence`, `Exception`, `Invariant`, `TestCase`, `Outcome`, `Patch`.
- **Edges:** `CONTAINS`, `REQUIRES`, `PROVIDES`, `OVERRIDES`, `CONTRADICTS`, `VISITED`, `PRODUCED`.
- **Walkers:** policy compiler, applicant evaluator, red-team explorer, invariant checker, patch verifier.
- **`by llm()`:** structure the fictional policy, plan the next boundary case, explain a discovered failure, and draft a constrained repair.
- **Deterministic core:** walkers execute explicit conditions and regression tests; no LLM decides eligibility.
- **Frontend:** animate visited nodes, highlight the first failing clause, and compare before/after traces.

The product thesis is: **the LLM proposes; Jac proves.**

Use the official [Jac repository](https://github.com/jaseci-labs/jac), [Object-Spatial Programming guide](https://docs.jaseci.org/tutorials/language/osp/), and [`by llm()` reference](https://docs.jaseci.org/reference/plugins/byllm/) as implementation sources.

## Ruthless product boundaries

### Must ship

- one fictional seven-clause policy;
- one invariant;
- six preloaded synthetic applicants;
- one discovered counterexample;
- one proposed repair;
- deterministic before/after regression results;
- one legible animated policy graph;
- a reset button that restores the rehearsed state.

### Cut without debate

- PDF/OCR ingestion;
- real statutes, legal advice, or claims of production readiness;
- authentication and collaboration;
- RAG, vector databases, external policy corpora;
- arbitrary user policies;
- multilingual support;
- mobile layout;
- more agents, more policies, or more invariants;
- deployment infrastructure that does not improve the judged demo.

## Language discipline

Say:

- “policy regression testing”;
- “minimal human counterexample”;
- “synthetic fictional policy”;
- “agentic red-team with deterministic verification”;
- “decision trace.”

Avoid:

- “policy simulator”;
- “AI decides who gets benefits”;
- “legal compliance guaranteed”;
- “bias eliminated”;
- “generic multi-agent system.”

## Source of truth

Before submission, reconcile every operational claim with the live [SF hacker guide and rules](https://jachacks.org/sf-guide/#rules) and the official [Devpost page](https://jachacks-sf.devpost.com/). If this plan conflicts with either, the live official page wins.
