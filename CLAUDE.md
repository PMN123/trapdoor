# Trapdoor — project context for Claude Code

This project was built and verified with **Jac 0.34.6**. An organizer has since asked the team to
confirm whether the event requires a 0.16.x or 0.30.x toolchain. Do not change the compiler or the
project pin until the organizer supplies the exact full version.

Before writing or editing any Jac:

1. Read **`AGENTS.md`** (shared with Codex) and **`docs/PREFLIGHT_RESULTS.md`** (verified toolchain facts).
2. Use the project **`jac` MCP server** for authoritative syntax and compiler tools. In Claude Code,
   approve it with `/mcp`, call `understand_jac_and_jaseci`, fetch `jac://guide/pitfalls` and
   `jac://guide/patterns`, then fetch the task-specific `jac://...` resources. Do **not** use
   exported `.claude/skills/jac-*` files.
3. Validate every edited file with the MCP `validate_jac` tool and `jac check` before running. The
   live compiler is the source of truth.

Key gotchas (full list in `AGENTS.md`): capital `Root` in walker entry types; bracket filters `[?…]`;
`jac run` persists the graph in `.jac/`; byLLM needs `[byllm.model]` + `jac install`; use
**`ollama_chat/qwen3.6`** (local, free) — never the plain `ollama/` prefix.
