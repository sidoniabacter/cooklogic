# Decisions

Why things are the way they are. Read this before reopening a decision.
Newest first. One entry per decision; do not rewrite old entries, add a new
one that replaces them.

## Entry format

```
## YYYY-MM-DD: short title
Decision: what was decided, in one sentence.
Why: the reason, and what it costs.
Rejected: the alternatives considered and why they lost.
```

## Entries

## 2026-10-26: Remove old Playwright test files

Decision: Delete tests and test-results directories containing files from another project.
Why: Clean slate for fresh Playwright installation and test creation; avoids confusion with old test configurations.
Rejected: Keeping the old files would mix test suites from different projects and potentially cause conflicts.

## 2026-10-26: Create start page

Decision: Create start_page.dart in project root with CookLogic welcome screen.
Why: Provides a basic entry point for the CookLogic app to begin development and testing.
Rejected: Delaying page creation would stall UI development.
