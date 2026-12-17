# Workflows

For anyone meeting this repo's way of working for the first time.
When you would read this: before the first piece of work, or when the four workflow files make sense individually but the shape they form is unclear.

From first principles, this repo is a machine that turns intentions into shipped improvements for named roles, without regressions.
Day to day, that is one outer loop, run over and over:

```
      intend -----------> build -----------> ship ---------> operate
         ^                  |                 |                |
         |                  |                 |                |
         |                  v                 v                v
     plan the next       the manifest       story flips      the fleet runs
     piece of work       changes, lint      done, record     what the repo
         ^                green, converge    lands, docs       declares
         |                  |             pass                  |
         |                  |                |                  |
         +------------------+----------------+------------------+
                 learn: every defect upgrades the guards
```

The states, each owned by one document:

| State | The document |
|---|---|
| Intend | [plan.md](./plan.md) |
| Build | [converge.md](./converge.md) |
| Ship | [ship.md](./ship.md) |
| Operate | [operate.md](./operate.md) |
| Learn | [fix.md](./fix.md), invoked from wherever something went wrong |

Verify is not a state you enter -- it is the floor under every other one: the hooks run the same gate on every commit, CI runs it on every push, and green means go, red stops work ([the assembly](../guides/tooling.md)).
`fleet:verify` is the read-only drift check of the whole fleet -- safe any time, run before and after anything that matters.

Two recorders cut across every state, invoked from wherever they are needed:

- **Decide** -- a significant choice becomes an ADR right where it happens ([plans/adrs/](../../../plans/adrs/README.md)).
- **Document** -- the docs update in the same change that changes behavior ([documentation.md](../standards/documentation.md)).

A day in the life, one pass through the loop:

- Read the roadmap's top.
- No story there? Plan writes one; a spike's knowledge lands in specs/.
- Converge changes the declaration, the hooks firing on every commit.
- The criteria pass; ship flips the story done and the dated record lands.
- Operate runs what shipped: verify checks drift, the alert chain watches, and the next defect goes to fix.md -- which upgrades the guards so the next pass through the loop cannot repeat it.

The project's needs trump the template: adapt the loop, but keep a loop.
