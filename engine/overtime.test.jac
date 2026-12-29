"""Run with jac test engine/overtime.jac. No graph, remote service or model."""

sv {
    test "published examples reproduce the anchor totals under synthetic allocations" {
        controls = _overtime_suite("stack");
        hospital = controls[0];
        assert hospital["id"] == "H01";
        assert hospital["first"] == 56 and hospital["second"] == 56;
        assert hospital["daily"] == 32 and hospital["period"] == 32;
        assert hospital["credit"] == 32 and hospital["expected"] == 32;
        assert hospital["actual"] == 64;
        uneven = controls[7];
        assert uneven["id"] == "W01";
        assert uneven["first"] == 30 and uneven["second"] == 50;
        assert uneven["expected"] == 10;
        assert controls[5]["days"] == uneven["days"];
        assert controls[5]["expected"] == 0;
    }

    test "hand calculated controls pin both systems and every mutant" {
        # Fixed oracles in H01..H07, W01..W03 order. Regressions shared by
        # expected and actual still fail here, including on passing controls.
        ids = ["H01", "H02", "H03", "H04", "H05", "H06", "H07", "W01", "W02", "W03"];
        answers = {
            "reference": [32, 1, 8, 10, 8, 0, 0, 10, 0, 7],
            "stack": [64, 1, 8, 12, 9, 0, 0, 10, 0, 7],
            "period": [32, 0, 8, 10, 1, 0, 0, 10, 0, 7],
            "weekly": [32, 0, 8, 10, 8, 10, 0, 10, 0, 7],
            "average": [32, 1, 8, 10, 8, 0, 0, 0, 0, 7]
        };
        for candidate in answers {
            controls = _overtime_suite(candidate);
            assert len(controls) == len(ids);
            for i in range(len(ids)) {
                row = controls[i];
                assert row["id"] == ids[i];
                assert row["expected"] == answers["reference"][i] , ids[i];
                assert row["actual"] == answers[candidate][i] , candidate + " " + ids[
                    i
                ];
            }
        }
    }

    test "one hour over each threshold counts and exactly at it does not" {
        for extra in [0, 1] {
            days = [8, 8, 8, 8, 8, extra, 0, 8, 8, 8, 8, 8, 0, 0];
            for system in ["weekly", "hospital"] {
                row = _overtime_row("", "", days, system, "reference");
                assert row["expected"] == extra;
                assert row["actual"] == extra;
            }
            day = _overtime_row("", "", [8 + extra] + [0] * 13, "hospital", "period");
            assert day["expected"] == extra and day["actual"] == 0;
        }
    }

    test "invalid inputs fail closed without stale evidence" {
        for bad in [[], [0] * 13, [0] * 15, [-1] + [0] * 13, [0] * 13 + [25]] {
            response = overtime_lab(bad, "hospital", "stack");
            assert len(response) == 1 and response["error"];
        }
        assert overtime_lab([0] * 14, "unspecified", "weekly")["error"];
        assert overtime_lab([0] * 14, "weekly", "unknown")["error"];
        assert overtime_lab([0] * 14, "weekly", "stack")["error"] == "";
        assert overtime_lab([24] * 14, "hospital", "reference")["error"] == "";
    }

    test "only JSON integers are valid daily hours" {
        for value in [True, False, "8", 8.0, 8.5, None, [], {}] {
            response = overtime_lab([value] + [8] * 13, "hospital", "stack");
            assert len(response) == 1 and response["error"];
        }
    }

    test "every divergent fixture produces a deterministic one minimal witness" {
        for candidate in ["reference", "stack", "period", "weekly", "average"] {
            for control in _overtime_suite(candidate) {
                days = control["days"] as list[int];
                original = days[:];
                system = control["system"] as str;
                result = overtime_lab(days, system, candidate);
                assert result["error"] == "";
                assert days == original;
                assert result == overtime_lab(days, system, candidate);
                if control["expected"] == control["actual"] {
                    assert result["witness"] is None;
                    continue;
                }
                reduced = _shrink_overtime(days, system, candidate);
                assert result["witness"] == reduced;
                assert reduced["expected"] != reduced["actual"];
                minimal = reduced["days"] as list[int];
                for i in range(14) {
                    assert 0 <= minimal[i] <= days[i];
                    if minimal[i] > 0 {
                        one_less = minimal[:];
                        one_less[i] -= 1;
                        trial = _overtime_row("", "", one_less, system, candidate);
                        assert trial["expected"] == trial["actual"];
                    }
                }
            }
        }
    }
}
