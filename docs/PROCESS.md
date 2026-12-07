# How we build features

A spec-first process for building a product with an AI coding agent (or people) doing most of the implementation. It's written to be copied into a new project as-is: replace the bracketed placeholders and delete what doesn't apply.

The idea in one line: **decide in writing, build in small milestones, prove each one against a checklist, and keep the docs describing the product as it is today.**

How to use this file:

- **Starting a new project from this template?** Ask your coding agent to follow `KICKOFF.md`. It walks you through §0 and leaves you ready for the first milestone.
- **Bringing this process into a repo that already has code?** Ask your coding agent to follow `ADOPT.md` from NewProductTemplate. It reads the code, drafts `docs/DESIGN.md` describing the product as it is today, asks you what's intended, and records past work as milestone M0.
- **Starting a new project some other way?** Work through §0 once. It gets you the design doc, the instructions file, the repo and the environments the rest of the process needs.
- **Building a feature in a running project?** Skip to §3.
- **Using the software factory?** Read §9 and `docs/FACTORY.md`.

---

## At a glance: 2 tracks, one design doc

![A project starts once, from KICKOFF.md (new product) or ADOPT.md (existing repo), which write the first docs/DESIGN.md. Then two tracks, by hand and the software factory, both read and update it and end on main, then a manual deploy](process-map.svg)

A project starts once: `KICKOFF.md` writes the first `docs/DESIGN.md` for a new product, or `ADOPT.md` writes it from the code of an existing repo, recording past work as milestone M0. After that, work reaches production on one of 2 tracks. **By hand**, you and one agent session follow §3. **Through the software factory** (optional; see §9 and `docs/FACTORY.md`), agents carry a GitHub issue labeled `factory` to a pull request, each job in its own git worktree at `.worktrees/<job-id>`. Both tracks read `docs/DESIGN.md` before they start, change it in the same PR as the code, and end on `main`. Deploying is a separate step a person runs.

The same flow as a Mermaid chart, which GitHub draws from text you can edit:

```mermaid
flowchart LR
  subgraph start["Start, once"]
    direction TB
    K["New product: KICKOFF.md<br/>interviews you, writes it"]
    A["Existing repo: ADOPT.md<br/>reads the code, asks you<br/>past work = M0, built"]
  end
  subgraph hand["By hand: §3"]
    direction LR
    S1["1 Decide<br/>owner decisions<br/>docs/features/*.md"] --> S2["2 Milestone<br/>M#35; + Done when"] --> S3["3 Build<br/>branch + PR"] --> S4["4 Verify<br/>the check command"] --> S5["5 Docs<br/>DESIGN.md = today"] --> S6["6 Ship<br/>merge the PR"]
  end

  subgraph factory["Software factory: /factory run"]
    direction LR
    F0["Issue<br/>label: factory"] --> F1["Intake<br/>accept, ask, reject"] --> F2["Spec<br/>spec.md, local"] --> F3["Build<br/>own worktree, draft PR"] --> F4["Gate<br/>factory/checks.sh"] --> F5["Review<br/>code, security, ux, ui"] --> F6["Approve"]
    F4 -- "fail" --> F3
    F5 -- "changes, 3 rounds max" --> F3
    F6 -- "escalate" --> NH["Needs you<br/>merge, feedback or reject"]
  end

  D[("docs/DESIGN.md<br/>the product, today")]
  K -- "first version" --> D
  A -- "first version" --> D
  S2 -- "adds M#35; and Done when" --> D
  S5 -- "rewrites it to match the build" --> D
  F1 -. "checks the issue fits" .-> D
  F3 -- "edits it if behaviour changes" --> D
  D -. "edited? escalate" .-> F6

  S6 --> M["main<br/>no auto-deploy"]
  F6 -- "approve: gh pr merge" --> M
  NH -- "you merge" --> M
  M --> P["Deploy by hand<br/>the deploy command in AGENTS.md"] --> L(["production"])

  style D fill:#b8f5d0,stroke:#0d0e0f,color:#0d0e0f
```

Solid arrows write to `DESIGN.md` or move work forward; dotted arrows only read it or check it. Where `DESIGN.md` changes:

| When | Who | What changes |
| --- | --- | --- |
| Step 2, before any code | You, with the agent | Adds M# with its *Done when* list, a dated status note, and Planned notes in each section the feature will change. |
| Step 5, before the PR merges | The agent building it | Marks M# built with the date and migrations; Planned notes become current behaviour; the feature spec gets its status line. |
| Any factory round | The factory builder | Edits only what the change makes untrue. |
| Factory approval | The approver | Doesn't edit. A factory PR that changes `DESIGN.md` is escalated to you. |

A factory `spec.md` lives in `factory/jobs/<id>/` and isn't committed. The lasting record of a factory change is the PR, its commit messages and the `DESIGN.md` edit. A feature that needs owner decisions, a migration or a payments change is better built by hand, with a feature spec in `docs/features/`: the approver escalates those anyway.

---

## 0. Kickoff: before the first feature

> **Existing repo?** §0 still applies, with 3 differences, all handled by `ADOPT.md`: DESIGN.md is drafted from the code and then checked with the owner, finding by finding, instead of from an interview alone; the check command wraps the repo's existing lint, test and build steps; and past work goes in as milestone **M0, built**, so the next piece of work is M1.

Do these in order. Each one is quick, and every later step assumes they exist. If you skip one, the process breaks down later in a way that's hard to trace back.

### 0.1 Name the owner and write the product in one paragraph

Name **one owner**: the person who decides prices, scope, what the product claims, and anything a customer will read. The agent asks them; it never decides those things itself.

Then write one paragraph: who uses the product, what they do, what they get, and how money moves. If you can't write it, you aren't ready for 0.2. Brainstorm until you can (the prompt in 0.2 does this).

### 0.2 Write `docs/DESIGN.md`

If the project already has a design doc, check it has the shape in §2, a milestones section with *Done when* lists, and a conventions section, and fill in what's missing.

If it doesn't exist, build it with an LLM using the prompt below. Use any capable model. Paste the prompt, answer its questions, and push back when it decides something for you. Expect a few rounds. Save the result as `docs/DESIGN.md` and read it end to end yourself before you go on: the agent will follow it to the letter.

<details>
<summary><strong>Prompt: brainstorm and write DESIGN.md</strong></summary>

```text
You're helping me write the product and technical design doc for a new product. A coding
agent will build the product from this doc, one milestone at a time, so it has to be specific
enough to build from and honest about what isn't decided.

Here's what I have so far:
<paste your one-paragraph description, notes, sketches, competitors, constraints, budget,
stack preferences, anything>

How to work with me:
1. Interview me first. Ask one question at a time, most important first, and wait for my
   answer. Cover: who the user is and the job they're hiring the product for; the one core
   flow, start to finish; how money moves (price, when it's charged, refunds); what an admin
   or operator does by hand; what must never go wrong (lost payments, wrong emails, data
   leaks); the stack, if I haven't said; and what's explicitly NOT in the first version.
2. Push for the smallest MVP that takes real money or real usage. Wherever something could be
   done by hand by the owner at first (fulfilment, review, generation, support), suggest that
   and move the automation to a later phase.
3. Don't invent facts that customers will read: names, prices, statistics, testimonials,
   turnaround times, legal terms. Ask me, or mark them STUB.
4. When you make a technical choice for me, say so and give the reason in one line. When
   something is my decision, list it under "Risks and open decisions" instead of choosing.

When we're done, write the doc in Markdown with these numbered sections:

  Title: "<Product>: Product & Technical Design (MVP v1.0)"
  A status block at the top: "> Status (<today's date>): nothing built yet. Build order: §<milestones>."
  1. MVP in one paragraph
  2. Stack: a table of layer, choice, and why
  3. User flow: every screen or step, in order
  4. Core lifecycle: the main object's states, every allowed transition and what triggers it,
     as a table. Name the one function that owns transitions.
  5. Operations: what the owner or admin does by hand, step by step
  6+. One section per subsystem the MVP needs (for example: input handling, payments, data
     model with every table, column, type, constraint and access rule, storage, routes and
     server actions, admin dashboard, emails with their triggers)
  Then: Environment variables (name, where it's used, secret or public)
  Then: Risks and open decisions (numbered, each with what decides it)
  Then: Later phases (what's deliberately not in the MVP)
  Then: Build milestones, M1 to Mn. M1 is always foundations: schema and migrations, access
     rules, environment validation, error tracking, the transition function, a seeded admin.
     Each milestone is one branch and PR, has a one-line scope, and a "Done when:" list of
     outcomes someone can check, including what must NOT happen.
  Last: Conventions for the coding agent: the rules that must never break, as short absolute
     sentences (for example: state changes only through one function; vendor SDKs only in
     their adapter files; secrets never reach the client; webhooks verified, deduplicated
     and idempotent; money in integer cents; the server sets prices; each milestone ships
     migration, code and tests together).

Rules for the doc: plain and specific, no marketing language, tables where they help, money in
integer cents, times with time zones. Describe what will be built, not alternatives you
rejected.
```

</details>

### 0.3 Write `AGENTS.md` (and a one-line `CLAUDE.md`)

The instructions file is short and points to the design doc; the doc holds the detail. Put it all in `AGENTS.md`, and make `CLAUDE.md` the single line `@AGENTS.md`. Claude Code reads `CLAUDE.md` and follows the import; other agents, including the software factory's, read `AGENTS.md`. One file means every agent gets the same rules. This template ships both files with placeholders. If you're not using the template, give your LLM the finished `DESIGN.md` and this prompt, then compare the result to the template in §7.

<details>
<summary><strong>Prompt: write AGENTS.md from DESIGN.md</strong></summary>

```text
Below is the design doc for a product a coding agent will build. Write the agent's
instructions file, AGENTS.md, for the repo root. The agent reads it at the start of every
session, so it has to be short (under about 60 lines) and every line has to change what the
agent does.

Use exactly these sections:

# <Product>
One paragraph: who uses it, what they do, how money moves.

## Spec
- The product and technical spec is `docs/DESIGN.md`. Read it before any task and follow it.
- Build in the milestone order in section <n>. One milestone per branch/PR.
- Follow the conventions in section <n>.
- If the spec and the code disagree, ask before changing either.
- After finishing a milestone, verify its "Done when" list and update `docs/DESIGN.md` if
  anything changed.
- Feature specs live in `docs/features/`. When one is referenced, read it together with
  `docs/DESIGN.md`.
- How a feature goes from decision to deploy: `docs/PROCESS.md`.

## Stack
One line.

## Rules that must never break
Taken from the design doc's conventions. Short, absolute, checkable. Name real file paths and
function names where the doc gives them.

## Commands
Dev, the one check command to run before pushing, tests, database tests, end-to-end tests,
type generation, migrations, deploy. Mark any command that destroys data, and say where it
must never run.

## Fresh checkout, dev server, checks
How to set up a fresh checkout (install dependencies, which env file to copy), how to start
the dev server on a given port, and the validation commands the check command runs.

If the doc doesn't settle something one of these sections needs (for example the deploy
command), write TODO and a question instead of guessing.

<paste DESIGN.md>
```

</details>

If the project has rules about copy, voice, design tokens, accessibility or performance budgets, put them in `AGENTS.md` as tables and rules, and enforce as many as you can with a linter or a CI check. A rule a tool checks gets followed; a rule in prose sometimes doesn't.

### 0.4 Set up the repo

- A git repo with a remote. Protect `main` so changes arrive by pull request.
- `docs/` with `DESIGN.md`, `PROCESS.md` (this file) and an empty `features/`.
- **One check command** (for example `npm run check`) that runs lint, typecheck, unit tests and the build. Add budgets (bundle size, performance) when the project has them.
- **CI that runs the same check command** on every pull request. If it passes locally, it passes in CI.
- `.env.example` listing every variable from the design doc, with no values. Real values stay out of git.

### 0.5 Set up environments

- **Dev and prod are separate**: separate databases, test-mode payment keys in dev, separate email sending domains or sandboxes. No production key ever goes in a local env file or a test.
- Decide whether the dev database is shared. If it is, write in `AGENTS.md` that destructive resets are forbidden, and use additive migrations only (§4).
- A migrations folder and a command that generates typed database types from the schema.

### 0.6 Set up tests

- A unit test runner, wired into the check command.
- If there's a database: a database test suite that runs against dev and checks access rules (for example, an anonymous client can't read private rows).
- One end-to-end test that loads the home page. It's trivial now, but later milestones add the real flows to an end-to-end setup that already works.

### 0.7 Decide how to deploy

Write the deploy command in `AGENTS.md`, and say whether merging deploys or a person deploys by hand. Note where production secrets live.

### 0.8 Kickoff checklist

```
- [ ] Owner named; product in one paragraph
- [ ] docs/DESIGN.md: numbered sections, open decisions listed, M1..Mn with "Done when"
- [ ] AGENTS.md: spec pointer, rules that must never break, commands, fresh-checkout setup; CLAUDE.md imports it
- [ ] docs/PROCESS.md in place; docs/features/ exists
- [ ] Repo with remote, main protected
- [ ] One check command; CI runs it on every PR
- [ ] .env.example; dev and prod separate; no prod keys locally
- [ ] Migrations folder and type generation (if there's a database)
- [ ] Unit, DB and end-to-end runners, each with one passing test
- [ ] Deploy method written down
```

When every box is ticked, start building. The MVP milestones are already in the design doc, so each one starts at §3 step 3 (build), then goes through verify, docs and ship. After the MVP, every new feature starts at §3 step 1.

---

## 1. The documents

Every project has the same small set of files. Each one has one job.

| File | Job | Changes when |
| --- | --- | --- |
| `AGENTS.md` (+ `CLAUDE.md`, which imports it) | The contract for anyone changing the repo: stack, commands, rules that must never break, conventions. Short. Points to the design doc. | A rule, command or convention changes |
| `docs/DESIGN.md` | The product and technical spec. The single source of truth for what the product is and how it works **today**. | Every feature, at the end of its branch |
| `docs/features/YYYY-MM-DD-<name>-design.md` | One feature's spec: what changes, the decisions behind it, data model, UI, tests. | Before the feature is built; status line updated when built |
| `docs/features/YYYY-MM-DD-<name>-plan.md` | Optional. A task-by-task build plan for a big feature, with global constraints. | Before building a big feature |
| `docs/LAUNCH.md` | Optional. Go-live checklist: production accounts, env vars, manual checks. | Before launch, and when production setup changes |
| `docs/licenses/` | Saved copies of third-party licenses (music, fonts, stock media) with the date saved. | When a licensed asset is added |

Rules for the documents:

- **The design doc describes the present.** Plans go in clearly marked "Planned" notes or in feature specs. When a branch is finished, the design doc matches the built product.
- **Decisions are dated and attributed.** Write "owner's decision 2026-12-02", not "we decided". When a decision reverses an older one, say what it supersedes, and leave a dated line where the old rule was.
- **If the spec and the code disagree, ask before changing either.** One of them is wrong, and only the owner knows which.

---

## 2. The design doc's shape

`docs/DESIGN.md` uses numbered sections so other docs, commits and conversations can point at them (§7, §15).

```
# <Product>: Product & Technical Design

> Status (<date>): what's built and live, what's pending.
> <Feature> (<owner's decision, date>; <milestone>, <state>): two or three sentences and a link to its feature spec.
> ... one dated note per significant change, newest first ...

1. The product in one paragraph
2. Stack
3. User flow
4. Core lifecycle / state machine
5. Operations (the manual or admin side)
6..n. One section per subsystem (payments, data model, routes, admin, emails, ...)
n+1. Environment variables
n+2. Risks and open decisions
n+3. Later phases (explicitly not in the MVP)
n+4. Build milestones
n+5. Conventions for the coding agent
```

The status notes at the top are the fastest way for a new reader, human or agent, to learn what changed and where to read more.

---

## 3. The process, step by step

### Step 1: Decide, then write the feature spec

Before any code:

1. Get the owner's decisions on everything that's product, not engineering: what's sold, prices, copy claims, limits, names. Number them and date them.
2. Write `docs/features/YYYY-MM-DD-<name>-design.md` from the template in §6.
3. List the **rules that don't change**. Restating the invariants the feature touches is how you catch the design breaking one.
4. Never invent facts that will reach customers: names, statistics, testimonials, turnaround times, legal text. Ask, or mark them `STUB` so they can't ship as fact.

For a big feature, also write a `-plan.md`: the goal, the architecture in one paragraph, global constraints (what must not be touched, which commands are forbidden), and a checkbox task list.

The spec can go in its own first commit (`Spec: <feature> (M7)`) so it's reviewed before the code.

### Step 2: Add the milestone to the design doc

In the design doc's milestones section, add the next **M#**:

```
**M8: <Feature>** (owner's decision <date>; spec `docs/features/<file>`). <One PR | N PRs, in this order>:

1. *<Slice name>:* what it contains. *Done when:* concrete, checkable outcomes.
```

- **Done when** lists outcomes someone can check, not tasks. "A replayed webhook does nothing", not "add webhook dedupe".
- Include the negative checks: what must still behave as before, what must **not** happen.
- Split big features into PRs that each leave the product working. Order them so the risky part lands first behind an admin-only or internal surface.
- Add a dated status note at the top of the design doc pointing to the spec, and a "Planned" note in each section the feature will change.

### Step 3: Build, one milestone (or slice) per branch and PR

- Never commit straight to `main`. Name the branch after the feature (`csv-export`, `mobile-speed`).
- Build milestones in order. Don't start M(n+1) until M(n)'s *Done when* passes.
- **Each milestone ships migration + code + tests together.** No "tests later" PR.
- Follow the rules that must never break (§5) and the repo conventions. If a rule gets in the way, stop and ask; don't route around it.
- Before using a framework or library API, read its docs for the installed version, not memory.
- Keep diffs focused. Don't reformat files you aren't otherwise changing.

### Step 4: Verify

1. Run the full check script (lint, typecheck, unit tests, build, budgets). It's the same thing CI runs.
2. Run the slower suites the change touches: database tests for schema changes, end-to-end tests for user flows.
3. Walk the milestone's *Done when* list one item at a time, and record how each was checked. Something you couldn't check is reported as unchecked, not assumed.
4. Look at it on a phone-sized screen if it has UI.

### Step 5: Bring the docs up to date

This is part of the feature, not a follow-up. Before the PR merges:

- Mark the milestone as built in the design doc, with the date and the names of the migrations it added.
- Turn every "Planned" note the feature touched into a description of current behaviour.
- Update the feature spec's status line (`Status: built <date>, branch <name>`), and record any decision made during the build in its decisions list.
- If the feature changes a rule, command, convention or what the product says about itself, update `AGENTS.md`.
- Add new env vars to `.env.example` and to the design doc's environment section.

### Step 6: Ship

- Commit message: a short subject in the form `Area: what changed`, then a body of bullets saying what changed and why, ending with `Spec: docs/features/<file> (DESIGN.md M#)`.
- Open a PR. Its description repeats the *Done when* list with how each item was verified.
- Review fixes go in their own commit (`Review fixes: ...`).
- Deploy the way the project's deploy note says. If production deploys are manual, merging is not deploying.

---

## 4. Database changes

- **Migrations are additive.** New tables, columns, views, indexes. Altering or dropping anything that exists needs an explicit owner decision and a data plan.
- New columns get a default that keeps existing rows behaving as before (`default 'paid'`, `default 1`).
- Regenerate the typed client after a migration and commit it with the migration.
- **Never run a destructive reset against a shared database**, dev included, unless you've confirmed nobody else's data lives there. Prefer `db push` of additive migrations. Never use production keys for tests or local runs.
- Row-level security is on for every table. Service-role-only tables enable RLS, revoke writes from client roles, and add no policies.

---

## 5. Rules that must never break

Every project lists its own in `AGENTS.md`, as short, absolute, checkable sentences. These are the ones that tend to apply to any product that takes money and talks to customers:

- **State changes go through one function.** A single `transitionX()` owns the state machine; nothing writes the status column directly.
- **Customer-facing side effects go through one function**, triggered by a deliberate action. Payment records an order; it never sends or generates anything on its own.
- **Vendor SDKs live only in their adapter files** (`src/lib/payments/<vendor>.ts`, `src/lib/email/<vendor>.ts`). Swapping a vendor touches one file.
- **Secrets never reach the client.** Server modules import `server-only`.
- **Webhooks: verify the signature on the raw body, dedupe by event id, process idempotently.**
- **Large files go straight from the browser to storage** on signed URLs, never through an app route.
- **Money in integer cents. Times as `timestamptz`.**
- **The server sets prices.** Never trust a price, quantity or plan from the browser.
- **Users can only reach what's theirs**, enforced in the database (RLS), not only in the UI.

Add project-specific ones: copy and voice rules enforced by a linter, accessibility level, performance budgets enforced in CI, which pages must be static, "every page works on a phone".

---

## 6. Feature spec template

```markdown
# <Feature name>

Status: <planned | building | built> <date>, branch `<branch>`, <one PR | N PRs>. Owner decisions <date>. Read with `docs/DESIGN.md`; once built, its §<n>, §<n> change to match this.

## What changes

<Two or three paragraphs, or a table, describing the product after this ships.>

## Owner decisions (<date>)

1. **<Decision in bold.>** <Why, and any consequence.>
2. ...

## Rules that don't change

- <Each invariant this feature touches, restated.>

## Data model

Migration `<timestamp>_<name>.sql`, additive:

- <columns, tables, views, constraints, defaults for existing rows>
- `<path/to/module.ts>` is the one place that says <X>.

## Server

<Routes, actions, webhooks, jobs. What's validated, what's ignored from the client.>

## UI

<Customer side, admin side, per page. Copy lives in `<copy file>`.>

## Emails / notifications

<Which change, which are new, what triggers each.>

## Tests

- <Unit, DB and end-to-end tests, including the negative cases.>

## Out of scope

- <What this deliberately doesn't do, and where it might go later.>
```

---

## 7. Instructions file template

A starting `AGENTS.md` for a new project. `CLAUDE.md` holds one line, `@AGENTS.md`.

```markdown
# <Product>

<One paragraph: who uses it, what they do, how money moves.>

## Spec

The product and technical spec is `docs/DESIGN.md`. Read it before any task and follow it.

- Build in the milestone order in section <n>. One milestone per branch/PR.
- Follow the conventions in section <n>.
- If the spec and the code disagree, ask before changing either.
- After finishing a milestone, verify its "Done when" list and update `docs/DESIGN.md` if anything changed.
- Feature specs live in `docs/features/`. When one is referenced, read it together with `docs/DESIGN.md`.
- The process is `docs/PROCESS.md`.

## Stack

<One line.>

## Rules that must never break

- <Short, absolute, checkable.>

## Commands

- Dev: `<cmd>`
- Check (run before pushing): `<cmd>`
- Test: `<cmd>` · DB tests: `<cmd>` · E2E: `<cmd>`
- Types: `<cmd>`
- Deploy: `<cmd>`
- Never: `<destructive commands and why>`

## Fresh checkout, dev server, checks

- Setup: `<install command>`; copy `<env file>` from `.env.example`.
- Dev server on a given port: `<cmd> <port>`
- Validation, the same steps as the check command: `<cmd>`, `<cmd>`, ...
```

---

## 8. Checklist

Copy into the PR description.

```
Before code
- [ ] Owner decisions recorded, dated and numbered
- [ ] Feature spec in docs/features/
- [ ] Milestone with a "Done when" list in DESIGN.md
- [ ] Status note and "Planned" notes in DESIGN.md

Build
- [ ] Own branch, one milestone or slice
- [ ] Migration additive, defaults keep old rows working, types regenerated
- [ ] Rules that must never break still hold
- [ ] Tests added with the code, including negative cases

Verify
- [ ] Full check script passes
- [ ] DB / end-to-end suites run where touched
- [ ] Each "Done when" item checked, and how
- [ ] Works on a phone

Docs
- [ ] DESIGN.md describes the product as built (milestone marked, Planned notes resolved)
- [ ] Feature spec status updated, decisions made during the build recorded
- [ ] AGENTS.md / .env.example updated if needed

Ship
- [ ] Commit body ends with `Spec: <file> (DESIGN.md M#)`
- [ ] PR merged, deployed the project's way
```

---

## 9. The software factory (optional)

[SoftwareFactory](https://github.com/kunalrupani/SoftwareFactory) is a separate tool you can install into a project once it's running. It takes GitHub issues labeled `factory` and turns each into a pull request: intake, spec, build, checks, review, approval. It doesn't replace this process. It's a second way to get small, well-scoped work through §3, steps 3 to 6.

- **When to install it:** after kickoff and M1, once the check command passes in CI and `AGENTS.md` has its "Fresh checkout, dev server, checks" section. The factory runs those exact commands.
- **What to send it:** small changes that fit inside today's `DESIGN.md`: copy edits, UI polish, small features, bug fixes. Anything that needs an owner decision, a migration, or a change to money, auth or the core lifecycle goes by hand, starting at §3 step 1.
- **How DESIGN.md stays true:** factory agents read `AGENTS.md` and the docs it points to, so they read `DESIGN.md` too. The builder updates it in the same PR when a change makes it untrue, and the approver escalates any such edit to you.
- **What stays with you:** labeling issues, PRs the approver escalates, pushing migrations, and deploying. The factory never deploys.

How to install it, the lines to add to its agents for a project that follows this process, and the day-to-day loop: `docs/FACTORY.md`.

