---
name: helix-workflow
description: HELIX test-first workflow with an authority-ordered planning stack. Use when working through Frame/Design/Test/Build/Deploy/Iterate phases, executing planned work, or aligning implementation to specs.
argument-hint: "[scope]"
---

# HELIX Workflow Skill

Guide development using the HELIX methodology: a test-first workflow with a
canonical planning stack.

## Use This Skill When

- the user is building or refining a feature under HELIX
- the repo has `docs/helix/` or `workflows/helix/`
- the user wants TDD phase guidance or artifact sequencing
- the user wants implementation kept aligned to requirements, design, and tests
- the user wants a planned HELIX task executed end-to-end with the right quality gates
- the user wants to know whether more HELIX work remains or what the next action should be
- the user wants a repo-wide reconciliation, drift analysis, or traceability audit
- the user wants to backfill HELIX documentation from an existing repo or subsystem

For alignment review, documentation backfill, or other cross-phase repo work, read:

- [cross-phase-actions.md](references/cross-phase-actions.md)

The separate `helix-alignment-review` skill remains available as a narrower
specialist alias for review-heavy requests.

## HELIX Phases

`FRAME -> DESIGN -> TEST -> BUILD -> DEPLOY -> ITERATE`

- `Frame`: define the problem, users, requirements, and acceptance criteria
- `Design`: define architecture, contracts, and technical approach
- `Test`: write failing tests that specify behavior
- `Build`: implement the minimum code to make tests pass
- `Deploy`: release with monitoring and rollback readiness
- `Iterate`: learn from production and plan the next cycle

## Authority Order

When artifacts disagree, prefer:

1. Product Vision
2. Product Requirements
3. Feature Specs / User Stories
4. Architecture / ADRs
5. Solution / Technical Designs
6. Test Plans / Tests
7. Implementation Plans
8. Source Code / Build Artifacts

Tests govern build execution, but they do not override upstream requirements or
design.

## References

Read as needed:

- `workflows/helix/README.md`
- the relevant phase README and artifact prompts and templates
- `workflows/helix/actions/` for phase rules; skip their issue-tracker steps

## On Invocation

When this skill is invoked, **execute work immediately** — do not just report
status or describe what you would do, and do not ask for confirmation.

1. **Pick the work** — the scope given, else the next unblocked item of the
   implementation plan (smallest one with clear governing artifacts). If there
   is none, go to step 5.
2. **Load context** — read the item's acceptance criteria and governing
   artifacts (requirements, design, tests).
3. **Implement** — follow the current phase. Record out-of-scope work in the
   plan instead of doing it.
4. **Verify and commit** — run tests, lint, type and format checks. Fix within
   scope, or leave the item open with a note. Commit, mark it done in the plan
   and return to step 1.
5. **Decide what is next** — align (drift between plan and code), backfill
   (missing artifacts), wait, ask, or stop. Say which and why.

## How To Work

1. Identify the current phase from the docs and tests.
2. Do the minimum correct work for that phase.
3. Preserve traceability to upstream artifacts.
4. Keep Build subordinate to failing tests.
5. If implementation reveals plan drift, refine upstream artifacts explicitly.

## Core Questions

- `Frame`: what problem are we solving, for whom, and how will we know it works?
- `Design`: what structure, contracts, and constraints satisfy the requirement?
- `Test`: what failing tests prove the behavior?
- `Build`: what is the minimum implementation to make those tests pass?
- `Deploy`: how do we release safely and observe health?
- `Iterate`: what did we learn, and what follow-up work belongs in the plan?

## Notes

- Use TDD strictly: Red -> Green -> Refactor.
- Security belongs in every phase.
- Escalate contradictions instead of patching around them in code.
- For repo-wide reconciliation or traceability work, use the alignment review flow.
- For repo-wide documentation reconstruction, use the backfill flow rather than inventing requirements from code alone.
- When planned work runs out, decide whether to align, backfill, wait or stop.

### Test Phase Artifacts
- Test Plan
- Test Suites
- Security Tests

### Build Phase Artifacts
- Implementation Plan
- Secure Coding Guidelines

### Deploy Phase Artifacts
- Deployment Checklist
- Monitoring Setup
- Runbooks

### Iterate Phase Artifacts
- Metrics Dashboard
- Lessons Learned
- Improvement Backlog

## When to Use HELIX

**Good fit**:
- New products or features requiring high quality
- Mission-critical systems where bugs are expensive
- Teams practicing or adopting TDD
- AI-assisted development needing structure
- Security-sensitive applications

**Not ideal for**:
- Quick prototypes or POCs
- Simple scripts with minimal complexity
- Emergency fixes needing immediate deployment

Always enforce the test-first approach: specifications drive implementation, quality is built in from the start.
