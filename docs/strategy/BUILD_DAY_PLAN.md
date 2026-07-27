# Build Day — Sunday, July 26

**Two people. Zero hand-written code. Three Claude windows, two Codex resets, $100 of API credit,
plus P2's own agent capacity.**

**P1** owns the engine (`main.jac`, walkers, agent loop, Phases 0–4). **P2** owns the client
(`*.cl.jac`, Phase 5 from 11:30), then video, Devpost draft, and reset testing. Ownership rules and
the walker contract live in `AGENT_PLAYBOOK.md` → "Team". **The extra pair of hands buys depth and
slack — not scope.** The binding scope below does not move.

Phases and prompts live in `AGENT_PLAYBOOK.md`. This file is the clock, the checkpoints, and the
things that will bite you.

---

## Scope is locked elsewhere — `AGENT_PLAYBOOK.md` → "Binding build-day scope"

**Single source of truth for *what* ships: the binding-scope block at the top of
`AGENT_PLAYBOOK.md`.** One historical, source-cited **EAD retrodiction** (`8 CFR 274a.13` at
**T = 2022-01-01**), one planning agent, deterministic minimisation and regression, no hit rate, no
current-rule prediction. Where any other doc disagrees, the playbook wins. Do not reopen at 10:45.

**Nothing below is deleted.** Every idea stays in the repo — deferred, gated, or reframed. The
distinction that matters is *what you promise on stage* versus *what you point at when a judge asks
where this goes next.*

| File | Idea | Status |
|---|---|---|
| `AGENT_PLAYBOOK.md` | **EAD retrodiction** | **Critical path — must ship** |
| `product/CASE_LIBRARY.md` Tier 0 | Medicaid IFC candidate finding | **Beat 2 — stretch, 2:45 gate.** Ships `UNVERIFIED`; beat 1's validation does not transfer |
| `CORPUS.md`, `BACKTEST.md` | 8 titles, ~1,000 sections, hit rate | Deferred — roadmap answer, never a stage claim |
| `product/AGENTIC_DESIGN.md` | Six agent roles, pattern-library learning curve | Deferred — one agent ships; describe the rest as design |
| `IDEA.md` | Bayhaven, Bug A + Bug B | **Emergency fixture only. Not planned — real law is the product** |

Verified 26 July, 00:40 — facts you may say on stage:

- The `2022-01-01` eCFR snapshot of `8 CFR 274a.13` genuinely still reads **"180 days"**.
- eCFR XML embeds `<XREF>Link to an amendment published at …</XREF>` plus `EFFDNOTE`/`CITA` blocks
  **inside clause text** (5 and 12 respectively in part 274a). Phase 0 strips them — that strip is
  what makes the blinding claim true rather than decorative.
- If Medicaid comes up in Q&A: FR **2026-11094**, effective **31 July 2026**, comments close
  **31 July 2026**, states implement by **1 January 2027**. Not "December 2026", and do not say
  nobody has been affected.

---

## The real day

The old plan stopped at 7:15. The event runs to 9:30 and **the top teams demo twice.** Budget energy
and battery accordingly.

| Time | What | Note |
|---|---|---|
| 6:30–8:15 | Preflight (`PREFLIGHT.md`) | **Self-serve — send Claude no messages.** The 5h clock starts on your first one. |
| **8:15** | Claude window 1 opens | Deliberate start, anchored so window 3 opens fresh at 6:15 PM. |
| 8:00–10:00 | Check-in, breakfast | Bring photo ID. |
| 10:00–10:30 | Keynote — Prof. Jason Mars | |
| 10:30–10:45 | Briefing | **Rubric is released here and on Discord.** Write it down; it supersedes the Devpost text. |
| **10:45** | **Hacking opens** | First commit. Window 1 carries you to 1:15 PM. |
| 11:00–12:00 | Jac Workshop — "DON'T SKIP THIS" | See below. |
| 11:30 | Codex reset #1 → UI track | Parallel with Claude on the engine. |
| 1:00–2:15 | Lunch | Eat at the keyboard. |
| 3:30–4:30 | Career AMA | Skip. |
| 4:30–5:30 | YC workshop | Skip. |
| **4:30** | **Feature freeze** | Hard. No exceptions. The bounded UI taste gate must already pass. |
| **5:50** | **Partial submission checkpoint** | Draft on Devpost or you may not be judged. |
| **6:45** | **Internal submit deadline** | Not 7:15. |
| **7:15** | Submissions close — hard | Late = ineligible. |
| 7:30–8:15 | Demos, 4 min, parallel groups | |
| 8:45–9:15 | **Second-round demos** | Top teams. Bug B is your ammunition here. |
| 9:30 | Closing ceremony | |

### The workshop question — **resolved by having two people**

The plan collided with the 11:00–12:00 Jac workshop, and as a solo build it was a genuine tradeoff.
It isn't one any more: **P2 goes, P1 builds.** Mentors and organizers are in that room, organizers
run judging, and being seen costs you nothing now. P2 brings back anything the compiler docs got
wrong and any rubric detail the 10:30 briefing left ambiguous.

Preflight was 10/10, so P1 has no reason to attend. If a smoke test had failed, P1 goes too and the
engine waits an hour — an hour with someone who knows the compiler still beats four hours of an
agent guessing.

---

## Definition of done

By 4:30, one uninterrupted run must:

1. load the Bayhaven policy graph
2. run the agent live, generating applicants nobody wrote in advance
3. surface an invariant violation
4. minimise it to a smallest failing fact set
5. **reject** a broad patch, naming the fraud case that would slip through
6. accept a narrow patch
7. re-run every case deterministically and update the counts
8. reset with one keypress

If you can do that once, you can do it four times for judges.

### Bounded UI taste gate

Before 4:30, P2 runs [`UI_TASTE_BRIEF.md`](UI_TASTE_BRIEF.md) against the integrated workbench.
This is a readability, consistency, accessibility, and anti-slop check, not a new feature phase.
TasteSkill's landing-page hero, imagery, dependency, and animation prescriptions do not apply to
the four-panel product UI. The existing Jac/native-CSS stack and frozen contract remain fixed.

### Bounded JacHammer deployment gate

After the mounted integration, test, browser, and taste gates pass, make one 20-minute deployment
attempt using [`JACHAMMER_DEPLOYMENT_PLAN.md`](JACHAMMER_DEPLOYMENT_PLAN.md). Deploy the exact tested
pushed SHA through `jachammer.ai`; add no hosting feature, dependency, or contract change. If the
hosted app or its reset path is not stable after one redeploy, stop and record the demo locally with
`jac start app.jac`.

---

## Checkpoint cuts

Check the clock, not your optimism.

**Reordered 26 July against the official rubric** (`RUBRIC.md`). The previous order cut the minimiser
at 2:45 but UI polish only at 3:30 — that sacrificed a scoring component before a decorative one.
Under the real rubric, UI polish costs almost nothing (Demo & Story asks whether the flow *runs*, not
whether it's beautiful) while the minimiser carries both Technical Execution and Use of Jac.

| At | If behind, cut |
|---|---|
| 12:00 | Bug B. One bug, flawless. |
| 1:30 | **UI polish → plain styled panels, no animation.** Cut this first; it is the cheapest thing on the board. |
| 2:45 | The live agent loop → deterministic search over generated combinations. Keep generation. **Costs Use of Jac points — decide here, not at 4:00.** |
| 3:30 | The minimiser. Show the raw counterexample. **Close to un-cuttable — it is the hard part the rubric asks about.** |
| 4:00 | All model/network integration. Lock the happy path. |

The taste gate survives the 1:30 polish cut. "Plain styled panels, no animation" still means
projector-readable type, visible focus, one coherent token system, honest locked/fallback states,
and no decorative glow, repeated eyebrows, or fake status chrome.

**Never cut the code beat.** Use of Jac is 40% and the rubric says *"point to it in your demo, don't
just say it."* Forty seconds of `main.jac` on screen outscores any UI work you could do instead.

**Never cut:** graph semantics and walkers, the live generation step, the rejected patch, the fraud
regression, the fictional-data disclosure, the reset, the video, the submission.

---

## Submission checklist

**Rules and eligibility**

- [ ] ≥40% of repo is Jac — check GitHub's language bar before submitting
- [ ] Repo is **public**
- [ ] All commits timestamped inside 10:45 AM–7:15 PM
- [ ] Starred [github.com/jaseci-labs/jac](https://github.com/jaseci-labs/jac) *(on the official checklist)*
- [ ] **One main track: Agentic AI** ($2,000 / $1,000). **Confirmed 26 July** — pick one main track,
      then select special awards, which are judged separately. Do not also select Social Impact or
      Fintech/Open. `research/RULES_AND_RUBRIC.md` still records "no one-track restriction" and is
      out of date; the multi-track block in `IDEA.md` → Tracks is now dead, not conditional.
- [ ] **Special awards: Best Use of Jac** ($400) and **AI for Defense** ($500). Both genuine — see
      `DEVPOST_DRAFT.md` → Intended tracks for the exact framing.
- [ ] **Best JacHammer** ($400) — make the bounded JacHammer deployment attempt after the core gate;
      select the tool-usage award only if the public URL works at the recorded tested SHA.
- [ ] **Both members on the Devpost team**, both registered on Luma, both checked in
- [ ] Commits from **both** people timestamped inside 10:45 AM–7:15 PM

**Repository**

- [ ] README: problem, demo, Jac architecture, setup, limitations
- [ ] Repo flipped **public** (it is private as of 26 July 00:40 — `gh repo edit --visibility public`)
- [ ] No `.env`, keys, or tokens committed — **check this twice, you exported an API key today**.
      `.gitignore` now covers `.env*`, `*.pem`, `*.key`, and `.jac/`; verify with `git status` before
      every push and never `git add -f` a build directory.
- [ ] Fresh-clone launch instructions actually tested
- [ ] Pre-event research Markdown clearly labelled as planning, not implementation

**Product**

- [ ] Reset tested **three times in a row from a dirty state**, not once. `jac run` persists the root
      graph in `.jac/` and re-runs *accumulate* nodes — a reset that looks fine on the first press can
      show duplicated applicants or stale counts on the third. Verify counts return to baseline
      exactly each time.
- [ ] Model warmed before recording **and** before judging (`ollama ps` must show qwen3.6 resident)
- [ ] "Fictional policy · synthetic applicants" visible on screen
- [ ] Counts correct in both baseline and patched runs
- [ ] Model-outage fallback works
- [ ] Legible from twelve feet
- [ ] No unsupported legal, fairness, or production-readiness claims

**Video and pitch**

- [ ] 1:30, matches live Devpost requirements
- [ ] Problem stated within eight seconds
- [ ] Working product on screen, not slides
- [ ] Graph, walkers, and `by llm()` explicitly shown
- [ ] Audio checked, link works signed-out
- [ ] Local backup + three screenshots

---

## Things that will bite you

- **`pip install jac` is a name-squat.** Use the install script. See `JAC_GROUND_TRUTH.md` §1.
- **Jac needs Python 3.12+.**
- **You exported an API key.** It must not reach the repo.
- **The rubric changes at 10:30.** The Devpost criteria are what's published now; the briefing
  releases the real one. Adjust rather than assuming your research holds.
- **Fort Mason is cold and windy.** Bring a jacket regardless of forecast.
- **Stagger breaks — never both away at once.** With two people the project no longer stops for
  food, but it does stop if you both leave together. Front-load the hard parts anyway; the afternoon
  is for things you can do tired.
- **Two people is a coordination cost, not just capacity.** The failure mode is now merge conflicts
  and a silently-changed walker contract, not fatigue. Separate clones (`.jac/` accumulates graph
  state per working dir), absolute file ownership, and announce contract changes out loud.
- **Both sets of commits must land inside 10:45–7:15**, and both members must appear on the Devpost
  team. Organizers may inspect commit history.
- **Parallel-group judging** means your judges may not see the other strong projects. Pitch as if
  yours is the only one they'll remember, because for them it might be.

---

## One question for `#ask-an-organizer`

Ask exactly this, early:

> "Is the 40% Jac threshold measured by GitHub Linguist, and does generated or config code count
> toward the total?"

It's the only open question with a decision attached. The Saturday/Sunday discrepancy is a typo, and
3-vs-4 minutes is already resolved: build three minutes of content, hold the fourth for questions.

---

## Final operating principle

At every decision ask: **does this make the judge understand the failure, see Jac's role, or trust
the repair?** If not, cut it.
