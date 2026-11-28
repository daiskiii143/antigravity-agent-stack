# Antigravity Agent Stack

Production-ready subagent delegation and anti-hallucination framework for Antigravity, connected to [github.com/daiskiii143/antigravity-agent-stack](https://github.com/daiskiii143/antigravity-agent-stack.git).

## Architecture

This repository equips Antigravity with a robust subagent delegation workflow and strict verification gates:

- **Hydrogen SubAgent Team MCP Server (`mcp/hydrogen_team.py`)**:
  - Built with `FastMCP` and the `openai` Python SDK targeting OpenRouter (`https://openrouter.ai/api/v1`).
  - Utilizes cost-effective, high-speed free models with automatic fallback to `openrouter/free`:
    - `delegate_deep_coding` -> `deepseek/deepseek-chat-v3-0324:free` (heavy coding, refactoring, debugging, with AST syntax parsing check).
    - `delegate_architecture_and_review` -> `nvidia/nemotron-3-ultra-super-49b-a12b:free` (architecture critique, security, and edge-case auditing).
    - `delegate_fast_draft_or_scan` -> `baidu/ernie-5.5-flash-preview:free` (rapid drafting, context scans).
- **Subagent Orchestrator Skill (`skills/subagent-orchestrator`)**:
  - Directs the coordinator agent to plan file modifications first, delegate focused tasks, request diffs/targeted functions, and audit tricky logic.
- **Anti-Hallucination Gate (`skills/anti-hallucination-gate`) & Rules (`rules/anti-hallucination.md`)**:
  - `verify_code.py` performs AST parsing on Python files and `node --check` on JavaScript files.
  - Zero-tolerance policy against hallucinating tool/test executions and hardcoding secrets.

---

## Getting Started

### 1. Configure OpenRouter API Key
Export your `OPENROUTER_API_KEY` in your shell profile (e.g. `~/.zshrc`):

```bash
echo 'export OPENROUTER_API_KEY="your-openrouter-api-key-here"' >> ~/.zshrc
source ~/.zshrc
```

> **Security Note:** Never commit API keys or `.env` files to this repository. The `.gitignore` file enforces exclusion of sensitive credentials.

### 2. Run the Installer
Execute the installation script to install dependencies, copy skills, and configure MCP servers:

```bash
chmod +x install.sh
./install.sh
```

### 3. Refresh MCP Servers
In Antigravity:
- Open the MCP Servers tab/view or run the MCP reload action to activate `hydrogen-subagent-team`.
- Verify the subagent tools (`delegate_deep_coding`, `delegate_architecture_and_review`, `delegate_fast_draft_or_scan`) appear in the tools catalog.

### 4. Verify Syntax & Safety
Run the anti-hallucination verification suite before committing any code:

```bash
python3 skills/anti-hallucination-gate/scripts/verify_code.py mcp/hydrogen_team.py skills/anti-hallucination-gate/scripts/verify_code.py
```

### 5. Repository Sync
Push updates to GitHub:

```bash
git status # Ensure no .env or secret files are tracked
git add .
git commit -m "feat: initial commit of antigravity-agent-stack"
git push -u origin main
```
