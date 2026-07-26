# Model Access and Budget

**Status: UNRESOLVED. Resolve before 10:45 AM — this is a hard blocker for the entire `by llm()`
architecture.**

---

## The correction

An earlier revision of this repo assumed $100 of **Anthropic API credits** were available. That was
Claude's inference from "usage credits," not something the user stated, and **it is wrong.**

Verified against Anthropic's support documentation:

> Paid Claude subscriptions (Pro, Max, Team, Enterprise) and Claude Console/API billing are
> **separate products.** A paid Claude plan does not include API credits.

Subscription usage credits cover overflow on Claude.ai and Claude Code — chat and coding-agent usage.
They **cannot** pay for API calls made by an application through the Console. byLLM calling Claude
from inside Trapdoor is Console/API usage, and it needs its own billing.

**Practical consequence:** the $100 pays for your *coding agents* tomorrow. It does **not** pay for
Trapdoor's own runtime inference. Those are different buckets.

---

## Options, best first

### 1. Sponsor credits — ask tonight, ask again at check-in

JacHacks SF sponsors include **Google DeepMind, NVIDIA, Base44, Lovable, Koyal AI, and NSF**.
Hackathons routinely distribute API credits to participants, and sponsors generally *want* them used.

**Post in `#ask-an-organizer` tonight** and ask at the sponsor tables during 8:00–10:00 check-in.
Ten minutes of asking is worth more than any other item on this page.

### 2. Google Gemini free tier

byLLM sits on LiteLLM-style provider routing, so Gemini is a supported backend. Gemini's free tier is
generous enough to plausibly cover a scan of this size.

**DeepMind is a sponsor** — using Gemini is both free and rhetorically well-aimed at the room.

Verify during preflight that `by llm(model="gemini/...")` resolves with your key before depending on
it.

### 3. Local Qwen3.6 — **confirmed available, treat as the working default**

The user is running **Qwen3.6 locally.** Free, unlimited, and **works without network** — a genuine
advantage on conference wifi, which is historically what kills demos. Plan around this and treat
everything else as upside.

Two things to verify in preflight:

- **byLLM can route to it.** Ollama-style local endpoints are supported through byLLM's provider
  routing, but confirm the exact `by llm(model="...")` string resolves before depending on it. This
  is preflight check M2.
- **Throughput.** Time a single extraction call. At 4 seconds per call a 4,000-call scan is over four
  hours and the scan must shrink; at under a second it's fine. Measure, then set scan size — don't
  guess.

Quality is the real tradeoff, and it bites hardest on **clause extraction**, where a dropped
subsection becomes a false finding. Mitigate with tight typed schemas and rich `sem` annotations, and
hand-spot-check more extractions than you would with a frontier model.

**Hybrid is the best configuration if any paid access materialises:** run the bulk scan locally on
Qwen for free, and spend a small paid balance only on the handful of calls that are visible to judges
— the demo-path hypothesis, the repair draft, and the grading of seed cases. Twenty dollars of Haiku
covers that comfortably, and quality where it shows.

**If Qwen struggles with structured extraction specifically**, that's the signal to buy a small
Console balance rather than to abandon the scan. Extraction fidelity is the one place where model
quality converts directly into whether your findings are real.

### 4. Put $20–50 on a Console account

Simplest, entirely under your control, and you keep whatever's unused. If the scan is the centrepiece
of the pitch, this is cheap insurance against the other three falling through.

---

## Re-scoping the scan

**Do not plan 1,000 rules against an unconfirmed budget.** Scale is a dial, and the demo must be
presentable at whatever has finished by 4:30.

| Budget reality | Scan size | What you can still claim |
|---|---|---|
| Sponsor or paid API credits | 500–1,000 sections | Full hit-rate claim with a real denominator |
| **Qwen local + small paid balance** *(likely)* | 300–800 | Full claim; bulk scan local, judge-visible calls on Haiku |
| Qwen local only | 150–400, throughput permitting | Same claim, smaller sample — state the sample size plainly |
| Gemini free tier | 200–400 | Same claim, smaller sample |
| Nothing works | 8 seed cases from `CASE_LIBRARY.md` | Deterministic engine + hand-verified cases. Lose the scale claim, keep the demo. |

**A smaller sample honestly reported beats a large one you can't substantiate.** "I sampled 180
sections and 12 of 17 proposals matched the actual amendment" is a completely respectable result and
nobody will hold the sample size against you. Inflating it is what gets you disqualified.

---

## Cost drivers, if you are paying

The dominant cost is **input tokens on clause extraction** — CFR sections are long and you feed them
whole. Roughly: ~1,000 extractions, ~2,400 probe iterations, ~300 drafts and grades; order 9M input
and 2.5M output tokens across a full run.

Three rules:

1. **Use the cheapest capable model for the batch.** Reserve anything larger for the handful of calls
   on the visible demo path. Running the scan on a frontier model is how you burn the whole budget
   before the batch finishes.
2. **Check spend after the first 50 rules and extrapolate** before committing to the full run.
3. **Checkpoint to disk after every rule.** If you hit a limit, you keep everything already computed.

---

## Preflight additions

Add to the `PREFLIGHT.md` scorecard:

| # | Check | Status |
|---|---|:--:|
| M1 | Model backend confirmed and named | ☐ |
| M2 | A `by llm()` call succeeds against that backend | ☐ |
| M3 | Sponsor credits asked for on Discord | ☐ |
| M4 | Fallback backend tested (local or free tier) | ☐ |
| M5 | Scan size set to match confirmed budget | ☐ |

**If M1 and M2 are not green by 10:45, the first build task is fixing them** — before any graph
modelling. Everything downstream depends on inference working.
