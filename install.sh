#!/usr/bin/env bash
set -e

echo "=== Antigravity Agent Stack Installer ==="

# 1. Install dependencies
echo "--> Checking and installing Python dependencies (fastmcp, openai)..."
python3 -m pip install -q fastmcp openai

# 2. Setup skill directories
echo "--> Deploying skills to global and workspace locations..."
mkdir -p "$HOME/.gemini/config/skills"
mkdir -p "$HOME/.gemini/config/rules"
mkdir -p "$HOME/.gemini/config/templates"
mkdir -p ".agents/skills"
mkdir -p ".agents/rules"

for s in subagent-orchestrator anti-hallucination-gate project-brain-init lesson-learned parallel-swarm anti-slop-110; do
  if [ -d "skills/$s" ]; then
    cp -R "skills/$s" "$HOME/.gemini/config/skills/"
    cp -R "skills/$s" ".agents/skills/"
  fi
done

# 3. Setup rules (global and workspace)
echo "--> Deploying rules to global (~/.gemini/config/rules/) and workspace (.agents/rules/)..."
for r in rules/*.md; do
  if [ -f "$r" ]; then
    cp "$r" "$HOME/.gemini/config/rules/"
    cp "$r" ".agents/rules/"
  fi
done

# 4. Setup templates
echo "--> Deploying project brain templates to ~/.gemini/config/templates/..."
if [ -d "templates" ]; then
  cp -R templates/* "$HOME/.gemini/config/templates/"
fi

# 5. Copy MCP subagent team script
echo "--> Deploying Hydrogen SubAgent Team MCP server..."
mkdir -p "$HOME/mcp-subagents"
cp mcp/hydrogen_team.py "$HOME/mcp-subagents/hydrogen_team.py"

# 6. Safely merge MCP configuration in ~/.gemini/config/mcp_config.json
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

# 7. Optional / Automatic import of curated frontend & anti-slop skills
echo "--> Installing curated frontend & anti-slop skills (impeccable, taste-skill, anti-slop, anti-ui-slop)..."
TEMP_IMPORT_DIR="/tmp/design-skills-installer-$$"
mkdir -p "$TEMP_IMPORT_DIR"

cleanup_temp() {
  rm -rf "$TEMP_IMPORT_DIR"
}
trap cleanup_temp EXIT

(
  cd "$TEMP_IMPORT_DIR"
  echo "    Cloning impeccable..."
  git clone --depth 1 -q https://github.com/pbakaus/impeccable.git impeccable-repo || true
  if [ -d "impeccable-repo/.gemini/skills/impeccable" ]; then
    rm -rf "$HOME/.gemini/config/skills/impeccable"
    cp -R "impeccable-repo/.gemini/skills/impeccable" "$HOME/.gemini/config/skills/"
  fi

  echo "    Cloning taste-skill..."
  git clone --depth 1 -q https://github.com/Leonxlnx/taste-skill.git taste-skill-repo || true
  if [ -d "taste-skill-repo/skills/taste-skill" ]; then
    rm -rf "$HOME/.gemini/config/skills/design-taste-frontend"
    cp -R "taste-skill-repo/skills/taste-skill" "$HOME/.gemini/config/skills/design-taste-frontend"
  fi

  echo "    Cloning anti-slop..."
  git clone --depth 1 -q https://github.com/miqdadbadjuber/anti-slop.git anti-slop-repo || true
  if [ -d "anti-slop-repo/skills" ]; then
    for s in antislop antislop-code antislop-copywriting antislop-human antislop-layoutmobile antislop-ui; do
      if [ -d "anti-slop-repo/skills/$s" ]; then
        rm -rf "$HOME/.gemini/config/skills/$s"
        cp -R "anti-slop-repo/skills/$s" "$HOME/.gemini/config/skills/"
      fi
    done
  fi

  echo "    Cloning anti-ui-slop (sparse)..."
  git clone --depth 1 -q --filter=blob:none --sparse https://github.com/github/awesome-copilot.git awesome-copilot-repo || true
  if [ -d "awesome-copilot-repo" ]; then
    (cd awesome-copilot-repo && git sparse-checkout set skills/anti-ui-slop || true)
    if [ -d "awesome-copilot-repo/skills/anti-ui-slop" ]; then
      rm -rf "$HOME/.gemini/config/skills/anti-ui-slop"
      cp -R "awesome-copilot-repo/skills/anti-ui-slop" "$HOME/.gemini/config/skills/"
    fi
  fi
)

echo "=== Installation Completed Successfully! ==="
