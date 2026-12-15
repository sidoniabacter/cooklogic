---
name: dart-unit-testing
description: "Use when asked to write or run unit or widget tests, or when changing code under lib/. Test the current behavior honestly; never change implementation or weaken tests merely to make a test pass."
---

# Dart and Flutter Testing

Test Dart behavior against the user's request and the project's existing
contracts. A passing test must provide trustworthy evidence; do not manipulate
the implementation or the test to manufacture a green result.

## Procedure

1. Read `AGENTS.md`, `docs/IMPLEMENTATION.md`, `docs/ARCHITECTURE.md`,
   and `docs/PRODUCT.md`. Inspect the relevant Dart function or widget, its
   callers, and the existing tests in `test/` before deciding how to test it.
2. Use the project's existing test conventions (`flutter test`,
   `flutter_test` matchers, existing helpers, fakes, and fixture data). Do not
   add a dependency, package, or new test framework without approval first.
3. For a request to write or run tests, exercise the code as it exists. Add or
   run tests only; do not change application code to make those tests pass.
   Base expectations on the user's requirements, an existing specification,
   and observable behavior, not on guesses about intended behavior.
4. If a test fails, report the failing behavior and relevant evidence. Do not
   weaken, delete, skip, or rewrite a valid test to hide the failure. If the
   test expectation or requirement is ambiguous, explain the ambiguity and ask
   before changing it.
5. If the user explicitly asks to change code under `lib/`, implement only the
   requested behavior. Tests may be added or run to verify that request, but
   do not alter the implementation merely to satisfy a test that conflicts
   with the request or established behavior. Report conflicts rather than
   disguising them.
6. Run the focused test first (for example, `flutter test
   test/<file>_test.dart`), then the project-required test/check commands in
   `docs/IMPLEMENTATION.md`. Report exactly what passed, failed, or could not be run.
   Do not claim behavior was verified by hand unless it was.

## Completion

Summarize the tests run and their results. Clearly distinguish a test failure
from a test-runner, build, or environment problem, and state any behavior that
remains unverified.
