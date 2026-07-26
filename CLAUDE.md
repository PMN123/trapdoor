# Trapdoor — project context for Claude Code

This is a **Jac 0.34.6** build. Before writing or editing any Jac:

1. Read **`AGENTS.md`** (shared with Codex) and **`docs/PREFLIGHT_RESULTS.md`** (verified toolchain facts).
2. Use the exported **`jac-*` skills** (in `.claude/skills/`) and/or the `jac` MCP server for authoritative
   syntax — do not rely on memory of older Jac.
3. Validate every file with `jac check` before running. The compiler is the source of truth.

Key gotchas (full list in `AGENTS.md`): capital `Root` in walker entry types; bracket filters `[?…]`;
`jac run` persists the graph in `.jac/`; byLLM needs `[byllm.model]` + `jac install`; use
**`ollama_chat/qwen3.6`** (local, free) — never the plain `ollama/` prefix.
