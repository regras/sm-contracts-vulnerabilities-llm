"""LangGraph workflow for vulnerability analysis."""

from typing import TypedDict
from langgraph.graph import StateGraph, END
from analysis.core.llm_client import create_llm_client
import analysis.config as config
from analysis.core.slither_client import SlitherClient


class ContractAnalysisState(TypedDict):
    """Analysis flow state."""

    contract_source: str
    resultado: dict


# Captures the exact prompt sent to the model in the most recent analysis call,
# so experiment runners can persist it for reproducibility. Mirrors the
# `last_usage` pattern used by the LLM client.
LAST_PROMPT: str | None = None
LAST_PROMPT_VARIANT: str | None = None


def analyze_contract_node(state: ContractAnalysisState) -> ContractAnalysisState:
    """Graph node that performs vulnerability analysis.

    Args:
        state: State containing contract source code

    Returns:
        State updated with analysis result
    """
    llm = create_llm_client()

    # Prepare source with line numbers to avoid ambiguity
    raw_lines = state["contract_source"].split("\n")
    numbered_lines = [f"{i+1}: {line}" for i, line in enumerate(raw_lines)]
    numbered_source = "\n".join(numbered_lines)

    # Apply line prefixing only if enabled
    if config.ENABLE_LINE_PREFIXING:
        source_to_analyze = numbered_source
        source_info = "(each line is prefixed with its number, use THESE numbers when reporting `line`)"
    else:
        source_to_analyze = state["contract_source"]
        source_info = (
            "(lines are NOT numbered - report lines as you identify them)"
        )

    tool_findings = []
    if "slither" in config.ENABLED_TOOLS and "contract_path" in state:
        sl = SlitherClient()
        try:
            tool_findings = sl.run(state["contract_path"])
        except Exception as exc:
            tool_findings = [
                {
                    "type": "tool_error",
                    "lines": None,
                    "description": str(exc),
                    "tool": "slither",
                }
            ]

    # Task instructions honour the active PROMPT_VARIANT (default/minimal/cot),
    # allowing us to measure prompt sensitivity as an alternative hypothesis.
    task_instructions = (
        config.get_task_instructions()
        if hasattr(config, "get_task_instructions")
        else config.SYSTEM_PROMPT
    )

    # Prepare analysis prompt, including tool findings if available
    prompt = f"""{task_instructions}

        Enabled tool(s): {', '.join(config.ENABLED_TOOLS) or 'none'}

        Pre-LLM findings (tools):
        {tool_findings}

        Solidity contract to analyze {source_info}:

        ```text
        {source_to_analyze}
        ```

        Return ONLY the structured JSON with vulnerabilities found.
        Include field `source` in each vulnerability when it comes from an external tool (e.g. 'slither')."""

    # Record the exact prompt for reproducibility (see LAST_PROMPT above).
    global LAST_PROMPT, LAST_PROMPT_VARIANT
    LAST_PROMPT = prompt
    LAST_PROMPT_VARIANT = getattr(config, "PROMPT_VARIANT", "default")

    # Call LLM and return result directly
    resultado = llm.invoke(prompt)

    result_state = {
        **state,
        "resultado": (
            resultado.model_dump() if hasattr(resultado, "model_dump") else resultado
        ),
        "tool_findings": tool_findings,
    }
    if getattr(config, "LOG_PROMPTS", False):
        result_state["prompt_used"] = prompt
        result_state["prompt_variant"] = getattr(config, "PROMPT_VARIANT", "default")
    return result_state


def build_workflow():
    """Build the LangGraph workflow for analysis.

    Returns:
        Compiled workflow ready for execution
    """
    workflow = StateGraph(ContractAnalysisState)

    workflow.add_node("analyze", analyze_contract_node)
    workflow.set_entry_point("analyze")
    workflow.add_edge("analyze", END)

    app = workflow.compile()
    return app


def run_analysis(state_or_source) -> dict:
    """Run analysis on a contract.

    Args:
        state_or_source: Contract source code (str) or state dict

    Returns:
        Dictionary with vulnerabilities found
    """
    app = build_workflow()

    if isinstance(state_or_source, str):
        initial_state = {"contract_source": state_or_source, "resultado": {}}
    else:
        initial_state = {**state_or_source, "resultado": {}}

    final_state = app.invoke(initial_state)

    return final_state["resultado"]
