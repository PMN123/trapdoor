---
name: atomic-commit
description: Commit current work as one or more atomic commits — one logical change each, gated on `jac check` and a secrets scan before anything lands. Use when finishing a unit of work, before switching tasks, or when `git status` has drifted into a pile of unrelated edits. Enforces the JacHacks audit-trail rules (commits inside the hacking window, never rewrite pushed history) and the two-person file-ownership boundary in docs/strategy/TEAM_SPLIT.md.
---

# Atomic commit

## Why this matters on this project specifically

**Organizers may inspect commit history to verify the build timeline.** A steady sequence of small
commits across the day is evidence the project was built at the event. One 3,000-line commit at
7:10 PM reads as pre-built code being dumped, and that is a disqualification conversation, not a
style preference.

**Two people, four-plus agent sessions.** Small commits merge. Large ones conflict, and a conflict
in `main.jac` at 4:00 PM costs an hour nobody has.

## The rule

**One logical change per commit.** A commit either does one thing completely, or it is two commits.

Three tests — fail any one and split:

1. Can you describe it in one line without the word "and"?
2. Would reverting it undo exactly one decision?
3. Does the repo still build afterwards?

Test 3 failing means the work is *unfinished*, not that the commit is too big. Finish it, then commit.

## Procedure

1. **Read the diff.** `git status` then `git diff`. Never assume what changed — agents touch more
   files than they report.
2. **Secrets gate.** Confirm no `.env*`, `*.key`, `*.pem`, `secrets.toml`, or `.jac/` is staged.
   Never `git add -A` without reading `git status` first. **Never `git add -f`** — that flag exists
   to defeat `.gitignore`, and `.gitignore` is what keeps keys and the persisted graph out of the repo.
3. **Build gate.** Run `jac check <file>` (or the `jac` MCP `validate_jac` tool) on every `.jac` file
   in the diff. A commit that does not type-check is not atomic, it is a landmine for the other person.
4. **Ownership gate.** P1 commits engine files (`main.jac`, walkers, node/edge types, `jac.toml`).
   P2 commits client files (`*.cl.jac`, styling, the ingester). **If your diff crosses that boundary
   you have edited someone else's file** — stop and talk to them rather than committing over it.
   See `docs/strategy/TEAM_SPLIT.md`.
5. **Stage by concern**, not by convenience: `git add <path>` or `git add -p` for hunk-level splits.
6. **Commit** using the format below.
7. **Repeat** until `git status` is clean. Then push.

## Message format

```
<type>: <imperative summary, 72 chars or less>

<why this change exists — the diff already says what changed>
<any consequence the other person needs to know, especially a contract change>
```

Types: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`.

**If the commit changes the walker contract** — a walker name, an argument, a `reports` shape — say
so on its own line and tell the other person out loud. A silent rename is the single most expensive
failure available today.

## Hard prohibitions

- **Never rewrite pushed history.** No `--amend`, `rebase -i`, `reset --hard`, or force-push on
  anything already pushed. The commit timeline *is* the audit trail — preserve timestamps rather
  than rewriting them.
- **Never commit `.jac/`.** It holds the project venv and the persisted demo graph. Committing it
  leaks demo state and skews the language bar toward Python, which puts the ≥40% Jac rule at risk.
- **Implementation commits belong inside the hacking window** (10:45 AM–7:15 PM on event day).
  Planning and research commits before it are permitted and are clearly labelled as such.

## When `git status` is already a mess

Do not commit a pile as one commit to "clean it up." Use `git add -p` and split by concern — engine
change, UI change, docs change, config change. If two concerns genuinely touch the same hunk, commit
the whole hunk with the more important type and explain both in the body.
