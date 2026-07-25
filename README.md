# TRAPDOOR — JacHacks SF 2026 Playbook

> **Unit tests for rules that govern people.**

This private repository contains pre-event research, product strategy, and build-day planning for **TRAPDOOR**, a Jac-native system that finds reproducible human counterexamples in policies, proposes narrow repairs, and deterministically verifies that those repairs work.

## The thesis

Software receives unit tests before it ships. Rules governing aid, access, and money often do not.

TRAPDOOR turns a short policy into a typed decision graph. An autonomous red-team searches that graph for a legitimate person the policy accidentally excludes. A repair agent proposes a narrow change. Deterministic Jac walkers rerun the original case and adversarial controls, proving whether the change fixes the failure without opening an obvious exploit.

The demo's decisive moment:

1. A fire-displaced resident fails an emergency-relief policy because the same fire destroyed the proof-of-address documents the policy requires.
2. TRAPDOOR exposes the exact clause path that caused the denial.
3. It proposes an alternative-proof exception.
4. The same walkers rerun the graph: the legitimate resident turns green while the fraud control remains red.

**Closing line:** “TRAPDOOR proves how rules break before people do.”

## Why this idea

The JacHacks SF rubric explicitly rewards technical execution, deep Jac usage, creativity, presentation, impact, and genuine agentic behavior. It specifically calls out `by llm()`, walkers, graph-native modeling, and single-file full-stack development. TRAPDOOR makes all of those visible in one closed loop:

```text
policy → typed graph → adversarial search → minimal counterexample
       → narrow repair → deterministic regression proof
```

It also avoids categories already saturated by prior JacHacks winners: medical councils, fraud investigators, code-security graphs, generic personal assistants, life operating systems, benefits navigators, and “several agents debate” demos.

## Repository guide

### Research

- [Rules and rubric](docs/research/RULES_AND_RUBRIC.md)
- [Past winners and strategic patterns](docs/research/PAST_WINNERS.md)
- [Source index](docs/research/SOURCES.md)

### Product strategy

- [Concept and positioning](docs/strategy/IDEA.md)
- [Demo and pitch](docs/strategy/DEMO_AND_PITCH.md)
- [Build-day plan](docs/strategy/BUILD_DAY_PLAN.md)

### Product and technical design

- [Jac-native architecture](docs/product/ARCHITECTURE.md)
- [Risk register and ruthless cuts](docs/product/RISK_REGISTER.md)
- [Alternative ideas and decision record](docs/product/ALTERNATIVES.md)

## Non-negotiable product principles

1. **The LLM proposes; Jac proves.** LLM output is never the final eligibility decision.
2. **Every result has an executable trace.** A judge can inspect the exact visited clauses and evidence.
3. **One memorable failure beats broad coverage.** The hackathon build supports one fictional policy and a tiny, excellent regression suite.
4. **Agent behavior must be observable.** Show planning, tool calls, graph memory, and iteration—not an API call behind a spinner.
5. **No legal claims.** The demonstration policy and applicants are fictional and labeled as such.

## Competition targets

- **Primary:** Agentic AI
- **Primary:** Social Impact
- **Designed for:** Best JacHammer
- **Do not select Fintech/Open merely to prize-shop.** Select it only if the shipped demonstration genuinely includes a financial-policy use case.

## Pre-event compliance

This repository intentionally contains **planning documents only**. It contains no implementation, scaffold, fixtures, UI assets, prompts, policy dataset, or executable Jac code.

JacHacks SF permits brainstorming and planning before the event but requires all coding and building to occur during hacking hours, **10:45 AM–7:15 PM PT on Sunday, July 26, 2026**. The implementation repository and its first code commit should therefore be created only after hacking begins.

See the [official hacker guide](https://jachacks.org/sf-guide/#rules) and [Devpost rules](https://jachacks-sf.devpost.com/rules).

## Current status

- Research completed: July 24, 2026
- Concept selected: TRAPDOOR
- Pre-event artifact: planning and research only
- Implementation status: deliberately not started

