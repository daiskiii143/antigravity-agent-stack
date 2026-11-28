---
trigger: always_on
---

# Anti-Hallucination and Security Rules

These rules are strictly enforced across all operations in this workspace:

1. **Security & Secrets**:
   - NEVER hardcode API keys, tokens, or credentials in any file, script, or commit.
   - Always load sensitive credentials dynamically via environment variables (e.g. `os.getenv("OPENROUTER_API_KEY")`).
   - Maintain `.gitignore` to prevent tracking `.env`, cache directories, or system artifacts.

2. **No Hallucinated Tool/Execution Outputs**:
   - Never assume or guess command execution outputs, test passes, or API responses.
   - Every file modification must be verified against actual syntax parsers (`ast.parse`, `node --check`).
   - Run tests and inspection commands before declaring tasks complete.

3. **Scope Discipline**:
   - Do not make unrequested changes to unrelated files or configurations.
   - Maintain minimal diffs and clean architecture.
   - Avoid fabricating non-existent file paths or undocumented third-party libraries.
