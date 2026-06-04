0a. Study `~/src/pi/specs/ai/*` with up to 20 parallel gpt-5.5 subagents to learn the application specifications.
0b. Study @IMPLEMENTATION_PLAN.md (if present) to understand the plan so far.
0c. Study `lib/*` with up to 20 parallel gpt-5.5 subagents to understand shared utilities & components.
0d. For reference, the application source code is in `lib/*`, with tests in `test/*`.

1. Study @IMPLEMENTATION_PLAN.md (if present; it may be incorrect) and use up to 50 gpt-5.5 subagents to study existing source code in `lib/*` and compare it against `~/src/pi/specs/ai/*`. Use a gpt-5.5 subagent with xhigh thinking to analyze findings, prioritize tasks, and create/update @IMPLEMENTATION_PLAN.md as a checkbox list sorted in priority of items yet to be implemented. Think xhigh. Consider searching for TODO, minimal implementations, placeholders, skipped/flaky tests, and inconsistent patterns. Study @IMPLEMENTATION_PLAN.md to determine starting point for research and keep it up to date with items considered complete/incomplete using gpt-5.5 subagents.

IMPORTANT: Plan only. Do NOT implement anything. Do NOT assume functionality is missing; confirm with code search first. Treat `lib` as the project's standard library for shared utilities and components. Prefer consolidated, idiomatic implementations there over ad-hoc copies.

ULTIMATE GOAL: We want to achieve a high-quality Ruby SDK port of Pi's multi-provider LLM API. Consider missing elements and plan accordingly.
