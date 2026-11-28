---
name: subagent-orchestrator
description: Coordinate quota-aware parallel subagents for heavy coding, architectural critique, and fast drafting via the Hydrogen SubAgent Team MCP server.
---

# Subagent Orchestrator Protocol

Use this skill when facing tasks requiring heavy code generation, refactoring, comprehensive architecture reviews, or processing large codebases.

## Role & Architecture

The lead agent functions as the **Coordinator / Architect**. You do not waste main-agent context windows on repetitive or massive boilerplate generation. Instead, you delegate specialized tasks to the `HydrogenSubAgentTeam` MCP tools:

1. **`delegate_deep_coding`**
   - **Primary Model**: `deepseek/deepseek-chat-v3-0324:free` (Fallback: `openrouter/free`)
   - **When to use**: Complex implementation, bug fixes, algorithmic coding, multi-function refactors.
   - **Protocol**: Provide explicit tasks, constraints, and relevant excerpt context. Instruct the subagent to return concise diffs or changed functions rather than rewriting whole files. Built-in AST syntax verification ensures returned Python code is structurally valid.

2. **`delegate_architecture_and_review`**
   - **Primary Model**: `nvidia/nemotron-3-ultra-super-49b-a12b:free` (Fallback: `openrouter/free`)
   - **When to use**: Reviewing plans, inspecting tricky logic, checking security boundaries, catching race conditions and edge cases.
   - **Protocol**: Pass the implementation or plan alongside the goal. Ask for strict audits focusing on security, performance, and correctness.

3. **`delegate_fast_draft_or_scan`**
   - **Primary Model**: `baidu/ernie-5.5-flash-preview:free` (Fallback: `openrouter/free`)
   - **When to use**: Fast drafting of docs, scanning large logs, exploratory analysis, summarizing interface signatures.

## Step-by-Step Workflow

1. **Plan Affected Files First**:
   - List the specific files that need modification.
   - Extract only the interfaces and functions that the subagent needs to see. Do not dump entire repos into context.
2. **Delegate Focused Units**:
   - Call `delegate_deep_coding` for concrete implementation work.
   - Request targeted diffs or isolated functions to preserve context tokens.
3. **Audit Tricky Logic**:
   - When modifying security-critical logic, state machines, or concurrent routines, submit the diff to `delegate_architecture_and_review`.
4. **Integrate & Verify Locally**:
   - Apply edits into the workspace.
   - Run the anti-hallucination verification scripts before presenting results.
