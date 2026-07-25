# Trapdoor Demo and Pitch

The demo must tell one complete story: **a legitimate survivor is denied, the graph exposes why, and a narrow repair fixes her without admitting fraud.**

## Rehearsed click path

1. Open the preloaded Bayhaven policy graph.
2. Click **Run baseline** and show five expected results plus Elena’s denial.
3. Click Elena to animate her clause-by-clause trace.
4. Click **Red-team policy**; show the agent selecting the “document-loss after disaster” boundary.
5. Reveal the invariant violation and minimal counterexample.
6. Click **Draft patch** and display the two-independent-records exception.
7. Click **Verify patch**; show all six cases rerun.
8. End on a split-screen diff: Elena turns green, fraud stays red, invariant passes.

All network- or model-dependent outputs should have a rehearsed cached fallback. The audience must never watch a blank spinner.

## 90-second submission-video script

| Time | Spoken line | Screen |
|---:|---|---|
| 0:00–0:08 | “Software gets unit tests. Rules deciding who receives emergency aid usually don’t. This is Trapdoor.” | Title, tagline |
| 0:08–0:18 | “Trapdoor compiles a fictional disaster-relief policy into an executable Jac graph.” | Seven-clause graph appears |
| 0:18–0:30 | “Applicants and evidence are graph nodes. Jac walkers execute every requirement and preserve the exact decision path.” | Baseline results; Elena red |
| 0:30–0:44 | “Elena is a real resident, but her lease and utility bill burned with her home. The policy demands those documents, so it denies the person the program was built to help.” | Elena trace stops at Clause 3 |
| 0:44–0:56 | “A `by llm()` red-team searches boundary conditions and finds this minimal human counterexample.” | Red-team plan; invariant violation |
| 0:56–1:10 | “It proposes a narrow alternative-proof exception. The LLM proposes—but Jac proves.” | Patch diff; click Verify |
| 1:10–1:23 | “Deterministic walkers rerun every case. Elena becomes eligible. The duplicate claim and fabricated address still fail.” | Before/after regression matrix |
| 1:23–1:30 | “Trapdoor proves how rules break before people do.” | Passing invariant and logo |

Record the 90-second version first. It is the submission safety asset.

## Three-minute live pitch

### 0:00–0:25 — Hook

“A wildfire destroys Elena’s home. Then the relief program asks for a utility bill from inside that home. She is denied—not because she is ineligible, but because nobody tested the policy against the disaster it governs.

Software gets unit tests. Rules that govern people should too.”

### 0:25–0:45 — Product

“Trapdoor converts policy clauses into an executable graph, red-teams their boundary conditions, produces a minimal human counterexample, and regression-tests a targeted repair.”

Show the graph. Explicitly state that the policy and people are synthetic.

### 0:45–1:25 — Failure

Run the baseline. Open Elena.

“Every clause, evidence item, and outcome is a Jac node. Walkers carry Elena through the requirements and leave an auditable execution trace. Identity passes. Disaster-zone residence passes. Clause 3 fails because it enumerates only a lease, deed, or utility bill.

The system’s invariant says credible independent evidence should survive document loss. A `by llm()` red-team plans adversarial boundary cases and discovers the smallest one that violates it.”

### 1:25–2:10 — Repair and proof

Draft and verify the exception.

“The agent proposes two independent alternative records when the declared disaster made listed documents unavailable. But it cannot approve its own work.

Deterministic walkers rerun the graph. Elena now passes with a fire-department record, school record, and verified landlord affidavit. Tessa’s single unverifiable letter still fails. Noah’s duplicate household still fails. The invariant turns green.”

### 2:10–2:40 — Why Jac

“This is not an LLM wrapper. Policy, evidence, exceptions, test cases, and outcomes live in a persistent graph. Walkers are executable audits. `by llm()` chooses productive attacks and drafts repairs; graph traversal supplies the proof.

The LLM proposes. Jac proves.”

### 2:40–3:00 — Vision and close

“Today it is one fictional emergency grant. The same primitive can test school admissions, insurance protocols, or internal company policies before the edge cases become real people.

Trapdoor: unit tests for rules that govern people. We prove how rules break before people do.”

## Four-minute expansion

If the live format permits four minutes under the [SF hacker guide](https://jachacks.org/sf-guide/#rules), keep the three-minute core intact and use only the extra minute:

- 20 seconds: zoom into typed nodes and edges;
- 20 seconds: show the red-team’s chosen tool/walker;
- 20 seconds: answer “why this is safe” with deterministic verification and fictional data.

Do not add another storyline.

## Presenter-role variants

### Solo

- Presenter narrates while operating the rehearsed click path.
- Use a remote/cursor plan that never requires typing.
- Keep a video and three screenshots ready if the app fails.

### Two people

- **Speaker:** hook, human story, value, closing.
- **Driver/technical speaker:** controls UI and owns the Jac explanation from 2:10–2:40.
- Handoff phrase: “Here is what makes that proof possible.”

### Three people

- **Story lead:** hook, Elena, vision, close.
- **Demo driver:** all clicks and recovery.
- **Jac lead:** graph model, walkers, `by llm()`, deterministic verifier, technical questions.
- Never rotate speakers more than twice during three minutes.

### Four people

Use the three-person stage plan; the fourth teammate owns timing, laptop/power/network, submission integrity, and judge Q&A backup. Do not force equal speaking time.

## Judge-question answers

**Why is this agentic?**  
The red-team observes graph/test state, selects a boundary to explore, invokes walker-backed tools, evaluates the counterexample, and iterates toward an invariant violation.

**Why not a prompt plus spreadsheet?**  
The graph persists relationships and execution traces; mobile walkers evaluate and retest changes over that structure. The repair is accepted by deterministic regressions, not prose.

**Does AI decide eligibility?**  
No. The demo’s LLM generates tests and proposes text. Explicit policy conditions and walkers produce eligibility outcomes.

**Is this legal advice?**  
No. The policy, applicants, and results are fictional. Trapdoor demonstrates a policy-testing primitive.

**How is fraud prevented?**  
The patch broadens acceptable evidence only under a declared-disaster condition and requires two independent verified sources; the fraud regression remains denied.

**What would come next?**  
Versioning, policy-author approval, larger invariant suites, human review workflows, and domain validation—not autonomous deployment.

## Failure choreography

- **LLM stalls:** click **Use rehearsed red-team result**.
- **Graph animation breaks:** open the static trace panel.
- **Patch call fails:** select the preloaded candidate patch.
- **Regression run fails:** show the saved before/after matrix and explain the deterministic tests.
- **App dies:** play the 90-second recording, then answer architecture questions from one static diagram.

Never narrate debugging. Recover in one sentence: “We saved this run so I can show the complete proof.”

## Demo quality gate

- The graph is readable from the back of the room.
- Elena’s failure is visible within 45 seconds.
- The patch changes exactly one policy branch.
- Elena turns green while Tessa and Noah remain red.
- “Fictional policy and synthetic applicants” appears on screen.
- No real names, personal data, or legal claims appear.
- The 90-second and three-minute versions both end cleanly without rushing.
- All timing and media requirements are checked against the live [rules](https://jachacks.org/sf-guide/#rules) and [Devpost submission page](https://jachacks-sf.devpost.com/).
