"""Run against jac start with python3 tests/overtime_http.py [base_url]."""

import argparse
import json
import random
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen


CANDIDATES = ("stack", "period", "weekly", "average", "reference")
SEED = 778601
# Synthetic daily allocations. The first two reproduce the weekly totals and
# overtime hours in WHD Fact Sheet 54 (attendance bonus) and 29 CFR 778.104.
DOL = [0, 8, 8, 16, 8, 16, 0, 0, 8, 8, 16, 8, 0, 16]
UNEVEN = [6, 6, 6, 6, 6, 0, 0, 8, 8, 8, 8, 8, 8, 2]
CASES = (
    ("hospital", DOL, 32),
    ("weekly", UNEVEN, 10),
    ("hospital", UNEVEN, 0),
    ("hospital", [9] + [0] * 13, 1),
    ("hospital", [10] + [8] * 10 + [0] * 3, 10),
    ("hospital", [12] * 7 + [0] * 7, 28),
    ("hospital", [8] * 11 + [0] * 3, 8),
    ("hospital", ([8] * 5 + [0] * 2) * 2, 0),
    ("weekly", [0] * 14, 0),
    ("weekly", [24] * 14, 256),
)


def oracle(days, system, candidate):
    """Count straight-time capacity first, independently of the Jac evaluator."""
    first, second = sum(days[:7]), sum(days[7:])
    total = first + second
    capacity = sum(min(8, hours) for hours in days)
    weekly = total - min(first, 40) - min(second, 40)
    daily = total - capacity
    period = total - min(total, 80)
    if system == "hospital":
        expected = total - min(capacity, 80)
        actual = {"stack": daily + period, "period": period, "weekly": weekly}.get(
            candidate, expected
        )
    else:
        expected = weekly
        actual = period if candidate == "average" else weekly
    return dict(first=first, second=second, weekly=weekly, daily=daily, period=period,
                credit=min(daily, period), expected=expected, actual=actual)


def post(url, payload, invalid=False):
    request = Request(url, data=json.dumps(payload).encode(),
                      headers={"Content-Type": "application/json"})
    try:
        with urlopen(request, timeout=15) as response:
            data = json.load(response)
    except HTTPError as exc:
        if invalid and exc.code in (400, 422):
            return
        raise AssertionError((payload, exc.code, exc.read(300))) from exc
    if data.get("ok") is True:
        data = data["data"]["result"]
    if invalid:
        assert data.get("error") and not data.get("result"), (payload, data)
    else:
        assert data["error"] == "", (payload, data["error"])
    return data


def check_row(row, candidate):
    days, system = row["days"], row["system"]
    assert system in ("hospital", "weekly") and len(days) == 14, row
    assert all(type(h) is int and 0 <= h <= 24 for h in days), row
    for key, value in oracle(days, system, candidate).items():
        assert type(row[key]) is int and row[key] == value, (candidate, key, value, row)
    return row["expected"] != row["actual"]


def check_witness(result, witness, candidate):
    if not check_row(result, candidate):
        assert witness is None, (candidate, witness)
        return
    assert witness and check_row(witness, candidate), (candidate, result, witness)
    days = witness["days"]
    assert witness["system"] == result["system"], witness
    assert all(a <= b for a, b in zip(days, result["days"])), (result, witness)
    for index, hours in enumerate(days):
        if hours:
            smaller = days.copy()
            smaller[index] -= 1
            sub = oracle(smaller, result["system"], candidate)
            assert sub["expected"] == sub["actual"], (candidate, witness, smaller, sub)


def replay_export(url, filename):
    """Re-run only the input. Never follow links or restore state from a file."""
    saved = json.loads(filename.read_text(encoding="utf-8"))
    if saved.get("schema") != "trapdoor.overtime.v1":
        raise SystemExit("Unsupported export schema.")
    inputs = saved["input"]
    if set(inputs) != {"days", "system", "candidate"}:
        raise SystemExit("Unexpected input fields.")
    if (inputs["system"] not in ("hospital", "weekly")
            or inputs["candidate"] not in CANDIDATES
            or not isinstance(inputs["days"], list) or len(inputs["days"]) != 14
            or not all(type(x) is int and 0 <= x <= 24 for x in inputs["days"])):
        raise SystemExit("Invalid comparison input.")
    actual = post(url, inputs)
    check_witness(actual["result"], actual["witness"], inputs["candidate"])
    for row in actual["suite"]:
        check_row(row, inputs["candidate"])
    # Python equality treats True == 1. Compare JSON types as well as values.
    if json.dumps(actual, sort_keys=True) != json.dumps(saved["comparison"], sort_keys=True):
        raise SystemExit("Replay differs from the exported comparison.")
    print("Replay matched the result, reduced case and every control.")


def main(url):
    rng = random.Random(SEED)
    samples = [(system, [rng.randint(0, bound) for _ in range(14)], None)
               for bound in (8, 12, 24) for system in ("hospital", "weekly")]
    baseline = replay = None
    witnesses = 0
    cases = [*CASES, *samples]
    for system, days, pinned in cases:
        for candidate in CANDIDATES:
            payload = dict(days=days, system=system, candidate=candidate)
            data = post(url, payload)
            row = data["result"]
            assert (row["system"], row["days"]) == (system, days), (payload, row)
            if pinned is not None:
                assert row["expected"] == pinned, (payload, row, pinned)
            check_witness(row, data["witness"], candidate)
            witnesses += data["witness"] is not None
            if days == DOL and candidate == "stack":
                replay = payload, data["witness"]["days"]
            suite = data["suite"]
            controls = [(r["id"], r["name"], r["system"], r["days"]) for r in suite]
            assert controls and len(set(r["id"] for r in suite)) == len(suite)
            if baseline is None:
                baseline = controls
            assert controls == baseline, (payload, controls)
            failures = sum(check_row(r, candidate) for r in suite)
            assert (failures > 0) == (candidate != "reference"), (candidate, failures)

    invalid = [dict(days=d) for d in (DOL[:-1], DOL + [0], [], None, "0" * 14)]
    invalid += [dict(days=[x] + DOL[1:]) for x in (-1, 25, 8.5, 8.0, True, False, "8", None, {}, [])]
    invalid += [dict(system="other"), dict(candidate="other")]
    for change in invalid:
        post(url, {"system": "hospital", "candidate": "stack", "days": DOL, **change},
             invalid=True)
    payload, reduced = replay
    again = post(url, payload)
    assert again["result"]["days"] == DOL and again["witness"]["days"] == reduced
    check_witness(again["result"], again["witness"], "stack")
    print(f"Passed {len(cases) * len(CANDIDATES)} comparisons (seed {SEED}), "
          f"{witnesses} irreducible witnesses, {len(baseline)} controls per comparison, "
          f"{len(invalid)} invalid inputs and a deterministic replay.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O so the regression assertions are enabled.")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base_url", nargs="?", default="http://127.0.0.1:8000")
    parser.add_argument("--replay", type=Path, help="Recheck an exported JSON comparison")
    args = parser.parse_args()
    endpoint = args.base_url.rstrip("/") + "/function/overtime_lab"
    if args.replay:
        replay_export(endpoint, args.replay)
    else:
        main(endpoint)
