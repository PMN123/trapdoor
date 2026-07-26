# Team split — two people, build day

Decided 26 July, ~10:30, when a second member joined. Team size 1–4, so this is clean on the rules.
Both members registered on Luma and checked in.

**Ownership rules here are binding.** Where this file and `AGENT_PLAYBOOK.md` → "Team" disagree, this
file wins; the playbook carries the phase specs and acceptance tests.

---

## The constraint has moved

Both members have full Claude and Codex access. **Agent capacity is no longer the bottleneck —
integration is.** With four-plus agent sessions live across two humans, the top build risks are now:

1. Two agents editing the same file
2. The walker contract changing without the other person hearing about it
3. Two people running `jac run` in the same working directory

Everything below exists to kill those three.

---

## Resources

| | P1 (you) | P2 (teammate) |
|---|---|---|
| Claude | All models | All models |
| Codex | 2 resets + one full week | 5.6 ("luna") |
| Qwen local | via MCP, usability iffy | local |

**Spend P2's Codex, hoard P1's.** P2's quota is fresher, and now that P2 owns the UI, both of P1's
Codex resets become emergency lifelines instead of one. That is a real gain over the solo plan.

**Use Opus for authoring Jac.** Jac syntax is the single largest build risk — neither member can
debug it by hand. Pair every file with `jac check` and the `validate_jac` MCP tool before running.

**Do not use Qwen to write Jac.** "Iffy" is fine, because authoring is not its job. Qwen's job is
being the free, offline-safe **byLLM runtime backend** (`ollama_chat/qwen3.6`) when conference wifi
dies. That role is verified and load-bearing — see `../PREFLIGHT_RESULTS.md`.

### The credits correction — read this before spending

Claude Code credits pay for the **coding agents**. They do **not** pay for Trapdoor's own `by llm()`
calls, which are Console/API billing and a separate bucket (`../MODEL_BUDGET.md`). So: burn freely on
Opus authoring the engine; the demo's inference still runs on local Qwen unless someone puts $20 on a
Console account. Confusing these two buckets is how the demo ends up without a model.

---

## Ownership — absolute, across people *and* agents

| | Owns | Never touches |
|---|---|---|
| **P1** | `main.jac`, node/edge types, every walker, the `by llm(tools=)` agent loop, minimiser, regression, `jac.toml` | `*.cl.jac`, styling, the ingester |
| **P2** | `*.cl.jac`, Tailwind, the four panels, the ingester module, video, Devpost draft, screenshots | `main.jac`, walker internals, `jac.toml` |

No file has two owners. If you need a change in the other person's file, ask — do not edit.

---

## P1 — engine, critical path

| Time | Work |
|---|---|
| 10:45–11:15 | **Phase 0 spec.** Define what "blinded" means and the exact shape of the stripped-clause artifact. **Hand-paste one section's text** so you are never blocked on P2's ingester. |
| 11:15–12:15 | Phase 1 — graph + deterministic evaluator |
| 12:15–1:30 | Phase 2 — planning agent, `by llm(tools=)` |
| 1:30–2:45 | Phase 3 — minimiser + patch cycle, **including the reject branch** |
| 2:45 | Gate call on Medicaid beat 2 — see the playbook's binding scope |
| 3:30–4:30 | Integrate P2's UI against the real engine |

P1 skips the 11:00 workshop and builds.

## P2 — two parallel agent tracks, both against a contract

| Time | Work |
|---|---|
| 10:45–11:00 | Clone into a **separate directory**, `jac --version` → 0.34.6, read `../PREFLIGHT_RESULTS.md` |
| 11:00–12:00 | **Jac workshop.** Bring back anything the compiler docs got wrong and any rubric detail the briefing left ambiguous |
| 12:00–3:30 | **Codex 5.6 session** → `*.cl.jac`: read `UI_TASTE_BRIEF.md`, audit first, then build four panels + the live agent activity log against **fixtures**, never a running engine |
| 12:00–2:00 | **Claude session, in parallel** → the eCFR ingester as an isolated module that writes a file P1's engine reads. Zero file overlap |
| 2:00–3:00 | Social-impact evidence pass (below) + walk the room, count the field |
| 3:30–4:30 | Integrate with P1 and pass the bounded `UI_TASTE_BRIEF.md` visual gate before freeze |
| 4:30–5:50 | Video, Devpost draft, screenshots, reset testing |

### UI taste is a gate, not scope

The vendored `design-taste-frontend` skill is an audit and preflight layer for P2, adapted in
[`UI_TASTE_BRIEF.md`](UI_TASTE_BRIEF.md). It does not generate Trapdoor's dashboard architecture,
add a dependency, reopen copy or contract decisions, or buy animation time. If polish is cut, keep
the readable type, focus states, one-theme/accent/radius system, honest states, and five-second
first-failure test.

---

## The walker contract

**P1 writes it before 11:30 and hands it to P2.** Walker names, arguments, and `reports` shapes.
P2's UI is built against that contract and seeded fixtures — *not* against a running engine, which
will not exist until Phase 2 lands.

If the contract changes, **P1 announces it out loud.** A silent rename is the one failure that costs
an hour neither of you has. Keep it in one file that P1 owns and P2 only reads.

## Two clones, not one

`jac run` persists the root graph in `.jac/` **per working directory**. Two people running in the
same directory accumulate each other's nodes and read wrong counts — the same trap that already
forced "test the reset three times from a dirty state." Separate clones, or `git worktree`. `.jac/`
stays gitignored.

## Git discipline

Short-lived branches, merge to `main` often, no force-push, no `git add -f` on a build directory.
**Commits from both people must be timestamped inside 10:45 AM–7:15 PM** — organizers may inspect
commit history, and a commit from an unregistered contributor is worse than no commit.

## Sync points

**12:00 · 1:30 · 2:45 · 3:30 · 4:30.** These are the existing checkpoint-cut times in
`BUILD_DAY_PLAN.md`, so the sync and the cut decision happen in the same breath. Two minutes each:
what landed, what's blocked, did the contract move.

**Never both away at once.** With two people the project no longer stops for food — but it does stop
if you leave together. Stagger breaks.

---

## What the second pair of hands does *not* buy

**Scope.** The binding scope in `AGENT_PLAYBOOK.md` does not move because capacity went up. The extra
capacity buys **depth and slack**: a rehearsed demo, a tested reset, a recorded video with two clean
takes, and a person free to think during judging. Every hackathon team that converts surplus capacity
into surplus features ships something half-integrated at 4:30.

The 2:45 Medicaid gate stays a gate.
