# Adopt: bring this process into an existing repo

These instructions are for the coding agent adopting NewProductTemplate into a repo that **already has code**, working with the product's owner. Use `KICKOFF.md` instead for a new, empty product.

The owner starts it from the existing repo's root, in Claude Code, by asking:

> Adopt NewProductTemplate into this repo, following ADOPT.md from https://github.com/kunalrupani/NewProductTemplate.

If you only have the link, read this file first with `gh api repos/kunalrupani/NewProductTemplate/contents/ADOPT.md -H 'Accept: application/vnd.github.raw'`.

It ends with one pull request that adds the process to the repo: a `docs/DESIGN.md` describing the product **as it is today**, an `AGENTS.md`, one check command, CI, and the templates. The app's code doesn't change, apart from a few tests if the core flow has none.

## The one rule

The code shows **what** the product does, not **why**, and not whether it was meant to. Never write existing behaviour into DESIGN.md as intended without the owner's yes. Every finding is one of 3 kinds:

- **Confirmed:** the code is clear and the behaviour is plainly intended (a login page, a Stripe checkout). Record it.
- **Needs the owner's call:** it could be a decision or an accident. For example, an order can go from `paid` back to `pending`; a page is reachable without signing in; two prices exist for the same thing. Ask.
- **Unknown:** the code doesn't say (why a limit is 50, whether a dead feature is coming back). Record it under "Risks and open decisions". Never guess.

Never decide prices, names, claims or anything a customer reads. Never "fix" code during adoption: a bug you find becomes a finding, and later a feature or an issue.

## 0. Preflight

Stop and tell the owner if any of these fail.

- This is **not** NewProductTemplate itself (`git remote get-url origin`), and it already has application code.
- `gh auth status` shows a user who can push to `origin`. The working tree is clean.
- The repo doesn't already have a `docs/DESIGN.md` or `docs/PROCESS.md`. If it does, ask the owner whether to merge into them or stop.

Then create a branch: `git switch -c adopt-template`.

## 1. Copy the template in, without overwriting anything

1. Get the template into a temporary folder **outside** the repo: `gh repo clone kunalrupani/NewProductTemplate "$(mktemp -d)/npt" -- --depth 1`.
2. Copy these into the repo: `AGENTS.md`, `CLAUDE.md`, `docs/PROCESS.md`, `docs/DESIGN.md`, `docs/FACTORY.md`, `docs/process-map.svg`, `docs/features/`, `scripts/check.sh`, `.github/pull_request_template.md`, `.github/ISSUE_TEMPLATE/`, `.github/workflows/check.yml`.
3. **Don't copy** `README.md`, `KICKOFF.md`, `ADOPT.md`, `.env.example` or `.gitignore`. They're handled below.
4. Where a file already exists, merge; never replace:
   - **`CLAUDE.md`** exists: move its content into the matching sections of `AGENTS.md` (nothing is lost), then make `CLAUDE.md` the single line `@AGENTS.md`. If the repo already has an `AGENTS.md`, keep it and add the template's sections that are missing.
   - **`.gitignore`**: append the template's lines that are missing (`.env*`, `!.env.example`).
   - **`.env.example`**: keep it; step 3 completes it.
   - **CI**: if the repo already has a workflow that runs lint, tests and build, don't add a second one. Make that workflow run `bash scripts/check.sh` instead, and skip copying `check.yml`. Otherwise, copy `check.yml` and set up the toolchain in it.
   - **PR or issue templates** exist: keep the repo's, and add the template's checklist to them.
5. Delete the temporary folder. Show the owner `git status` and say which files were added and which were merged.

## 2. Read the codebase before asking anything

Read, don't run anything that writes. Note each finding with its file and line. Cover at least:

- **Stack:** package files, framework, hosting config, database, auth, payments, email, error tracking, test runners.
- **What users do:** routes, pages, API endpoints, server actions, CLI commands. Walk the main flow from first visit to the user getting what they came for.
- **Data:** schema, migrations, models, access rules (row-level security, middleware, permission checks).
- **The core object and its lifecycle:** its statuses, and every place that changes them. Note whether one function owns the changes or many places do.
- **Outside services:** every SDK and API, and which files import them.
- **Background work:** cron jobs, queues, webhooks, emails.
- **Environment:** every env var the code reads (search for them), and which are secret.
- **Tests and checks:** what exists, how it's run, what CI does, and what isn't covered.
- **Deploy:** how production is deployed, and whether merging deploys.
- **Existing notes:** README, docs, comments, old specs or tickets the owner points to.

Never open real secret files (`.env`, `.env.local`, production env files). Read `.env.example` and the code instead.

## 3. Draft DESIGN.md, then review it with the owner

1. Ask the owner the questions in `docs/PROCESS.md` §0.1: who the owner is, and the product in their words. Write the one-paragraph MVP description and get their yes.
2. Fill in `docs/DESIGN.md` from your findings, keeping the template's section order. It describes the product **today**. Sections the product doesn't have (no payments, say) are deleted, not invented. Add `.env.example` entries for every env var found, with no values.
3. Show the owner the findings that need their call, **one at a time**, each with the file and what you saw. For each, record their answer: intended (goes into DESIGN.md), a bug (goes under "Risks and open decisions" as a fix to plan), or undecided (the same, as an open decision).
4. Put every Unknown under "Risks and open decisions".
5. **Milestones:** replace the template's M1 with:

   ```markdown
   **M0: Existing product (adopted <YYYY-MM-DD>, built)**
   Everything that existed when the process was adopted, as described in this doc.
   *Done when:* `bash scripts/check.sh` passes locally and in CI; <the main flow, checked by hand or by a test>.
   ```

   Then ask the owner what they'll build next, and add it as M1 with a *Done when* list. If they don't know yet, leave M1 out.
6. Set the status block to: `**Status (<date>):** adopted into the spec-first process; M0 built. Build order: §<n>.`
7. Ask the owner to read the whole doc. Don't go on until they say it's right.

## 4. AGENTS.md: the rules the code already follows

1. Fill in `AGENTS.md` from DESIGN.md: the product paragraph, the `§<n>` references, the stack line and the commands, taken from the repo's real scripts.
2. **Rules that must never break:** propose them from patterns the code already keeps (one function owns status changes; a vendor SDK is imported in one file only; money is stored in cents). Show the owner each rule with the files that follow it. Add only the ones they approve. Where the code breaks a rule in a few places, say so: the owner decides between a rule plus a fix to plan, or no rule.
3. Fill in "Fresh checkout, dev server, checks" with the commands that work today.
4. Ask the owner the environment and deploy questions in `KICKOFF.md` §5 (separate dev and prod, a shared dev database, how production deploys). Record the answers.
5. Delete the "TEMPLATE, NOT FILLED IN YET" note.

## 5. The check command and tests

1. Fill in `scripts/check.sh` with the repo's existing steps: install if needed, then lint, typecheck, tests and build, using the commands already in its package scripts or Makefile. Keep it non-interactive and non-destructive, and leave out suites that touch shared systems (list those in `AGENTS.md`).
2. Run `bash scripts/check.sh`. If it fails on the main branch's code, **don't fix the app**. Tell the owner what fails. With their yes, leave that step out of `check.sh` for now and record it under "Risks and open decisions" as a first fix.
3. If the main flow has no automated test, propose 1 to 3 tests that lock in today's behaviour (not what it should be), and add them with the owner's yes. Without them, the checks can't protect the product, and the software factory shouldn't be installed.

## 6. Finish

1. Add a short section to the repo's README, keeping everything else: where the spec is (`docs/DESIGN.md`), how features get built (`docs/PROCESS.md`), the rules (`AGENTS.md`), the check command, and: *"Process from [NewProductTemplate](https://github.com/kunalrupani/NewProductTemplate). See docs/FACTORY.md for using it with SoftwareFactory."*
2. Run `bash scripts/check.sh`. It must pass.
3. Walk the checklist in `docs/PROCESS.md` §0.8 with the owner and say which items are done and which are left.
4. Commit on `adopt-template` and open a pull request: `Adopt the spec-first process: design doc, AGENTS.md and check command`. In the PR body, list the files added, the files merged, the open decisions recorded, and anything left out of `check.sh`.
5. Tell the owner what comes next:
   - Review and merge the PR. Nothing in the app changed, so nothing needs deploying.
   - Work through the fixes under "Risks and open decisions" and the next milestone with `docs/PROCESS.md` §3: *"Build M1 from docs/DESIGN.md, following docs/PROCESS.md §3."*
   - The software factory can go in once the check command really protects the main flow: `docs/FACTORY.md`.
