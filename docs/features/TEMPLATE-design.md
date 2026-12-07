# <Feature name>

Status: <planned | building | built> <YYYY-MM-DD>, branch `<branch>`, <one PR | N PRs>. Owner decisions <YYYY-MM-DD>. Read with `docs/DESIGN.md`; once built, its §<n> and §<n> change to match this. Milestone: M<n>.

## What changes

<Two or three paragraphs, or a table, describing the product after this ships.>

## Owner decisions (<YYYY-MM-DD>)

1. **<Decision in bold.>** <Why, and any consequence.>
2. ...

## Rules that don't change

- <Each invariant this feature touches, restated from AGENTS.md or DESIGN.md.>

## Data model

Migration `<timestamp>_<name>.sql`, additive:

- <columns, tables, views, constraints, and defaults that keep existing rows working>
- `<path/to/module>` is the one place that says <X>.

## Server

<Routes, actions, webhooks, jobs. What's validated, what's ignored from the client.>

## UI

<Customer side, admin side, per page. Where the copy lives.>

## Emails / notifications

<Which change, which are new, what triggers each.>

## Tests

- <Unit, DB and end-to-end tests, including the negative cases.>

## Out of scope

- <What this deliberately doesn't do, and where it might go later.>
