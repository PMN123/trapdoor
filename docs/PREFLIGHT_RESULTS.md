# Preflight results — verified 2026-07-25 (night before)

Run against a **cold machine**. Everything below was executed, not assumed. Where reality
disagreed with `PREFLIGHT.md` / `JAC_GROUND_TRUTH.md`, the verified truth is here — **this file wins.**

**Toolchain: Jac `0.34.6`.** Installed via the official script. The CLI has drifted from what the
prep docs describe; the corrections below matter tomorrow morning.

## Scorecard

| # | Check | Status | Note |
|---|---|:--:|---|
| 1 | `jac --version` | ✅ | **0.34.6**, bundled Python 3.12 runtime |
| 2.1 | Hello world | ✅ | `jac run hello.jac` |
| 2.2 | Graph + walker + filter | ✅ | after syntax fixes (see below) |
| 2.3 | `by llm()` typed return | ✅ **live, on LOCAL Qwen** | `ollama_chat/qwen3.6`, no key, no cost (~21s/call) |
| 2.4 | Tool calling invokes tool | ✅ **live, on LOCAL Qwen** | real tool invocation confirmed (~5s) |
| 2.5 | `jac start` serves a page | ✅ | HTTP 200 on :8000 |
| 2.6 | Client renders from a walker | ✅ | full POST/LIST round-trip over `/walker/<Name>` |
| 3 | MCP / tooling | ✅ **exceeded** | `jac mcp` server exists + `jac guide` skills exported |
| 4 | Reference app | ⚠️ | meals jacpack is **stale** (169 `jac check` errors) — use the scaffold instead |
| 5 | Agents loaded | ✅ (tooling) | 40 Jac skills exported to `.claude/skills/` |

**Preflight is effectively 10/10 — and the AI runs free on the local model.** No API key was needed:
both byLLM tests pass live on local Qwen. Claude remains a one-line swap for the demo (see below).

---

## CLI drift — the corrections that will bite at 10:45

1. **Run a file:** `jac run file.jac` (bare `jac file.jac` still works).
2. **Scaffold full-stack:** `jac create <name> --kind web-app`. The doc's `--use client` is **dead** —
   `--use` now takes a **jacpack path/URL**. Kinds: cli, service, web-app, native-binary, …
3. **Serve:** `jac start` serves :8000; `jac dev` = hot reload; in a web-app dir `jac run` also serves.
4. **Filter syntax:** bracket only — `[?cond]`, `[?:Type, cond]`. Parenthesized `(?…)` was **removed**
   (error E0048).
5. **Walker entry type:** `can x with Root entry` — **capital `Root`** in type annotations, bare
   `root` as a value. Writing `` `root `` as the entry type fails at runtime.
6. **Spawn result:** `root spawn W()` returns the **walker**, not the reports. Read `result.reports`,
   and type the channel: `has reports: list[T] = [];` (omitting `= []` makes it a required param).

## Persistence — the surprise that will double your demo output

`jac run` **persists the root graph** in a `.jac/` directory in the working dir. Re-running a script
**accumulates** nodes (a filter that should return one Bob returned three after three runs). For a
repeatable demo or test, `rm -rf .jac` first. Great for a real app; a trap for a scripted demo.

## byLLM — three things the prep doc gets wrong, all fixed here

The `by llm()` mechanism works, but three things must be right — all verified live:

**1. It's a capability that must be installed per-project.** Real LLM calls (local OR cloud) need
`litellm` in the project's `.jac/venv`. Loose scripts in a bare dir throw
*"'litellm' is required … Capability 'llm' is required but not installed."* Fix: work inside a
`jac.toml` project and declare the capability, then `jac install`:

```toml
[byllm.model]
default_model = "${LLM_MODEL:-ollama_chat/qwen3.6}"   # local by default; override per-shell for Claude
```

**2. The doc's 2.3 snippet omits the import + glob.** Correct shape:

```jac
import from jaclang.byllm.lib { Model }
glob llm: Model = Model(model_name="ollama_chat/qwen3.6");

obj Verdict { has label: str; has confidence: float; has reason: str; }
sem Verdict.confidence = "A value between 0.0 and 1.0";
sem classify = "Classify whether an insurance denial was unfair.";
def classify(text: str) -> Verdict by llm();   # bare `llm` = the glob named `llm`
```

**3. For local Ollama, use `ollama_chat/`, NOT `ollama/`.** With `ollama/qwen3.6`, typed/structured
returns fail — *"typed-output generation failed after 4 attempts … got str."* Switching to
**`ollama_chat/qwen3.6`** (litellm's native `/api/chat` provider) makes both structured output and
tool-calling work. This one-word change is the difference between "local is unusable" and "local is free."

### Verified working — local Qwen, no key, no cost

- **2.3 typed `Verdict`** → `label="unfair", confidence=0.95`, coherent reason. ~21s/call.
- **2.4 tool calling** → tool actually invoked (`[tool called with 47]`), answered "odd". ~5s.
- Also confirmed: plain `-> str` works on `ollama/` too; Qwen3.6 emits **no `<think>` tags** and
  produces clean JSON when asked directly — the model was never the problem, the provider prefix was.
- Reference project: `~/jac-scratch/llmtest/` (jac.toml has `[byllm.model]`, `jac install` done).
- `MockLLM` (`import from jaclang.byllm.lib { MockLLM }`, `config={"outputs":[Verdict(...)]}`) needs
  **no capability install** — use it in `jac test` so tests never hit a live model.

### Swapping to Claude for the demo (one line)

Local Qwen is free and unlimited — right for the whole build/red-team loop. But it's ~20s per typed
call and a 35B model; for the **live demo** (speed + adversarial reasoning quality) Claude may be worth
it. With the `default_model = "${LLM_MODEL:-...}"` pattern above, no code changes — just:

```bash
export ANTHROPIC_API_KEY='sk-ant-...'
LLM_MODEL=claude-haiku-4-5-20251001 jac start      # or claude-sonnet-4-6 for max quality
```

So: **build free on local, keep Claude credits as an optional demo-day upgrade** — not a prerequisite.

## Reference app — use the scaffold, NOT the meals jacpack

- **`jac create demo --kind web-app`** produces a working walker-backed guestbook that
  **type-checks 100% clean** on 0.34.6. It already demonstrates `walker:pub`, typed
  `reports: list[Message]`, and `root spawn` from the client with zero hand-written HTTP.
  Read `~/jac-scratch/demo/{main,endpoints.sv,frontend.impl}.jac`. **This is the canonical example.**
- **The meals jacpack is stale:** `jac check main.jac` → **169 errors** (parse-level `Missing ';'`,
  type-assignment errors, `global` keyword). It targets an older Jac. Don't paste it to agents as truth.
- **Response envelope:** `{ "ok": true, "data": { "result": …, "reports": […] }, "error": null, "meta": … }`.
  Endpoints are `POST /walker/<Name>`.

## Authoritative Jac tooling for the agents (the highest-leverage prep)

Both of these kill the "agents hallucinate Jac" risk `JAC_GROUND_TRUTH.md` was written to mitigate:

1. **Exported skills — DONE.** `jac guide --export .claude/skills` wrote **40 version-matched guides**
   as Claude Code skills (gitignored). Any Claude Code session opened in this repo auto-loads them.
   Start points: `jac-project-kinds`, `jac-core-cheatsheet`, `jac-walker-patterns`,
   `jac-node-edge-patterns`, `jac-by-llm`, `jac-sv-endpoints`, `jac-cl-components`.
2. **MCP server — TO WIRE.** `jac mcp` (stdio) exposes **46 resources + 19 tools**, including
   `validate_jac` (full type-check), `check_syntax`, `explain_error`, `search_docs`, `get_example`,
   `format_jac`, `get_ast`. Wire it into Claude Code so agents validate their own Jac against the real
   compiler before running:

   ```bash
   claude mcp add jac -- jac mcp          # Claude Code; add --scope user to make it global
   ```

### Cross-agent (Claude Code ⇄ Codex) — the setup works for both

Alternating between Claude and Codex is a first-class goal. What each reads:

- **Claude Code:** the 40 exported skills in `.claude/skills/` (auto-loaded in this repo) + the project
  `CLAUDE.md` (points at this doc) + the `jac` MCP server.
- **Codex:** does **not** read Claude skills. It reads **`AGENTS.md`** at the repo root (auto, walks up
  from cwd) — created here, it carries the same corrections + points at this doc. Wire the MCP server
  into `~/.codex/config.toml` (it already has an `[mcp_servers]` section):

  ```toml
  [mcp_servers.jac]
  command = "jac"
  args = ["mcp"]
  ```

- **Both** can also just run `jac guide --search <topic>` / `jac guide <name>` and `jac check <file>`
  directly in the shell — universal, no MCP needed. Tell Codex explicitly: *validate every Jac file with
  `jac check` (or the MCP `validate_jac` tool) before running, and consult `jac guide` before inventing
  syntax.* Restart Codex after editing its config.

## Environment notes

- System Python is **3.14.6**; irrelevant — the installer bundles its own 3.12 runtime.
- `jac` binary: `~/.local/bin/jac` (on PATH).
- macOS lacks `timeout(1)`; use `gtimeout` (coreutils) or background+kill if you need it.
- Scratch work lives in `~/jac-scratch/` (hello, graph, ai_mock, ai, agent, demo/, meals/).
