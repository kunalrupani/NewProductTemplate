# Feature specs

One file per feature, written **before** it's built (`docs/PROCESS.md` §3, step 1).

- Name: `YYYY-MM-DD-<name>-design.md`, dated the day the owner made the decisions.
- A big feature also gets `YYYY-MM-DD-<name>-plan.md`: a task-by-task build plan.
- Start from `TEMPLATE-design.md` and `TEMPLATE-plan.md` in this folder. Copy them; don't edit the templates.
- Each spec has a status line at the top. Update it when the feature is built: `Status: built <date>, branch <name>`.
- Specs stay after the feature ships. They record why the product works the way it does. `docs/DESIGN.md` says what it does today.

Small changes built by the software factory don't need a spec here: the factory writes its own short spec for each job (`docs/FACTORY.md`).
