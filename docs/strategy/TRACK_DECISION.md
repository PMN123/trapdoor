# Track decision — Agentic AI vs Social Impact

Written 26 July, ~10:35, after the published track list confirmed the one-main-track rule.

**Decision: default to Agentic AI. Confirm or switch at 5:00 PM with real information.**

---

## The published structure

Pick **one** main track, then select any special awards the project also fits. Special awards are
judged separately, so both can be won.

| Main track (pick one) | 1st | 2nd |
|---|---:|---:|
| **Agentic AI** | $2,000 | $1,000 |
| Fintech / Open | $1,500 | $800 |
| Social Impact | $1,500 | $800 |

| Special award (select separately) | |
|---|---:|
| Best JacHammer — *build with jachammer.ai* | $400 |
| Best Use of Jac — *hammers hardest on the language* | $400 |
| AI for Defense — *must use Jac* | $500 |

---

## Why Agentic AI, honestly

### The "less competition" premise is the weak part

The case for Social Impact was that Agentic AI is the flagship track at a Jac hackathon and will
therefore be crowded. That is probably true — and still not a reason to move.

Social Impact is the **most claimable** track at any hackathon. Every civic, health, education, and
accessibility project lands there, each with a sympathetic human story. Agentic AI is crowded with
projects that *call* themselves agentic; Social Impact is crowded with projects that genuinely
*are* impactful. Moving trades a field where Trapdoor wins on contrast for a field where it is the
technical outlier among sympathetic consumer apps.

Field softness is also not a variable under our control, and we cannot measure it from here. Fit is.

### Structural fit

| | Agentic AI rubric | Social Impact rubric |
|---|---|---|
| Unbounded generated case space | **the whole point** | invisible |
| `Attempt` nodes as memory across iterations | **the whole point** | invisible |
| Deterministic Jac **rejecting** the LLM's own patch | best 20 seconds of the demo | invisible |
| Beneficiary magnitude and evidence of need | not asked | **the whole point** |
| Who the product actually serves | — | agency rulemakers — *one step removed* from the person harmed |

Every distinctive thing about Trapdoor is an agentic mechanism. Under a Social Impact rubric all of
it reads as plumbing, and the question becomes "how many people does this help, how much, and how do
you know?" — where a prototype emitting *candidate contradictions for human review* competes badly
against something that touches end users directly.

`README.md` already commits to this: **"Not: the general public."** That is a deliberate, correct
product decision and a structural mismatch with "most significant societal impact."

Agentic AI is also the higher prize in both places.

---

## The hedge — costs nothing, so take it

Devpost track selection happens at **submission**, not now. The build is identical either way.

- Build the product as planned.
- **P2 walks the room and counts the field during the 2:00–3:00 slot** — Discord project channel,
  the tables nearby, anything organizers say about track volume.
- **Decide at 5:00 PM**, before the 5:50 partial-submission checkpoint.

The only thing that differs between the two pitches is which sentence opens it — and the opening
should lead with the human harm regardless. So the hedge costs one decision at 5:00 and nothing else.

---

## Making the Social Impact case real

Do these **regardless of track**. They strengthen the pitch in both, and every one of them is honest.

1. **Put a number on the affected population.** Not "people" — how many EAD renewals per year, and
   what USCIS processing times actually were against the 180-day auto-extension. Cite it.
   **P2, ~20 minutes.** Highest return per minute available today.
2. **Show the harm on screen.** One line above the four panels: *"This person filed on time and lost
   their legal right to work."* The UI is currently entirely engine-facing — nothing on it says a
   human was hurt. Near-zero cost.
3. **Shorten the beneficiary chain out loud** instead of hiding it: *"We don't serve the applicant.
   We serve the person who writes the rule the applicant lives under — that's the highest-leverage
   point in the system."* Stronger than pretending to be a benefits navigator, and it stays out of
   the CivicMesh lane `DECISION_LOG.md` already flags as occupied.
4. **Name the equity angle, once, without overclaiming.** A rule defect does not harm uniformly — it
   hits the people with no savings, no lawyer, and immigration status tied to employment.

What would genuinely convert this into a Social Impact winner is a **second defect in a different
sector**, which is exactly the Medicaid beat behind the 2:45 gate. Do not add it for the track. Take
it if the gate opens on its own terms.

**Claim discipline still binds.** Nothing here licenses a sentence the deterministic trace cannot
support. `BACKTEST.md` governs; if a social-impact framing needs a number we cannot cite, cut the
number, not the citation.

---

## Special awards — selected

- **Best Use of Jac** ($400). Genuine: the OSP graph *is* the domain model, walkers *are* the
  decision logic, the UI is `.cl.jac`, no TypeScript in the repo. Delete the graph and there is no
  product.
- **AI for Defense** ($500, must use Jac). Genuine, framed honestly. Trapdoor tests whether a rule
  set is satisfiable *before* it governs anyone; defense is among the most regulation-dense domains
  that exists, and **the FAR and DFARS live in CFR Title 48 — the same eCFR API this project already
  ingests.** Point the ingester at a different title and the engine is unchanged. No invented weapons
  angle, nothing reskinned, one concrete extension a judge can verify.
- **Best JacHammer** ($400) — **not selected** unless the project is actually built with
  jachammer.ai. It is a tool-usage award; the deep-Jac craft award is Best Use of Jac. Earlier
  revisions of `IDEA.md` conflated the two.

**Load-bearing test, applied before any claim:** if the feature backing a track claim could be
removed without breaking the demo, the claim is decoration and does not get made.
