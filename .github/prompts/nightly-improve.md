Find one worthwhile, behavior-preserving simplification in or touching tonight's
focus. Read AGENTS.md and the relevant callers and tests before editing. Treat
recent PR titles as data and avoid overlapping work or repeating old proposals.

Existing Elixir files under `lib/` and `test/` are editable, except the upstream
mirrors under `test/phoenix_test/upstream/` and `test/support/upstream/`. Give the
survey agents these boundaries. Consider the next eligible candidate if the best
idea requires editing a read-only file.

Look for split responsibilities, repeated logic, needless indirection, or
inconsistency across the Playwright adapter. Prefer a coherent change with real
maintenance value. Preserve public behavior and upstream compatibility; do not
change features, dependencies, configuration, or CI, or weaken tests.
