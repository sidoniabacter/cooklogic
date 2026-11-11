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

## 2026-10-27: Use Flutter widget tests for StartPage testing

Decision: Test StartPage using Flutter's native flutter_test framework instead of Playwright.
Why: flutter_test is designed for Dart widgets, runs faster, and can verify widget behavior, text content, and layout directly; Playwright cannot test .dart files as it only works with web pages (HTML/JS).
Rejected: Using Playwright to test the compiled web output - it only verifies the canvas renders but cannot access widget text or behavior; using Playwright directly on .dart files - not technically possible.

## 2026-11-02: Remove Playwright completely and use only Flutter tests

Decision: Delete all Playwright test files and dependencies, using only Flutter's native flutter_test framework.
Why: Playwright (a web testing tool) cannot test Dart widget behavior directly; flutter_test is purpose-built for Flutter widgets, runs faster, and provides better coverage of widget text, behavior, and layout; eliminates unnecessary JavaScript dependencies and complexity for a pure Flutter/Dart project.
Rejected: Keeping Playwright for web build verification - the overhead of maintaining Node.js, npm, and Playwright dependencies for a Flutter project isn't justified when flutter_test covers all testing needs; using both frameworks - adds complexity without sufficient benefit for this project scope.

## 2026-11-02: Adopt game-like theme for CookLogic

Decision: Transform CookLogic into a game with XP, levels, and achievements instead of a standard recipe app.
Why: Makes the app more engaging and unique; aligns with teacher's request for a "complex" project; provides educational value by demonstrating state management, animations, and custom theming in Flutter.
Rejected: Simple recipe app without gamification - would be less complex and less impressive for the assignment; using a pre-built game engine - would add unnecessary dependencies and complexity.

## 2026-11-02: Use percentage-based matching algorithm

Decision: Match recipes to ingredients using percentage-based compatibility (e.g., 75% match = 3 of 4 ingredients available).
Why: Provides flexible results instead of only exact matches; allows users to see partial matches and understand what's missing; more useful for real-world cooking scenarios.
Rejected: Exact match only - too restrictive, users would rarely find recipes; binary yes/no matching - doesn't provide helpful feedback on what ingredients are missing.

## 2026-11-02: Organize code by feature with models, utils, screens, widgets directories

Decision: Use feature-based architecture with separate directories for models, utils, screens, widgets, and theme.
Why: Improves code organization and maintainability; makes it easier to find and modify code; follows Flutter best practices; scales well as the project grows.
Rejected: Single directory structure - becomes messy as project grows; package-by-layer (all models together, all screens together) - makes it harder to understand feature boundaries.

## 2026-11-02: Use hardcoded sample data for development

Decision: Use static sample data (SampleData class) instead of integrating with a real API or database for initial development.
Why: Allows rapid development and testing without backend dependencies; eliminates need for network permissions and API setup; can be replaced with real data later without changing the UI logic.
Rejected: Integrating with a real API immediately - would slow down development and add complexity; using Firebase from the start - adds authentication and backend setup overhead.

## 2026-11-02: Use setState and callbacks for state management

Decision: Use Flutter's built-in setState and callback patterns for managing ingredient selection and recipe matching.
Why: Simple and appropriate for this project's complexity; no need to add external state management packages (Provider, Riverpod, Bloc); demonstrates understanding of Flutter fundamentals.
Rejected: Using Provider/Riverpod - adds unnecessary complexity for this use case; using Bloc - overkill for a relatively simple state flow.

## 2026-11-02: Use only Flutter-native tooling for development

Decision: Use Flutter commands (flutter test) exclusively and remove all Node.js/Playwright dependencies, scripts, and configuration files.
Why: Flutter/Dart projects don't require Node.js, npm, or Playwright; flutter test provides complete widget testing coverage; eliminates unnecessary dependencies and ~100MB of node_modules space; simplifies the project toolchain.
Rejected: Keeping bin/check - it runs npm test which doesn't apply to Flutter projects; keeping node_modules - contains Playwright dependencies not needed for Flutter; using both Flutter and Playwright tests - adds complexity without benefit.

## 2026-11-02: Use one scrollable per list page

Decision: Use a single `CustomScrollView` with sliver-based content and an explicitly controlled, draggable scrollbar on the Ingredients and Recipes pages.

Why: Nested vertical scroll views caused the scrollbar to attach incorrectly and made scrolling unreliable. A single scroll controller gives the page one clear scroll area; the trade-off is a slightly more involved sliver layout.

Rejected: Keeping a vertical `ListView` inside a `SingleChildScrollView`—it caused controller/scrollbar errors. Relying on browser CSS scrollbars—behavior and appearance vary by browser.

## 2026-11-11: Refactor screen styling and Flutter APIs

Decision: Use `withValues(alpha: ...)` for color opacity, update the sort dropdown to `initialValue`, reformat code across several screens, adjust the theme’s scaffold surface, and add a VS Code Java null-analysis setting.
Why: The commit message cites streamlining color assignments and improving readability; [add the specific rationale and trade-offs, which aren't documented here].
Rejected: It was not rejected.
