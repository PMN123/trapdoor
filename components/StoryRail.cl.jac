import "./StoryRail.css";
import from ..engine_client { DemoStage }
sv import from ..engine_core {
    AnswerKeyView,
    EngineStatus,
    PatchStagingRun,
    ProbeRun,
    ProposalView,
    RegressionResult,
    TraceView,
}


glob CACHED_MODE_COPY: str =
    "No model was called; deterministic demo draft used.";


"""The short, server-authored grade used in the compact outcome ribbon."""
def comparison_opening(comparison: str) -> str {
    if not comparison {
        return "Comparison not returned";
    }
    parts: list[str] = comparison.split(".");
    if len(parts) == 0 or not parts[0] {
        return comparison;
    }
    return parts[0];
}


"""A regression result as a compact status and failure count."""
def regression_copy(result: RegressionResult | None) -> str {
    if result is None {
        return "Not run";
    }
    failure_word: str = "failure" if result.failure_count == 1 else "failures";
    return (
        str(result.status)
        + " / "
        + str(result.failure_count)
        + " "
        + failure_word
    );
}


"""Structural class for a regression result without inventing a verdict."""
def regression_tone(result: RegressionResult | None) -> str {
    if result is None {
        return "state-pending";
    }
    if str(result.status) == "ACCEPTED" {
        return "state-accepted";
    }
    if str(result.status) == "REJECTED" {
        return "state-rejected";
    }
    return "state-pending";
}


"""Structural class for the selected walker's returned verdict."""
def trace_tone(trace: TraceView | None) -> str {
    if trace is None {
        return "state-pending";
    }
    if str(trace.verdict) == "ELIGIBLE" {
        return "state-accepted";
    }
    if str(trace.verdict) == "DENIED" {
        return "state-rejected";
    }
    return "state-review";
}


"""The complete evidence chain, with no claim that a configured model ran."""
def:pub StoryRail(   # jac:ignore[W3030] This component joins the frozen evidence views without changing their shapes.
    status: EngineStatus | None,
    selectedTrace: TraceView | None,
    probe: ProbeRun | None,
    staging: PatchStagingRun | None,
    broad: RegressionResult | None,
    narrow: RegressionResult | None,
    proposal: ProposalView | None,
    answer: AnswerKeyView | None,
    stage: DemoStage,
    busy: str,
) -> JsxElement {
    configured_model: str = (
        status.llm_backend if status is not None else "Not loaded"
    );

    probe_origin: str = "Probe not run";
    cached_probe: bool = False;
    if busy == "run_probe" and probe is None {
        probe_origin = "Origin pending";
    } elif probe is not None {
        probe_origin = (
            "Model-backed probe"
            if probe.agent_status == "MODEL"
            else "Deterministic probe"
        );
        cached_probe = probe.agent_status == "FALLBACK_DETERMINISTIC";
    }

    draft_origin: str = "Draft not staged";
    cached_draft: bool = False;
    if "stage_repair" in busy and staging is None {
        draft_origin = "Origin pending";
    } elif staging is not None {
        draft_origin = (
            "Model-backed draft"
            if staging.draft_status == "MODEL"
            else "Deterministic demo draft"
        );
        cached_draft = (
            staging.draft_status == "FALLBACK_CACHED"
            or staging.origin == "FALLBACK_CACHED"
        );
    }
    cached_mode: bool = cached_probe or cached_draft;

    walker_case: str = "No trace selected";
    walker_verdict: str = "Not evaluated";
    walker_first_fail: str = "None";
    if selectedTrace is not None {
        walker_case = selectedTrace.case_id;
        walker_verdict = str(selectedTrace.verdict);
        walker_first_fail = (
            selectedTrace.first_failing_clause
            if selectedTrace.first_failing_clause
            else "None"
        );
    }

    broad_copy: str = regression_copy(broad);
    narrow_copy: str = regression_copy(narrow);

    freeze_state: str = "Not sealed";
    seal_ribbon: str = "Not sealed";
    freeze_tone: str = "state-pending";
    if proposal is not None {
        if proposal.frozen and proposal.sha256 {
            freeze_state = "SEALED";
            seal_ribbon = proposal.sha256[:12];
            freeze_tone = "state-sealed";
        } else {
            freeze_state = "REFUSED";
            seal_ribbon = "Refused";
            freeze_tone = "state-rejected";
        }
    }

    grade_ribbon: str = "Locked";
    grade_tone: str = "state-pending";
    if answer is not None {
        if answer.unlocked {
            grade_ribbon = comparison_opening(answer.comparison);
            grade_tone = "state-grade";
        }
    }

    stage_label: str = str(stage).replace("_", " ");

    return <section
        className="story-rail"
        aria-label={"Evidence provenance at " + stage_label}
    >
        <h2 className="sr-only">Proof chain</h2>
        <ol className="proof-chain">
            <li className="proof-step state-configured">
                <span>Configured model</span>
                <strong>{configured_model}</strong>
                <small>Configuration only</small>
            </li>
            <li className={"proof-step proof-origin " + ("state-cached" if cached_mode else "state-pending")}>
                <span>Probe / draft origin</span>
                <strong>{probe_origin}</strong>
                <small>{CACHED_MODE_COPY if cached_mode else draft_origin}</small>
            </li>
            <li className={"proof-step " + trace_tone(selectedTrace)}>
                <span>Jac walker</span>
                <strong>{walker_case} / {walker_verdict}</strong>
                <small>First fail: {walker_first_fail}</small>
            </li>
            <li className={"proof-step " + regression_tone(broad)}>
                <span>Broad regression</span>
                <strong>{broad_copy}</strong>
            </li>
            <li className={"proof-step " + regression_tone(narrow)}>
                <span>Narrow regression</span>
                <strong>{narrow_copy}</strong>
            </li>
            <li className={"proof-step " + freeze_tone}>
                <span>Sealed SHA</span>
                <strong><code>{seal_ribbon}</code></strong>
                <small>{freeze_state}</small>
            </li>
            <li className={"proof-step " + grade_tone}>
                <span>Historical grade</span>
                <strong>{grade_ribbon}</strong>
            </li>
        </ol>
    </section>;
}
