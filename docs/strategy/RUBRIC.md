# The rubric — official, released 26 July

**This file supersedes every scoring assumption in the repo.** Where any other doc disagrees about
what judges score, this one wins. Source: `JacHacks_SF_Rubric_HACKERS.pdf`, organizer-published.

---

## What you are actually scored on

Each criterion 1–5 from the **4-minute demo**, then weighted. **Use of Jac is worth double any other
criterion.**

| # | Criterion | Weight | The question judges ask |
|---|---|---:|---|
| 01 | **Use of Jac** | **40%** | Is Jac doing real work at the center of the project? |
| 02 | Real-World Use Case | 20% | Would someone outside this room actually use it? |
| 03 | Technical Execution | 20% | How much did you build, and how well does it hold up? |
| 04 | Demo & Story | 20% | Did you show the core product working, end to end? |

**Gate: you must score ≥3 on Use of Jac to qualify for any track or any prize.** Below 3 is
explicitly "not eligible for prizes."

**Structure the 4 minutes exactly as the rubric asks:**

1. Say who it's for, and what breaks for them today.
2. Run the core workflow **live**. Don't describe it.
3. Show where Jac runs inside your product.

---

## Two corrections this forces

**1. Best JacHammer is not a tool award — it is the Use-of-Jac prize.** The rubric states plainly:
*"The highest score here also wins the Best JacHammer award."* The track page separately described it
as "use jachammer.ai to build and ship a working application," which conflicts. **The rubric is the
later and more specific document, and the action is identical under either reading: maximise Use of
Jac.** Select the award. Ask `#ask-an-organizer` to reconcile the two descriptions if there's a spare
moment, but do not spend build time on it.

**2. "Depth of Agentic Behavior" is not a criterion. It does not exist.** Earlier planning treated it
as the thing that decides the Agentic AI track. The real rubric is **the same four criteria for every
track** — track selection changes the comparison pool, not the scoring. Consequences:

- The rubric-fit argument for Agentic AI over Social Impact is much weaker than previously written.
  What survives is the higher prize ($2,000/$1,000 vs $1,500/$800) and the fact that Trapdoor is
  genuinely agentic so it won't look out of place.
- **The field-size argument gets relatively stronger**, which is what `TRACK_DECISION.md` was
  hedging for. Keep the 5:00 PM decision point; it is now the primary mechanism, not a nicety.

---

## Self-scorecard — honest, before fixes

| Criterion | Now | Why | After fixes |
|---|:--:|---|:--:|
| Use of Jac (40%) | **5**, conditionally | Graph *is* the domain model, walkers *are* the logic, `by llm(tools=)` is a real planning loop, UI is `.cl.jac`, zero TypeScript. The rubric's own 5-descriptor — *"walkers, graph traversal, byLLM, agentic flows"* — is a literal description of this architecture. **Conditional on showing the code.** | 5 |
| Real-World Use Case (20%) | **3** | *"Name one person, not a market."* Current framing is "agency rulemakers and legislative staff" — that is a market. | **5** |
| Technical Execution (20%) | **4** | Blinded retrodiction against a published amendment is ambitious and the hard part is real. Risk is "cleanly." | 4–5 |
| Demo & Story (20%) | **4** | Click path is rehearsed. Risk: cached fallbacks instead of live, and roadmap talk inside the 4 minutes. | **5** |

**Weighted, out of 500:** 5×40 + 3×20 + 4×20 + 4×20 = **420 (84%)**
**After fixes:** 5×40 + 5×20 + 4×20 + 5×20 = **480 (96%)**

**The cheapest 8 points on the board is rewriting one sentence.** Real-World Use Case 3→5 is worth
+40 weighted points and costs a single re-scripted line. Do it before anything else.

---

## The gaps, and exactly what fixes them

### 01 Use of Jac — one gap, and it is worth 40%

**Gap: the demo never puts Jac on screen.** The current pitch narrates "why Jac" for 25 seconds with
the *app* showing. The rubric is explicit: **"Be ready to show where Jac runs. Point to it in your
repo or your demo, don't just say it."** Forty percent of the score currently rests on narration.

**Fix A — a dedicated code beat, ~40 seconds, non-negotiable.** Open `main.jac` on screen and show
two things:

1. **One walker traversing the graph** — `visit`, an edge filter, the ordered trace being built. Say:
   *"This is the evaluator. It walks the clause graph and leaves an auditable trace. There is no
   database and no ORM — the graph is the policy."*
2. **The `by llm(tools=[...])` signature** — and say the line: *"There is no hand-written prompt
   anywhere in this file. The type signature is the specification."*

**Fix B — a "Where Jac runs" section in the README** with file:line pointers, so a judge who opens
the repo on their phone lands on the evidence in five seconds rather than scrolling.

### 02 Real-World Use Case — name one person

**Gap:** "agency rulemakers and legislative staff" is a market. The rubric rejects markets by name.

**Fix — name two humans in the first 30 seconds. One user, one person harmed.**

- **The user:** the regulation writer at USCIS who has to decide whether a 180-day auto-extension is
  long enough. **What breaks for them today:** they ship the rule and find out it was too short
  eighteen months later, from complaints. They have no way to test a rule before it governs anyone.
- **The person harmed:** someone who filed their renewal on time, did everything right, and lost the
  legal right to work while the agency sat on the paperwork.

**Do not broaden the pitch to sound bigger.** The rubric says *"a narrow, focused problem can earn a
5."* One rule, one retrodiction, one named user is an **asset** under this rubric. Every sentence
that widens the scope moves you toward "unclear," not toward "compelling."

### 03 Technical Execution — protect the hard part, not the pretty part

The 3-descriptor is *"a real build with the hard part genuinely done."* The 5 is *"ambitious scope,
cleanly pulled off in one day."* Judged **against one day of building, not a funded roadmap** — so
the narrow scope is again not a liability.

**The hard part is the deterministic minimiser, the reject branch, and the blinded retrodiction.**
It is not the UI.

**Fix — reorder the checkpoint cuts.** The existing cut order in `BUILD_DAY_PLAN.md` sacrifices the
minimiser at 2:45 but UI polish only at 3:30, which cuts the scoring part before the decorative
part. Under this rubric that is backwards: UI polish costs almost nothing (Demo & Story asks whether
the flow *runs*, not whether it's beautiful), while the minimiser carries both Technical Execution
and Use of Jac. **Cut UI polish first. The minimiser is close to un-cuttable.**

### 04 Demo & Story — live beats safe

**Gap 1 — cached fallbacks.** The demo doc's model discipline says treat the LLM as one live beat
with cached candidates one key away. Keep the cache, but **attempt live first every time.** The
rubric rewards *"Run the core workflow live. Don't describe it."* If you fall back, say so out loud —
honesty costs less than getting caught.

**Gap 2 — roadmap talk inside the four minutes.** *"You're scored on what you show, not what you
promise."* The current close spends its last twenty seconds on admissions rules, insurance
protocols, and internal company policy — none of which exist. **Cut it to one clause and spend the
recovered time on evidence.**

**Gap 3 — the strongest asset is under-used.** The 5-descriptor is *"demoed with real evidence."*
The retrodiction **is** real evidence: put the published Federal Register amendment on screen beside
the agent's proposal and let the judge read both. That is the closing image, not a roadmap sentence.

---

## Pre-demo checklist — run this against the rubric, not against your feelings

- [ ] Someone who is not on the team can name **the user** after watching, without being told
- [ ] The core workflow ran **live**, start to finish, without a cut
- [ ] `main.jac` appeared on screen with a walker and a `by llm()` signature visible
- [ ] The words "there is no hand-written prompt in this file" were said out loud
- [ ] The Federal Register amendment appeared beside the agent's proposal
- [ ] Nothing was promised that was not shown
- [ ] Total runtime ≤ 4:00, stopped talking on time
