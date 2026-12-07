# <Product>

> **TEMPLATE, NOT FILLED IN YET.** This project was made from NewProductTemplate and kickoff hasn't run. Before any other task, follow `KICKOFF.md` with the owner (or, in a repo that already had code, `ADOPT.md` from NewProductTemplate). Either one deletes this note. (Working on NewProductTemplate itself? Ignore this note and keep the placeholders.)

<One paragraph: who uses the product, what they do, what they get, and how money moves.>

This file is the contract for anyone, human or agent, changing this repo. `CLAUDE.md` imports it, so Claude Code and every other agent read the same rules.

## Spec

- The product and technical spec is `docs/DESIGN.md`. Read it before any task and follow it.
- Build in the milestone order in its §<n> (Build milestones). One milestone per branch and PR.
- Follow the conventions in its §<n> (Conventions for the coding agent).
- If the spec and the code disagree, ask before changing either.
- After finishing a milestone, verify its "Done when" list and update `docs/DESIGN.md` so it describes the product as built.
- If a change makes anything in `docs/DESIGN.md` untrue, update those lines in the same PR.
- Feature specs live in `docs/features/`. When one is referenced, read it together with `docs/DESIGN.md`.
- How a feature goes from decision to deploy: `docs/PROCESS.md`.
- Never invent facts a customer will read (names, prices, statistics, testimonials, turnaround times, legal text). Ask the owner, or mark it `STUB`.

## Stack

<One line, for example: Next.js (App Router, TypeScript) on Vercel · Postgres · Stripe · Resend · Vitest + Playwright.>

## Rules that must never break

<Short, absolute, checkable. Name real files and functions. Keep the ones that apply, delete the rest, add the product's own.>

- `<Object>` status changes only through `<transitionX>`.
- Customer-facing side effects (emails, deliveries) go through one function, triggered by a deliberate action.
- Vendor SDKs live only in their adapter files (`<path>`).
- Secrets never reach the client.
- Webhooks: verify the signature on the raw body, dedupe by event id, process idempotently.
- Money in integer cents. Times as timestamps with time zones.
- The server sets prices. Never trust a price, quantity or plan from the browser.
- Users can only reach what's theirs, enforced in the database, not only in the UI.

## Commands

- Dev: `<cmd>`
- Check, run before pushing (CI runs the same): `bash scripts/check.sh`
- Test: `<cmd>` · DB tests: `<cmd>` · E2E: `<cmd>`
- Types: `<cmd>`
- Migrations: `<cmd>` (additive only, dev project)
- Deploy: `<cmd>` (<merging deploys | a person deploys by hand>)
- Never: `<destructive command>`, because `<why, and where it must never run>`

## Fresh checkout, dev server, checks

- Setup: `<install command>`. Copy `.env.example` to `<env file>` and fill in dev values. Never use production keys locally.
- Dev server on a given port: `<cmd> <port>`
- Validation, the same steps as `scripts/check.sh`: `<lint>`, `<typecheck>`, `<test>`, `<build>`.

<!-- Optional sections. Add only the ones this product needs, as tables and rules, and enforce as many as possible with a linter or CI check:
## Copy rules
## Design tokens
## Accessibility
## Performance budgets
-->

<!-- When the software factory is installed, its installer adds a "Software factory" section here. See docs/FACTORY.md. -->
