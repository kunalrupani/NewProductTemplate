# Using this template with the SoftwareFactory

This project was made from, or adopted, [NewProductTemplate](https://github.com/kunalrupani/NewProductTemplate). It can also run [SoftwareFactory](https://github.com/kunalrupani/SoftwareFactory). This file explains how the two fit together and how to use them side by side.

![A project starts once, from KICKOFF.md (new product) or ADOPT.md (existing repo), which write the first docs/DESIGN.md. Then two tracks, by hand and the software factory, both read and update it and end on main, then a manual deploy](process-map.svg)

## Two repos, two jobs

| | NewProductTemplate | SoftwareFactory |
| --- | --- | --- |
| What it is | A way of working: the spec-first process, the design doc, the instructions file, one check command, CI | A tool: Claude Code agents and scripts that turn GitHub issues into pull requests |
| When you use it | Day 0: every new product starts from it | Later, once the product is running: optional |
| How it gets into a project | GitHub's **Use this template** button, once | A coding agent installs it from a tagged release, following its `INSTALL.md` |
| What happens after | The copy is yours. You fill it in and edit it; it never updates by itself | You upgrade by installing a newer tag. Its scripts are replaced, your adaptations are kept |
| Files it owns | `AGENTS.md`, `CLAUDE.md`, `docs/`, `scripts/check.sh`, `.github/` | `factory/`, `.claude/agents/`, `.claude/skills/factory/` |

They're kept separate because they change at different speeds and you can use either without the other. The process works with no factory at all. The factory works in a repo with no `DESIGN.md`. Used together, each makes the other better.

## What each gives the other

The template gives the factory what it needs to build safely:

- **One check command.** `scripts/check.sh` is what you, CI and the factory's gate all run. The factory's `factory/checks.sh` just calls it.
- **An `AGENTS.md` the factory agents read.** Every factory agent reads `AGENTS.md` and the docs it points to. So they all read `docs/DESIGN.md`, the rules that must never break, and the "Fresh checkout, dev server, checks" section (how to install, start the dev server on a port, and validate).
- **A spec to judge against.** Intake can tell whether an issue fits the product, and the approver can tell when a change crosses a line only you should decide.
- **Issue and PR templates.** `.github/ISSUE_TEMPLATE/factory-task.md` shows what a good factory issue looks like.

The factory gives the process a second track. Small, well-scoped work skips the feature spec and the milestone. It goes from issue to reviewed PR without you writing code, while `DESIGN.md` still stays true.

## The order of things for a new product

1. **Create the repo from the template.** On GitHub, open NewProductTemplate and click **Use this template**. Or run `gh repo create <owner>/<name> --private --template kunalrupani/NewProductTemplate --clone`.
2. **Run kickoff.** Open the new repo in Claude Code and ask: *"Follow KICKOFF.md."* The agent interviews you, writes `docs/DESIGN.md` and `AGENTS.md`, sets up the stack, the check command and CI, and deletes `KICKOFF.md`.
3. **Build the MVP by hand.** Milestones M1 onward, following `docs/PROCESS.md` §3, one branch and PR each. Money, auth, the schema and the core lifecycle get built here, with you in the loop.
4. **Install the factory** when all of these are true:
   - `bash scripts/check.sh` passes locally and in CI;
   - M1 is built, so the schema, access rules and core lifecycle exist;
   - `AGENTS.md` has a working "Fresh checkout, dev server, checks" section;
   - you have small issues you'd like built without writing them yourself.
5. **Apply the spec-first add-ons** below, so the factory's agents follow this process.
6. **Run both tracks** day to day.

## The order of things for an existing repo

1. **Adopt the template.** In the existing repo, ask: *"Adopt NewProductTemplate into this repo, following ADOPT.md from https://github.com/kunalrupani/NewProductTemplate."* The agent drafts `docs/DESIGN.md` from the code, checks it with you, writes `AGENTS.md` and `scripts/check.sh`, and opens a PR. Past work becomes milestone M0.
2. **Close the gaps by hand.** Work through the fixes under "Risks and open decisions", and add tests for the main flow if adoption didn't.
3. **Install the factory** when the same conditions as above hold, with "M1 is built" read as "M0 is recorded and the check command really protects the main flow". In a running product with a backlog, this can be soon after adoption.
4. **Apply the spec-first add-ons** below, and **run both tracks**.

If the repo already runs the factory, adopting the template doesn't change it. Apply the spec-first add-ons once `docs/DESIGN.md` exists, and point `factory/checks.sh` at `scripts/check.sh`.

## Installing the factory into a project made from this template

In Claude Code, from the project root, ask:

> Install the software factory from https://github.com/kunalrupani/SoftwareFactory at tag `<tag>` into this project. Follow its INSTALL.md, then apply the spec-first add-ons in docs/FACTORY.md.

Use the newest tag (`baseline1.0` at the time of writing; `gh api repos/kunalrupani/SoftwareFactory/tags --jq '.[].name'` lists them). Where the factory's `INSTALL.md` asks for project-specific choices, this template already has the answers:

| Install step | In a project made from this template |
| --- | --- |
| `factory/checks.sh` | Install dependencies if a fresh worktree needs them, then `exec bash scripts/check.sh`. Anything left out of `scripts/check.sh` because it touches shared systems stays out here too. |
| `AGENTS.md` | Already has "Fresh checkout, dev server, checks". The installer adds a "Software factory" section. Add one more line to it: *"Factory agents never touch shared or live systems: no migrations pushed, no destructive database commands, no scripts that call live payment or email APIs, no deploys. A migration is written as a new file and left for a person to push."* Name the project's real commands in that line. |
| `.gitignore` | The installer adds `/factory/jobs/` and `/.worktrees/`. Also exclude `.worktrees/` from any tool that scans the repo without reading `.gitignore`: linters, the TypeScript config, and the host's deploy-ignore file. |
| `factory/config.json` | Set `concurrency` to 1 to start, and read every PR. Raise it once you trust the output. |
| GitHub | Protect `main` so changes arrive by PR. The factory's merges go through `gh pr merge` like anyone else's. |

## Spec-first add-ons

After the install, add these lines to the factory's agents. They keep the agents' structure, file names and output formats as they are, as `INSTALL.md` requires; they only add project rules. Replace the `<placeholders>`.

**`.claude/agents/intake.md`**, as a paragraph at the top of `## How to decide`:

```markdown
This project is <Product>: <one line from AGENTS.md>. `docs/DESIGN.md` is the spec. If the request needs an owner decision that DESIGN.md doesn't record (a price, the offer, what's free and what's paid, a claim customers will read), use NEEDS-INFO. REJECT work that falls under DESIGN.md's Later phases, contradicts it, or breaks a rule in AGENTS.md "Rules that must never break": that is a feature for a person to spec by hand (docs/PROCESS.md §3).
```

**`.claude/agents/spec-writer.md`**, as a bullet under `## Rules`:

```markdown
- Read the sections of `docs/DESIGN.md` the change touches. If the change makes any of it untrue, require the builder to update exactly those lines. Never require new milestones, status notes or Planned notes: those belong to features built by hand.
```

**`.claude/agents/builder.md`**, as a bullet under `## Build`:

```markdown
- If your change makes anything in `docs/DESIGN.md` untrue, update those lines in the same PR. Don't add milestones, status notes or Planned notes, and don't rewrite sections the change doesn't touch.
```

**`.claude/agents/reviewer-code.md`**, as a bullet under `## Look for`:

```markdown
- **Design doc**: where the change touches behaviour `docs/DESIGN.md` describes, the doc still matches the code.
```

**`.claude/agents/approver.md`**, added to the ESCALATE list:

```markdown
- edits `docs/DESIGN.md`, `docs/PROCESS.md`, `AGENTS.md` or `CLAUDE.md`
- touches `<transitionX>` or any rule in AGENTS.md "Rules that must never break"
- adds a customer-facing claim, price or `STUB` content
```

Then make the other adaptations `INSTALL.md` asks for: the security hot spots, where the UI tokens live, the kinds of user. Take them from `AGENTS.md` and `docs/DESIGN.md`.

## Day to day: which track?

| The work | Track | Starts with |
| --- | --- | --- |
| Needs an owner decision: price, offer, claims, limits, names | By hand | `docs/PROCESS.md` §3 step 1, a feature spec in `docs/features/` |
| Adds a migration, or changes money, auth, access rules or the core lifecycle | By hand | The same |
| Spans several PRs or needs a milestone | By hand | The same |
| Copy edits, UI polish, small features, bug fixes inside today's `DESIGN.md` | Factory | An issue from the **Factory task** template, labeled `factory` |
| Not sure | Factory | Intake decides. It asks or rejects if the work belongs by hand |

### The factory loop, and how `DESIGN.md` stays true

1. You write an issue and add the `factory` label. Only people who can apply labels can start work: that's the trust boundary.
2. `/factory run` in Claude Code. Each job gets its own git worktree (`.worktrees/<job-id>`) and branch (`factory/<job-id>`), so your own checkout is never touched.
3. **Intake** reads the issue against `docs/DESIGN.md` and `AGENTS.md`: accept, ask you a question, or reject.
4. **Spec-writer** writes `factory/jobs/<id>/spec.md`. It's local and isn't committed. If the change makes `DESIGN.md` untrue, the spec requires that update.
5. **Builder** implements it, updates `DESIGN.md` if needed, pushes and opens a draft PR. The **gate** runs `factory/checks.sh` (your `scripts/check.sh`). Failures go back to the builder.
6. **Reviewers** (code, security, UX, UI, chosen by risk) review in parallel. Changes go back to the builder, for at most 3 rounds.
7. **Approver** merges it, or escalates to you. An edit to `DESIGN.md` always escalates, so a person approves every change to the source of truth.
8. You deploy, the project's way. The factory never deploys.

### What needs you

- `/factory what needs me?` lists PRs waiting on you and questions waiting on issue authors.
- An escalated PR: merge it to approve, or reply with `/factory <feedback>` for another round, or reject it.
- Migrations: the factory writes the file; you push it.
- Deploys.
- The dashboard: `cd factory && python3 -m http.server`, then open http://localhost:8000/dashboard.html.

## Keeping both up to date

- **The factory:** ask your agent to *"upgrade the software factory to tag `<tag>`, keeping this project's adaptations and the spec-first add-ons."* Generic files are replaced; `factory/checks.sh`, `factory/config.json` and the project lines in the agents are kept. Review the diff before you commit it.
- **The template:** a project doesn't receive later template changes. If NewProductTemplate improves (a better `PROCESS.md`, new add-ons in this file), copy the change in by hand and re-apply anything you'd changed for this project.
