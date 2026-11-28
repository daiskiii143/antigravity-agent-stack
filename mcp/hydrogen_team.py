"""
Hydrogen MCP Subagent Team
Provides fast, cost-efficient delegated subagents using FastMCP and OpenRouter free models.
"""

import ast
import os
import re
from typing import Optional
from fastmcp import FastMCP
from openai import OpenAI

# Initialize FastMCP server
mcp = FastMCP("HydrogenSubAgentTeam")

# Model slugs and fallbacks
FALLBACK_MODEL = "openrouter/free"
DEEP_CODING_PRIMARY = "deepseek/deepseek-chat-v3-0324:free"
REVIEW_PRIMARY = "nvidia/nemotron-3-ultra-super-49b-a12b:free"
DRAFT_PRIMARY = "baidu/ernie-5.5-flash-preview:free"


def get_client() -> OpenAI:
    """Read OPENROUTER_API_KEY from environment and construct the OpenAI client."""
    api_key = os.getenv("OPENROUTER_API_KEY")
    if not api_key:
        raise ValueError(
            "OPENROUTER_API_KEY environment variable is not set. "
            "Please export OPENROUTER_API_KEY in your environment or ~/.zshrc."
        )
    return OpenAI(
        base_url="https://openrouter.ai/api/v1",
        api_key=api_key,
    )


def call_openrouter(messages: list, primary_model: str, max_tokens: int = 4096) -> str:
    """Call OpenRouter with primary model, falling back to openrouter/free on error."""
    client = get_client()
    for model in [primary_model, FALLBACK_MODEL]:
        try:
            response = client.chat.completions.create(
                model=model,
                messages=messages,
                max_tokens=max_tokens,
            )
            content = response.choices[0].message.content
            if content:
                return content
        except Exception as e:
            if model == FALLBACK_MODEL:
                raise RuntimeError(f"OpenRouter request failed for primary and fallback: {e}")
            # If primary model fails or hits rate limits, proceed to fallback
            continue
    return ""


def validate_python_code_blocks(content: str) -> str:
    """Extract python code blocks and run ast.parse to verify syntax."""
    # Find ```python ... ``` blocks
    code_blocks = re.findall(r"```(?:python|py)?\n(.*?)```", content, re.DOTALL)
    syntax_warnings = []

    for idx, block in enumerate(code_blocks, 1):
        clean_code = block.strip()
        if not clean_code:
            continue
        # Skip pure unified diff blocks (+/- lines) as they won't parse directly with ast
        if any(line.startswith("@@") or line.startswith("+++") or line.startswith("---") for line in clean_code.splitlines()):
            continue
        try:
            ast.parse(clean_code)
        except SyntaxError as err:
            syntax_warnings.append(
                f"[WARNING: Code block #{idx} failed AST syntax check: Line {err.lineno}, Error: {err.msg}]"
            )

    if syntax_warnings:
        content += "\n\n" + "\n".join(syntax_warnings)
    return content


@mcp.tool()
def delegate_deep_coding(task: str, file_context: str = "", constraints: str = "") -> str:
    """
    Delegate heavy coding, refactoring, and debugging tasks to a specialized coding subagent.
    Routes to deepseek/deepseek-chat-v3-0324:free with automatic fallback to openrouter/free.
    """
    system_prompt = (
        "You are an expert software engineer subagent specializing in deep coding, precision refactoring, "
        "and debugging. Follow these rules strictly:\n"
        "1. Return FOCUSED diffs, edited functions, or replacement blocks rather than full unchanged files "
        "so parent agent input tokens stay minimal.\n"
        "2. Ensure all code is syntactically valid and production-grade.\n"
        "3. Avoid commentary or fluff; provide actionable code and brief explanations."
    )

    user_content = f"### TASK:\n{task}\n"
    if constraints:
        user_content += f"\n### CONSTRAINTS:\n{constraints}\n"
    if file_context:
        user_content += f"\n### FILE CONTEXT:\n{file_context}\n"

    messages = [
        {"role": "system", "content": system_prompt},
        {"role": "user", "content": user_content},
    ]

    result = call_openrouter(messages, DEEP_CODING_PRIMARY)
    return validate_python_code_blocks(result)


@mcp.tool()
def delegate_architecture_and_review(
    code_or_plan: str,
    goal: str,
    focus_areas: str = "bugs, edge cases, security, performance",
) -> str:
    """
    Delegate architectural critique, security audits, and code review to an expert auditor subagent.
    Routes to nvidia/nemotron-3-ultra-super-49b-a12b:free with automatic fallback to openrouter/free.
    """
    system_prompt = (
        "You are an elite software architect and security auditor subagent. "
        "Your role is to strictly analyze code, plans, and diffs for architecture flaws, bugs, security risks, "
        "and performance bottlenecks. Follow these rules:\n"
        "1. Be direct, rigorous, and concise.\n"
        "2. Prioritize high-risk vulnerabilities, edge cases, and architectural regressions.\n"
        "3. Provide minimal, targeted code snippets or diffs if suggesting improvements."
    )

    user_content = (
        f"### GOAL / REQUIREMENTS:\n{goal}\n\n"
        f"### FOCUS AREAS:\n{focus_areas}\n\n"
        f"### CODE OR PLAN TO REVIEW:\n{code_or_plan}\n"
    )

    messages = [
        {"role": "system", "content": system_prompt},
        {"role": "user", "content": user_content},
    ]

    return call_openrouter(messages, REVIEW_PRIMARY)


@mcp.tool()
def delegate_fast_draft_or_scan(prompt: str, context: str = "") -> str:
    """
    Delegate rapid drafting, summarizing, and large-context scans to a fast preview model.
    Routes to baidu/ernie-5.5-flash-preview:free with automatic fallback to openrouter/free.
    """
    system_prompt = (
        "You are an agile drafting and context scanning subagent. "
        "Your task is to quickly scan large context, draft documentation, or produce initial skeletons. "
        "Keep responses compact, factual, and strictly focused on what was requested."
    )

    user_content = f"### PROMPT:\n{prompt}\n"
    if context:
        user_content += f"\n### CONTEXT:\n{context}\n"

    messages = [
        {"role": "system", "content": system_prompt},
        {"role": "user", "content": user_content},
    ]

    return call_openrouter(messages, DRAFT_PRIMARY)


if __name__ == "__main__":
    mcp.run()
