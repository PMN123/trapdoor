"""Synthetic differential tests for two fixed overtime systems.

Assume covered, nonexempt work, a constant regular rate, aligned workdays
and weeks and, for the hospital case, an eligible employer with a prior
agreement for a fixed recurring 14-day period. Outputs count premium-hour
equivalents under full credit. They do not establish eligibility, distinct
clock hours, or wages due. Additional premiums can be paid voluntarily.
"""

def _overtime_row(
    case_id: str, name: str, days: list[int], system: str, candidate: str
) -> dict[str, str | int | list[int]] {
    # 29 USC 207(a)(1), 29 CFR 778.104: keep the weeks independent.
    first = sum(days[:7]);
    second = sum(days[7:]);
    weekly = max(0, first - 40) + max(0, second - 40);

    # 29 USC 207(j), (e)(5), (h)(2), 29 CFR 778.601(d): qualifying daily
    # premium payments may offset the period premium up to the amount due.
    # Keep both systems' subtotals available for comparison on every row.
    daily = sum([max(0, hours - 8) for hours in days]);
    period = max(0, first + second - 80);
    credit = min(daily, period);
    expected = daily + period - credit if system == "hospital" else weekly;

    # Each mutation changes exactly one system. The other system's controls
    # must continue to pass, even on a schedule where both rules would differ.
    # The reference candidate uses an independent expression in both systems.
    if system == "hospital" {
        actual = max(daily, period);
        if candidate == "stack" {
            actual = daily + period;
        } elif candidate == "period" {
            actual = period;
        } elif candidate == "weekly" {
            actual = weekly;
        }
    } else {
        straight = min(40, first) + min(40, second);
        actual = first + second - straight;
        if candidate == "average" {
            actual = period;
        }
    }
    return {
        "id": case_id,
        "name": name,
        "days": days,
        "system": system,
        "first": first,
        "second": second,
        "daily": daily,
        "period": period,
        "credit": credit,
        "weekly": weekly,
        "expected": expected,
        "actual": actual
    };
}


"""Remove hours in day order to a fixed point, without mutating caller input.

The surviving mismatch is 1-minimal under an individual one-hour deletion.
Its sign can change. This does not claim a global minimum.
"""
def _shrink_overtime(
    days: list[int], system: str, candidate: str
) -> dict[str, str | int | list[int]] {
    remaining = days[:];
    changed = True;
    while changed {
        changed = False;
        for i in range(14) {
            while remaining[i] > 0 {
                remaining[i] -= 1;
                trial = _overtime_row("", "", remaining, system, candidate);
                if trial["expected"] == trial["actual"] {
                    remaining[i] += 1;
                    break;
                }
                changed = True;
            }
        }
    }
    return _overtime_row("MIN", "Reduced schedule", remaining, system, candidate);
}


def _overtime_suite(candidate: str) -> list[dict[str, str | int | list[int]]] {
    # Synthetic allocations. H01 follows the totals in WHD Fact Sheet #54
    # (attendance bonus, 8 and 80 example). W01 uses 29 CFR 778.104's
    # 30/50 split. H06 holds that split fixed while changing the system.
    uneven = [6, 6, 6, 6, 6, 0, 0, 8, 8, 8, 8, 8, 8, 2];
    single = [9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
    return [
        _overtime_row(
            "H01",
            "Double shifts",
            [16, 16, 8, 8, 8, 0, 0, 16, 16, 8, 8, 8, 0, 0],
            "hospital",
            candidate
        ),
        _overtime_row("H02", "One long day", single, "hospital", candidate),
        _overtime_row(
            "H03",
            "Eleven shifts",
            [8, 8, 8, 8, 8, 8, 0, 8, 8, 8, 8, 8, 0, 0],
            "hospital",
            candidate
        ),
        _overtime_row(
            "H04",
            "Partial credit",
            [10, 8, 8, 8, 8, 8, 0, 8, 8, 8, 8, 8, 0, 0],
            "hospital",
            candidate
        ),
        _overtime_row(
            "H05",
            "Daily excess leads",
            [16, 8, 8, 8, 8, 0, 0, 8, 8, 8, 8, 1, 0, 0],
            "hospital",
            candidate
        ),
        _overtime_row("H06", "Uneven fortnight", uneven, "hospital", candidate),
        _overtime_row(
            "H07",
            "At both limits",
            [8, 8, 8, 8, 8, 0, 0, 8, 8, 8, 8, 8, 0, 0],
            "hospital",
            candidate
        ),
        _overtime_row("W01", "Uneven weeks", uneven, "weekly", candidate),
        _overtime_row("W02", "Short week", single, "weekly", candidate),
        _overtime_row(
            "W03",
            "Both weeks over",
            [7, 7, 7, 7, 7, 7, 0, 9, 9, 9, 9, 9, 0, 0],
            "weekly",
            candidate
        )
    ];
}


"""Evaluate one schedule and replay the same candidate against fixed controls."""
def:pub overtime_lab(
    days: list[object], system: str, candidate: str
) -> dict[str, object] {
    if not isinstance(days, list) or len(days) != 14 {
        return {"error": "Enter exactly 14 consecutive days."};
    }
    # A list[int] wire annotation coerces JSON booleans and numeric strings
    # before this function runs. Inspect each original value before narrowing.
    schedule: list[int] = [];
    for hours in days {
        if type(hours) != int or (hours as int) < 0 or (hours as int) > 24 {
            return {
                "error": "Each day must contain a whole number of hours from 0 to 24."
            };
        }
        schedule.append(hours as int);
    }
    if system not in ["weekly", "hospital"] {
        return {"error": "Choose weekly or hospital overtime."};
    }
    if candidate not in ["reference", "stack", "period", "average", "weekly"] {
        return {"error": "Unknown candidate rule."};
    }
    row = _overtime_row("INPUT", "Your schedule", schedule, system, candidate);
    witness: dict[str, str | int | list[int]] | None = None;
    if row["expected"] != row["actual"] {
        witness = _shrink_overtime(schedule, system, candidate);
    }
    return {
        "error": "",
        "result": row,
        "witness": witness,
        "suite": _overtime_suite(candidate)
    };
}
