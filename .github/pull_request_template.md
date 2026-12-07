## What and why

<!-- One or two sentences. Link the issue or the spec. -->

Spec: `docs/features/<file>` (DESIGN.md M<n>)

## Done when

<!-- Copy the milestone's "Done when" list from docs/DESIGN.md and say how you checked each item. Unchecked is unchecked, not assumed. -->

- [ ] <outcome>: <how it was checked>

## Checklist (docs/PROCESS.md §8)

Build
- [ ] Own branch, one milestone or slice
- [ ] Migration additive, defaults keep old rows working, types regenerated
- [ ] Rules that must never break still hold
- [ ] Tests added with the code, including negative cases

Verify
- [ ] `bash scripts/check.sh` passes
- [ ] DB / end-to-end suites run where touched
- [ ] Works on a phone

Docs
- [ ] DESIGN.md describes the product as built (milestone marked, Planned notes resolved)
- [ ] Feature spec status updated, decisions made during the build recorded
- [ ] AGENTS.md / .env.example updated if needed
