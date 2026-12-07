# Kickoff: turn this template into a product

These instructions are for the coding agent running kickoff, working with the product's owner. The owner starts it by asking: *"Follow KICKOFF.md."* It carries out `docs/PROCESS.md` §0 and ends with a repo that's ready for milestone M1.

Work in the root of the new repo. Do the steps in order. Ask the owner whenever a step needs a decision, one question at a time. Never decide prices, names, claims or anything a customer will read: ask, or mark it `STUB`.

## 0. Preflight

Stop and tell the owner if any of these fail.

- The repo has no application code yet. If it already has code, stop: this is the wrong file. Use `ADOPT.md` from NewProductTemplate instead.

- This repo was created from NewProductTemplate (`AGENTS.md` starts with the "TEMPLATE, NOT FILLED IN YET" note), and it isn't NewProductTemplate itself (`git remote get-url origin`).
- It's a git repository with a GitHub remote called `origin`, and `gh auth status` shows a user who can push.
- The working tree is clean.

## 1. The owner and the product (PROCESS.md §0.1)

1. Ask who the **owner** is: the one person who decides prices, scope, claims and anything a customer reads.
2. Ask the owner to describe the product in their own words, plus anything they have: notes, sketches, competitors, constraints, budget, stack preferences.
3. Write one paragraph: who uses it, what they do, what they get, how money moves. Read it back and get the owner's yes.

## 2. The design doc (PROCESS.md §0.2)

1. Interview the owner using the prompt "Brainstorm and write DESIGN.md" in `docs/PROCESS.md` §0.2. Follow its rules: one question at a time, the smallest MVP that takes real money or real usage, manual first where possible, no invented facts.
2. Fill in `docs/DESIGN.md`, keeping its section order. Number the sections, replace every `<placeholder>`, and fix the `§<n>` references. Put open questions under "Risks and open decisions", not into choices you made for the owner.
3. Milestones: M1 is always Foundations. Every milestone has a one-line scope and a *Done when* list of checkable outcomes, including what must not happen.
4. Ask the owner to read the whole doc. Make their changes. Don't go on until they say it's right.

## 3. The instructions file (PROCESS.md §0.3)

1. Fill in `AGENTS.md` from `docs/DESIGN.md`: the product paragraph, the `§<n>` references, the stack line, the rules that must never break (taken from DESIGN.md's conventions, with real paths and function names), and the commands. Where a command isn't settled yet, write `TODO:` and the question.
2. Delete the "TEMPLATE, NOT FILLED IN YET" note.
3. Leave `CLAUDE.md` as the single line `@AGENTS.md`.
4. If the product has rules about copy, design tokens, accessibility or performance, add them as tables and rules in the optional sections, and plan a linter or CI check for each.

## 4. The stack, the check command and CI (PROCESS.md §0.4 to §0.6)

1. Scaffold the stack named in DESIGN.md §2 with its official generator, using the versions current today. Read each tool's docs for the installed version; don't rely on memory. Ask before anything that costs money or creates accounts.
2. Add the stack's build output and dependency folders to `.gitignore`.
3. Fill in `scripts/check.sh` with the real steps: install if needed, then lint, typecheck, unit tests, build, and budgets if the product has any. Keep it non-interactive and non-destructive. It must exit 0 on the fresh scaffold.
4. Set up the toolchain in `.github/workflows/check.yml` (uncomment and adjust the setup step).
5. Test runners: a unit test runner wired into the check, and one passing test. Add a database test suite and an end-to-end test that loads the home page if DESIGN.md has a database and a UI. Slow or shared-system suites stay out of `scripts/check.sh`; list their commands in `AGENTS.md`.
6. `.env.example`: every variable in DESIGN.md's environment section, with no values.
7. Fill in `AGENTS.md` "Fresh checkout, dev server, checks" with the real commands, and the Commands section.

## 5. Environments and deploy (PROCESS.md §0.5, §0.7)

Ask the owner, and record the answers in `AGENTS.md` and DESIGN.md:

- Are dev and prod separate (database, payment keys, email)? They must be. Where do production secrets live?
- Is the dev database shared with anyone? If so, write in `AGENTS.md` that destructive resets are forbidden, naming the command.
- How does production deploy, and does merging deploy? Write the deploy command in `AGENTS.md`.

Don't create production accounts, keys or deployments during kickoff unless the owner asks.

## 6. Finish

1. Replace `README.md` with a short README for the product: what it is (the one paragraph), how to run it locally, how to run the checks, and links to `docs/DESIGN.md`, `docs/PROCESS.md` and `AGENTS.md`. End with: *"Made from [NewProductTemplate](https://github.com/kunalrupani/NewProductTemplate). See docs/FACTORY.md for using it with SoftwareFactory."*
2. Delete `KICKOFF.md`. This also turns the CI check on.
3. Run `bash scripts/check.sh`. It must pass.
4. Walk the kickoff checklist in `docs/PROCESS.md` §0.8 with the owner, item by item, and say which are done and which are left (for example, protecting `main`).
5. Commit on a branch named `kickoff` and open a pull request, unless the owner asks to commit straight to `main`. Commit message: `Kickoff: <Product> design doc, instructions and check command`.
6. Tell the owner what comes next:
   - Build M1 by hand: *"Build M1 from docs/DESIGN.md, following docs/PROCESS.md §3."*
   - Install the SoftwareFactory once the MVP is running: `docs/FACTORY.md`.
