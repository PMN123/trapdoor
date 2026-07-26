# Jac Ground Truth

**Purpose:** this file exists so that tomorrow's coding agents pattern-match on *real, verified* Jac
instead of hallucinating it. Jac has a small public corpus, so Claude and Codex will confidently
invent syntax that does not exist. Every snippet below is transcribed from the official docs at
`docs.jaseci.org` on 2026-07-25.

**Rule for tomorrow: paste this file into the context of every coding agent session, first message.**

If an agent writes Jac that does not match a pattern in this file, assume the agent is wrong before
you assume the compiler is wrong.

---

## 1. Installation — three landmines, verified

These cost real time if you hit them cold at 10:45 AM.

| Command | Result |
|---|---|
| `pip install jac` | ❌ **WRONG.** Installs a Jinja asset compressor (v0.18.0) that has nothing to do with Jac. The name is squatted. |
| `pip install jaclang` | ⚠️ Installs the language, but PyPI's latest is **0.6.1**, which predates `jac start`, `jac create`, `impl`, and jac-client. Also hard-fails on Python 3.10. |
| `pip install jaseci` | ✅ **CORRECT.** Meta-package bundling `jaclang` + `byllm` + `jac-client` + `jac-scale` + `jac-super`. |
| `curl -fsSL https://raw.githubusercontent.com/jaseci-labs/jaseci/main/scripts/install.sh \| bash` | ✅ **BEST.** Installs `uv`, a Python 3.12+ runtime, and the whole ecosystem. Use this. |

**Jac requires Python 3.12+.** If you have 3.10 or 3.11 as your default, the pip path will fail in
confusing ways inside mypy vendoring. The install script sidesteps this by bringing its own runtime.

Verify:

```bash
jac --version     # should print an ASCII logo + version + Python version
```

Scaffold the full-stack app:

```bash
jac create trapdoor --use client
cd trapdoor
jac install
jac start          # serves on http://localhost:8000
```

`main.jac` is the default entry point. If you name it something else, pass it: `jac start app.jac`.

### Escape hatches if the toolchain fights you

- **Jac GPT** — <https://jac-gpt.jaseci.org> — a Jac-specific assistant. Faster than arguing with a general model about syntax.
- **Playground** — <https://playground.jaseci.org/cl/app> — run Jac in a browser to check a snippet without touching your build.
- **VS Code extension** — search `jaclang`, "Jac Language Support" by Jaseci Labs. Gives syntax highlighting, real-time errors, and graph visualization.
- **Jacpacks** — working project templates: `jac create app --use https://raw.githubusercontent.com/jaseci-labs/jacpacks/main/<name>/<name>.jacpack`. The `multi-user-todo-meals-app` pack is a working full-stack + `by llm()` app that runs on an `ANTHROPIC_API_KEY` — the single best reference implementation to read.
- **MCP server + agent skills** — the docs list `reference/mcp/` and `quick-guide/agent-skills-and-mcp/`. Those pages did not render for me, so **check `jac mcp --help` during preflight.** If a Jac MCP server exists, wiring it into your coding agent is the highest-leverage thing you can do tomorrow morning.

---

## 2. Basics

Semicolons are required. Braces, not indentation. Comments use `#`.

```jac
with entry {
    print("Hello from Jac!");
}
```

`with entry { }` is the module's main block. Types are Python-compatible.

```jac
def add(a: int, b: int) -> int {
    return a + b;
}

glob MAX_SIZE: int = 100;

type Json = str | int | float | bool | None | list[Json] | dict[str, Json];
```

Control flow is Python semantics with C syntax:

```jac
if x > 5 { print("big"); } elif x > 2 { print("mid"); } else { print("small"); }
for i in range(10) { if i == 3 { continue; } if i == 7 { break; } }
while n > 0 { n -= 1; } else { print("completed normally"); }
label = "high" if x > 5 else "low";
match value { case 1: print("one"); case x if x > 5: print(f"big: {x}"); case _: print("other"); }
```

Collections and comprehensions are Python.

---

## 3. Objects

`obj` is a dataclass. **All instance fields must be declared with `has`.** Assigning an undeclared
attribute is an anti-pattern and the compiler will fight you.

```jac
obj Dog {
    has name: str = "Unnamed",
        age: int = 0;

    def bark() {
        print(f"{self.name} says Woof!");
    }

    static def make(name: str) -> Dog {
        return Dog(name=name);
    }
}
```

`postinit()` runs after construction. Access modifiers work on every archetype:

```jac
obj:pub Person {
    has:pub name: str;
    has:priv ssn: str;
    has:protect age: int;
}
```

Declaration and definition can be split — useful for keeping `main.jac` readable:

```jac
obj Calculator {
    has value: int = 0;
    def add(n: int) -> int;          # declaration only
}

impl Calculator.add(n: int) -> int {  # can live in a .impl.jac file
    self.value += n;
    return self.value;
}
```

Enums:

```jac
enum Status { PENDING, ACTIVE, DONE }
enum Verdict: str { ELIGIBLE = "eligible", DENIED = "denied", REVIEW = "needs_review" }
```

---

## 4. Object-Spatial Programming — the part that wins Best JacHammer

### Nodes and edges

```jac
node Person {
    has name: str;
    has age: int = 0;
}

node Dog(Animal) { has breed: str; }   # inheritance works

edge Friendship { has since: int; }
```

Connect with `++>`. Both node creation and connection in one expression:

```jac
with entry {
    root ++> Person(name="Alice", age=25);
    root ++> Person(name="Bob", age=30);

    new_node = here ++> Todo(title="write spec");   # inside a walker ability
}
```

`root` is the graph root and is **persistent** — this is Jac's headline feature. Nodes reachable
from `root` survive across runs.

### Graph queries — this is the expressive core, use it heavily

```jac
[root -->]                          # all outgoing neighbours
[root <--]                          # incoming
[root <-->]                         # both directions
[root -->][?:Person]                # type filter
[root -->][?age >= 18]              # attribute filter
[root -->][?:Person, age > 25]      # combined
[root ->:Friendship:->]             # traverse a typed edge
[root ->:Friendship:since > 2020:->]  # edge with condition
[edge root -->]                     # the edge objects themselves, not the targets
[root ->:Friendship:-> ->:Friendship:->]   # friends of friends

[root -->][?age >= 18](=verified=True);    # bulk attribute update
```

### Walkers

A walker is mobile computation. `can <name> with <NodeType> entry` fires on arrival at that node
type. `here` is the current node. `visit` moves. `report` collects a value into the walker's result.

```jac
walker Greeter {
    has greeting: str = "Hello";

    can greet_root with Root entry {
        print(f"{self.greeting} from root!");
        visit [-->];
    }

    can greet_person with Person entry {
        print(f"{self.greeting}, {here.name}!");
        report here.name;
        visit [-->];
    }
}

with entry {
    result = root spawn Greeter();          # returns the list of reported values
    result = root spawn Greeter(greeting="Hey");
}
```

`visit` variants:

```jac
visit [-->];                       # all outgoing
visit [-->][?:Person];             # type-filtered
visit [->:Friendship:->];          # via edge type
visit : 0 : [-->];                 # first outgoing only
visit : -1 : [-->];                # last outgoing only
visit here;                        # re-visit current node
visit [-->] else { print("dead end"); }    # fallback when nowhere to go
```

Nodes can react to walkers arriving (`visitor` is the walker):

```jac
node Gateway {
    can log with Inspector entry {
        print(f"Inspector arrived, walker state: {visitor.depth}");
    }
}
```

Type-dispatch inside an ability:

```jac
walker AnimalVisitor {
    can handle with Animal entry {
        ->Dog{ print(f"{here.name} is a {here.breed}"); }
        ->Cat{ print(f"{here.name} says meow"); }
        ->_  { print(f"{here.name} is some animal"); }
    }
}
```

Useful builtins: `save(node)` persists, `printgraph(root)` dumps the graph for debugging.

### Special names

| Name | Meaning |
|---|---|
| `here` | the current node, inside a walker ability |
| `visitor` | the visiting walker, inside a node/edge ability |
| `root` | the persistent graph root |
| `self` | the archetype instance |

---

## 5. `by llm()` — AI as a language construct

**There is no prompt to write.** The compiler builds the prompt from your function name, parameter
names, type annotations, and `sem` strings. This is the single feature judges will be looking for.

```jac
def classify_sentiment(text: str) -> str by llm;
def categorize(title: str) -> Category by llm();          # returns a typed enum
def plan_shopping(recipe: str) -> list[Ingredient] by llm();   # returns typed objects
def summarize(text: str) -> str by llm(model="gpt-4o");
def stream_story(prompt: str) -> str by llm(stream=True);

with entry {
    result = "Explain quantum computing simply" by llm;    # inline expression form
}
```

**Structured output is the killer feature:** annotate the return type as your own `obj` and the model
must fill it. This is how Trapdoor generates applicants without free-text parsing.

### `sem` — semantic annotations

`sem` is **not a comment.** It injects text into the compiled prompt at runtime.

```jac
sem Ingredient.cost = "Estimated cost in USD";
sem plan_shopping = "Generate a shopping list for the given recipe.";
sem summarize.text = "The article or document to summarize";
sem summarize.return = "A 2-3 sentence summary";
sem Priority.CRITICAL = "Requires immediate attention within 1 hour";
```

Use `sem` heavily. It is the cheapest way to steer output quality, and it reads beautifully to a
judge — the "prompt" is part of the type system.

### Tool calling — a native ReAct loop in one line

```jac
def get_weather(city: str) -> str { return f"Weather for {city}"; }
def search_web(query: str) -> list[str] { return [f"Result for {query}"]; }

def answer_question(question: str) -> str by llm(
    tools=[get_weather, search_web]
);
```

The LLM decides which tools to call and in what order. **This is your entire "Depth of Agentic
Behavior" rubric score, and it is four lines.** Point tools at walker-backed functions and the agent
is genuinely planning over your graph.

Extra context injection:

```jac
glob company_info = "TechCorp, products: CloudDB, SecureAuth";
def support_agent(question: str) -> str by llm(incl_info={"company": company_info});
```

Multimodal: `import from byllm.lib { Image }`.

### Model configuration

byLLM reads standard provider env vars. `ANTHROPIC_API_KEY` works out of the box — the official
`multi-user-todo-meals-app` jacpack is built around exactly that. Set it before `jac start`:

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
```

Note: MTLLM is **deprecated**; anywhere old docs or a model's memory says `mtllm`, the current
package is `byllm`.

---

## 6. Full-stack in Jac (`jac-client`) — this is the 40%-Jac answer

Rule 07 requires **at least 40% of your code in Jac**, checked against your repo. A React/TS
frontend would blow that budget instantly. jac-client lets you write the UI *in Jac*; it compiles to
JavaScript with React as the renderer.

Two ways to mark client code:

```jac
cl {
    def Header() {
        return <h1>Trapdoor</h1>;
    }
}
```

…or name the file `Something.cl.jac` and the whole file is client-side, no wrapper needed.

### Reactive state

Inside client code, `has` creates reactive state (this is `useState`):

```jac
cl {
    def Counter() {
        has count: int = 0;
        return <button onClick={() => count = count + 1}>{count}</button>;
    }
}
```

### Calling walkers from the client

Public walkers automatically become endpoints. No manual API wiring, no fetch boilerplate.

```jac
walker:pub GetTodos {
    can get with Root entry {
        report [{"title": t.title} for t in [root -->][?:Todo]];
    }
}

cl {
    def TodoList() {
        has items: list = [];
        # spawn syntax works from client code
        result = root spawn GetTodos();
    }
}
```

`walker:pub` = open endpoint. `walker:priv` = requires a bearer token / per-user auth.

### Styling and npm

Tailwind works. npm packages import from client code:

```jac
cl import from "some-package" { Thing }
```

```bash
jac add --npm --dev tailwindcss @tailwindcss/vite
```

**Recommendation for tomorrow: do not pull in a graph-visualisation library.** A CSS/SVG clause
ladder is more legible on a projector than a force-directed hairball, and it removes an entire class
of integration risk. Tailwind and hand-written SVG only.

Routing is file-based (`pages/`), using BrowserRouter under the hood.

---

## 7. Things agents get wrong — check these first

When generated Jac fails to compile, it is almost always one of these:

1. **Missing semicolons.** Jac is not Python.
2. **`mtllm` instead of `byllm`.** Deprecated package name, still all over model memory.
3. **Undeclared fields.** Every instance field needs `has`. No dynamic attribute assignment.
4. **Python-style class bodies.** It's `obj`/`node`/`edge`/`walker`, not `class` with `__init__`.
5. **`Architype`.** That's jaclang ≤0.6 vocabulary. Dead.
6. **Inventing decorators.** There is no `@walker` or `@node`. The archetype keyword *is* the declaration.
7. **`can` ability signature.** It is `can <name> with <NodeType> entry { }` — the `with … entry` clause is not optional and is not a Python `with`.
8. **Writing a REST layer by hand.** `walker:pub` already is the endpoint. If an agent writes FastAPI routes, it has misunderstood the stack and is also burning your Jac percentage.
9. **Returning free text from `by llm()`.** Annotate a typed return. That's the whole point.
10. **Treating `sem` as documentation** and stripping it during "cleanup". It's load-bearing.

---

## 8. Sources

All verified 2026-07-25 against:

- [Installation](https://docs.jaseci.org/quick-guide/install/)
- [Syntax cheatsheet](https://docs.jaseci.org/quick-guide/syntax-cheatsheet/)
- [jac-client reference](https://docs.jaseci.org/reference/plugins/jac-client/)
- [byLLM reference](https://docs.jaseci.org/reference/plugins/byllm/)
- [Object-Spatial Programming](https://docs.jaseci.org/reference/language/osp/)
- [JacHacks SF hacker guide](https://jachacks.org/sf-guide/)
