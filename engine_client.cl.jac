"""The single seam between the Trapdoor client and the engine.

Every `sv import` in the client lives here and nowhere else. Panels take typed
contract objects as props and never reach the server themselves, so when P1
publishes the corrected contract the only file that has to change is this one.

Two kinds of data cross this seam:

  LIVE     - read from a `def:pub` that exists today. Rendered as fact.
  PENDING  - the engine endpoint is not published yet. The adapter returns a
             typed object carrying `state = Live.PENDING` and *no* values. The
             UI must render the pending state, never a placeholder number.

The five PENDING shapes below are deliberately field-complete: when P1 adds
`minimise`, `run_broad_regression`, `run_narrow_regression`, `freeze_proposal`
and `reveal_answer_key`, the merge is an additive swap of the stub body for an
`await`, with no change to any panel.
"""

sv import from main {
    engine_status,
    get_source_provenance,
    get_clause_ladder,
    list_cases,
    replay_control_pack,
    run_probe,
    CaseView,
    ClauseStatus,
    ClauseView,
    EngineStatus,
    Hypothesis,
    ProbeRun,
    SourceView,
    StepView,
    TraceView,
    Verdict,
}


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


"""Whether a panel is showing engine truth or waiting on an unpublished endpoint."""
enum:pub Live: str {
    OK = "OK",
    PENDING = "PENDING_ENGINE"
}


# --------------------------------------------------------------------------
# Shapes for the five endpoints P1 has not published yet.
# Field names mirror the eventual contract so the swap stays additive.
# --------------------------------------------------------------------------

obj:pub MinimalFactSet {
    has state: Live = Live.PENDING;
    has requested: bool = False;
    has case_id: str = "";
    has facts: list[str] = [];
    has evaluation_count: int = 0;
    has note: str = "";
}


obj:pub RegressionResult {
    has state: Live = Live.PENDING;
    has requested: bool = False;
    has label: str = "";
    has rule_text: str = "";
    has accepted: bool = False;
    has failing_case_ids: list[str] = [];
    has passing: int = 0;
    has total: int = 0;
    has note: str = "";
}


obj:pub FreezeResult {
    has state: Live = Live.PENDING;
    has requested: bool = False;
    has canonical_payload: str = "";
    has sha256: str = "";
    has note: str = "";
}


obj:pub RevealResult {
    has state: Live = Live.PENDING;
    has requested: bool = False;
    has unlocked: bool = False;
    has citation: str = "";
    has match_dimensions: list[str] = [];
    has claim_label: str = "";
    has caveat: str = "";
    has note: str = "";
}


"""One row of the results matrix: the seeded expectation beside what the walker just returned."""
obj:pub MatrixRow {
    has case_id: str;
    has label: str;
    has control_kind: str;
    has expected_verdict: str;
    has actual_verdict: str;
    has first_failing_clause: str;
    has trace: list[str];
    has agrees: bool;
}


"""Counts for the header chip. `known` is False before the stage that produces them."""
obj:pub StageCount {
    has known: bool = False;
    has passing: int = 0;
    has total: int = 0;
    has caption: str = "";
}


# The proposal the operator stages against the engine's authoritative value.
# 540 is a STAGED number chosen in the client; the 180 it replaces is read live
# from ClauseView.param_days. The UI must label them that way - never present
# the staged value as if the engine returned it.
glob:pub STAGED_EXTENSION_DAYS: int = 540;
glob:pub STAGED_RULE_TEXT: str =
    "Extend the automatic extension to 540 days only where C1-C4 all pass and "
    "the renewal remains pending; leave the termination at 180 days otherwise.";

glob:pub PENDING_NOTE: str = "Engine endpoint not published - awaiting P1.";


glob HEX_DIGITS: str = "0123456789abcdef";


"""SHA-256 over a UTF-8 string using the browser's Web Crypto, returned as lowercase hex.

The browser globals cross the boundary as `any` on purpose: an isolated
`jac check` has no typed stubs for `crypto`/`TextEncoder`/`Uint8Array`, and
hand-rolling the hex from integers keeps the rest of the function plain Jac
instead of JS-idiomatic calls the checker flags for portability.
"""
async def sha256_hex(text: str) -> str {
    host: any = window;  # jac:ignore[W1037]
    subtle: any = host.crypto.subtle;  # jac:ignore[W1037]
    encoder: any = new(TextEncoder);  # jac:ignore[W1037]
    digest: any = await subtle.digest("SHA-256", encoder.encode(text));  # jac:ignore[W1037]
    raw: any = new(Uint8Array, digest);  # jac:ignore[W1037]
    out: str = "";
    for index in range(len(raw)) {
        value: int = int(raw[index]);
        out = out + HEX_DIGITS[value // 16] + HEX_DIGITS[value % 16];
    }
    return out;
}


obj:pub EngineClient {

    # ---------------- live reads ----------------

    async def status -> EngineStatus {
        return await engine_status();
    }

    async def source -> SourceView {
        return await get_source_provenance();
    }

    async def ladder -> list[ClauseView] {
        return await get_clause_ladder();
    }

    async def cases -> list[CaseView] {
        return await list_cases();
    }

    async def baseline -> list[TraceView] {
        return await replay_control_pack();
    }

    async def probe(goal: str) -> ProbeRun {
        return await run_probe(goal);
    }

    # ---------------- pending engine work ----------------

    """Minimise the confirmed defect to its irreducible facts. PENDING: needs P1's minimiser."""
    async def minimise(case_id: str) -> MinimalFactSet {
        return MinimalFactSet(state=Live.PENDING, requested=True, case_id=case_id, note=PENDING_NOTE);
    }

    """Replay the control pack against the unconditional repair. PENDING: needs P1's regression."""
    async def broad_regression -> RegressionResult {
        return RegressionResult(
            state=Live.PENDING,
            requested=True,
            label="Unconditional 540-day extension",
            note=PENDING_NOTE
        );
    }

    """Replay the control pack against the eligibility-gated repair. PENDING: needs P1's regression."""
    async def narrow_regression -> RegressionResult {
        return RegressionResult(
            state=Live.PENDING,
            requested=True,
            label="Eligibility-gated 540-day extension",
            rule_text=STAGED_RULE_TEXT,
            note=PENDING_NOTE
        );
    }

    """Hash the canonical proposal payload.

    This one is genuinely live: the payload is assembled from values the engine
    returned this session and hashed in the browser, so nothing is pinned in the
    bundle. It stays honest about which number came from where.
    """
    async def freeze_proposal(
        status: EngineStatus,
        source: SourceView,
        authoritative_days: int,
    ) -> FreezeResult {
        payload: str = "\n".join([
            "trapdoor/freeze/v1",
            f"policy_citation={status.policy_citation}",
            f"snapshot_date={status.snapshot_date}",
            f"source_sha256={source.body_sha256}",
            f"ingest_mode={source.ingest_mode}",
            f"authoritative_param_days={str(authoritative_days)}",
            f"staged_param_days={str(STAGED_EXTENSION_DAYS)}",
            f"staged_rule={STAGED_RULE_TEXT}",
        ]);
        digest = await sha256_hex(payload);
        return FreezeResult(state=Live.OK, requested=True, canonical_payload=payload, sha256=digest);
    }

    """Unlock the post-2022 answer key. PENDING: needs P1's reveal endpoint.

    Nothing about the historical amendment is shipped in this bundle. The fields
    stay empty until a real `reveal_answer_key()` returns `unlocked = true`.
    """
    async def reveal -> RevealResult {
        return RevealResult(state=Live.PENDING, requested=True, unlocked=False, note=PENDING_NOTE);
    }

    # ---------------- derived view helpers ----------------

    """Join seeded expectations to the baseline replay. Both are in seed order."""
    def matrix(cases: list[CaseView], baseline: list[TraceView]) -> list[MatrixRow] {
        rows: list[MatrixRow] = [];
        # `case` is a reserved word in JavaScript and jac2js emits identifiers
        # verbatim, so naming this loop variable `case` compiles clean under
        # `jac check` and then dies in the Vite bundle. Keep it `seeded`.
        for (index, seeded) in enumerate(cases) {
            if index >= len(baseline) {
                continue;
            }
            view = baseline[index];
            expected = str(seeded.expected_verdict);
            actual = str(view.verdict);
            rows.append(MatrixRow(
                case_id=seeded.case_id,
                label=seeded.label,
                control_kind=seeded.control_kind,
                expected_verdict=expected,
                actual_verdict=actual,
                first_failing_clause=view.first_failing_clause,
                trace=[step for step in view.trace],
                agrees=expected == actual
            ));
        }
        return rows;
    }

    """The header count for the current stage. Never a constant - see requirement 5."""
    def stage_count(
        stage: DemoStage,
        rows: list[MatrixRow],
        broad: RegressionResult,
        narrow: RegressionResult,
    ) -> StageCount {
        if stage == DemoStage.OPENING {
            return StageCount(known=False, caption="Baseline not run");
        }
        if stage == DemoStage.BROAD_REJECTED {
            if broad.state == Live.PENDING {
                return StageCount(known=False, caption="Broad regression pending");
            }
            return StageCount(
                known=True,
                passing=broad.passing,
                total=broad.total,
                caption="Broad repair - controls held"
            );
        }
        if stage == DemoStage.NARROW_ACCEPTED
            or stage == DemoStage.FROZEN
            or stage == DemoStage.ANSWER_REVEALED {
            if narrow.state == Live.PENDING {
                return StageCount(known=False, caption="Narrow regression pending");
            }
            return StageCount(
                known=True,
                passing=narrow.passing,
                total=narrow.total,
                caption="Narrow repair - controls held"
            );
        }
        agreeing = len([row for row in rows if row.agrees]);
        return StageCount(
            known=True,
            passing=agreeing,
            total=len(rows),
            caption="Baseline matches seeded expectation"
        );
    }

    """The authoritative day count the repair would change, read off the live ladder."""
    def authoritative_days(ladder: list[ClauseView]) -> int {
        best: int = 0;
        for clause in ladder {
            if clause.param_days > best {
                best = clause.param_days;
            }
        }
        return best;
    }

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

    def next_label(stage: DemoStage) -> str {
        if stage == DemoStage.OPENING { return "Run baseline"; }
        if stage == DemoStage.BASELINE { return "Start probe"; }
        if stage == DemoStage.AGENT_RUNNING { return "Show finding"; }
        if stage == DemoStage.FINDING { return "Minimise"; }
        if stage == DemoStage.MINIMISED { return "Test broad repair"; }
        if stage == DemoStage.BROAD_REJECTED { return "Test narrow repair"; }
        if stage == DemoStage.NARROW_ACCEPTED { return "Freeze proposal"; }
        if stage == DemoStage.FROZEN { return "Reveal answer key"; }
        return "Demo complete";
    }

    """Stage index, used for ordering comparisons in the panels."""
    def rank(stage: DemoStage) -> int {
        for (index, item) in enumerate(self.stages()) {
            if item == stage {
                return index;
            }
        }
        return 0;
    }

    """True once the demo has reached `at_least`."""
    def reached(stage: DemoStage, at_least: DemoStage) -> bool {
        return self.rank(stage) >= self.rank(at_least);
    }
}
