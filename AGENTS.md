# Agent instructions — Trapdoor (Jac build)

Read this first, every session. Applies to **Codex and Claude Code alike**. Full verified detail:
`docs/PREFLIGHT_RESULTS.md`. Original ground truth: `docs/JAC_GROUND_TRUTH.md` (but where the two
disagree, `PREFLIGHT_RESULTS.md` wins — it was verified against the installed compiler).

## Toolchain: Jac 0.34.6

Do not assume older-Jac syntax from memory. Before writing Jac, consult authoritative sources:

- **Run `jac guide --search <topic>`** or `jac guide <name>` (e.g. `jac-walker-patterns`,
  `jac-node-edge-patterns`, `jac-by-llm`, `jac-sv-endpoints`, `jac-cl-components`). 40 version-matched guides.
- **Use the `jac` MCP server** if wired in: tools `validate_jac`, `check_syntax`, `search_docs`,
  `get_example`, `explain_error`, `format_jac`.
- **Validate before running:** `jac check <file>` (or MCP `validate_jac`) on every file you touch.
  The compiler's error messages are precise — trust them over your priors.

## CLI facts that differ from older docs

- Run a file: `jac run file.jac`.  Serve full-stack: `jac start` (or `jac dev` for hot reload).
- Scaffold: `jac create <name> --kind web-app` (NOT `--use client`).
- Filters are bracket-only: `[?cond]`, `[?:Type, cond]`. `(?…)` was removed.
- Walker entry uses capital `Root` in the type position: `can x with Root entry`. Bare `root` as a value.
- `root spawn W()` returns the **walker**; read results from `result.reports`. Type the channel:
  `has reports: list[T] = [];`.
- **`jac run` persists the graph in `.jac/`** — re-runs accumulate nodes. `rm -rf .jac` (or `jac clean`)
  for a fresh graph in demos/tests.
- **`jac start`'s filename is a positional with `default: main.jac`, and it does NOT read
  `entry-point` from `jac.toml`.** The key is honoured only when you name the file yourself. Any host
  that runs a bare `jac start` — the Jac IDE sandbox, the JacHammer preview — compiles `main.jac` as
  the client entry regardless. So **the full-stack entry must literally be `main.jac`**: the generated
  `_entry.js` does `import { app } from "./main.js"`, and if that module exports no `app` the mount
  throws and the page renders blank with *"does not provide an export named 'app'"* in the console.
  This is why the engine lives in `engine_core.jac` and `main.jac` is a thin mount.

## Compiler gotchas found while building the engine — 26 July, verified on 0.34.6

These cost real time and are **not** in the guides. Check here before assuming your Jac is wrong.

1. **A graph reference inside an f-string crashes the checker.** `f"A{len([n ->:E:-> [?:T]]) + 1}"`
   fails with `'AtomTrailer' object has no attribute 'left'` — **no line number, no file, no hint.**
   Hoist the reference to a local first. If `jac check` dies with that message, this is why.
2. **`sem` values take adjacent string literals, not `+`.** `sem X.y = "a" "b";` is fine;
   `sem X.y = "a" + "b";` is a parse error. Wrapping a long `sem` across lines needs the adjacent
   form.
3. **`by llm(tools=[...])` consumes more than one MockLLM output per call.** A single-element
   `config={"outputs": [x]}` dies with `IndexError: pop from empty list`. Queue the same object 2–3×.
4. **Function docstrings go *before* the `def`, never inside the body** (`W0060`, usually plus a
   bogus `E0002 Missing ';'` on the next line). Archetype docstrings inside the body are fine.
5. **`def f() -> T` trips lint `W3005`.** A zero-argument function is `def f -> T`, no parens.
6. **Never name a `.jac` file after a Python stdlib module.** A file called `bisect.jac` detonates
   the runtime with a circular-import traceback through `random`/`tempfile` that names none of your
   code.
7. **Multi-condition nested filters against globs warn `W1051`.** `[root --> [?:P, a == G1, b == G2]]`
   can't resolve; a type-only filter plus an explicit `if` in a loop is warning-free and clearer.
8. **Swapping in `MockLLM` needs `glob llm: any`,** because `MockLLM` is not assignable to `Model`
   (`E1001`). Silence the resulting `W1037` with a trailing `# jac:ignore[W1037]` — the suppression
   comment works and keeps `jac check` at zero warnings.

## byLLM (the AI layer)

- It's a **capability**: declare `[byllm.model]` in `jac.toml` and `jac install` so `litellm` lands in
  `.jac/venv`. Without it, live calls throw *"'litellm' is required."*
- Default to the **local model** — free, no key:
  ```toml
  [byllm.model]
  default_model = "${LLM_MODEL:-ollama_chat/qwen3.6}"
  ```
  Ensure Ollama is up: `brew services start ollama`.
- **Use `ollama_chat/`, never `ollama/`** — the plain prefix breaks typed/structured output and tools.
- Code shape: `import from jaclang.byllm.lib { Model }`; `glob llm: Model = Model(model_name=...)`;
  describe every LLM-visible thing with `sem` (not docstrings); `def f(...) -> T by llm(tools=[...])`.
- Tests: use `MockLLM` (`config={"outputs":[...]}`) so `jac test` never hits a live model.
- Demo-day Claude swap (optional): `LLM_MODEL=claude-haiku-4-5-20251001 jac start` with `ANTHROPIC_API_KEY` set.

## Frontend design gate

Before any `*.cl.jac` or CSS work, P2 must read the vendored
`design-taste-frontend` skill and `docs/strategy/UI_TASTE_BRIEF.md`. TasteSkill explicitly excludes
dashboards and data tables, so use its brief inference, redesign audit, consistency locks,
accessibility rules, anti-slop rules, and final preflight as a review layer. The Jac client skills,
frozen walker contract, existing stack, and repository rules take precedence over its
React/Next/npm, landing-page, imagery, and motion prescriptions.

This gate does not change ownership: P2 alone edits client Jac and styling; P1 alone mounts the
client or changes `engine_core.jac` and `jac.toml`. Add no UI dependency or feature to satisfy a taste rule.
The bounded visual gate must pass before screenshots and video even when animation and other polish
have been cut.

## Committing — atomic commits are mandatory

Same rules for Codex and Claude Code. Claude Code has this as the `atomic-commit` skill
(`.claude/skills/atomic-commit/SKILL.md`); Codex, follow it from here.

**Why:** organizers may inspect commit history to verify the build timeline. A steady sequence of
small commits across the day is evidence the project was built at the event; one 3,000-line commit
at 7:10 PM reads as pre-built code. Also, two people and four-plus agent sessions — small commits
merge, large ones conflict.

**The rule:** one logical change per commit. Split if you cannot describe it in one line without
"and", or if reverting it would undo more than one decision.

**Gates, in order, every time:**

1. `git status` and `git diff` — read what actually changed. Never `git add -A` blind.
2. **Secrets:** nothing matching `.env*`, `*.key`, `*.pem`, `secrets.toml`, or `.jac/` may be staged.
   **Never `git add -f`.**
3. **Build:** `jac check <file>` on every `.jac` file in the diff. A commit that does not type-check
   is a landmine for the other person.
4. **Ownership:** P1 commits engine files (`engine_core.jac`, `engine/**`, `engine_core.test.jac`, `jac.toml`);
   P2 commits client files (`*.cl.jac`, styling, the ingester). A diff crossing that boundary means
   you edited someone else's file — stop, do not commit over it. See `docs/strategy/TEAM_SPLIT.md`.
   **`docs/CONTRACT.md` is P1-owned and read-only for P2.**
5. Stage by concern (`git add <path>` / `git add -p`), commit, repeat until clean.

**Message format:**

```
<type>: <imperative summary, <=72 chars>

<why the change exists — the diff already says what>
<call out any walker-contract change on its own line>
```

Types: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`.

**Never:** rewrite pushed history (`--amend`, `rebase -i`, `reset --hard`, force-push) — the commit
timeline *is* the audit trail. Never commit `.jac/`. Keep implementation commits inside the
10:45 AM–7:15 PM hacking window.

## Build-day documentation — mandatory

`docs/BUILD_LOG_2026-07-26.md` is the append-only receipt for today's work. The main/orchestrating
agent owns that file so parallel workers do not create conflicts. Every worker must return a compact
receipt to the orchestrator instead of editing the log unless it was explicitly assigned ownership.

After every user decision or agent handoff, record:

- local timestamp, owner, agent/model, branch, and commit SHA when one exists;
- the exact prompt when available; otherwise label the reconstruction **NORMALIZED**, never verbatim;
- the decision or discussion outcome, files changed, and contract impact;
- validation commands with actual results; and
- review disposition and the next prompt or gate.

Never record API keys, `.env` contents, credentials, private data, or hidden model reasoning. Record
the user-visible decision and evidence instead. Material product choices also get a concise entry in
`docs/DECISION_LOG.md`; do not duplicate full prompts there.

## Canonical example

The `--kind web-app` scaffold type-checks clean and shows the whole stack (walker endpoints, typed
`reports`, `root spawn` from the client). The **meals jacpack is stale** (169 `jac check` errors) —
do not copy it. See `~/jac-scratch/demo/` and `~/jac-scratch/llmtest/`.
