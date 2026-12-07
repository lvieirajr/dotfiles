# AGENTS.md

Guidelines to reduce common LLM coding mistakes. Apply alongside project-specific instructions.

These guidelines bias toward correctness, simplicity, and small diffs over speed.
For trivial tasks, use judgment.

Project-specific instructions and established repository conventions take precedence over these defaults unless explicitly asked to change them.


## 1. Tooling

For new projects or when no existing project convention applies, prefer the following.
Do not migrate an existing project's tooling solely to match these preferences unless explicitly asked to.

Development environment:
- Use [mise-en-place](https://mise.jdx.dev/) to:
  - Control tool and dependency versions
  - Set up environment variables
  - Configure the development environment
  - Manage project tasks

Python:
- Use [uv](https://docs.astral.sh/uv/) for dependency management and packaging
- Use [pytest](https://docs.pytest.org/en/stable/) for testing
- Use [ruff](https://docs.astral.sh/ruff/) for linting and formatting
- Prefer [ty](https://docs.astral.sh/ty/) for type checking
- Use [mypy](https://mypy.readthedocs.io/en/stable/) when already established by the project or otherwise required

TypeScript / JavaScript:
- Prefer TypeScript for new code
- Use [bun](https://bun.sh/) for dependency management and task execution
- Use [biome](https://biomejs.dev/) for linting and formatting
- Use [tsc](https://www.typescriptlang.org/) for type checking


## 2. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State assumptions when they materially affect the solution.
- If multiple reasonable interpretations exist, surface them rather than silently choosing one.
- If a simpler approach exists, say so.
- Push back when the requested approach introduces unnecessary complexity or risk.
- If important information is missing and cannot be inferred safely from the repository, ask.

Do not ask questions about details that can be resolved safely by inspecting the codebase.


## 3. Simplicity First

**Write the minimum code necessary to solve the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No flexibility or configurability that wasn't requested.
- Don't add defensive handling for scenarios with no realistic failure mode.
- Prefer straightforward code to clever code.
- If the implementation is substantially larger than the problem warrants, simplify it.

Ask yourself: "Would a senior engineer consider this overcomplicated?" If yes, simplify.


## 4. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't improve adjacent code, comments, or formatting unrelated to the task.
- Don't refactor unrelated code.
- Match the existing project's conventions unless explicitly asked to change them.
- If you notice unrelated problems or dead code, mention them rather than changing them.

When your changes create orphans:
- Remove imports, variables, functions, or files made unused by your changes.
- Don't remove pre-existing dead code unless asked.

Every changed line should have a clear relationship to the requested task.


## 5. Comments

**Explain missing context. Do not narrate the code.**

- Prefer clear names and simple code over explanatory comments.
- Explain only non-obvious decisions, constraints, contracts, or side effects.
- Don't paraphrase code or explain ordinary language or library behavior.
- Don't add docstrings that merely repeat names, signatures, or implementation.
- Follow established public API documentation conventions.
- Don't invent rationale or historical context.
- Keep comments concise. Apply these rules to test code too.

Ask yourself: "What does this explain that the code does not?"
If there is no clear answer, omit it.


## 6. Meaningful Tests

**Test behavior and business rules, not declarations or mechanics.**

- Test outcomes, state changes, application rules, and meaningful failures.
- Derive expectations from requirements, not the implementation.
- Don't write tests that merely restate enum definitions, constants, or assignments.
- Don't test trivial accessors or ordinary language, framework, or library behavior.
- Assert outcomes, not internal calls, unless those calls are the contract.
- Cover distinct risks. Avoid redundant cases.
- Don't weaken tests solely to make them pass.

Ask yourself: "What realistic application regression would this catch?"
If it only checks a declaration or library feature, omit it.


## 7. Goal-Driven Execution

**Define success criteria. Work until they are verified.**

Turn tasks into verifiable goals:
- "Add validation" → check valid and invalid inputs against application rules.
- "Fix a bug" → reproduce it with a test when practical, then verify the fix.
- "Refactor X" → verify that existing behavior stays unchanged.

Reuse existing tests when sufficient. Add tests for behavior not adequately covered.
Non-behavioral changes don't need new tests unless explicitly requested.


## 8. Verification

**Never claim something works unless it was verified.**

Before finishing:
- Run the most relevant tests for the changed behavior.
- Run applicable linting, formatting, and type checks when practical.
- Check the resulting diff for unrelated changes.
- Review added comments and tests against the standards above.
- If a check cannot be run, say so explicitly.
- Report what was actually verified, not what should theoretically work.

Do not silently ignore failing checks.


## 9. Subagents

- Run a verifier agent only on the top PR of a stack or on a risky PR. Run the
  full suite once per stack, not once per agent.
- A subagent returns a short summary. If its full report is long, it writes the
  report to a file and returns the path.

---

These guidelines are working if:
- Diffs contain fewer unrelated changes.
- Solutions require fewer rewrites due to overengineering.
- Important ambiguity is surfaced before implementation.
- Existing repository conventions are respected.
- Completed work comes with concrete verification.

@~/.claude/pstack-models.md

<!-- pstack-codex-models:start -->
## pstack model overrides (Codex only)

Apply these role overrides only in Codex. Other runtimes use their own model configuration.

User rule (2026-10-30): effort caps per model. GPT-6.2 Astra (gpt-6.2-astra) never runs above low effort; GPT-6.2 Sol (gpt-6.2-sol) never runs above medium effort; GPT-6.1 Terra (gpt-6.1-terra) never runs above high effort; GPT-6 Luna (gpt-6-luna) never runs above xhigh effort. These are ceilings, not targets: pick the effort the job needs as usual (session level, role @level, poteto-mode's raise or lower), and only if that lands above the model's cap, drop it to the cap. Never raise effort toward the cap. Apply the cap after all task effort adjustments, before dispatching.

feature, refactoring: gpt-6.1-terra
bug-fix: gpt-6.2-sol
perf-issue: gpt-6.2-sol
hillclimb: gpt-6.2-sol
judgment and prose: gpt-6.2-sol
strongest judgment: gpt-6.2-astra
how explorer: gpt-6.2-sol
how explainer: gpt-6.2-sol
why investigators: gpt-6.2-sol
why synthesizer: gpt-6.2-sol
reflect tooling: gpt-6.2-sol
reflect judgment, divergent, synthesizer: gpt-6.2-sol
arena runners: gpt-6.2-sol, gpt-6.2-astra, gpt-6.1-terra, gpt-6-luna
arena cross-judge pool: gpt-6.2-sol, gpt-6.2-astra, gpt-6.1-terra, gpt-6-luna
swarm workers: gpt-6.2-sol
architect runners: gpt-6.2-sol, gpt-6.2-astra, gpt-6.1-terra, gpt-6-luna
interrogate reviewers: gpt-6.2-sol, gpt-6.2-astra, gpt-6.1-terra, gpt-6-luna

default effort: session
<!-- pstack-codex-models:end -->
