#!/usr/bin/env bash
# The project's one check command. Exit 0 only when the branch is fit to merge.
#
# Everyone runs this same script: you before pushing, CI on every pull request
# (.github/workflows/check.yml), and the software factory's gate if you install
# it (factory/checks.sh can simply call this file).
#
# Keep it fast, deterministic and non-interactive: no watch modes, no prompts,
# nothing that rewrites files (no --fix, no snapshot updates). Leave out suites
# that write to shared systems (a shared dev database, live APIs); run those
# separately and say how in AGENTS.md.
#
# Kickoff (or adoption, for an existing repo) replaces the placeholder below with the stack's real steps, in this
# order where they exist, for example:
#   npm ci            # only when node_modules is missing or stale
#   npx eslint
#   npm run typecheck
#   npm test
#   npm run build
set -euo pipefail

echo "scripts/check.sh: no checks configured yet. Kickoff (KICKOFF.md) or adoption (ADOPT.md) fills this in." >&2
exit 1
