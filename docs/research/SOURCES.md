# Research Sources and Evidence Policy

Research retrieved: **2026-07-24**

This register separates organizer-controlled facts, official technical documentation, participant self-reports, and our own inference. Pages may change after the retrieval date; no archived snapshot was created.

## Classification

| Class | Meaning | Appropriate use |
|---|---|---|
| A — Organizer-controlled current event source | JacHacks or its organizer-managed Devpost pages for SF 2026 | Rules, schedule, submission requirements, tracks, prizes, and rubric |
| B — Organizer-published historical source | Official JacHacks winner pages | Winner names, builders, displayed awards, and organizer-written project summaries |
| C — Official technical primary source | Jaseci/Jac repository and documentation | Jac language capabilities and intended programming model |
| D — Participant-authored primary source | A team’s Devpost project page | Self-reported architecture, implementation details, metrics, challenges, and demos |
| E — Analysis | Manual synthesis across the source set | Competitive patterns, category saturation, positioning, and recommendations; must be labeled inference |

When two Class A sources conflict, this research records both. It does not silently choose whichever statement is more convenient.

## Current-event sources

| Source | Class | What it supports | Limits or conflict notes |
|---|---|---|---|
| [JacHacks SF 2026 Hacker Guide](https://jachacks.org/sf-guide/) | A | Venue, schedule, track descriptions, itemized awards, submission checklist, broad judging guidance, and numbered rules | Says four-minute demos, $10K+ / around $10K, Sunday event, and an absolute no-late deadline |
| [JacHacks SF Devpost overview](https://jachacks-sf.devpost.com/) | A | Required deliverables, public repository, 1:30 video, itemized $8,100 awards, six-part rubric, and challenge description | Its metadata says “US only” and age of majority; its rubric says three-minute pitch while other sections say four-minute demo; its requirements mistakenly call July 26 “Saturday” |
| [JacHacks SF Devpost full rules](https://jachacks-sf.devpost.com/rules) | A | Eligibility detail, schedule, original-work rule, allowed tools/libraries/APIs, team size, organizer/judge exclusion, and conduct | Says “open to everyone” without the age/geography limits shown in Devpost metadata; allows a narrow multi-team technical-issue deadline exception |
| [JacHacks SF Devpost resources](https://jachacks-sf.devpost.com/resources) | A | Links to Jac/Jaseci and Discord | Minimal substantive guidance as retrieved |
| [Jac source repository](https://github.com/jaseci-labs/jac) | C | Official codebase and repository required by the event checklist | Repository state can change; implementation should pin the event-time Jac version |

## Historical outcome sources

| Source | Class | What it supports | Limits |
|---|---|---|---|
| [JacHacks Spring winners](https://jachacks.org/spring/) | B | 13 winner entries, award labels, builders, organizer summaries, and Spring event totals | Winner-only view; no rubric scores |
| [JacHacks Winter winners](https://jachacks.org/winter/) | B | 10 winner entries, award labels, builders, organizer summaries, and Winter event totals | Winner-only view; no rubric scores |

## Official Jac technical sources

| Source | Class | Relevant verified capability | Why it matters to Trapdoor |
|---|---|---|---|
| [Jac repository](https://github.com/jaseci-labs/jac) | C | Official Jac implementation and project source | Required foundation and submission dependency |
| [Object-Spatial Programming tutorial](https://docs.jaseci.org/tutorials/language/osp/) | C | Nodes are connectable classes, typed edges carry relationship data, and walkers move computation through graph topology | Policy clauses, evidence, exceptions, test cases, and outcomes can be modeled as graph objects traversed by evaluator walkers |
| [byLLM reference](https://docs.jaseci.org/reference/plugins/byllm/) | C | Typed `by llm()` functions, structured outputs, local/MCP tool calling, tool sequencing, agents as walkers, and LLM-guided traversal are documented features | Supports a bounded red-team planner that calls deterministic rule-evaluation tools and returns typed candidate cases or patches |
| [Jac documentation home](https://docs.jaseci.org/) | C | Official documentation index for language, full-stack, Scale, client, AI, and deployment material | Use as the routing source when implementation details move between versions |

The official [Object-Spatial Programming tutorial](https://docs.jaseci.org/tutorials/language/osp/) states that a public walker can become an API endpoint and describes walker traversal as deterministic for the same graph and walker. The official [byLLM reference](https://docs.jaseci.org/reference/plugins/byllm/) documents typed outputs and tool-using agent patterns. Those are technical facts. The proposed separation “the LLM proposes; a deterministic walker proves” is **our design inference** from those capabilities.

## Spring participant project pages

All sources in this section are Class D. Award status and official short descriptions were cross-checked against the [Spring winner page](https://jachacks.org/spring/).

| Project | Participant page | Research use |
|---|---|---|
| CivicMesh | [Devpost](https://devpost.com/software/civicmesh-0ctxl5) | Claimed multi-walker pipeline, eligibility/resource graph, visible reasoning, and outcome learning |
| MediGraph | [Devpost](https://devpost.com/software/medigraph) | Claimed deterministic conflict walker, typed `by llm()` tools, evidence graph, and safety critic |
| CONSILIUM | [Devpost](https://devpost.com/software/consilium-mqu6w3) | Claimed triage/debate architecture and multi-agent clinical reasoning |
| Persist | [Devpost](https://devpost.com/software/persist-yindp5) | Claimed deterministic rules engine, appeal generation, auditability, and live OSP visualization |
| Sentinel | [Devpost](https://devpost.com/software/sentinel-multi-agent-fraud-investigation-system) | Claimed five-agent pipeline, claims graph, investigation artifacts, runtime, and precision |
| Killbill | [Devpost](https://devpost.com/software/killbill-wam45d) | Claimed deterministic recurrence detection plus bounded LLM judgment and generation |
| Nourish | [Devpost](https://devpost.com/software/demo-wrtjkc) | Project-specific food-rescue and dispatch details |
| Orion & Diana | [Devpost](https://devpost.com/software/orion-eua8x9) | Project-specific satellite and oil-spill details |
| Ori | [Devpost](https://devpost.com/software/ori-4mscde) | Project-specific full-stack Jac and vehicle-protocol details |
| FutureOS | [Devpost](https://devpost.com/software/futureos-f03dgs) | Claimed persistent graph, agent activity, goal planning, and Jac full-stack design |
| PairUp | [Devpost](https://devpost.com/software/pairup-qmjrke) | Project-specific matching and demo details |
| DepGraph | [Devpost](https://devpost.com/software/depgraph) | Project-specific dependency reasoning, CVE-chain, and repair-plan details |
| Drowzie | [Devpost](https://devpost.com/software/drowzie) | Project-specific sleep correlation and behavior-nudge details |

## Winter participant project pages

All sources in this section are Class D. Award status and official short descriptions were cross-checked against the [Winter winner page](https://jachacks.org/winter/).

| Project | Participant page | Research use |
|---|---|---|
| GraphClaw | [Devpost](https://devpost.com/software/project-e54qlw07j9i1) | Project-specific graph-memory, walker-agent, and installable-skill details |
| GhostWatch | [Devpost](https://devpost.com/software/ghostwatch) | Claimed deterministic-first security logic, persistent incident state, sandbox evidence, and optional remediation |
| PolyWatch | [Devpost](https://devpost.com/software/polywatch) | Project-specific prediction-market investigation details |
| SybilScope | [Devpost](https://devpost.com/software/sybilscope) | Project-specific wallet graph, Sybil detection, and walker reasoning details |
| Hijac | [Devpost](https://devpost.com/software/hijac) | Project-specific mobile sensor and routine-action details |
| Jac in the Block | [Devpost](https://devpost.com/software/jac-in-the-block) | Project-specific block programming, graph visualization, linter, and debugger details |
| ChainViz | [Devpost](https://devpost.com/software/npm-supply-chain-risk-analyzer) | Project-specific npm graph, visualization, and blast-radius details |
| 6th Sense | [Devpost](https://devpost.com/software/6th-sense-5cfry8) | Project-specific ambient social-assistance details |
| Corpus | [Devpost](https://devpost.com/software/corpus-43v970) | Project-specific codebase graph, breakage detection, and repair details |
| Inocula | [Devpost](https://devpost.com/software/inocula-weaponize-the-trust-graph-then-inoculate-it) | Claimed Bluetooth attack/defense lab, trust graph, walker detection, hardware integration, and typed AI analysis |

## Known source conflicts

| Topic | Statement A | Statement B | Research treatment |
|---|---|---|---|
| Live pitch | Four-minute demo in the guide and Devpost requirements | Three-minute pitch in one Devpost rubric criterion | Prepare a three-minute core and four-minute extended version; ask organizer |
| Prize pool | $10K+ / around $10K in organizer prose | $8,100 in itemized cash awards | Treat $8,100 as the enumerated amount; unlisted sponsor awards remain unconfirmed |
| Eligibility | Devpost metadata: age of majority and US only | Detailed rules: open to everyone, with no age/geography limit stated | Do not infer eligibility; obtain written confirmation where relevant |
| Weekday | Sunday, July 26 in guide, event header, and full rules | “Saturday, July 26” in Devpost requirements | Treat Saturday as a likely copy error, but verify logistics |
| Late submissions | Guide says no late submissions | Full rules mention a narrow multi-team technical-issue exception | Submit early; do not plan on the exception |

See [RULES_AND_RUBRIC.md](./RULES_AND_RUBRIC.md) for the full evidence and operational implications.

## Evidence rules used in this repository

1. Current-event facts cite a Class A page directly.
2. Winner names and awards cite a Class B page; implementation claims cite a Class D page.
3. Jac capability claims cite Class C documentation.
4. Self-reported performance figures retain attribution such as “the project page reports.”
5. Any conclusion drawn across projects is labeled **Inference**.
6. An absence claim is limited to the reviewed winner sample, never the entire hackathon field.
7. If a live organizer announcement conflicts with these files, record the new statement, time, and channel before updating the plan.

