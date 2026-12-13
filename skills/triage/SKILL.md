---
name: triage
description: Review a plan or task list against the current repository, sharpen unclear items and fill gaps. Use when a plan needs cleanup, prioritization or gap analysis.
argument-hint: "[plan|task list]"
disable-model-invocation: true
---

# Triage

Check the open work in $ARGUMENTS (else the project's implementation plan; if
there is none, ask) against the current repository.

## Steps

1. **Survey** — read every open item with its priority, dependencies and
   governing artifacts.

2. **Compare to the repository** — find items that are stale, already done or no
   longer relevant.

3. **Sharpen unclear items**:
   - Description and acceptance criteria
   - Governing artifact references
   - Dependencies
   - Split what is too large; merge what overlaps

4. **Find gaps** — work that should be listed and is not:
   - Untested acceptance criteria
   - Implementation that drifted from specs
   - Missing deployment or iterate follow-up
   - Untracked quality concerns

5. **Add the missing items**, each with a description, acceptance criteria,
   governing artifacts and dependencies.

6. **Report** — what was improved, added and removed as stale, and the state of
   the plan.
