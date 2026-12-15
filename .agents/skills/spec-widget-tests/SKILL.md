---
name: spec-widget-tests
description: "Write and run Flutter widget tests for behavior in docs/PRODUCT.md. Use when asked to test a feature, verify that it works, or check app behaviors."
---

**A failing test is reported, never rewritten to pass.**

# Spec Widget Tests

Create and run Flutter tests that verify a feature against its agreed spec.
Treat the spec as the source of expected behavior; a failing test is evidence
of a problem, not a reason to weaken the test.

## Procedure

1. Read `AGENTS.md`, `docs/IMPLEMENTATION.md`, `docs/PRODUCT.md`, and
   `docs/ARCHITECTURE.md`. Read the relevant behavior section in
   `docs/PRODUCT.md`. If the user has not identified behavior and more than
   one could apply, ask which one to test.
2. Read the relevant application files under `lib/`, the existing tests in
   `test/`, and any widget, state, or routing setup they rely on before
   editing. Follow the existing test conventions and use only the project's
   existing dependencies and commands.
3. Treat each bullet under the spec's `## Behavior` section as one behavior,
   even if the text wraps across multiple Markdown lines. Write exactly one
   distinct `test()` or `testWidgets()` for each behavior bullet. Give each
   test a descriptive name and cover all conditions and outcomes stated by
   that behavior.
4. Add tests in the existing test location, using the feature's name for the
   test file (for example, `test/<feature>_test.dart`). Prefer
   user-observable outcomes (rendered widgets, state changes, navigation,
   dialogs and snackbars) over implementation details. Do not invent
   requirements beyond the spec.
5. Run the focused test file first (for example, `flutter test
   test/<feature>_test.dart`), then run the documented project test command
   from `docs/IMPLEMENTATION.md`. Run the repository check too when that document
   requires one. Report the actual commands and results.
6. When asked to verify that the feature works, try the relevant behavior by
   hand in the running app as required by `docs/IMPLEMENTATION.md`. If that is not
   possible, say so and limit the conclusion to the automated test results.
7. Report any failing behavior clearly, linking it to the spec bullet and
   test. Do not change application code unless the user also requested
   implementation or fixes. Do not edit a spec or weaken, remove, skip, or
   rewrite a test just to make a broken feature pass. If a test itself appears
   incorrect or the spec is ambiguous, explain the evidence and ask before
   changing expectations.

## Completion

Summarize the behavior-to-test coverage, test and check results, and any
unverified or failing behavior. Do not claim full verification unless the
required repository check passed and behavior was tried by hand in the app, as
described in `docs/IMPLEMENTATION.md`.
