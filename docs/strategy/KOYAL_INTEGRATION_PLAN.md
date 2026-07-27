# Koyal integration plan — cinematic regression

**Prepared:** 26 July 2026, 14:30 PDT

**Status:** PLAN ONLY — blocked behind the integrated Phase 3/browser gate

**Implementation owner:** P2 (client, video, submission assets)

**Engine/contract impact:** none

## Decision

Use Koyal as a **cinematic regression**, not as a promotional trailer and not as a proof engine.

> **Koyal renders our regression suite as film: the character and facts stay fixed; only the rule
> changes.**

The same fictional composite appears in three branches:

1. **Baseline:** `C-001` filed on time, remains eligible, and is still denied at `C5` on day 195.
2. **Broad repair:** `C-001` is helped, but `C-003` also escapes; Jac rejects the repair.
3. **Narrow repair:** only `C-001` changes, all controls remain protected, and Jac accepts it.

Koyal makes the counterfactual legible to a regulation writer. Trapdoor's existing Jac results
remain the only source for case ids, dates, clause ids, verdicts, patch status, hashes, and the
historical grade.

## Why this is a real workflow

A generic Koyal launch video could be removed without changing the product story. This cannot:
the film's three branches are the same branches the deterministic regression actually evaluates.
The creative artifact answers a product question the four-panel workbench does not answer quickly:
**what does this rule change mean for a person, and who else slips through?**

The workflow also uses Koyal where its official materials say it is strongest: script/audio input,
consistent characters and settings, scene-level direction, storyboarding, editing, and export.

As of this plan, no public Koyal API, SDK, webhook guide, or supported embed contract was found.
Official materials describe creation and export through the product UI. Therefore:

- use a manual script/shot-list handoff and a downloaded local export for the hackathon;
- do not call undocumented endpoints visible in Koyal's web application;
- do not put a Koyal credential, project token, or private share link in this repository; and
- treat an API-backed integration as a future upgrade unless Koyal confirms a supported interface.

Official references:

- <https://koyal.ai/>
- <https://www.ycombinator.com/companies/koyal>

## Current gate

Do not start Koyal implementation or spend generation credits until the existing combined gate is
green. At 14:30 PDT:

- branch `codex/p1-p2-integration` is at `9c25da5`;
- `jac check .` is green, **16/16**;
- P1 correction/integration files are still locally modified;
- the reviewed P2 client still contains Phase 3 shadow data and placeholders; and
- R009 explicitly keeps Phase 4, Firecrawl, video polish, and stretch work closed.

The Koyal plan may be prepared in parallel. The app hook may start only after the mounted, truthful
nine-stage flow, reset race, browser console, and visual preflight are accepted.

## Product experience

### Placement

Add one optional **“Watch cinematic regression”** action at the `FROZEN` stage. Open a contained
dialog or lightbox; do not reflow the four evidence panels. The film must contain no post-freeze
answer-key information, so it can play immediately before the reveal without weakening the blind
boundary.

At `ANSWER_REVEALED`, keep the action available and show the live historical grade beside it. The
film never says the government made the same fix. The live model's 240-day proposal is a 1-of-4
partial match; the cached 540-day fallback is 2-of-4.

### Truth overlay

Koyal supplies images, motion, character continuity, setting, and mood. Trapdoor supplies a normal
HTML overlay from the current server response:

| Film branch | Live Jac overlay |
|---|---|
| Baseline | `C-001` · `DENIED` · first failure `C5` · day 195 |
| Broad | current broad patch id · `REJECTED` · first escaped control `C-003` |
| Narrow | current narrow patch id · `ACCEPTED` · only `C-001` changed |
| Frozen | current proposal SHA-256 |
| Revealed | current 1-of-4 or 2-of-4 grade, matched and missed dimensions |

Do not ask the video model to draw dates, citations, UI, government forms, or verdict text. Those
details are generated text failure points and already exist authoritatively in Trapdoor.

Persistent disclosure:

> **Fictionalized composite from a synthetic test case. Koyal visualizes the consequence; Jac
> verifies the rule. Not legal advice.**

### Playback

- no autoplay or background loop;
- visible play/pause, scrub, mute, close, and keyboard focus;
- captions or a complete transcript;
- a local poster image if video playback fails;
- reset closes the film and returns playback to time zero; and
- local export, not a network-dependent Koyal player, for the judged path.

## Koyal shot plan

Target a **35–45 second sponsor cut** and a **12–20 second main-demo excerpt**.

1. **Same person, same facts.** A fictional worker submits a renewal on time and continues working
   while it remains pending. Avoid agency seals, realistic government documents, or real personal
   information.
2. **Four gates open.** A restrained physical metaphor shows `C1` through `C4` accepting the same
   person. Exact labels are added by Trapdoor, not generated into the footage.
3. **The trapdoor at `C5`.** Day 195 arrives after a 180-day rule; the fifth gate closes despite
   every prior condition remaining satisfied.
4. **Broad branch.** The barrier disappears for everyone. The target crosses, but an ineligible
   control crosses too. A red Jac overlay identifies `C-003`; avoid moralizing the character.
5. **Rewind to the same frame.** Preserve character, wardrobe, camera axis, and setting so the
   branch change is visually test-like rather than a new vignette.
6. **Narrow branch.** The timely, still-pending target crosses while the invalid control remains
   stopped. End on the frozen-proposal state, before any historical answer is shown.

Preferred visual direction: institutional cinematic realism, restrained and humane, with one
repeatable location and one consistent composite character. Avoid glossy startup imagery,
courtroom clichés, flags, politicians, or disaster spectacle.

## Three-minute credit budget

Confirm how Koyal meters retries before rendering. If the event credit is charged by generated
output duration, use:

| Allocation | Duration |
|---|---:|
| Six master shots | 0:48 |
| Alternate takes for continuity/artifacts | 0:48 |
| Neutral inserts and transitions | 0:24 |
| Untouched recovery reserve | 1:00 |
| **Total** | **3:00** |

Kill a shot after two failed continuity attempts. Replace it with a neutral insert, a silhouette, or
the existing Trapdoor UI; do not consume the reserve chasing a perfect face or generated text.

## Implementation slices

### K0 — prepare now, no credits

P2 may prepare the Koyal script, voiceover, character reference, shot list, and disclosure. Claiming
the event offer and entering `JACHACKS` happens in the user's Koyal account, never in repository
automation.

### K1 — render after the core gate

Generate the six-shot master, one continuity alternate for each decisive branch, and neutral
inserts. Export locally. Record:

- the exact Koyal prompt/script and generation date;
- which scenes are Koyal output;
- the export file SHA-256;
- the fictional-composite disclosure; and
- confirmation that no private or post-freeze answer-key data entered the prompt.

Keep this in a small JSON manifest beside the approved export. Do not store credentials, billing
data, or a private project URL.

### K2 — minimal client hook

Likely P2-owned files:

- `components/CinematicRegression.cl.jac`
- `components/CinematicRegression.css`
- `frontend.cl.jac`
- a local Koyal video, poster, captions, and manifest under the client bundler's verified asset path

First run a tiny asset-path spike and prove the downloaded format bundles and plays. Do not add an
npm dependency. The component receives existing stage/result data; it does not define shadow
server types or add an endpoint.

### K3 — submission and demo

Add the 12–20 second excerpt to the required 90-second submission video without replacing the live
Jac flow or the 45-second code beat. Keep the full 35–45 second cut for the Koyal use-case review.

Suggested subtrack description:

> Trapdoor turns a Jac regression suite for federal regulation into a Koyal cinematic
> counterfactual. The same person and facts pass through three rule branches: the original rule,
> an intuitive broad repair that lets a bad control escape, and the narrow repair deterministic Jac
> accepts. Koyal makes the human consequence visible; Jac supplies every fact and verdict.

## Schedule and go/no-go

- **Now:** finish the prompt pack and ask Koyal the integration questions below.
- **By 15:30:** if the combined Phase 3/browser/visual gate is not green, cancel the app hook.
- **By 16:00:** a Koyal export must be local, continuity-checked, and fact-safe.
- **By 16:20:** the optional component must build and pass browser smoke tests.
- **16:30:** feature freeze. No Koyal debugging after this point.

If the app hook is cancelled, the pre-rendered Koyal film may still be used in the submission video
and shared as the sponsor use case, but the team must describe that honestly as a presentation
workflow rather than an in-app API integration.

## Validation gate

Before merging K2:

- `jac check` every touched `.jac` file and `jac check .`;
- current engine and ingester suites remain green;
- `jac build --client web` succeeds;
- the complete nine-stage browser flow still works with zero console errors;
- no film or overlay exposes the answer key before reveal;
- both live 240-day and cached 540-day proposal paths render truthful dynamic labels;
- baseline, broad, and narrow footage all use the same composite and factual setup;
- local playback works with conference internet disabled;
- reset while playing closes and rewinds the dialog;
- controls and captions work from the keyboard;
- 1920×1080, 1440×900, and 1280×720 remain unclipped;
- the export, poster, captions, and manifest contain no secrets or personal data; and
- `git diff --check`, ownership review, and the atomic-commit gates pass.

## Kill criteria

Do not ship the in-app feature if any of these is true:

- it delays or destabilizes the core nine-stage flow;
- it requires a new server endpoint or a frozen-contract change;
- it relies on undocumented Koyal endpoints or an authenticated remote player;
- character/fact continuity still drifts after two retries;
- generated text or imagery implies a real applicant, official document, or legal conclusion;
- the film implies a 4-of-4 historical match;
- the local export materially harms client build/load time; or
- the integrated browser gate cannot finish by 16:20.

## Ask Koyal

Best single question for Mehul or Discord:

> Can Koyal import a structured shot list or expose a supported project API/deep link while
> preserving one character across counterfactual branches and retaining our case/clause metadata?

Follow-ups:

1. Is there a supported API/SDK today, with hackathon access?
2. Can it accept a structured storyboard rather than one prose prompt?
3. Are generation jobs asynchronous, and are status callbacks/webhooks available?
4. Does export provide a stable downloadable file or embeddable public URL with documented CORS?
5. How are retries charged against the three-minute event credit?
6. Can a character/seed be locked across three alternate policy branches?

Any future API adapter must use a supported interface, keep credentials server-side, and return an
asynchronous job receipt. That is explicitly outside today's frozen implementation unless Koyal
provides the interface and the core gate opens with enough time to validate it.
