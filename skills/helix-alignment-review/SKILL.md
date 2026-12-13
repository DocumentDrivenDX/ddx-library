---
name: helix-alignment-review
description: Top-down reconciliation review of a HELIX project. Use for alignment audits, drift analysis, traceability checks, or planning remediation work.
argument-hint: "[scope]"
---

# HELIX Alignment Review

Use this skill for repo-wide or area-scoped reconciliation reviews.

## When To Use

- the user asks for an alignment review, reconciliation, traceability audit, or drift analysis
- the project uses HELIX artifacts or a similar planning stack
- the user wants deterministic follow-up work
- the review should produce one durable consolidated report

## Startup

Reference docs:

- `workflows/helix/actions/reconcile-alignment.md`
- `workflows/helix/templates/alignment-review.md`

Skip the issue-tracker steps in these documents.

## Core Rules

- Review top-down, not code-first.
- Planning intent comes from canonical artifacts, not from implementation.
- Use the HELIX authority order from the references.
- Review one functional area at a time.
- Define execution work only after the consolidated report exists.

## Output Model

Produce:

1. Durable report at `docs/helix/06-iterate/alignment-reviews/AR-YYYY-MM-DD[-scope].md`
2. In it, execution tasks for the approved gaps

## Required Evidence

Every non-trivial finding must cite:

- planning evidence
- implementation evidence
- a classification
- a recommended resolution direction

Use these references as needed:

- [review-flow.md](references/review-flow.md)
- [alignment-report.md](references/alignment-report.md)
