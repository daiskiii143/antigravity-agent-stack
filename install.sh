#!/usr/bin/env bash
set -e

echo "=== Antigravity Agent Stack Installer ==="

# 1. Install dependencies
echo "--> Checking and installing Python dependencies (fastmcp, openai)..."
python3 -m pip install -q fastmcp openai

# 2. Setup skill directories
echo "--> Copying skills to global and workspace locations..."
mkdir -p "$HOME/.gemini/config/skills"
mkdir -p ".agents/skills"
mkdir -p ".agents/rules"

cp -R skills/subagent-orchestrator "$HOME/.gemini/config/skills/"
cp -R skills/anti-hallucination-gate "$HOME/.gemini/config/skills/"

cp -R skills/subagent-orchestrator ".agents/skills/"
cp -R skills/anti-hallucination-gate ".agents/skills/"

# 3. Setup rules
echo "--> Copying rules into workspace..."
cp rules/anti-hallucination.md ".agents/rules/"

# 4. Copy MCP subagent team script
echo "--> Deploying Hydrogen SubAgent Team MCP server..."
mkdir -p "$HOME/mcp-subagents"
cp mcp/hydrogen_team.py "$HOME/mcp-subagents/hydrogen_team.py"

# 5. Safely merge MCP configuration in ~/.gemini/config/mcp_config.json
echo "--> Updating MCP configuration in ~/.gemini/config/mcp_config.json..."
python3 - << 'EOF'
import json
import os
import re
from pathlib import Path

config_path = Path.home() / ".gemini" / "config" / "mcp_config.json"
config_path.parent.mkdir(parents=True, exist_ok=True)

data = {}
if config_path.exists():
    try:
        with open(config_path, "r", encoding="utf-8") as f:
            data = json.load(f)
    except Exception as e:
        print(f"Notice: Failed to parse existing mcp_config.json ({e}), initializing new configuration.")
        data = {}

if not isinstance(data, dict):
    data = {}

mcp_servers = data.setdefault("mcpServers", {})

subagent_script = str(Path.home() / "mcp-subagents" / "hydrogen_team.py")

# Resolve API key from environment or ~/.zshrc
api_key = os.getenv("OPENROUTER_API_KEY", "")
if not api_key:
    zshrc_path = Path.home() / ".zshrc"
    if zshrc_path.exists():
        match = re.search(r"^export OPENROUTER_API_KEY=\"([^\"]+)\"", zshrc_path.read_text(encoding="utf-8"), re.M)
        if match:
            api_key = match.group(1).strip()

mcp_servers["hydrogen-subagent-team"] = {
    "command": "python3",
    "args": [subagent_script],
    "env": {
        "OPENROUTER_API_KEY": api_key
    }
}

with open(config_path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)

print(f"Successfully configured 'hydrogen-subagent-team' in {config_path}")
EOF

echo "=== Installation Completed Successfully! ==="
