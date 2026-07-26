# Case Library

Real, documented regulatory defects across sectors. Every one is verifiable against primary sources.

**Purpose:** seed the backtest, validate the agent, and prove breadth. If the agent independently
reproduces the fixes in Tier 1, Tiers 2 and 3 become believable.

**Verify each citation yourself before presenting it.** These were assembled from secondary sources
and search results on 2026-07-25. The demo inherits any error here.

---

## Tier 0 — Live and prospective · **lead the demo with these**

Defects in rules that took effect months ago or have not taken effect yet. **Nobody has been able to
fix these, because the harm hasn't finished happening.** This is the tier that makes the tagline
literal: *proves how rules break before people do.*

### 0A. Medicaid work reporting requirements — health · **the headline**

**Rule:** CMS **Interim Final Rule, June 2026**, implementing H.R. 1 work requirements for Medicaid
expansion populations (FR doc **2026-11094**, published 3 June 2026). **Effective 31 July 2026 —
five days after the hackathon.** States must implement **no later than 1 January 2027.**

**The defect — documentation burden anti-correlated with the population it gates.** The requirement
is to *work*. What's actually enforced is the ability to *document work on time*, through state
verification infrastructure that does not exist yet and must be built inside an 18-month window.

The research is already explicit that these are different things:

> Between **19% and 37% of people who already work** will nevertheless lose Medicaid coverage —
> including people who are meeting the requirement but cannot document it.

Compounding clauses in the same IFR: a **narrowed definition of medical frailty**, and **less
flexibility for self-attestation** than stakeholders expected. Critical definitions — including what
documentation suffices when documentation isn't reasonably available — are left to states, so
identical circumstances produce different outcomes by geography.

**Scale:** CBO projects 11.8M losing Medicaid over ten years under H.R. 1, **4.8M attributable to
work requirements.**

**Why this is the strongest case available:**

1. **The harm hasn't landed yet.** Every other case in this library is retrospective. The rule takes
   effect five days from now and states have until 1 January 2027 to implement, so the coverage
   losses are still ahead. Do **not** say nobody has been affected or that no state has implemented —
   say the losses have not yet materialised at scale.
2. **It's an interim final rule, and the comment period closes 31 July 2026** — the same day it takes
   effect, five days from the hackathon. Your tool's output is *literally submittable as a public
   comment* to docket **CMS-2026-2047**. That is not a hypothetical use case — it's the use case,
   live, with a deadline you can name from the stage.
3. **Third parties have already quantified it** (CBO, CBPP, Georgetown CCF, RWJF), so the finding is
   corroborated without you having to assert it.

**Close the pitch on this.** "This rule takes effect Friday. The comment period closes the same day —
five days from now, docket CMS-2026-2047. This output is a comment."

*Verified against the Federal Register on 26 July 2026: FR 2026-11094, effective 31 July 2026,
comments due 31 July 2026, state implementation deadline 1 January 2027.*

### 0B. SNAP ABAWD exemption removal — food assistance

**Rule:** 7 CFR 273.24 as amended by H.R. 1 (One Big Beautiful Bill Act). **Already in force**, phased
in early 2026 — verify your state's exact date.

**What changed:** ABAWD age range widened from 18–54 to **18–64**. The dependent exemption narrowed
to dependents **under 14**. And blanket exemptions were **removed entirely for veterans, people
experiencing homelessness, and former foster youth.** Non-compliance means benefits stop after three
months.

**The defect — circular evidence.** A homeless veteran was previously exempt twice over. Now neither
blanket exemption exists, and the remaining paths are:

- the **medical/disability exemption**, which requires documentation from a licensed medical provider
- being found "obviously unfit for employment," which requires telling a caseworker
- and critically: **exemptions are not applied automatically — they must be requested**

Every one of those paths presupposes a stable mailing address, an ongoing provider relationship,
somewhere to store documents, and the ability to keep appointments. **Those are precisely the things
the qualifying condition — homelessness — removes.**

The proof requirement is *anti-correlated with the condition it exists to recognise.* That's a clean,
statable structural defect, and it is operating on real people right now.

**Pattern:** `CIRCULAR_EVIDENCE` compounded with `MISMATCHED_MEASUREMENT_SCOPE`.

### Why Tier 0 changes the pitch

`CASE_LIBRARY` Tiers 1 and 2 prove the *method* works. Tier 0 proves the *product* matters. Sequence
the demo accordingly:

> "Here's a defect from 2022. The government fixed it in October that year — my agent proposed the
> same fix without seeing it. Now here's one from a rule that takes effect in December, which nobody
> has fixed, because it hasn't hurt anyone yet."

---

## Tier 1 — Defect existed, agency fixed it, the fix is public

These are your answer key. The agent must propose these *blind* (see `AGENTIC_DESIGN.md`).

### 1. The ACA "family glitch" — health · **strongest case in the library**

**Rule:** 26 CFR 1.36B (Treasury/IRS, premium tax credit eligibility)

**The defect — a textbook interaction bug.** Two provisions, each reasonable alone:

- Employer coverage is "affordable" if it costs less than a threshold percentage of income
- Anyone with an affordable employer offer is ineligible for exchange subsidies

The 2012 regulations measured affordability against the cost of **self-only** coverage. But
ineligibility applied to the **entire family.** So if an employee's own coverage was cheap, the whole
family was locked out of subsidies — even when family coverage cost many times more and was
genuinely unaffordable.

Nothing in either provision is wrong. The defect lives in the join: one clause measures one thing,
the other applies to a different population.

**Scale:** roughly 5 million people.

**The fix:** T.D. 9968, final rule issued **11 October 2022**, effective tax year 2023. Affordability
for family members is now measured against the cost of **family** coverage, with a separate
determination for the employee. Proposed April 2022 as REG-114339-21.

**Why this is the best demo case:** the defect is purely structural — no domain knowledge needed to
see it once stated — and the remedy is exactly what a reasoning agent would propose: *index the
measurement to the population it governs.* If your agent produces "measure affordability against
family coverage cost," that's a clean, checkable match.

**Bonus nuance worth knowing:** some commentators argued the IRS lacked statutory authority to fix
this by regulation at all (see Health Affairs Forefront, "The IRS Cannot 'Fix' The 'Family Glitch'").
Excellent material for Q&A — it shows the repair space is constrained by more than logic, which is a
sophisticated point about the tool's limits.

### 2. EAD automatic extension — immigration

**Rule:** 8 CFR 274a.13(d)

**The defect — temporal deadlock.** Work authorization expires on a fixed date. Renewal grants an
automatic extension of bounded length. USCIS processing routinely exceeded that length. People who
filed on time and remained fully eligible **lost legal work authorization, and their jobs**, while
their renewal sat pending.

**The fix history:**

| Date | Action |
|---|---|
| Pre-2022 | 180-day automatic extension; processing exceeded it |
| May 2022 | Temporary final rule → 540 days (87 FR 26614), explicitly covering people who already lost authorization |
| Apr 2024 | Second temporary final rule (89 FR 24628) |
| 13 Dec 2024 | **Permanent** final rule → 540 days (FR 2024-28584) |
| **30 Oct 2025** | **DHS removes automatic extensions entirely** (FR 2025-19702) |

**Why it's valuable:** the government patched it, made the patch permanent, then removed it. **The
defect is live again today.** That last row is what makes this urgent rather than historical.

### 3. Public Service Loan Forgiveness — education

**Rule:** 34 CFR 685 (PSLF)

**The defect — unsatisfiable conjunction.** Four independent conditions all had to hold
simultaneously: qualifying employer type, qualifying loan type, qualifying repayment plan, and
payments made in full and on time. Each was individually reasonable. Jointly, almost nobody satisfied
all four — and borrowers had no way to discover a mismatch until they applied ten years later.

**Scale:** GAO found **99% of applications denied** as of March 2019 — of the first ~28,000
applicants, 96 were approved.

**The fixes:** TEPSLF (Congress, 2019) relaxed the repayment-plan condition. The Limited PSLF Waiver
(6 Oct 2021 – 31 Oct 2022) waived loan-type and repayment-plan requirements retroactively. Result:
over 1 million borrowers, $78.5 billion forgiven.

**Why it's valuable:** the defect is a *conjunction* defect, a different shape from the deadlock —
good evidence your pattern library generalises. And the ten-year feedback delay is a compelling
human story: you cannot discover you were disqualified until a decade of payments has passed.

### 4. SSI in-kind support and maintenance — disability

**Rule:** 20 CFR 416 (SSI income counting)

**The defect.** Food provided by others counted as "in-kind support and maintenance," reducing
benefits. Households sharing meals were penalised, and the rules were so complex that administration
itself was error-prone.

**The fix:** SSA removed food from ISM calculations, added SNAP to the public-assistance household
rule, and simplified rent analysis for parent/child arrangements. **Effective 30 September 2024.**

**Why it's valuable:** the agency's own stated rationale was simplification and administrability —
useful for showing the agent can identify defects that are burdens rather than hard contradictions.

---

## Tier 2 — Known harm, still unpatched

Documented damage, no fix. **These are your actionable findings.**

### 5. SSI asset limits and the marriage penalty — disability

**Rule:** 20 CFR 416.1205

**The defect.** The SSI resource limit is **$2,000 for an individual and $3,000 for a couple** —
unchanged since **1989**, never indexed to inflation. Two consequences:

- **Erosion:** the threshold has lost most of its real value over roughly four decades
- **Marriage penalty:** the couple limit is less than twice the individual limit, so two eligible
  people lose resources simply by marrying

**Status:** legislation repeatedly proposed, not enacted. The defect is arithmetic, undisputed, and
still live.

**Why it's valuable:** a `THRESHOLD_STALENESS` pattern — a fixed nominal value with no indexing
mechanism. That pattern is machine-detectable at scale across the entire CFR, and it's a strong
candidate for cross-sector recurrence.

### 6. Benefits cliffs — food and income support

**Rules:** 7 CFR 273 (SNAP) interacting with TANF, childcare subsidy, and Medicaid eligibility

**The defect.** Earning one additional dollar can cost more than a dollar in combined lost benefits,
producing a marginal tax rate above 100%. The defect exists in **no single program** — it emerges
only from the interaction of separately-administered eligibility schedules.

**Documentation:** Atlanta Fed CLIFF tooling, APHSA's Benefits Cliffs Resource Hub, AEI's *Stranded
by the Safety Net* (2025). One documented case: a $26,000 salaried position produced a net annual
loss of roughly $4,000.

**Status:** some states have implemented mitigations; no federal structural fix.

**Why it's valuable:** the purest cross-program interaction defect available, and it directly
justifies the graph architecture — you cannot see it by reading any one regulation.

---

## Tier 3 — Novel predictions

Produced by the run itself. No seeds — that's the point. Report with citations, marked
`UNVERIFIED`, framed as candidates for human review.

---

## Coverage

| Sector | Tier 0 (live/prospective) | Tier 1 (validated) | Tier 2 (unpatched) |
|---|---|---|---|
| Health | **Medicaid work requirements** | ACA family glitch | Benefits cliffs |
| Food / income support | **SNAP ABAWD exemptions** | — | Benefits cliffs |
| Immigration | EAD removal (Oct 2025) | EAD extension | — |
| Education | — | PSLF | — |
| Disability | — | SSI ISM | SSI asset limits |

Housing (24 CFR 982), veterans benefits (38 CFR 3), and FMLA (29 CFR 825) are in the scan target
list but have no hand-verified seed case yet. **Do not claim coverage you haven't verified** — scan
them, report what turns up, and mark it unverified.

---

## Defect patterns extracted

These seed the `DefectPattern` library in `AGENTIC_DESIGN.md`. Cross-sector recurrence of any one of
them is a headline finding.

| Pattern | Seen in | Signature |
|---|---|---|
| `MISMATCHED_MEASUREMENT_SCOPE` | ACA family glitch | a test measured on population A gates outcomes for population B |
| `TEMPORAL_DEADLOCK` | EAD | required proof cannot be obtained within the deadline to submit it |
| `UNSATISFIABLE_CONJUNCTION` | PSLF | independently reasonable conditions that jointly almost never hold |
| `THRESHOLD_STALENESS` | SSI asset limits | fixed nominal value with no indexing mechanism |
| `CROSS_PROGRAM_CLIFF` | Benefits cliffs | combined marginal withdrawal exceeds marginal gain |
| `DELAYED_DISQUALIFICATION` | PSLF | ineligibility is undiscoverable until long after the harm is irreversible |

`MISMATCHED_MEASUREMENT_SCOPE` and `THRESHOLD_STALENESS` are the two most mechanically detectable at
scale — prioritise them in the Prospector if you need results fast.

---

## Sources

**Tier 0**

- [Georgetown CCF — explainer on the Medicaid work reporting IFR (16 July 2026)](https://ccf.georgetown.edu/2026/07/16/new-federal-medicaid-work-reporting-requirements-rule-threatens-coverage-for-vulnerable-americans-an-explainer-of-the-interim-final-rule/) · [Foley Hoag — CMS interim final rule alert (June 2026)](https://foleyhoag.com/news-and-insights/publications/alerts-and-updates/2026/june/cms-issues-interim-final-rule-imposing-medicaid-work-requirements-for-expansion-populations/)
- [CBPP — reducing coverage losses under the new work requirement](https://www.cbpp.org/research/health/a-guide-to-reducing-coverage-losses-through-effective-implementation-of-medicaids) · [CBPP — states need more time](https://www.cbpp.org/research/health/states-need-more-time-to-prepare-for-medicaid-work-requirement) · [RWJF — millions could lose coverage (March 2026)](https://www.rwjf.org/en/insights/our-research/2026/03/millions-could-lose-health-coverage-due-to-new-rules.html)
- [NACo — USDA guidance on SNAP ABAWD changes under H.R. 1](https://www.naco.org/news/usda-issues-guidance-snap-abawd-work-requirement-changes-under-hr-1) · [USDA FNA — SNAP work requirements](https://www.fna.usda.gov/snap/work-requirements) · [Legal Aid DC — important changes to SNAP work requirements](https://www.legalaiddc.org/legal-info/important-changes-snap-work-requirements)

**Tiers 1–2**

- [IRS final rule on the family glitch (Groom Law Group)](https://www.groom.com/resources/fixing-the-glitch-the-irs-releases-final-rule-addressing-the-family-glitch/) · [healthinsurance.org summary](https://www.healthinsurance.org/obamacare/irs-regulations-fix-the-acas-family-glitch-as-of-2023/) · [Health Affairs counterargument](https://www.healthaffairs.org/content/forefront/irs-cannot-fix-family-glitch)
- [FR 2024-28584 — permanent 540-day EAD extension](https://www.federalregister.gov/documents/2024/12/13/2024-28584/increase-of-the-automatic-extension-period-of-employment-authorization-and-documentation-for-certain) · [FR 2025-19702 — removal](https://www.federalregister.gov/documents/2025/10/30/2025-19702/removal-of-the-automatic-extension-of-employment-authorization-documents)
- [GAO on PSLF eligibility](https://www.gao.gov/blog/eligibility-public-service-loan-forgiveness-has-changed-temporarily.-heres-what-it-means-borrowers) · [NAAG on the Limited Waiver](https://www.naag.org/attorney-general-journal/the-public-service-loan-forgiveness-program-and-the-limited-waiver-opportunity/)
- [SSA ISM rule changes (Justice in Aging)](https://justiceinaging.org/supplemental-security-income-ssi-in-kind-support-rules/) · [Margolis Bloom summary](https://margolisbloom.com/planning-for-life/ssa-eases-in-kind-support-rules-for-ssi/)
- [SSI marriage penalty and asset limits](https://www.law.georgetown.edu/poverty-journal/blog/for-true-marriage-equality-end-the-ssi-marriage-penalty/)
- [APHSA Benefits Cliffs Resource Hub](https://aphsa.org/benefit-cliff-dashboard/) · [AEI, *Stranded by the Safety Net* (2025)](https://www.aei.org/research-products/report/stranded-by-the-safety-net-how-to-fix-the-benefit-cliff-problem/)
