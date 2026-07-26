# Trapdoor

> **Unit tests for rules that govern people.**

Trapdoor compiles real federal regulation into an executable Jac graph, runs an agent that
hypothesises where the rules contradict themselves, and **backtests its proposed repairs against the
amendments agencies actually published.**

Point it at a regulation as it existed in 2019. It finds a contradiction and proposes a fix. Then
check 2022: did the agency do the same thing? Across a thousand rules, that's a measured hit rate
against independent ground truth.

**The LLM proposes; Jac proves.**

Built by a two-person team at JacHacks SF, 26 July 2026.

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

7. [`docs/strategy/TEAM_SPLIT.md`](docs/strategy/TEAM_SPLIT.md) — **who owns what.** Two people, file ownership, the walker contract, sync points
8. [`docs/strategy/AGENT_PLAYBOOK.md`](docs/strategy/AGENT_PLAYBOOK.md) — build phases with literal prompts and acceptance tests
9. [`docs/strategy/BUILD_DAY_PLAN.md`](docs/strategy/BUILD_DAY_PLAN.md) — the clock, checkpoints, cut order
10. [`docs/product/ARCHITECTURE.md`](docs/product/ARCHITECTURE.md) — graph model, walkers, trust boundary

**Presenting it**

11. [`docs/strategy/RUBRIC.md`](docs/strategy/RUBRIC.md) — **the official rubric, the self-scorecard, and the gaps.** Supersedes every scoring assumption in this repo. Read before the other two.
12. [`docs/strategy/TRACK_DECISION.md`](docs/strategy/TRACK_DECISION.md) — **which track and why.** Agentic AI by default, confirmed at 5:00 PM
12. [`docs/strategy/DEMO_AND_PITCH.md`](docs/strategy/DEMO_AND_PITCH.md) — click path, scripts, Q&A, failure choreography
13. [`docs/strategy/DEVPOST_DRAFT.md`](docs/strategy/DEVPOST_DRAFT.md) — submission copy
14. [`docs/strategy/JUDGE_QA.md`](docs/strategy/JUDGE_QA.md) — anticipated questions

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

## Where Jac runs

> Judges score **Use of Jac at 40%** and are told to *"point to it in your repo or your demo, don't
> just say it."* This section is that pointer. **Fill in the line numbers before submitting** — a
> judge should land on real code in five seconds, not scroll.

| What | Where | Why it's Jac doing real work |
|---|---|---|
| The policy **is** a graph | `main.jac` — `Clause`, `EvidenceType`, `Invariant` nodes | No database, no ORM. Clauses and evidence are nodes; `REQUIRES` / `SATISFIED_BY` / `TOLLS` edges carry the rule semantics. |
| Decisions **are** walkers | `main.jac` — `Evaluate`, `CheckInvariants`, `Minimise`, `Regress` | Walkers traverse the clause graph and build an ordered, auditable trace in place. Same input, same trace. |
| The agent loop | `main.jac` — `red_team(...) by llm(tools=[...])` | A real planning loop with tools over graph state, not a single completion call. **No hand-written prompt string exists in this repo.** |
| Persistent memory | `Attempt` / `Outcome` nodes on `root` | Every red-team iteration persists, so the agent reasons over what it already tried. |
| The UI | `*.cl.jac` | jac-client. There is no TypeScript in this project. |

## Repository layout

```
main.jac, *.cl.jac, jac.toml   implementation — repo root, from 10:45 AM
docs/                          planning and research — pre-event, clearly labelled
.gitattributes                 keeps planning Markdown out of the language bar
```

Implementation lives at the **repo root**, not in a subfolder — `jac start` expects a project
directory, and nesting buys nothing. `docs/` is marked `linguist-documentation` so GitHub's language
bar reflects shipped code rather than planning prose.

## Status

Pre-event as of 10:45 AM, 26 July 2026. Everything committed before that timestamp is planning and
research — **no implementation code exists before 10:45 AM**, per JacHacks rule 03. History is
preserved rather than rewritten so the build timeline is auditable.

Two-person team. Ownership and the walker contract: [`docs/strategy/TEAM_SPLIT.md`](docs/strategy/TEAM_SPLIT.md).
