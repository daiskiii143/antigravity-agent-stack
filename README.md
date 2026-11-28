# Antigravity Agent Stack

Production-ready subagent delegation, smart architecture governance, and anti-hallucination framework for Antigravity, connected to [github.com/daiskiii143/antigravity-agent-stack](https://github.com/daiskiii143/antigravity-agent-stack.git).

---

## Smart Senior Architect Architecture

This repository turns Antigravity into a senior software architect across every project on your Mac:

```
┌────────────────────────────────────────────────────────────────────────────────┐
│                           ANTIGRAVITY SENIOR ARCHITECT                         │
├────────────────────────┬─────────────────────────────┬─────────────────────────┤
│    GOVERNANCE RULES    │     DELEGATION & SWARM      │   PROJECT MEMORY BRAIN  │
│ 01-architect-mindset   │  HydrogenSubAgentTeam MCP   │  project-brain-init     │
│ 02-smart-delegation    │  parallel-swarm             │  lesson-learned         │
│ anti-hallucination     │  subagent-orchestrator      │  templates/GEMINI.md    │
└────────────────────────┴─────────────────────────────┴─────────────────────────┘
```

### 1. Global Governance & Rules (`rules/` -> `~/.gemini/config/rules/`)
- **`01-architect-mindset.md` (`trigger: always_on`)**: Enforces inspecting target files before editing, outlining brief plans for multi-file edits, zero guessing of paths/APIs/test outputs, and surgical diffs over full rewrites.
- **`02-smart-delegation.md` (`trigger: model_decision`)**: Offloads heavy code generation (>40 lines) to `delegate_deep_coding`, routes tricky algorithms through `delegate_architecture_and_review`, and validates modified files with `verify_code.py`.
- **`anti-hallucination.md` (`trigger: always_on`)**: Enforces strict security boundaries, secret protection, and AST syntax parsing.

### 2. Project Memory Brain & Self-Learning
- **`templates/GEMINI.md`**: Standard project memory scaffold capturing `## Tech Stack`, `## Architecture & Key Paths`, `## Commands`, `## Design Rules`, and `## Lessons Learned (Do Not Repeat)`.
- **`project-brain-init` skill**: Automatically analyzes package manifests (`package.json`, `pyproject.toml`, `go.mod`), config files, and folder trees to generate a project-tailored `GEMINI.md`.
- **`lesson-learned` skill**: Run immediately after fixing a tricky bug or agent mistake to append a permanent 1-2 line rule under `## Lessons Learned (Do Not Repeat)` so the mistake is never repeated.

### 3. Parallel Swarm Engine (`parallel-swarm`)
- Harnesses native `run-workflow` scripting with fast open models (`flash` / `flash_lite`) and workspace isolation (`inherit` for read-only audits, `share` or `branch` for parallel code modifications).
- Built-in patterns for multi-file code reviews, multi-bug fan-out investigations, and full-site UI audits.

### 4. Hydrogen SubAgent Team MCP Server (`mcp/hydrogen_team.py`)
- Built on `FastMCP` and `OpenAI` client pointing to OpenRouter (`https://openrouter.ai/api/v1`).
- Uses 100% free models by default with automatic fallback to `openrouter/free`:
  - `delegate_deep_coding` -> `CODING_MODEL` (default: `nvidia/nemotron-3-ultra-550b-a55b:free`) with built-in AST syntax validation.
  - `delegate_architecture_and_review` -> `REVIEW_MODEL` (default: `nvidia/nemotron-3.5-super-vl:free`) for architecture audits.
  - `delegate_fast_draft_or_scan` -> `FAST_MODEL` (default: `baidu/ernie-5.5-flash-preview:free`) for rapid summaries and large-context scans.

### 5. Real-Dev Website Workflow
Four curated frontend anti-slop skills load on-demand without context bloat:
- **`impeccable`**: Init & Critique — design foundations, typography scales, contrast, motion, and UX copy hierarchy.
- **`design-taste-frontend`**: Art Direction & Browser Checks — visual tone and rhythm inspired by sites like figma.com.
- **`anti-ui-slop`**: Real Screens & Component Contracts — grounding layouts in real web patterns and state contracts.
- **`anti-slop`**: Final Gate (PASS/FAIL) — pre-flight verification across code comments, copywriting, mobile layouts, and accessibility.

---

## Model Overrides & Upgrades

Switch models anytime without altering the codebase by setting environment variables in `~/.zshrc`:

```bash
# Optional: upgrade to DeepSeek V4.1 Flash when you have credits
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
Export your `OPENROUTER_API_KEY` in `~/.zshrc`:

```bash
echo 'export OPENROUTER_API_KEY="your-openrouter-api-key-here"' >> ~/.zshrc
source ~/.zshrc
```

> **Security Note:** Never commit API keys or `.env` files to this repository. The `.gitignore` file enforces exclusion of sensitive credentials.

### 2. Run the Installer
Execute the installation script to deploy rules, skills, templates, and configure MCP servers:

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
git commit -m "feat: smart architect upgrade"
git push -u origin main
```
