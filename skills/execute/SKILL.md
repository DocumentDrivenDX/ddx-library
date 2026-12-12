---
name: execute
description: Implement one task end to end - load its governing documents, implement, verify and commit. Use when the user wants a single task or plan item executed completely.
argument-hint: "[task|scope]"
disable-model-invocation: true
---

# Execute

Take one task and finish it.

Task or scope: $ARGUMENTS

## Steps

1. **Identify the task** — from the argument, else the next unblocked item of the
   implementation plan. If neither gives one with clear governing artifacts, ask.

2. **Load context** — read the governing artifacts. Know what "done" means from
   the acceptance criteria.

3. **Implement** — write the code, docs or config the task needs. Stay within
   scope. Do not add unspecified functionality.

4. **Verify** — run the project's tests and quality checks. Ensure:
   - All relevant tests pass
   - No previously passing checks now fail
   - Test coverage improves or stays stable
   - Lint, format and static analysis gates pass

5. **Commit** — summarize what was done and reference the governing artifacts.

6. **Report follow-on work** — list what implementation revealed, and add it to
   the plan document if there is one. Do not silently absorb extra scope.
