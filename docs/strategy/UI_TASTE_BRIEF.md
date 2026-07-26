# TasteSkill frontend integration - P2 visual handoff

## Upstream skill

`design-taste-frontend` v2 **experimental** at exact commit
`e988add20dab0fa97d7a76781c48961c8184288e`, already vendored in both `.agents` and
`.claude`. Upstream explicitly excludes dashboards and data tables. Trapdoor uses its
**brief inference**, redesign audit, consistency locks, accessibility rules, anti-slop rules,
and final preflight only. Jac client skills and repo rules override React/Next/npm/hero/image/motion
prescriptions throughout.

## One-line design read

> Reading this as: a single-screen, trust-first regulatory evidence instrument for agency staff and
> hackathon judges, with restrained forensic language, built in Jac client and native CSS.

## Mode: Redesign - Preserve

| Dial | Value | Rationale |
|---|---|---|
| `DESIGN_VARIANCE` | 4 | Preserve the workbench structure while making hierarchy deliberate rather than symmetrical card soup. |
| `MOTION_INTENSITY` | 2 | Permit only focus, active, trace-progress, and changed-row feedback. No decorative or scroll-driven motion. |
| `VISUAL_DENSITY` | 7 | The evidence is dense by design, but projector readability still sets the minimum type and spacing. |

### Preserve (from current P2 branch audit)

- **Four-panel IA:** clause ladder, agent activity, results matrix, and repair/evidence.
- **Source banner and stage track** above the four-panel workbench.
- **Nine-stage sequence** with exact frozen contract meaning/copy.
- **Source provenance** display.
- **Honest MODEL / FALLBACK disclosure** in the status row.
- **Semantic reject/accept/review states** (red/green/amber only as documented exceptions).
- **R key** resets to opening state.
- **Actual semantic table and log**, not fake product screenshots.

### Retire (current P2 branch audit)

- Radial glow behind any element.
- Generic rounded-card treatment on non-card elements.
- Repeated uppercase eyebrows ("CLAIM", "VERDICT", etc.).
- Excess pill badges.
- Inconsistent nine-radius vocabulary. Consolidate it to a documented scale.
- Tiny metadata: the audit found 28 declarations below 12px.
- Inter as an unexamined default. Use the existing system sans stack intentionally; add no font dependency.
- Decorative middle-dot, em-dash, and en-dash separators. Use layout, plain labels, or the word
  `None` for empty values.
- Missing visible focus and active states.

## Visual system

- **Theme:** one off-black/cool-neutral dark system. No section-level theme flips.
- **Accent:** one cyan action, selection, and focus accent.
- **Semantic colors:** red (reject), green (accept), and amber (needs review) are documented
  exceptions only.
- **Structure over color:** borders, spacing, alignment, and hierarchy carry meaning beyond hue.
- **Radius scale:** 12px for primary panels and 6px for nested controls. Full pills are reserved for
  compact semantic status only.
- **Typography:** the system sans stack for body and labels; mono only for clause IDs, hashes, and
  citations. Target 16px body, 14px metadata, and at least 22px for decisive verdicts.
- **State hierarchy:** first failing clause, changed result row, and accepted/rejected repair are
  visually ordered in that sequence. Passed, failed, and unvisited differ structurally as well as
  by color.

## Constraints

- P2 owns `*.cl.jac` and CSS. Do not touch server or engine Jac from the UI branch.
- **No new dependencies.** Everything ships with existing stack + vendored skill.
- **No new features.** No route, field, endpoint, contract, or visible legal-claim changes.
- Do not edit `main.jac`, `jac.toml`, the ingester, or `docs/CONTRACT.md` from this handoff.
- P1 mounts the client later; this brief is read-only for P1 until integration.

## Exact handoff sequence

1. **Normal merge** current shared line into P2 (never rebase).
2. **Audit before editing.** Compare this brief against the existing P2 branch state.
3. **P2 edits only its client and CSS.** Bring fixtures and visible states up to the current frozen
   contract without changing that contract.
4. **3:30 integration** with P1 mounting the client against the real engine.
5. **4:30 freeze** concepts and dependencies. Afterward, fix only correctness, accessibility, or
   clipping.

## Hard preflight

Every row must pass before screenshots or video:

- Source provenance uses the current `body_sha256` beginning `b6a65334`, not P2's stale
  `9124bf81` fixture.
- Phase 3 finding, regression, freeze, and reveal data render without changing their shapes.
- Broad repair names `C-003` as an escaped invalid control.
- Narrow repair changes only `C-001`; all other controls retain their required outcomes.
- Both regression results show authoritative clause value `180`.
- Frozen proposal hash is exactly 64 lowercase hexadecimal characters.
- Locked answer-key state renders `lock_reason` and no answer-key fields; revealed state renders the
  full claim label and caveat.
- Source snapshot, fallback disclosure, synthetic-data disclosure, and legal caveats remain visible.

### Visual QA gates (in addition to existing engine tests)

| Gate | Criteria |
|---|---|
| Resolution pass | Render at 1920×1080, 1440×900, 1280×720 — no clipping or overflow at any. |
| Five-second / 12-foot test | A stranger can point at the failing clause within five seconds; legible from twelve feet. |
| Keyboard focus | Every interactive element receives visible focus/active styles; R resets correctly. |
| Console audit | No JS/console errors on load or during state transitions. |
| Type scale | Body 16px target, metadata at least 14px, decisive verdicts at least 22px; one sans plus scoped mono. |
| One system | Exactly one theme, one action accent, and one documented radius vocabulary; no decorative glow, fake status chrome, or numbered/repeated eyebrows. |
| Honest states | Loading / locked / fallback are explicitly disclosed; nothing pretends to be live when it is cached. |
| Semantic state | Pass, fail, review, and unvisited remain distinguishable without relying on color alone. |

Tables and logs are deliberate product-UI exceptions to TasteSkill's landing-page rules. No imagery
is required: the evidence is the product, not decoration around it.
