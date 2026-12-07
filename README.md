# NewProductTemplate

A starting point for building a product with an AI coding agent doing most of the implementation. It gives every new product the same spec-first process: **decide in writing, build in small milestones, prove each one against a checklist, and keep the docs describing the product as it is today.**

It pairs with [SoftwareFactory](https://github.com/kunalrupani/SoftwareFactory), an optional tool that turns labeled GitHub issues into reviewed pull requests once the product is running.

![A project starts once, from KICKOFF.md (new product) or ADOPT.md (existing repo), which write the first docs/DESIGN.md. Then two tracks, by hand and the software factory, both read and update it and end on main, then a manual deploy](docs/process-map.svg)

## Start a new product

1. **Create the repo.** Click **Use this template** on GitHub, or run:

   ```
   gh repo create <owner>/<name> --private --template kunalrupani/NewProductTemplate --clone
   ```

2. **Run kickoff.** Open the new repo in [Claude Code](https://claude.com/claude-code) and ask:

   > Follow KICKOFF.md.

   The agent interviews you about the product one question at a time and writes `docs/DESIGN.md`. It then fills in `AGENTS.md`, scaffolds the stack, sets up the check command and CI, and replaces this README with one for your product. You make every product decision; the agent never invents prices, names or claims.

3. **Build the MVP, one milestone at a time.** Ask: *"Build M1 from docs/DESIGN.md, following docs/PROCESS.md §3."* Then M2, and so on, one branch and PR each.

4. **Optional: add the software factory** once the MVP is running, for the stream of small changes that follows. See [docs/FACTORY.md](docs/FACTORY.md).

## Start from an existing repo

Already have code? Don't use **Use this template**: that makes a new, empty repo. Bring the process into the repo you have instead.

1. **Open the existing repo** in Claude Code, with a clean working tree and enough env setup to run it locally (a dev database, never production).
2. **Run adoption.** Ask:

   > Adopt NewProductTemplate into this repo, following ADOPT.md from https://github.com/kunalrupani/NewProductTemplate.

   The agent copies the template's files in on a branch (`adopt-template`) without overwriting anything. It merges an existing `CLAUDE.md`, `.gitignore` and CI instead. It then **reads the codebase first** and drafts `docs/DESIGN.md` describing the product as it is today.
3. **Answer "intended or accident?"** The agent sorts what it found into 3 kinds: *confirmed*, *needs your call* and *unknown*. It asks you about the second kind one at a time, and records the third under "Risks and open decisions". Nothing existing is written down as intended without your yes, and no app code is "fixed" along the way.
4. **Approve the rules.** The agent proposes the rules that must never break from patterns the code already follows, and wraps the repo's existing lint, test and build commands in `scripts/check.sh`.
5. **Merge the PR.** Past work is recorded as milestone **M0, built**. Your next piece of work is M1, built the normal way (`docs/PROCESS.md` §3).

Allow 30 to 60 minutes for your questions. Old notes, specs or tickets help with the "why" questions, but you don't need a written PRD.

| | New product | Existing repo |
| --- | --- | --- |
| Instructions | [`KICKOFF.md`](KICKOFF.md) | [`ADOPT.md`](ADOPT.md) |
| How the template gets in | **Use this template** | The agent copies files in on a branch, merging what exists |
| Where DESIGN.md comes from | Interviewing you about what to build | Reading the code, then asking you what's intended |
| Stack, check command, CI | Scaffolded | Wrapped around what's already there |
| First milestone | M1 Foundations | M0 "existing product", already built; the next work is M1 |

## What's in it

| File | What it's for |
| --- | --- |
| [`KICKOFF.md`](KICKOFF.md) | Instructions for the agent that turns the template into your product. Deleted when kickoff is done. |
| [`ADOPT.md`](ADOPT.md) | Instructions for the agent that brings the process into a repo that already has code. Never copied into the repo. |
| [`AGENTS.md`](AGENTS.md) | The contract for anyone changing the repo: the spec pointer, rules that must never break, commands, fresh-checkout setup. Placeholders until kickoff. |
| [`CLAUDE.md`](CLAUDE.md) | One line, `@AGENTS.md`, so Claude Code and every other agent read the same rules. |
| [`docs/PROCESS.md`](docs/PROCESS.md) | The process: kickoff (§0), the documents (§1), the design doc's shape (§2), the 6 steps for every feature (§3), database changes, rules, templates, the PR checklist, and the factory (§9). |
| [`docs/DESIGN.md`](docs/DESIGN.md) | The product and technical design, as a skeleton. Kickoff fills it in, and every feature keeps it true. |
| [`docs/features/`](docs/features/) | One spec per feature, written before it's built, from `TEMPLATE-design.md` (and `TEMPLATE-plan.md` for big ones). |
| [`docs/FACTORY.md`](docs/FACTORY.md) | How this template and SoftwareFactory work together: when to install it, the lines to add to its agents, and which work goes on which track. |
| [`scripts/check.sh`](scripts/check.sh) | The one check command, run by you, by CI and by the factory's gate. Kickoff fills it in. |
| [`.github/`](.github/) | CI that runs the check (skipped until kickoff is done), a PR template with the checklist, and issue templates for factory tasks and features built by hand. |
| `.env.example`, `.gitignore` | Every env var the app reads, with no values, and a starting ignore list that keeps real env files out of git. |

## How DESIGN.md stays true

`docs/DESIGN.md` describes the product as it is **today**. Every agent reads it before a task, and it changes in the same pull request as the code:

1. **Before code**, you record your decisions and write a feature spec in `docs/features/`. A milestone (M#) with a *Done when* list goes into DESIGN.md, plus "Planned" notes where things will change.
2. **The feature is built** on its own branch and checked against its *Done when* list.
3. **Before it merges**, DESIGN.md is rewritten to describe what was built. The milestone is marked built with the date, and Planned notes become plain descriptions.
4. **Through the factory**, small changes skip steps 1 and 2. The builder updates only the DESIGN.md lines a change makes untrue, and any such edit is escalated to you to approve.

If DESIGN.md and the code ever disagree, nobody "fixes" either without asking the owner: only the owner knows which one is wrong.

## NewProductTemplate and SoftwareFactory

| | NewProductTemplate | SoftwareFactory |
| --- | --- | --- |
| Is | A way of working, copied once | A tool, installed and upgraded from tagged releases |
| Used | Day 0 of every product, or the day an existing repo adopts it | After the MVP is running, optional |
| Owns | `AGENTS.md`, `docs/`, `scripts/check.sh`, `.github/` | `factory/`, `.claude/agents/`, `.claude/skills/factory/` |

The template gives the factory what it needs: one check command, an `AGENTS.md` its agents read, and a design doc to judge issues against. The factory gives the process a second track for small work. Full details: [docs/FACTORY.md](docs/FACTORY.md).

## Working on this template

To improve the template itself, edit it here. Keep everything generic: no product names, domains, keys or customer data, because projects copy it as-is. Projects made from it don't receive later changes automatically. They copy improvements in by hand.
