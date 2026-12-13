---
name: grind
description: Work through a plan's open tasks continuously with sub-agents. Use when the user wants sustained forward progress on a plan or task list.
argument-hint: "[plan|task list]"
disable-model-invocation: true
---

# Grind

Run a continuous execution loop over the open tasks in: $ARGUMENTS
(else the project's implementation plan; if there is none, ask).

Do not stop while actionable work remains.

## Execution discipline

1. **Review the list** — what is open, what is blocked, what depends on what.

2. **Pick the best work** — the highest-impact actionable task, not the easiest.
   If a high-priority task is blocked, consider whether unblocking it is the real
   best work.

3. **Use sub-agents** — delegate implementation to preserve your context for
   planning and decisions.

4. **Maintain alignment** — check work against the governing specs. On drift,
   fix the plan or raise it.

5. **Measure progress** — after each task, confirm it moved things forward. If
   not, find out why.

6. **Record follow-on work** — add it to the plan. Do not absorb undocumented
   scope.

7. **Verify and commit** — all checks pass before a task counts as done. Mark it
   done in the plan and commit with a message that names it.

## When to stop

- No actionable task remains and none can be unblocked
- A decision from the user is required
- The plan needs restructuring that requires the user
