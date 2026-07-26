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
4. **Ownership:** P1 commits engine files (`main.jac`, walkers, node/edge types, `jac.toml`);
   P2 commits client files (`*.cl.jac`, styling, the ingester). A diff crossing that boundary means
   you edited someone else's file — stop, do not commit over it. See `docs/strategy/TEAM_SPLIT.md`.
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

## Canonical example

The `--kind web-app` scaffold type-checks clean and shows the whole stack (walker endpoints, typed
`reports`, `root spawn` from the client). The **meals jacpack is stale** (169 `jac check` errors) —
do not copy it. See `~/jac-scratch/demo/` and `~/jac-scratch/llmtest/`.
