"""Live proof of the composed path: by llm(tools=[...]) -> walker -> typed trace.

`jac test` runs against MockLLM so it never touches a backend. This script is
the other half: it runs `form_hypothesis` against the real model configured in
jac.toml (`claude-sonnet-5` by default, keyed from $ANTHROPIC_API_KEY) and prints
the tool calls the ReAct loop actually made, in order.

    jac run engine/live_probe.jac
    LLM_MODEL=ollama_chat/qwen3.6 jac run engine/live_probe.jac   # keyless fallback

If the tool-call log below is non-empty, the model genuinely reached into the
graph through walker-backed tools rather than answering from the prompt.
"""

import from engine_core { engine_status, run_probe }

glob PROBE_GOAL: str =
    "Find a worker who followed every rule in this regulation and still lost "
    + "their legal right to work. Name the single clause responsible.";

with entry:__main__ {
    status = engine_status();
    print(f"model backend : {status.llm_backend}");
    print(f"policy        : {status.policy_citation} @ T = {status.snapshot_date}");
    print(f"goal          : {PROBE_GOAL}");
    print("");

    run = run_probe(PROBE_GOAL);

    print("--- tool calls the ReAct loop actually made -------------------------");
    if len(run.tool_calls) == 0 {
        print("  (none - the model answered without touching the graph)");
    }
    for call in run.tool_calls {
        print(f"  -> {call}");
    }
    print("");
    print(f"--- typed hypothesis  [source: {run.agent_status}] --------------------");
    if run.agent_note != "" {
        print(f"  note      : {run.agent_note}");
    }
    print(f"  pattern   : {run.hypothesis.defect_pattern}");
    print(f"  clause    : {run.hypothesis.clause_id}");
    print(f"  case      : {run.hypothesis.probe_case_id}");
    print(f"  statement : {run.hypothesis.statement}");
    print("");
    print("--- what the deterministic walker independently found ----------------");
    print(f"  verdict           : {run.trace.verdict}");
    print(f"  trace             : {' -> '.join(run.trace.trace)}");
    print(f"  first failing     : {run.trace.first_failing_clause}");
    print(f"  reason            : {run.trace.reason}");
    print("");
    print(f"confirmed by the walker: {run.confirmed}   (persisted as {run.attempt_id})");
}
