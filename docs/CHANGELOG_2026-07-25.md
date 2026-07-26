# Changelog — 2026-07-25

Revision of the Trapdoor plan after verifying the live rules, the Jac toolchain, and the judging
criteria. Context change: **solo builder, no prior Jac, fully agentic implementation.**

---

## New files

| File | Why |
|---|---|
| `JAC_GROUND_TRUTH.md` | Verified Jac syntax reference. Paste into every agent session. Jac's public corpus is small enough that models confidently hallucinate syntax; this is the countermeasure. |
| `PREFLIGHT.md` | Six smoke tests with pass criteria, plus the session-window plan. |
| `strategy/AGENT_PLAYBOOK.md` | Seven build phases with literal prompts and acceptance tests. For an agentic build this replaces pre-written code as the prep artifact — and it's the only kind of prep rule 03 permits. |

## Rewritten

`strategy/IDEA.md` · `product/ARCHITECTURE.md` · `strategy/BUILD_DAY_PLAN.md` · `strategy/DEMO_AND_PITCH.md`

---

## Findings that forced changes

### 1. The 40% Jac rule — missed entirely by the original research

`research/RULES_AND_RUBRIC.md` recorded the requirement as *"must use Jac meaningfully."* The live
rule is quantitative:

> **Rule 07:** "at least **40% of your code in Jac**. We WILL check your GitHub repo."
> Submission checklist: *"GitHub link (code must be at least 40% Jac)"*

The planned React/TS graph frontend would have made the repo majority TypeScript and failed rule 07
on inspection.

**Change:** UI is written in Jac via `jac-client` (`.cl.jac` → React). Also captures the rubric line
rewarding *"single-file full-stack development"* — the highest-value criterion the original plan
left on the table.

### 2. The agent wasn't searching

The original design had an LLM "red-team" select from six hand-authored applicants to find a
counterexample the author had planted. Against a rubric criterion reading *"real autonomous
behavior… wrapping an API call doesn't count,"* that's fatal — and it collapses under the
second-round demo, where judges poke at what they liked.

**Change:** the agent *generates* typed `Applicant` objects via `by llm(tools=[...])`, evaluates them
through deterministic walkers, reads traces, and iterates. Unbounded search space. Nothing planted.

### 3. The planted bug was too obvious, and it didn't need the architecture

"A wildfire destroyed her documents and the policy demanded documents" is the first thing anyone
thinks of, real relief programs solved it with self-certification decades ago, and — worst — it's a
single-clause enumeration gap findable by *reading Clause 3*. The graph, walkers, and search were
massively over-engineered for it, which is exactly what makes a judge suspicious.

**Change:** two *interaction* bugs, both invisible on the page and both requiring reasoning over
relationships:

- **Bug A — temporal deadlock.** Clause 1 requires a county inspection; Clause 5 sets a 30-day
  deadline; the inspection takes 45 days. The policy is **unsatisfiable** for partial-damage
  survivors. A proof, not a counterexample.
- **Bug B — household paradox.** Clause 4's "household" is never time-indexed, so the same word
  under-pays roommates and over-pays a split couple — and the fraud case is the bug inverted, making
  the anti-fraud regression free.

Bug A leads. Bug B is held for the second-round demo.

### 4. Toolchain landmines that would have cost hours

- `pip install jac` installs a **Jinja asset compressor** — the name is squatted on PyPI. Verified.
- `pip install jaclang` gives **0.6.1**, which predates `jac start`, `jac create`, `impl`, and
  jac-client, and hard-fails on Python 3.10.
- Correct: the install script, or `pip install jaseci`. **Requires Python 3.12+.**
- `jac-client` and `jac-scale` are not resolvable as standalone PyPI names in every environment; the
  meta-package is the reliable path.

Also found: `by llm(tools=[...])` provides a native ReAct loop in one line, `sem` injects semantics
into compiled prompts, and the `multi-user-todo-meals-app` jacpack is a working full-stack + LLM
reference implementation that runs on an Anthropic key.

### 5. Stale and corrected facts

- Prizes: $8,100 → **$8,600** itemized. New track: **AI for Defense, $500 (Initium)**, explicitly
  listing "decision support."
- The published rubric is superseded at the **10:30 AM briefing** and on Discord. Don't over-fit to
  the Devpost text.
- Devpost shows 12 registered participants and one listed judge. Luma is the real RSVP so that isn't
  headcount, but this is likely a smaller field than Spring's 81 projects.
- The day ends at **9:30 PM**, not 7:15. Second-round demos at 8:45.
- The build plan previously ran straight through the **11:00–12:00 Jac workshop**, flagged "DON'T
  SKIP THIS." Now an explicit decision keyed to the preflight scorecard.
- Organizer questions cut from five to one: whether 40% Jac is measured by GitHub Linguist.

### 6. Strategy corrections

- **Stop optimizing for Best JacHammer.** It's $500; Agentic AI 1st is $2,000. Deep Jac use falls out
  of jac-client + walkers + `by llm(tools=)` for free, and the criterion deciding the larger prize is
  Depth of Agentic Behavior — the thing the original design faked.
- **The rejected broad patch was missing from the demo click path** despite being the moment that
  proves the LLM isn't in charge. It's now step 7, in red, before the accepted patch.
- **Graph-visualisation library cut.** A CSS/SVG clause ladder is more legible on a projector and
  removes an integration risk.

---

## Deliberately not done

**Pre-writing the submission code.** Rule 03 restricts coding to 10:45 AM–7:15 PM and states commit
history will be checked; rule 08 makes misrepresentation grounds for disqualification.

Beyond the rules question, it would likely have made things worse: the bottleneck tomorrow is Jac
syntax hallucination and toolchain breakage, not typing speed. Code written tonight against an
uninstalled toolchain, by someone who can't debug it by hand, is a liability at 11 AM. An exact spec
plus verified syntax plus a working environment gets the same code generated in minutes, against a
compiler that's already proven to run.

---

## Unchanged, because it was right

The core concept, the "unit tests for rules that govern people" framing, the deterministic trust
boundary, the cut-list discipline, the competitive analysis of past winners, and **"the LLM proposes;
Jac proves"** — the best line in the whole plan.
