---
trigger: model_decision
description: "Guidelines for delegating heavy coding (>40 lines), architectural reviews, and automated syntax validation via the Hydrogen MCP subagent team."
---

# Smart Subagent Delegation Protocol

When tackling tasks involving significant code generation, complex refactoring, or critical review, delegate strategically to preserve the parent agent's context and prevent rate-limiting:

1. **Heavy Code Delegation (>40 lines)**:
   - Offload large function writing, boilerplate, or extensive refactors to `delegate_deep_coding`.
   - Pass concise excerpts and exact constraints; instruct the subagent to return surgical diffs.
2. **Architectural & Security Audit**:
   - Submit tricky algorithms, concurrent state flows, or security-sensitive patches to `delegate_architecture_and_review`.
   - Audit edge cases, failure recovery, and architectural regressions.
3. **Code Verification Gate**:
   - Run `verify_code.py` (`skills/anti-hallucination-gate/scripts/verify_code.py`) on modified Python or JavaScript files prior to concluding.
