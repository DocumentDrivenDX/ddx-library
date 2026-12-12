# Cross-Phase Actions

Use these repo-level HELIX actions when the task is larger than a single phase
or story.

## Next-Action Check

Use when the user asks whether HELIX work remains or what comes next. Read the
implementation plan and recent changes, change nothing, and answer one of:
implement, align, backfill, wait, ask for guidance, or stop.

## Documentation Backfill

Use when:

- the repo has incomplete or missing `docs/helix/` artifacts
- the codebase exists but the planning stack does not
- the user wants HELIX docs reconstructed from current evidence

Reference docs:

- `workflows/helix/actions/backfill-helix-docs.md`
- `workflows/helix/templates/backfill-report.md`

Skip the issue-tracker steps in these documents.

Key rules:

- research first
- review recursively across folders and file-sets
- maintain a coverage ledger
- use confidence levels: `HIGH`, `MEDIUM`, `LOW`
- ask the user before finalizing low-confidence canonical content
- write the durable report to `docs/helix/06-iterate/backfill-reports/`

## Alignment Review

Use when:

- the planning stack already exists and needs reconciliation against implementation
- the user wants drift classification, traceability auditing, or remediation planning

Reference docs:

- `workflows/helix/actions/reconcile-alignment.md`
- `workflows/helix/templates/alignment-review.md`

Skip the issue-tracker steps in these documents.

Key rules:

- review top-down
- classify gaps explicitly
- review one functional area at a time
- consolidate findings before proposing execution work
