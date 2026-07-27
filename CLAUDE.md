# Trapdoor — project context for Claude Code

This is a **Jac 0.34.6** build. Before writing or editing any Jac:

1. Read **`AGENTS.md`** (shared with Codex) and **`docs/PREFLIGHT_RESULTS.md`** (verified toolchain facts).
2. Use the exported **`jac-*` skills** (in `.claude/skills/`) and/or the `jac` MCP server for authoritative
   syntax — do not rely on memory of older Jac.
3. Validate every file with `jac check` before running. The compiler is the source of truth.

Key gotchas (full list in `AGENTS.md`): capital `Root` in walker entry types; bracket filters `[?…]`;
`jac run` persists the graph in `.jac/`; byLLM needs `[byllm.model]` + `jac install`; use
**`ollama_chat/qwen3.6`** (local, free) — never the plain `ollama/` prefix.

**The entry point must stay named `main.jac`.** `jac start` defaults to that filename and ignores
`entry-point` in `jac.toml`, so hosted previews that run a bare `jac start` load it no matter what.
`main.jac` is the thin full-stack mount that exports `app`; the engine is `engine_core.jac`, which
must stay free of JSX. Run the engine demo with `jac run engine_core.jac`, tests with
`jac test engine_core.jac`.
