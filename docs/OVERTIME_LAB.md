# When two overtime tests count the same premium

A technical case study and reproducible demo, December 2026

**Can a passing weekly calculation hide a broken daily rule?** Yes. A synthetic nine-hour
shift with no other work triggers one premium-hour equivalent under the modeled hospital
agreement. A period-only implementation returns zero. A weekly control with identical
hours also returns zero, correctly for that separate system.

This post-event extension tests deliberately injected implementation faults. The original
[JacHacks walkthrough](../README.md) and historical backtest remain separate. The examples
show how code behaves under stated assumptions. They provide no legal advice or wage determination.

## Try it

Use Jac 0.34.6 in a fresh checkout. Install project dependencies if needed with `jac install`.
Run on a trusted local network. Jac's development server may listen beyond loopback.
The admin portal is disabled in this project configuration.

```sh
TRAPDOOR_DRAFT_MODE=cached jac start --port 8713
```

Open [Overtime rule lab](http://127.0.0.1:8713/?lab=overtime) or follow **Overtime rule lab**
from the [walkthrough](http://127.0.0.1:8713/). The new calculation never calls a model.
The environment setting keeps the original walkthrough on its disclosed cached path.

1. **Double shifts** opens with two 56-hour weeks. Four 16-hour days create 32 daily excess
   hours. Total hours exceed 80 by 32. Adding both gives 64. Full daily premium credit leaves 32.
2. Choose **Conflicts only**. The stacking error changes H01, H04 and H05. Click
   **Replay counterexample** on H01 to load an 81-hour schedule. It still yields 16 versus 17.
3. Choose **Test correction**. Both results become 16. The suite names the three resolved
   conflicts and reports zero new ones. **Restore candidate** reinstates the faulty version.
4. Select **W01 Uneven weeks** and **Average two weeks**. The 30/50 split yields ten versus zero.
   Change one day and press **Run tests**. Edit a field again to see stale results disappear.
5. **Export JSON** saves the submitted inputs, source links, assumptions, comparison, reduced
   case if any, and ten controls. Check the saved calculation with the replay command below.

## Scope and sources

The input consists of 14 consecutive whole-hour values from 0 through 24. Each is an aligned
workday. The model assumes covered nonexempt work, a constant regular rate and full credit
for qualifying daily premiums paid. One unit represents the additional half-rate premium
for an hour. Weekly and hospital systems are separate scenarios fixed before work begins.
The model never chooses whichever result is lower.

| Question | Model choice | Authority or example |
| --- | --- | --- |
| What applies ordinarily? | Sum each seven-day week's positive excess over 40. | [29 USC § 207(a)(1)](https://uscode.house.gov/us/usc/119-134/t29/s207/) and [29 CFR § 778.104](https://www.ecfr.gov/current/title-29/subtitle-B/chapter-V/subchapter-B/part-778/subpart-B/section-778.104), including the W01 split |
| When is 8/80 in scope? | Assume an eligible hospital, prior agreement or understanding and recurring 14-day period. Count excess above 8 daily and 80 per period. | [§ 207(j)](https://uscode.house.gov/us/usc/119-134/t29/s207/) and [§ 778.601(a)–(c), (e)](https://www.ecfr.gov/current/title-29/subtitle-B/chapter-V/subchapter-B/part-778/subpart-G/section-778.601) |
| How is overlap handled? | With daily excess D and period excess P, credit min(D, P), giving D + P − min(D, P). | [§ 207(e)(5), (h)(2)](https://uscode.house.gov/us/usc/119-134/t29/s207/) and [§ 778.601(d)](https://www.ecfr.gov/current/title-29/subtitle-B/chapter-V/subchapter-B/part-778/subpart-G/section-778.601) |
| Where does H01 come from? | A synthetic allocation follows the 56/56 attendance bonus example. We omit dollar and bonus calculations. | [US Department of Labor Fact Sheet 54](https://www.dol.gov/agencies/whd/fact-sheets/54-healthcare-overtime), July 2009 |

A higher payment by itself does not establish a violation. The model excludes eligibility
determinations, variable rates, other exceptions, state or contractual overlays, and fractional
hours. The source links are references for human review. No live law update is inferred.

## Implementation and failure cases

The [Jac endpoint](../engine/overtime.jac) checks original JSON types before narrowing to
integers. An early typed list silently converted a Boolean to an hour. The HTTP suite caught it.
Each call returns the result, a possible smaller witness and the same ordered controls. There
are no graph writes. Jac's client can reuse identical read-only calls. The [client](../components/RuleLab.cl.jac)
keeps unsubmitted edits separate from the latest response and compares resolved and new failures by ID.

| Candidate | Failing fixtures out of ten |
| --- | --- |
| Stack both premiums | H01, H04, H05 |
| Ignore the daily limit | H02, H05 |
| Force weekly limits | H02, H06 |
| Average two weeks | W01 |
| Corrected calculation | None |

The reducer visits days in order and removes hours while the outputs still disagree. It repeats
to a fixed point. Every accepted deletion decreases the total, so at most 336 can succeed.
The final witness admits no single one-hour deletion that preserves a mismatch. It can change
the direction of error and carries no global minimality guarantee.

## Reproduce the checks

Keep the server running for HTTP and browser checks. The last command needs Node, Playwright
and Chromium available in the test environment. Omit `--walkthrough` to skip the original
graph-writing cycle. Only use that flag with a disposable local graph and cached mode.

```sh
jac check main.jac engine/overtime.jac engine/overtime.test.jac frontend.cl.jac components/RuleLab.cl.jac
jac test engine/overtime.jac
jac test engine_core.jac
jac test ingest_ecfr.jac
python3 -B tests/overtime_http.py http://127.0.0.1:8713
python3 -B tests/overtime_http.py http://127.0.0.1:8713 --replay trapdoor-overtime.json
node tests/browser.cjs --walkthrough --capture
```

The [Jac tests](../engine/overtime.test.jac) pin 50 candidate/control outcomes. The
[HTTP oracle](../tests/overtime_http.py) independently counts straight-time capacity. It checks
80 comparisons, 17 malformed inputs and one repeat. Replay compares the calculation and
controls with a fresh response. It cannot authenticate an export or validate legal sources.
The [browser test](../tests/browser.cjs) checks seven viewport widths, source links, reduction,
correction, validation, one simulated service failure and retry, and the actual download.
Captures stay under ignored `.jac/verification/`.

A passing suite establishes agreement on these fixtures. It does not estimate real-world accuracy
or establish a defect in the statute.
