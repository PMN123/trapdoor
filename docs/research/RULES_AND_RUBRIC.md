# JacHacks SF 2026: Rules, Rubric, and Open Questions

Research retrieved: **2026-07-24**  
Event date: **2026-07-26**  
Scope: organizer-published JacHacks pages and the organizer-managed Devpost listing.

> This is a research summary, not an organizer ruling. The official pages contain unresolved contradictions. Confirm the highlighted items in `#ask-an-organizer` or at the 10:30 AM briefing before relying on them.

> **Superseded on two points, 26 July.** (1) **Tracks: pick exactly one main track**, then select
> special awards, which are judged separately. Anything below recording "no one-track restriction" is
> out of date. (2) The special awards are **Best JacHammer** ($400, for applications built with
> jachammer.ai), **Best Use of Jac** ($400, deep-Jac craft), and **AI for Defense** ($500, must use
> Jac) — these are distinct awards and earlier notes conflated the first two. Current track decisions
> live in `../strategy/DEVPOST_DRAFT.md` → Intended tracks.

## Fast facts

| Item | Published information | Source |
|---|---|---|
| Venue | Founders, Inc., Fort Mason Center, 2 Marina Blvd., Building B300, San Francisco | [Official Hacker Guide](https://jachacks.org/sf-guide/) |
| Check-in | 8:00–10:00 AM PT | [Official Hacker Guide](https://jachacks.org/sf-guide/#schedule), [Devpost rules](https://jachacks-sf.devpost.com/rules) |
| Hacking window | 10:45 AM–7:15 PM PT | [Official Hacker Guide](https://jachacks.org/sf-guide/#rules), [Devpost rules](https://jachacks-sf.devpost.com/rules) |
| Partial submission | 5:50 PM; submit a draft, then continue editing | [Official Hacker Guide](https://jachacks.org/sf-guide/#submit), [Devpost overview](https://jachacks-sf.devpost.com/) |
| Final submission | 7:15 PM PT | [Official Hacker Guide](https://jachacks.org/sf-guide/#submit), [Devpost rules](https://jachacks-sf.devpost.com/rules) |
| Team size | 1–4 people | [Official Hacker Guide](https://jachacks.org/sf-guide/#rules), [Devpost rules](https://jachacks-sf.devpost.com/rules) |
| Project limit | One project per team | [Official Hacker Guide](https://jachacks.org/sf-guide/#rules) |
| Required platform | A working software project that meaningfully uses Jac | [Official Hacker Guide](https://jachacks.org/sf-guide/#rules), [Devpost overview](https://jachacks-sf.devpost.com/) |
| Live judging | In person; at least one team member must present | [Official Hacker Guide](https://jachacks.org/sf-guide/#rules), [Devpost overview](https://jachacks-sf.devpost.com/) |
| Demo video | 1 minute 30 seconds | [Devpost overview](https://jachacks-sf.devpost.com/) |

## Eligibility and build rules

The following requirements are consistent across the detailed organizer pages:

1. Every team member must register on Luma and check in at the venue.
2. At least one team member must be present for the live demo.
3. A team may contain no more than four people.
4. A team may enter only one project.
5. Brainstorming and planning before the event are allowed; coding and building must occur during the published hacking window.
6. The organizers may inspect GitHub commit history to verify the build timeline.
7. AI tools, open-source libraries, and APIs are allowed, but the submitted project must be the team’s original work created at the event.
8. The project must be working software and must use Jac meaningfully.
9. The Devpost submission must be in before the deadline.
10. Misrepresentation, harassment, or other bad-faith conduct can lead to removal or disqualification.

Sources: [Official Hacker Guide — rules](https://jachacks.org/sf-guide/#rules) and [Devpost — full rules](https://jachacks-sf.devpost.com/rules).

The Devpost full rules also say organizers and judges are not prize-eligible. The official guide does not state that additional exclusion. [Devpost — full rules](https://jachacks-sf.devpost.com/rules)

### Pre-event documentation risk

The rules expressly permit pre-event brainstorming and planning but reserve “coding and building” for the event. These research files are planning material, not implementation. That distinction is an **interpretation**, not an explicit organizer ruling. To keep the audit trail clean:

- Do not commit implementation code, generated application scaffolding, UI assets, or working prototypes before 10:45 AM on July 26.
- Preserve timestamps rather than rewriting history.
- Consider starting the submission implementation in a fresh event-time directory or branch while retaining these files as clearly labeled pre-event research.
- Ask the organizer whether pre-event research commits may remain in the eventual public submission repository.

The final submission requires a **public GitHub repository**, even if planning begins in a private repository. [Devpost — requirements](https://jachacks-sf.devpost.com/)

## Submission checklist

The Devpost submission requires:

- Project name and description: what it does, the problem it solves, and how it uses Jac.
- A link to a **public** GitHub repository.
- Track selection for every track the project genuinely fits.
- A 1:30 demo video.
- A draft submission by the 5:50 PM checkpoint and a completed submission by 7:15 PM.

The official guide additionally lists a GitHub link, demo video, written description of the Jac/Jaseci usage, and starring the [Jac repository](https://github.com/jaseci-labs/jac). Starring the repository appears in the submission checklist, not in the numbered eligibility rules. [Official Hacker Guide — submissions](https://jachacks.org/sf-guide/#submit)

## Published tracks and cash awards

| Track or award | First | Second | Published subtotal |
|---|---:|---:|---:|
| Agentic AI | $2,000 | $1,000 | $3,000 |
| Fintech / Open | $1,500 | $800 | $2,300 |
| Social Impact | $1,500 | $800 | $2,300 |
| Best JacHammer | $500 special award | — | $500 |
| **Total of itemized awards** |  |  | **$8,100** |

Sources: [Official Hacker Guide — prizes](https://jachacks.org/sf-guide/#prizes) and [Devpost — prizes](https://jachacks-sf.devpost.com/).

The guide says projects may select the tracks that “meaningfully fit,” while Devpost says to choose the tracks a project “genuinely fits.” Neither page publishes a one-track-only restriction. [Official Hacker Guide](https://jachacks.org/sf-guide/#prizes), [Devpost overview](https://jachacks-sf.devpost.com/)

## Judging rubric

Devpost publishes six criteria but no numeric weights or scoring scale. [Devpost — judging criteria](https://jachacks-sf.devpost.com/)

| Criterion | What the published rubric asks for | Evidence Trapdoor should make visible |
|---|---|---|
| Technical Execution | Working software, clean code, sound architecture, stable demo, and graceful edge-case handling | One preloaded policy and deterministic cases that run every time; a visible failure state; no dependency on live OCR or external policy data |
| Use of Jac and Jaseci | Deep use of `by llm()`, walkers, graph-native data modeling, and single-file full-stack development scores materially above superficial use | Typed policy graph, walker-executed rule paths, a real `by llm()` planner/tool loop, persistent cases and outcomes, and a Jac client UI |
| Creativity and Innovation | A fresh approach that changes what judges think agentic AI can do; not another routine app | “Unit tests for rules that govern people”: produce a minimal human counterexample and a regression-tested repair |
| Presentation and Demo | A clear, engaging, structured pitch that a newcomer can understand | One human story, one animated clause path, one red failure, one patch, one green rerun |
| Impact and Novelty | A specific, grounded, consequential problem solved in an unfamiliar way | Show how an apparently neutral rule excludes a legitimate applicant, then repair it without opening a fraud path |
| Depth of Agentic Behavior | Real planning, memory, tool use, or multi-agent coordination; an API wrapper is insufficient | Let the red-team choose the next boundary case and call walker-backed tools; store attempts and outcomes; keep final rule evaluation deterministic |

The rightmost column is **project-specific inference**, not organizer text. The criterion names and middle-column summaries come from the [Devpost judging rubric](https://jachacks-sf.devpost.com/).

## What the organizer says wins demos

The official guide gives three broad judging signals:

- Working demos beat slide decks.
- Clear problem–solution stories beat feature dumps.
- Top teams return for a second-round demo.

Source: [Official Hacker Guide — how judging works](https://jachacks.org/sf-guide/#submit).

## Unresolved contradictions

These conflicts were simultaneously visible on 2026-07-24.

### 1. Three-minute pitch vs. four-minute demo

- The official guide schedule and judging section say **“4-minute demos.”**
- The Devpost challenge description and requirements also say **four-minute demos**.
- The Devpost “Presentation and Demo” criterion asks whether the **“3-minute pitch”** was clear.

Sources: [Official Hacker Guide](https://jachacks.org/sf-guide/#schedule) and [Devpost overview/rubric](https://jachacks-sf.devpost.com/).

**Safe operating interpretation — inference:** build a complete three-minute narrative and reserve the fourth minute for judge interaction, recovery, or one deeper Jac proof. Do not assume that interpretation is official; confirm it on Discord or at briefing.

### 2. $8,100 vs. “$10K+”

- The organizer guide headline says **“$10K+ in prizes”** and elsewhere says **“Around $10K.”**
- The Devpost prose also advertises **“$10,000+ in prizes.”**
- Devpost’s prize header and the sum of all currently itemized cash awards equal **$8,100**.
- The guide says amounts and additional sponsor tracks will be finalized before the event.

Sources: [Official Hacker Guide — prizes](https://jachacks.org/sf-guide/#prizes) and [Devpost — prizes](https://jachacks-sf.devpost.com/).

**Working conclusion:** $8,100 is the only fully enumerated cash total as of retrieval. The $10K+ figure may anticipate unlisted sponsor awards, but that is not confirmed by the itemized schedule.

### 3. Eligibility: “US only / age of majority” vs. “open to everyone”

- Devpost’s overview metadata says participants must be **above the legal age of majority in their country of residence** and are **“US only.”**
- The detailed Devpost rules say **“Open to everyone: students, professionals, founders, and first-time hackers”** and do not state a geography or age-of-majority restriction.
- The official guide likewise welcomes students, professionals, founders, and beginners, but does not explicitly resolve age or residency.

Sources: [Devpost overview](https://jachacks-sf.devpost.com/), [Devpost full rules](https://jachacks-sf.devpost.com/rules), and [Official Hacker Guide](https://jachacks.org/sf-guide/).

**Action required:** any participant who is a minor or is not a U.S.-eligible participant should obtain written organizer confirmation. “Open to everyone” should not be treated as a reliable override of Devpost’s age/geography metadata.

### 4. Saturday vs. Sunday

- The guide, Devpost event header, and full rules identify the event as **Sunday, July 26, 2026**.
- The Devpost submission requirement says the deadline is on **“Saturday, July 26.”**
- July 26, 2026 is Sunday.

Sources: [Official Hacker Guide](https://jachacks.org/sf-guide/), [Devpost overview](https://jachacks-sf.devpost.com/), and [Devpost full rules](https://jachacks-sf.devpost.com/rules).

**Working conclusion:** “Saturday” is almost certainly a copy error; the date and Sunday schedule agree. Confirm day-of logistics through the organizer channel.

### 5. Absolute deadline vs. platform-wide technical exception

- The guide calls 7:15 PM a hard deadline and says no late submissions will be accepted.
- The Devpost full rules add a narrow exception when a technical issue affects multiple teams.

Sources: [Official Hacker Guide](https://jachacks.org/sf-guide/#submit) and [Devpost full rules](https://jachacks-sf.devpost.com/rules).

**Operational rule:** submit early and do not plan around the exception.

## Compliance-first event plan

This section is **recommendation**, derived from the published schedule and requirements.

1. Before 10:45 AM: carry only research, the product thesis, a paper architecture, synthetic scenario text, and a task list.
2. At 10:45 AM: create the implementation baseline and make the first event-time commit.
3. Before 5:50 PM: create the Devpost draft with project name and team.
4. Before 6:45 PM: record or export the 1:30 demo video while the build is stable.
5. Before 7:00 PM: make the public repository and submission text final.
6. Before 7:15 PM: submit; use the remaining time only as buffer.
7. Prepare both a three-minute core pitch and a four-minute version until the organizer resolves the timing conflict.

## Questions to ask the organizer

1. Is the live judged segment three minutes or four minutes, and are questions inside that allotment?
2. Are any sponsor tracks or prizes still missing from the published $8,100 list?
3. Which eligibility statement controls: the Devpost “US only / age of majority” metadata or the detailed “open to everyone” rule?
4. May pre-event research-only Markdown commits remain in the eventual public submission repository?
5. Does the required 1:30 video have a strict maximum, or is 1:30 a target?

