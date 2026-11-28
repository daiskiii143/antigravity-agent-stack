# Antigravity Agent Stack

Production-ready subagent delegation and anti-hallucination framework for Antigravity, connected to [github.com/daiskiii143/antigravity-agent-stack](https://github.com/daiskiii143/antigravity-agent-stack.git).

## Architecture

This repository equips Antigravity with a robust subagent delegation workflow, verified anti-slop frontend skills, and strict verification gates:

- **Hydrogen SubAgent Team MCP Server (`mcp/hydrogen_team.py`)**:
  - Built with `FastMCP` and the `openai` Python SDK targeting OpenRouter (`https://openrouter.ai/api/v1`).
  - Utilizes 100% free OpenRouter models by default with automatic fallback to `openrouter/free`:
    - `delegate_deep_coding` -> `CODING_MODEL` (default: `nvidia/nemotron-3-ultra-550b-a55b:free`, fallback: `openrouter/free`) for heavy coding, refactoring, and debugging with built-in AST syntax parsing check.
    - `delegate_architecture_and_review` -> `REVIEW_MODEL` (default: `nvidia/nemotron-3.5-super-vl:free`, fallback: `openrouter/free`) for architecture critique, security, and edge-case auditing.
    - `delegate_fast_draft_or_scan` -> `FAST_MODEL` (default: `baidu/ernie-5.5-flash-preview:free`, fallback: `openrouter/free`) for rapid drafting and context scans.
- **Subagent Orchestrator Skill (`skills/subagent-orchestrator`)**:
  - Directs the coordinator agent to plan file modifications first, delegate focused tasks, request diffs/targeted functions, and audit tricky logic.
- **Anti-Hallucination Gate (`skills/anti-hallucination-gate`) & Rules (`rules/anti-hallucination.md`)**:
  - `verify_code.py` performs AST parsing on Python files and `node --check` on JavaScript files.
  - Zero-tolerance policy against hallucinating tool/test executions and hardcoding secrets.

---

## Real-Dev Website Workflow

Four curated frontend anti-slop skills are installed globally into `~/.gemini/config/skills/`. They load purely on-demand (no `trigger: always_on` context bloat) to guide real-world web development:

```
┌─────────────────┐     ┌───────────────────────┐     ┌────────────────┐     ┌─────────────┐
│   impeccable    │ ──> │ design-taste-frontend │ ──> │  anti-ui-slop  │ ──> │  anti-slop  │
│ Init & Critique │     │ Art Direction & Visual│     │ Real Screens & │     │ Final Gate  │
│     Polish      │     │      Verification     │     │  Safe Edits    │     │  PASS/FAIL  │
└─────────────────┘     └───────────────────────┘     └────────────────┘     └─────────────┘
```

1. **`impeccable` (Init, Critique & Polish)**:
   - **Role**: Foundations and holistic interface polish.
   - **When to use**: Initial scaffold, redesigning user journeys, typography scales, contrast/motion tuning, UX copy hierarchy, and creating `DESIGN.md` design system tokens.
2. **`design-taste-frontend` (Art Direction & Browser Checks)**:
   - **Role**: High-conviction visual aesthetics inspired by sites like figma.com and x.ai.
   - **When to use**: Establishing visual tone, editorial layout rhythms (one section per viewport, balanced padding), authentic asset direction, and live visual inspection in the browser.
3. **`anti-ui-slop` (Real Screens & Component Design Contracts)**:
   - **Role**: Preventing generic boilerplate and standardizing component states.
   - **When to use**: Grounding layouts in real web patterns, defining strict component props/state contracts (loading, error, empty, hover, active), and performing surgical component edits without breaking sibling components.
4. **`anti-slop` (Final Quality Assurance & PASS/FAIL Gate)**:
   - **Role**: Rigorous pre-flight audit across code, copy, mobile layouts, and human accessibility.
   - **When to use**: Run before completing any feature or submitting pull requests. Enforces strict checks across `antislop-code` (stripping useless AI comments), `antislop-copywriting` (removing marketing fluff), `antislop-layoutmobile` (responsive overflow prevention), and `antislop-human` (WCAG contrast and keyboard navigation).

---

## Model Overrides & Upgrades

You can switch models anytime without altering the codebase by setting environment variables in your shell (e.g. `~/.zshrc`).

### Upgrading to DeepSeek V4.1 Flash
If you add OpenRouter credits later and wish to use `deepseek/deepseek-v4.1-flash` for deep coding:
```bash
echo 'export CODING_MODEL="deepseek/deepseek-v4.1-flash"' >> ~/.zshrc
source ~/.zshrc
```

Supported model override variables:
- `CODING_MODEL`: Override model for `delegate_deep_coding` (default: `nvidia/nemotron-3-ultra-550b-a55b:free`)
- `REVIEW_MODEL`: Override model for `delegate_architecture_and_review` (default: `nvidia/nemotron-3.5-super-vl:free`)
- `FAST_MODEL`: Override model for `delegate_fast_draft_or_scan` (default: `baidu/ernie-5.5-flash-preview:free`)
- `FALLBACK_MODEL`: Fallback model if the primary fails (default: `openrouter/free`)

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
Execute the installation script to install dependencies, copy skills, install curated frontend skills, and configure MCP servers:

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
