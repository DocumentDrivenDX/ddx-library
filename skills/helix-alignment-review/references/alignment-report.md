# Alignment Report Structure

Use this section order:

1. Review Metadata
2. Scope and Governing Artifacts
3. Intent Summary
4. Planning Stack Findings
5. Implementation Map
6. Acceptance Criteria Status
7. Gap Register (with Quality Findings)
8. Traceability Matrix
9. Area Review Summary
10. Execution Tasks
11. Task Coverage Verification
12. Execution Order
13. Open Decisions

## Required Tables

### Acceptance Criteria Status

| Story / Feature | Criterion | Test Reference | Status | Evidence |
|-----------------|-----------|----------------|--------|----------|
| [US-XXX] | [criterion] | [test path or "none"] | [SATISFIED/TESTED_NOT_PASSING/UNTESTED/UNIMPLEMENTED] | [refs] |

### Gap Register

| Area | Classification | Planning Evidence | Implementation Evidence | Resolution Direction | Notes |
|------|----------------|-------------------|--------------------------|----------------------|-------|

### Traceability Matrix

| Vision Item | Requirement | Feature / Story | Architecture / ADR | Solution / Technical Design | Test Reference | Implementation Plan | Code Status | Classification |
|-------------|-------------|-----------------|--------------------|-----------------------------|----------------|---------------------|-------------|----------------|

### Area Review Summary

| Functional Area | Status | Key Findings | Recommended Direction |
|-----------------|--------|--------------|-----------------------|

### Execution Tasks

| Task | Type | Source Gap | Goal | Dependencies | Verification |
|------|------|------------|------|--------------|--------------|

### Task Coverage Verification

| Gap / Criterion | Covering Task | Status |
|-----------------|---------------|--------|
| [gap or criterion] | [task or "MISSING"] | [covered/missing/deferred] |
