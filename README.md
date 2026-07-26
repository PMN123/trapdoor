# Trapdoor

> **Unit tests for rules that govern people.**

Trapdoor compiles real federal regulation into an executable Jac graph, runs an agent that
hypothesises where the rules contradict themselves, and **backtests its proposed repairs against the
amendments agencies actually published.**

Point it at a regulation as it existed in 2019. It finds a contradiction and proposes a fix. Then
check 2022: did the agency do the same thing? Across a thousand rules, that's a measured hit rate
against independent ground truth.

**The LLM proposes; Jac proves.**

Built solo at JacHacks SF, 26 July 2026.

---

## Read in this order

**Before the event**

1. [`docs/MODEL_BUDGET.md`](docs/MODEL_BUDGET.md) — **unresolved blocker.** Which model backend pays for `by llm()`. Read first.
2. [`docs/PREFLIGHT.md`](docs/PREFLIGHT.md) — install, six smoke tests, session-window plan. **Start 5:45 AM.**
3. [`docs/JAC_GROUND_TRUTH.md`](docs/JAC_GROUND_TRUTH.md) — verified Jac syntax. **Paste into every agent session, first message.**

**The idea**

4. [`docs/product/BACKTEST.md`](docs/product/BACKTEST.md) — the core thesis, three tiers, methodology, honest claim limits
5. [`docs/product/CASE_LIBRARY.md`](docs/product/CASE_LIBRARY.md) — six real cited defects across five sectors, plus the defect patterns they seed
6. [`docs/product/AGENTIC_DESIGN.md`](docs/product/AGENTIC_DESIGN.md) — five pillars of agentic depth and the blinding boundary
7. [`docs/product/CORPUS.md`](docs/product/CORPUS.md) — data sources and user model
8. [`docs/strategy/IDEA.md`](docs/strategy/IDEA.md) — positioning and language discipline

**Building it**

7. [`docs/strategy/AGENT_PLAYBOOK.md`](docs/strategy/AGENT_PLAYBOOK.md) — build phases with literal prompts and acceptance tests
8. [`docs/strategy/BUILD_DAY_PLAN.md`](docs/strategy/BUILD_DAY_PLAN.md) — the clock, checkpoints, cut order
9. [`docs/product/ARCHITECTURE.md`](docs/product/ARCHITECTURE.md) — graph model, walkers, trust boundary

**Presenting it**

10. [`docs/strategy/DEMO_AND_PITCH.md`](docs/strategy/DEMO_AND_PITCH.md) — click path, scripts, Q&A, failure choreography
11. [`docs/strategy/DEVPOST_DRAFT.md`](docs/strategy/DEVPOST_DRAFT.md) — submission copy
12. [`docs/strategy/JUDGE_QA.md`](docs/strategy/JUDGE_QA.md) — anticipated questions

**History and research**

13. [`docs/DECISION_LOG.md`](docs/DECISION_LOG.md) — every material decision, why, and the evidence
14. [`docs/CHANGELOG_2026-07-25.md`](docs/CHANGELOG_2026-07-25.md) — what changed in the 25 July revision
15. [`docs/research/`](docs/research/) — rules, rubric, past winners, competitive landscape
16. [`docs/product/RISK_REGISTER.md`](docs/product/RISK_REGISTER.md) · [`ALTERNATIVES.md`](docs/product/ALTERNATIVES.md)

---

## The claim, stated precisely

Trapdoor is a **linter for regulation.** Linters have false positives; that's tolerable, because a
human was never going to read two hundred thousand pages anyway.

What may be said:

- Sampled N sections across eight federal CFR titles
- Flagged M candidate contradictions, each citing verbatim source text
- On the subset agencies later amended, K% of proposals matched the actual amendment
- Graded against a published rubric, hand-verified on 20 cases, failures shown

What may **not** be said: *"I found 1,000 broken laws"* or *"I solved them."* Findings are
**candidates for human review**, not legal conclusions. Full discipline in `BACKTEST.md`.

---

## Who it's for

Institutional, not consumer.

- **Primary:** agency rulemakers and legislative staff — test a rule *before* it governs people
- **Secondary:** legal aid organisations, ombudsmen, oversight bodies — systemic evidence, not case help
- **Not:** the general public. Individuals need help with their own case; that's a benefits
  navigator, a different product, and an already-occupied lane.

---

## Stack

Jac, top to bottom. Persistent graph state for clauses, evidence, hypotheses, attempts, and
outcomes. Walkers execute decisions and preserve auditable traces. `by llm(tools=[...])` drives a
real planning loop. UI in `.cl.jac` via jac-client — no TypeScript anywhere.

Data: [eCFR API](https://www.ecfr.gov/reader-aids/ecfr-developer-resources) for point-in-time
regulation; [Federal Register API](https://www.federalregister.gov/developers/documentation/api/v1)
for the answer key.

---

## Status

Pre-event. This repository contains planning and research only — **no implementation code exists
before 10:45 AM on 26 July 2026**, per JacHacks rule 03.
