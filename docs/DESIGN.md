# <Product>: Product & Technical Design (MVP v1.0)

> Build spec for the coding agent. `AGENTS.md` points here. This doc describes the product as it is **today**; plans are marked Planned or live in `docs/features/`.
>
> **Status (<YYYY-MM-DD>):** nothing built yet. Build order: §<n> (Build milestones).
>
> <!-- One dated note per significant change goes here, newest first, for example:
> **<Feature> (owner's decision YYYY-MM-DD; M<n>, <planned | built YYYY-MM-DD>):** two or three sentences and a link to `docs/features/<file>`. -->

## 1. MVP in one paragraph

<Who the user is, the job they hire the product for, what they do, what they get, how money moves. What the owner does by hand at first.>

## 2. Stack

| Layer | Choice | Why |
| --- | --- | --- |
| Framework | <choice> | <one line> |
| Hosting | <choice> | <one line> |
| Database | <choice> | <one line> |
| Auth | <choice> | <one line> |
| Payments | <choice> | <one line> |
| Email | <choice> | <one line> |
| Error tracking | <choice> | <one line> |
| Tests | <unit, DB, end-to-end runners> | <one line> |

## 3. User flow

<Every screen or step, in order, from first visit to the user getting what they paid for.>

1. <Step>
2. <Step>

## 4. Core lifecycle

The main object is `<object>`. Its status changes only through `<transitionX>()` in `<path>`.

| From | To | Trigger | Side effects |
| --- | --- | --- | --- |
| — | `<state>` | <what creates it> | <none, or what> |
| `<state>` | `<state>` | <trigger> | <what happens> |

## 5. Operations

<What the owner or admin does by hand, step by step. Anything automated later moves to §<later phases> until then.>

## 6. <Subsystem, for example Payments>

<One section per subsystem the MVP needs: input handling, payments, data model, storage, routes and server actions, admin dashboard, emails. Add sections 7, 8, ... as needed.>

### Data model

| Table | Column | Type | Constraints | Access rule |
| --- | --- | --- | --- | --- |
| `<table>` | `<column>` | `<type>` | <not null, default, check> | <who can read and write> |

## <n>. Environment variables

| Name | Used in | Secret or public |
| --- | --- | --- |
| `<NAME>` | `<path>` | <secret | public> |

Every variable here is also in `.env.example`, without a value.

## <n+1>. Risks and open decisions

1. **<Open question.>** Decided by: <the owner | data from X | the first N orders>.

## <n+2>. Later phases (not in the MVP)

- <What's deliberately left out, and roughly when it might come back.>

## <n+3>. Build milestones

Build in order. One milestone per branch and PR. Don't start the next until this one's *Done when* passes.

<!-- Adopted an existing repo? Replace M1 Foundations with "M0: Existing product (adopted <date>, built)" and make your next work M1. See ADOPT.md §3. -->

**M1: Foundations**
Schema and migrations, access rules, environment validation, error tracking, `<transitionX>`, a seeded admin, the check command and CI.
*Done when:* the schema builds from scratch on a fresh database; an anonymous client can't read private rows; the owner's account is admin; `bash scripts/check.sh` passes locally and in CI.

**M2: <Scope in one line>**
<What it contains.>
*Done when:* <outcomes someone can check, including what must NOT happen>.

## <n+4>. Conventions for the coding agent

- <The rules that must never break, as short absolute sentences. `AGENTS.md` repeats them.>
- Each milestone ships migration, code and tests together.
- Migrations are additive. Altering or dropping anything needs an owner decision and a data plan.
