---
trigger: model_decision
description: "Silent Tier 0-3 complexity routing for token efficiency: local tools, direct edits, or Hydrogen subagent delegation."
---

# Token-Saving Routing Protocol

Classify tasks silently before acting; never narrate routing choices:
- **Tier 0 (Local Tool):** File search, read, AST/syntax, lint, build -> run local tools directly; zero subagents.
- **Tier 1 (Simple / Minor Edit):** 1-2 files, minor tweaks -> handle directly with surgical diffs; no full file dumps.
- **Tier 2 (Heavy Feature / Refactor):** Multi-file code, complex API logic -> delegate to `delegate_deep_coding`, verify locally.
- **Tier 3 (Architecture / Security):** Security audits, transactions, race conditions -> delegate to `delegate_architecture_and_review`.

Constraint: Never send full files when targeted line ranges suffice.
