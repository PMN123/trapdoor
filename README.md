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

**Building on it — start here**

1. [`AGENTS.md`](AGENTS.md) — **read first, every session.** Toolchain facts, the compiler gotchas found while building the engine, commit discipline.
2. [`docs/CONTRACT.md`](docs/CONTRACT.md) — **the engine/client seam, frozen.** Endpoints, typed shapes, the control pack, panel wiring.
3. [`docs/PREFLIGHT_RESULTS.md`](docs/PREFLIGHT_RESULTS.md) — verified toolchain truth. Where it disagrees with `JAC_GROUND_TRUTH.md`, this wins.
4. [`docs/JAC_GROUND_TRUTH.md`](docs/JAC_GROUND_TRUTH.md) — verified Jac syntax reference.

**Before the event (historical)**

- [`docs/MODEL_BUDGET.md`](docs/MODEL_BUDGET.md) — which backend pays for `by llm()`. **Resolved:** local `ollama_chat/qwen3.6`, verified live and free; a cloud model is an optional one-line upgrade.
- [`docs/PREFLIGHT.md`](docs/PREFLIGHT.md) — install and smoke-test plan. Superseded by `PREFLIGHT_RESULTS.md`.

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
14. [`docs/BUILD_LOG_2026-07-26.md`](docs/BUILD_LOG_2026-07-26.md) — build-day prompts, discussions, commits, validation, and handoffs
15. [`docs/CHANGELOG_2026-07-25.md`](docs/CHANGELOG_2026-07-25.md) — what changed in the 25 July revision
16. [`docs/research/`](docs/research/) — rules, rubric, past winners, competitive landscape
17. [`docs/product/RISK_REGISTER.md`](docs/product/RISK_REGISTER.md) · [`ALTERNATIVES.md`](docs/product/ALTERNATIVES.md)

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
> just say it."* This section is that pointer. Every line number below is live — click one and you
> land on the code.

| What | Where | Why it's Jac doing real work |
|---|---|---|
| The policy **is** a graph | [`engine/policy.jac:39-165`](engine/policy.jac#L39-L165) | No database, no ORM. `Policy`, `Clause`, `Applicant`, `Invariant`, `Outcome`, `Attempt`, `Finding`, `PatchCandidate` are nodes; `Contains` / `Precedes` / `Guards` / `Produced` are typed edges carrying the rule semantics. |
| The clause ladder is **built as a chain** | [`engine/ead_2022.jac:97`](engine/ead_2022.jac#L97) | Five clauses of 8 CFR 274a.13(d), linked head-to-tail by `Precedes` edges. Edge-creation order *is* the precedence order — that's where determinism comes from. |
| Decisions **are** a walker | [`main.jac:146-242`](main.jac#L146-L242) — `Evaluate` | Lands on root, finds the case, hops to the pinned `Policy`, then walks the clause chain one `Precedes` edge at a time and stops at the first failure. Four abilities: [`locate_case`](main.jac#L158), [`enter_policy`](main.jac#L178), [`test_clause`](main.jac#L186), [`settle`](main.jac#L208). |
| The trace **is** the explanation | [`main.jac:208`](main.jac#L208) | The reported `Outcome` carries the verdict, the ordered visited clause ids, the first failing clause and its reason. There is no separate narrator that could disagree with the decision. |
| The agent loop | [`main.jac:491`](main.jac#L491) — `form_hypothesis(...) by llm(tools=[...])` | A real ReAct loop over three walker-backed tools, one of which ([`evaluate_case_tool`](main.jac#L479)) spawns the deterministic walker and hands the model a typed trace. **No hand-written prompt string exists in this repo** — the prompt is `sem` annotations on the type system. |
| The trust boundary | [`main.jac:551`](main.jac#L551) — `run_probe` | Whatever the model concludes, the walker is re-run and `confirmed` is true only if the trace independently agrees. Asserted in [`main.test.jac`](main.test.jac) — hand it a wrong hypothesis and the verdict does not move. |
| Persistent memory | `Attempt` / `Outcome` nodes on `root` | Every probe persists as an `Attempt` linked to its `Outcome`, so the agent's history accumulates across the demo rather than resetting per call. |
| The UI | `*.cl.jac` | jac-client. There is no TypeScript in this project. |

**Determinism is a test, not a claim.** `jac test` runs 13 tests including one that evaluates the
same applicant twice and asserts an identical verdict, ordered trace, first failing clause and
reason; and one that asserts the pinned 2022 source body contains no reference to any later
amendment, so the blinding boundary is enforced in code rather than by convention.

## Repository layout

```
main.jac                 entry point: the frozen UI contract, the Evaluate walker,
                         the def:pub API, and the by-llm agent loop
main.test.jac            engine tests (annex — run with `jac test main.jac`)
engine/policy.jac        node / edge / enum declarations
engine/clauses.jac       the deterministic clause predicates (pure, no LLM, no clock)
engine/ead_2022.jac      pinned 2022-01-01 source + idempotent graph seeder + control pack
engine/live_probe.jac    live byLLM tool-loop proof against the real model
*.cl.jac                 client UI
jac.toml                 project config, byLLM capability, npm deps
docs/                    planning and research — pre-event, clearly labelled
docs/CONTRACT.md         the engine/client seam. P1 owns it, P2 reads it.
```

Implementation lives at the **repo root**, not in a subfolder — `jac start` expects a project
directory, and nesting buys nothing. `docs/` is marked `linguist-documentation` so GitHub's language
bar reflects shipped code rather than planning prose.

## Running it

```bash
jac install                       # resolves byLLM's litellm into .jac/venv
jac run main.jac                  # seeds the graph, replays all 7 controls, prints the traces
jac clean --all --force           # reset the persisted graph (jac run persists it in .jac/)
jac test main.jac -v              # 13 tests, no live model - byLLM paths use MockLLM
jac run engine/live_probe.jac     # the real by-llm(tools=) loop against the local model
jac start main.jac --no-client    # API only, on :8000
```

The AI runs on **local `ollama_chat/qwen3.6`** by default — free, no API key, works with the
conference wifi down. A cloud model is a one-line swap with no code change:
`LLM_MODEL=claude-haiku-4-5-20251001 jac start`.

## Status

**Engine: the deterministic vertical slice is green.** One blinded retrodiction of `8 CFR 274a.13`
at `T = 2022-01-01`: a five-clause graph, a deterministic `Evaluate` walker, seven control cases that
reproduce their historical outcomes, and a verified live `by llm(tools=[...])` loop that reaches the
walker and gets a typed trace back. `jac check` is clean on every file; `jac test` is 13/13.

Everything committed before **10:45 AM, 26 July 2026** is planning and research — **no
implementation code exists before that timestamp**, per JacHacks rule 03. History is preserved
rather than rewritten so the build timeline is auditable.

Two-person team. Ownership: [`docs/strategy/TEAM_SPLIT.md`](docs/strategy/TEAM_SPLIT.md).
The engine/client seam: [`docs/CONTRACT.md`](docs/CONTRACT.md).
