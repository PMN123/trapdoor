# Preflight — before 10:45 AM

**Do this tonight if you're awake, otherwise self-serve from 6:30 AM without messaging Claude.**
Everything here is environment setup and learning on a throwaway repo. None of it is submission code.

**Hard rule: work in `~/jac-scratch`, not in the Trapdoor repo.** The submission repo gets its first
commit at 10:45 AM and contains nothing written earlier except the Markdown already in `docs/`.

---

## Session windows — anchored on submission

**The clock starts on your first message to Claude, not when you wake up.** That is the mechanic the
whole plan hinges on: preflight is you running shell commands and reading output, so it costs nothing
if you don't message. Do preflight self-serve from 6:30, **send zero messages**, and start the clock
deliberately at 8:15.

Anchor the tiling on **7:15 PM submission** — the one moment where being blocked is unrecoverable.
Everything else has a workaround.

| Window | Clock | Covers |
|---|---|---|
| 1 | 8:15 AM – 1:15 PM | Late preflight, briefing, build start 10:45, Phases 0–2 |
| 2 | 1:15 – 6:15 PM | Phases 3–6. Feature freeze, video, 5:50 checkpoint |
| 3 | 6:15 – 11:15 PM | **Submission crunch**, judging, second round, closing |

Why the seams land well:

- **1:15 PM** falls inside lunch (1:00–2:15) — a natural pause
- **6:15 PM** opens a *fresh* five-hour window right before the 6:45 internal deadline and the 7:15
  hard stop, and carries through judging and the 8:45 second round

### The two risks

**If preflight slips to the venue.** An 8:15 start puts preflight against check-in, breakfast, the
10:00 keynote, and the 10:30 briefing — where the real rubric drops and you should be present. That
leaves under two hours in a noisy room with no slack if the install fights you. **Do preflight
tonight, or self-serve at 6:30.** If you must do it cold at the venue, start the clock at 6:30
instead and accept weaker alignment (W1 6:30–11:30, W2 11:30–4:30, W3 4:30–9:30).

**Window 2 depletion at the 5:50 checkpoint.** Video recording (5:20–5:45) and the partial submission
sit four hours deep into W2. Front-load W2 — finish the engine early in it and treat the last hour as
low-Claude work you can do solo.

### Codex

Reset #1 at 11:30 for the UI track, parallel with Claude on the engine. **Hold reset #2 until after
4 PM** — it's the emergency lifeline, not a productivity boost. If window 1 runs dry before 1:15,
pull reset #1 forward and let Codex carry Phase 0.

Codex: you have two resets. Spend one at the start of the build as a parallel worker. **Hold the
second until after 4 PM** — that's your emergency lifeline, not a productivity boost.

---

## Step 1 — Install (10 min)

```bash
curl -fsSL https://raw.githubusercontent.com/jaseci-labs/jaseci/main/scripts/install.sh | bash
jac --version
```

**Do not `pip install jac`** — that's a name-squatted Jinja package. See `JAC_GROUND_TRUTH.md` §1.

Record the exact version string somewhere you can paste it. Pin it. Do not upgrade anything after
this point today.

Install the VS Code extension: search `jaclang`, "Jac Language Support" by Jaseci Labs.

**Pass criteria:** `jac --version` prints the ASCII logo and a Python 3.12+ line.

---

## Step 2 — Six smoke tests (45 min)

Run these in `~/jac-scratch`. Each one exists because it de-risks a specific thing that could eat
your afternoon. **Any failure here is worth an hour of your morning; the same failure at 2 PM costs
you the hackathon.**

### 2.1 — Hello

```bash
mkdir -p ~/jac-scratch && cd ~/jac-scratch
cat > hello.jac <<'EOF'
with entry {
    print("Hello from Jac!");
}
EOF
jac hello.jac
```

**Pass:** prints `Hello from Jac!`

### 2.2 — Graph and walker

```bash
cat > graph.jac <<'EOF'
node Person {
    has name: str;
    has age: int = 0;
}

walker Greeter {
    can start with Root entry {
        visit [-->];
    }
    can greet with Person entry {
        report here.name;
        visit [-->];
    }
}

with entry {
    root ++> Person(name="Alice", age=25);
    root ++> Person(name="Bob", age=30);
    print(root spawn Greeter());
    print([root -->][?age >= 28]);
}
EOF
jac graph.jac
```

**Pass:** reports both names; the filter returns only Bob.
**This proves:** node creation, `++>`, walker abilities, `visit`, `report`, `spawn`, filtered queries.
That's the entire graph engine Trapdoor needs.

### 2.3 — `by llm()` with a typed return ← **the one most likely to fail**

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
cat > ai.jac <<'EOF'
obj Verdict {
    has label: str;
    has confidence: float;
    has reason: str;
}

sem classify = "Classify the sentiment of the text.";
sem Verdict.confidence = "A value between 0.0 and 1.0";

def classify(text: str) -> Verdict by llm();

with entry {
    v = classify("This policy denied me because my documents burned in the fire.");
    print(v.label, v.confidence, v.reason);
}
EOF
jac ai.jac
```

**Pass:** prints three populated fields with no JSON parsing anywhere in your code.
**If this fails, everything downstream fails.** Debug it now. Check the key, check `byllm` is
installed (`pip show byllm`), and try `by llm(model="claude-haiku-4-5-20251001")` explicitly.

### 2.4 — Tool calling (the agentic core)

```bash
cat > agent.jac <<'EOF'
def check_number(n: int) -> str {
    print(f"  [tool called with {n}]");
    return "even" if n % 2 == 0 else "odd";
}

def analyze(question: str) -> str by llm(tools=[check_number]);

with entry {
    print(analyze("Is 47 even or odd? Use your tool."));
}
EOF
jac agent.jac
```

**Pass:** you see `[tool called with 47]` printed — proving the model actually invoked your function
rather than guessing. **This is your rubric score for Depth of Agentic Behavior.** If the tool line
never prints, the loop isn't real and you need to fix it before building on it.

### 2.5 — Full-stack scaffold

```bash
cd ~/jac-scratch
jac create demo --use client
cd demo
jac install
jac start
```

**Pass:** `http://localhost:8000` serves a page. Kill it, edit a string in `main.jac`, restart,
confirm the change appears.
**This proves:** jac-client installs, Bun/Vite resolve, the dev server binds. If this fails you have
no UI story and need to know at 6 AM, not 3 PM.

### 2.6 — Client calls a walker

Add to the scaffold's `main.jac`:

```jac
node Item { has label: str; }

walker:pub GetItems {
    can get with Root entry {
        report [{"label": i.label} for i in [root -->][?:Item]];
    }
}

with entry {
    root ++> Item(label="first");
}
```

Then render it from a `cl { }` block or `.cl.jac` file.

**Pass:** the browser displays "first", fetched from the graph, with zero hand-written HTTP code.
**This proves the whole architecture.** Once 2.2 through 2.6 pass, Trapdoor is assembly.

---

## Step 3 — Check for the Jac MCP server (10 min)

The docs list an MCP server and agent-skills page that didn't render for me. Try:

```bash
jac mcp --help
jac --help | grep -i mcp
```

If a Jac MCP server exists, **wire it into Claude Code and Codex before 10:45.** For a
zero-hand-written-code build, giving your agents authoritative Jac tooling is worth more than any
other prep. If it doesn't exist, fall back to pasting `JAC_GROUND_TRUTH.md` into every session.

**Build-day correction from Ayush:** Claude Code must use the live MCP, not exported
`.claude/skills/jac-*` files. The project `.mcp.json` runs `jac mcp --mode full`; approve it with
`/mcp` in each checkout.

Also open <https://jac-gpt.jaseci.org> in a tab and leave it there. When an agent and the compiler
disagree, Jac GPT breaks the tie faster than you will.

---

## Step 4 — Read one real app (20 min)

```bash
cd ~/jac-scratch
jac create meals --use https://raw.githubusercontent.com/jaseci-labs/jacpacks/main/multi-user-todo-meals-app/multi-user-todo-meals-app.jacpack
cd meals && jac install && jac start
```

This is a working full-stack + `by llm()` app that runs on an Anthropic key. **Read its `main.jac`
end to end.** It is the single best example of the exact shape Trapdoor needs, written by the people
who designed the language. Twenty minutes here saves an hour of arguing with an agent later.

---

## Step 5 — Load the agents (30 min)

Do not build. Prepare context so that at 10:45 you send one message and work starts.

1. Open Claude Code in the Trapdoor repo. Paste `JAC_GROUND_TRUTH.md`.
2. Have `AGENT_PLAYBOOK.md` open with the Phase 1 prompt ready to send.
3. Confirm `ANTHROPIC_API_KEY` is exported in the shell you'll build in, and that you have headroom on the $100 of credits.
4. Decide your model for the red-team loop. Haiku is the right default — the loop may run dozens of iterations and you're paying per call.

---

## Step 6 — Sleep

You have a 12-hour day ending with a 9:30 PM closing ceremony. Six hours of sleep beats a
pre-written repo you can't debug.

---

## Preflight scorecard

Fill this in. If anything is ❌ at 10:00 AM, that's your first build task, and the demo scope shrinks
to match.

**Ran cold the night before (2026-07-25). Full findings + CLI corrections: `PREFLIGHT_RESULTS.md`.**
Toolchain is **Jac 0.34.6**; several commands below have drifted — see the results doc before you build.

| # | Check | Status |
|---|---|:--:|
| 1 | `jac --version` works, version recorded (**0.34.6**) | ✅ |
| 2.1 | Hello world runs | ✅ |
| 2.2 | Graph + walker + filter | ✅ |
| 2.3 | `by llm()` returns a typed object | ✅ **live on LOCAL Qwen** (`ollama_chat/qwen3.6`, no key) |
| 2.4 | Tool calling actually invokes the tool | ✅ **live on LOCAL Qwen** (tool really fired) |
| 2.5 | `jac start` serves a page | ✅ |
| 2.6 | Client renders data from a walker | ✅ |
| 3 | MCP checked / Jac GPT open | ✅ **`jac mcp` exists**; project config added, per-machine approval required |
| 4 | Read the meals jacpack | ⚠️ **stale (169 errors)** — use the `--kind web-app` scaffold instead |
| 5 | Agents loaded with ground truth | ✅ Claude instructed to use MCP, not exported Jac skills |

**Application checks pass on 0.34.6.** Two organizer follow-ups are open: confirm the exact accepted
Jac semver, and approve the project Jac MCP in each teammate's Claude Code. Both AI tests pass
**free on local Qwen** (`ollama_chat/qwen3.6`) — no key required. Claude stays an optional one-line
demo-day upgrade (`LLM_MODEL=claude-… jac start`). Details in `PREFLIGHT_RESULTS.md`. Reproduce:
`cd ~/jac-scratch/llmtest && jac run main.jac && jac run tooltest.jac`.

**If 2.3 or 2.4 fail and you can't fix them by 10:45:** the fallback is a deterministic-only
Trapdoor with the red-team loop replaced by an explicit search over generated fact combinations.
That still demos well and still uses walkers heavily — it just costs you the byLLM rubric points.
Decide that at 10:45, not at 4 PM.
