# Agentic Design

The rubric criterion is explicit: *"Does your project actually behave like an agent? Show us real
autonomous behavior: planning, memory, tool use, or multi-agent coordination. **Wrapping an API call
doesn't count.**"*

This document exists so that every one of those words has a concrete, demonstrable answer — and so
that none of it is theater.

**The test for every claim below: can you point at something on screen that proves it?** If not, cut
the claim.

> **Build-day scope override (2026-07-26).** The shipped project leads with one historical EAD
> retrodiction and may add one clearly labelled prospective Medicaid companion after that path is
> stable. The six-role, cross-sector system below is deferred, not deleted. Its demonstrable
> build-day core is one planning agent using graph walkers, followed by deterministic minimisation
> and regression. Do not present the pattern library, learning curve, multi-agent role handoffs, or
> hit rate as shipped capabilities unless they actually ship.

---

## Five pillars

### 1. Planning — hypothesis-driven, not sampling

A weak agent generates random applicants and hopes one fails. That's fuzzing with extra steps, and a
judge will see it.

Trapdoor's agent **forms a hypothesis before it probes.** It reads clause pairs from the graph,
classifies their *shape*, and states what it expects to be wrong:

> **Hypothesis:** §274a.13(d) grants an automatic extension of bounded length L. §274a.12 conditions
> continued authorization on a pending application. If agency processing time exceeds L, an
> applicant who filed on time loses authorization while remaining eligible.
> **Probe:** construct an applicant with filing date T and processing time L+30.

Every hypothesis persists as a `Hypothesis` node with its rationale and outcome. **Show this panel
during the demo.** The difference between "the agent guessed 200 times" and "the agent reasoned about
what kind of defect this clause pair could have" is the whole criterion.

### 2. Memory — a pattern library with a measurable effect

Persistence is Jac's headline feature, so use it for something that *matters*, not just chat history.

`DefectPattern` nodes accumulate across the entire run:

| Pattern | Signature |
|---|---|
| `TEMPORAL_DEADLOCK` | deadline clause × proof-requirement clause where proof latency > deadline |
| `UNINDEXED_TEMPORAL_TERM` | a status term ("household", "resident") used without a measurement date |
| `CIRCULAR_EVIDENCE` | document A requires B; B requires A |
| `THRESHOLD_CLIFF` | benefit discontinuity at an income boundary |
| `ORPHANED_CROSS_REFERENCE` | a clause conditions on a provision that was amended or removed |
| `UNSATISFIABLE_CONJUNCTION` | conditions that cannot be jointly true |

Each pattern stores a probe template and a running hit rate. When the agent reaches rule #500, it
**retrieves matching patterns first** instead of reasoning from scratch.

**This is the memory claim you can prove:** plot *iterations-to-first-finding* against rule index
across the run. If the curve slopes down, memory is doing work. That chart is worth more than any
assertion — it's an observable behavioural change, on screen, from a system that learned.

Cross-sector recurrence is the bonus finding: the same pattern firing in immigration, housing, *and*
veterans benefits is a structural claim about how regulation gets drafted.

### 3. Tool use — walker-backed, genuinely consequential

Tools are Jac walkers, not HTTP wrappers. Each does real work against the graph:

| Tool | Does |
|---|---|
| `fetch_blind_clause_text(citation)` | sanitised body from the pinned pre-T snapshot; source citation and transformation record stay visible |
| `find_similar_clauses(shape)` | graph query across the whole corpus |
| `recall_patterns(shape)` | memory retrieval from the pattern library |
| `evaluate_applicant(a)` | **deterministic walker** — the authority on eligibility |
| `get_trace(outcome_id)` | ordered clause path with first failure |
| `check_invariants(outcome)` | deterministic invariant tests |
| `lookup_amendments(citation)` | Federal Register API — **Grader only, see blinding** |

`by llm(tools=[...])` gives this a native ReAct loop in one declaration. The model decides which to
call and in what order.

### 4. Multi-agent — a pipeline of distinct jobs

Not a debate club. Eight past winners already said "a team of specialized agents"; that phrase is
dead. What's defensible is **role separation with different tool grants**, because the separation
does actual epistemic work.

| Agent | Job | Tools | Sees post-T data? |
|---|---|---|---|
| **Prospector** | rank clause pairs by defect likelihood | `find_similar_clauses`, `recall_patterns` | ❌ |
| **Adversary** | generate applicants to confirm the hypothesis | `evaluate_applicant`, `get_trace`, `check_invariants` | ❌ |
| **Minimiser** | delta-debug to smallest failing fact set | *none — deterministic Jac, no LLM* | ❌ |
| **Repair Drafter** | propose the narrowest fix | `fetch_clause_text`, `evaluate_applicant` | ❌ |
| **Regression Verifier** | accept or reject the patch | *none — deterministic walkers* | ❌ |
| **Grader** | compare proposal to the real amendment | `lookup_amendments` | ✅ |

### 5. Self-correction — learning from ground truth

The Grader's verdict writes back to the `DefectPattern` that produced the finding. Patterns that
generate misses get down-weighted; patterns that produce matches get prioritised in later rules.

The loop closes: **the system learns which defect shapes it's actually good at, from the
government's own corrections.**

Be honest about the ceiling: this is within-run reweighting over a small sample, not a trained model.
Say that before a judge says it for you. "It's bandit-style reweighting across the run, not
fine-tuning" is a sentence that buys you enormous credibility.

---

## The blinding boundary — the crown jewel

**For the shipped EAD retrodiction, the agent that proposes the fix cannot see the answer.** The
claim is enforced by ingestion and tool grants, not by convention or prompt instruction:

- The blind date is pinned: **T = 2022-01-01** for `8 CFR 274a.13`.
- Before a `Source` node or blind text tool is created, ingestion removes `XREF`, `EFFDNOTE`, and
  `CITA` XML elements **and their text**. Those inline eCFR provenance markers can cite later
  amendments and would otherwise leak the answer.
- The raw XML is a local, unserved audit artifact. Blind-zone tools cannot fetch eCFR freely, read
  that artifact, reach the Federal Register, or receive any post-T text. The UI discloses:
  *"Snapshot: 2022-01-01 · amendment cross-references stripped at ingest."*

```
     ┌──────────── BLIND ZONE — eCFR as of date T only ────────────┐
     │  Prospector → Adversary → Minimiser → Drafter → Verifier    │
     └─────────────────────────────┬───────────────────────────────┘
                                   │  proposal is frozen and hashed
                                   ▼
     ┌──────────────────── GRADER — post-T data ───────────────────┐
     │  Federal Register API: what did the agency actually do?     │
     └─────────────────────────────────────────────────────────────┘
```

Freeze and hash the proposal before the Grader runs, and display the hash plus the stripping count.
This converts "trust me" into "check me."

**This is what turns a demo into an experiment**, and it is the single most impressive thing you can
say to a technical judge. Lead the architecture segment with it.

---

## The deterministic trust boundary — unchanged and non-negotiable

Everything above is the *proposal* side. None of it decides anything:

- No LLM output activates, deletes, or rewrites a `Clause`.
- Eligibility verdicts come from deterministic walkers only.
- Minimisation is a real algorithm (delta debugging), not a model call.
- A patch activates only if the target case flips, every previously-passing case still passes, and
  every fraud control still fails.
- Same graph version + same case ⇒ same outcome, same ordered trace, every time.

**The LLM proposes; Jac proves.**

---

## What to show on screen

Four things, and they map one-to-one onto the rubric wording:

1. **Hypothesis panel** — what it's testing and why → *planning*
2. **Persisted prior attempts** → *memory*
3. **Tool call log**, streaming live → *tool use*
4. **Pinned-source / frozen-proposal / grader boundary** → *honest experimental separation*

If a judge asks "is this actually agentic?", the answer is to point, not to explain.

---

## Failure modes to pre-empt

| Objection | Answer |
|---|---|
| "The pattern library is just a prompt" | It's persistent graph state that changes retrieval order and measurably reduces iterations. Show the curve. |
| "The LLM is deciding eligibility" | No. Point at the deterministic evaluator and re-run the same case twice for an identical trace. |
| "You leaked the answer into the prompt" | Show `T = 2022-01-01`, the stripping count, blind-zone tool grants, and the frozen proposal hash. |
| "Where is the agentic behavior?" | It forms a hypothesis, calls consequential graph walkers, reads the trace, and changes its next probe. The minimiser and regression authority remain deterministic. |
| "Grading is subjective" | For the shipped prototype, this is one visible comparison to a published amendment—not an accuracy study. |

---

## Cut order, if time runs short

Cut from the top. **Never cut the bottom two — they are the criterion.**

1. Cross-sector pattern recurrence analysis
2. Self-correction write-back
3. The iterations-to-finding curve
4. Prospector ranking (fall back to scanning all pairs)
5. — *do not cut below this line* —
6. **Hypothesis-before-probe planning**
7. **The blinding boundary**
