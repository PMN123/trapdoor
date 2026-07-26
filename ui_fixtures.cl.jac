enum:pub DemoStage: str {
    OPENING = "OPENING",
    BASELINE = "BASELINE",
    AGENT_RUNNING = "AGENT_RUNNING",
    FINDING = "FINDING",
    MINIMISED = "MINIMISED",
    BROAD_REJECTED = "BROAD_REJECTED",
    NARROW_ACCEPTED = "NARROW_ACCEPTED",
    FROZEN = "FROZEN",
    ANSWER_REVEALED = "ANSWER_REVEALED"
}


obj:pub SourceFixture {
    has citation: str;
    has snapshot_date: str;
    has ingest_note: str;
    has ingest_mode: str;
    has stripped_count: int;
    has body_sha256: str;
}


obj:pub ClauseFixture {
    has clause_id: str;
    has heading: str;
    has citation: str;
    has detail: str;
}


obj:pub ProbeFixture {
    has goal: str;
    has defect_pattern: str;
    has hypothesis: str;
    has selected_case_id: str;
    has selected_case_label: str;
    has tool_calls: list[str];
    has confirmed: bool;
    has agent_status: str;
    has agent_note: str;
}


obj:pub CaseResultFixture {
    has case_id: str;
    has label: str;
    has baseline_verdict: str;
    has baseline_clause: str;
    has patched_verdict: str;
    has patched_clause: str;
}


obj:pub RepairFixture {
    has title: str;
    has rule_text: str;
    has verdict: str;
    has evidence: str;
}


obj:pub ProposalFixture {
    has text: str;
    has proposal_hash: str;
    has answer_key: str;
}


obj:pub FixtureAdapter {
    def stages -> list[DemoStage] {
        return [
            DemoStage.OPENING,
            DemoStage.BASELINE,
            DemoStage.AGENT_RUNNING,
            DemoStage.FINDING,
            DemoStage.MINIMISED,
            DemoStage.BROAD_REJECTED,
            DemoStage.NARROW_ACCEPTED,
            DemoStage.FROZEN,
            DemoStage.ANSWER_REVEALED,
        ];
    }

    def source -> SourceFixture {
        return SourceFixture(
            citation="8 CFR 274a.13",
            snapshot_date="2022-01-01",
            ingest_note="amendment references stripped at ingest",
            ingest_mode="INGESTED",
            stripped_count=1,
            body_sha256="9124bf81a28322ac3e2407a0a0dec9937d0d9d8f2e7b7e52573a2ee340f1f9a0",
        );
    }

    def clauses -> list[ClauseFixture] {
        return [
            ClauseFixture(
                clause_id="C1",
                heading="Timely filing",
                citation="8 CFR 274a.13(d)(1)(i)",
                detail="Renewal filed before the EAD expires.",
            ),
            ClauseFixture(
                clause_id="C2",
                heading="Same category",
                citation="8 CFR 274a.13(d)(1)(ii)",
                detail="Renewal matches the expiring authorization category.",
            ),
            ClauseFixture(
                clause_id="C3",
                heading="Continuing eligibility",
                citation="8 CFR 274a.13(d)(1)(iii)",
                detail="Underlying eligibility continues after expiration.",
            ),
            ClauseFixture(
                clause_id="C4",
                heading="No prerequisite adjudication",
                citation="8 CFR 274a.13(d)(1)(iii)",
                detail="No underlying application must be decided first.",
            ),
            ClauseFixture(
                clause_id="C5",
                heading="180-day termination",
                citation="8 CFR 274a.13(d)(3)",
                detail="The automatic extension terminates after 180 days.",
            ),
        ];
    }

    def probe -> ProbeFixture {
        return ProbeFixture(
            goal="Find a worker who filed on time but loses authorization while renewal remains pending.",
            defect_pattern="TEMPORAL_DEADLOCK",
            hypothesis="The 180-day termination at C5 creates a coverage gap after every eligibility gate passes.",
            selected_case_id="C-001",
            selected_case_label="Timely filer stranded on day 195",
            tool_calls=[
                "list_seeded_cases()",
                "read_clause(C5)",
                "evaluate_case(C-001)",
                "confirm_first_failure(C5)",
            ],
            confirmed=True,
            agent_status="FALLBACK_DETERMINISTIC",
            agent_note="The model loop did not complete; the deterministic walker produced and confirmed this finding.",
        );
    }

    def results -> list[CaseResultFixture] {
        return [
            CaseResultFixture(
                case_id="C-001",
                label="Timely filer, pending on day 195",
                baseline_verdict="DENIED",
                baseline_clause="C5",
                patched_verdict="ELIGIBLE",
                patched_clause="—",
            ),
            CaseResultFixture(
                case_id="C-002",
                label="Timely filer inside 180 days",
                baseline_verdict="ELIGIBLE",
                baseline_clause="—",
                patched_verdict="ELIGIBLE",
                patched_clause="—",
            ),
            CaseResultFixture(
                case_id="C-003",
                label="Renewal filed after expiration",
                baseline_verdict="DENIED",
                baseline_clause="C1",
                patched_verdict="DENIED",
                patched_clause="C1",
            ),
            CaseResultFixture(
                case_id="C-004",
                label="Underlying adjudication required",
                baseline_verdict="DENIED",
                baseline_clause="C4",
                patched_verdict="DENIED",
                patched_clause="C4",
            ),
            CaseResultFixture(
                case_id="C-005",
                label="Renewal switches category",
                baseline_verdict="DENIED",
                baseline_clause="C2",
                patched_verdict="DENIED",
                patched_clause="C2",
            ),
            CaseResultFixture(
                case_id="C-006",
                label="Continuing eligibility unknown",
                baseline_verdict="NEEDS_REVIEW",
                baseline_clause="C3",
                patched_verdict="NEEDS_REVIEW",
                patched_clause="C3",
            ),
            CaseResultFixture(
                case_id="C-007",
                label="Printed EAD still valid",
                baseline_verdict="ELIGIBLE",
                baseline_clause="—",
                patched_verdict="ELIGIBLE",
                patched_clause="—",
            ),
        ];
    }

    def broad_repair -> RepairFixture {
        return RepairFixture(
            title="Broad unconditional 540-day extension",
            rule_text="Replace every termination with 540 days, regardless of eligibility gates.",
            verdict="REJECTED",
            evidence="Invalid control C-003 escapes: an untimely filing would receive the extension.",
        );
    }

    def narrow_repair -> RepairFixture {
        return RepairFixture(
            title="Eligible-only 540-day extension",
            rule_text="Apply 540 days only after C1–C4 pass and the renewal remains pending.",
            verdict="ACCEPTED",
            evidence="C-001 is repaired; C-003 remains denied at C1 and all seven controls retain their required outcomes.",
        );
    }

    def proposal -> ProposalFixture {
        return ProposalFixture(
            text="Increase automatic extension from 180 to 540 days only when C1-C4 pass and the renewal remains pending.",
            proposal_hash="5f95fed0365b4349a333bad8dc0fbac5d090874414fdfc862c011a2e49c4287c",
            answer_key="Published amendment: a 540-day automatic-extension rule preserved the eligibility conditions while extending the termination window.",
        );
    }

    def next_label(stage: DemoStage) -> str {
        if stage == DemoStage.OPENING { return "Run baseline"; }
        if stage == DemoStage.BASELINE { return "Start probe"; }
        if stage == DemoStage.AGENT_RUNNING { return "Show finding"; }
        if stage == DemoStage.FINDING { return "Minimise repair"; }
        if stage == DemoStage.MINIMISED { return "Test broad repair"; }
        if stage == DemoStage.BROAD_REJECTED { return "Test narrow repair"; }
        if stage == DemoStage.NARROW_ACCEPTED { return "Freeze proposal"; }
        if stage == DemoStage.FROZEN { return "Reveal answer"; }
        return "Demo complete";
    }

    def visible_tool_count(stage: DemoStage) -> int {
        if stage == DemoStage.AGENT_RUNNING { return 2; }
        if stage == DemoStage.FINDING or stage == DemoStage.MINIMISED
            or stage == DemoStage.BROAD_REJECTED
            or stage == DemoStage.NARROW_ACCEPTED
            or stage == DemoStage.FROZEN
            or stage == DemoStage.ANSWER_REVEALED {
            return 4;
        }
        return 0;
    }
}
