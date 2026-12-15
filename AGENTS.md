# CookLogic

CookLogic is a plain Flutter and Dart recipe app. It finds recipes from the
ingredients a user has available and adds game-like progress, achievements,
favorites and recipe contributions.

Do not add dependencies without explicit approval. Read the relevant canonical
documentation before changing the project.

## Reading order

1. `docs/IMPLEMENTATION.md` for setup, status, conventions, testing and workflow.
2. `docs/PRODUCT.md` for behavior, scope and acceptance requirements.
3. `docs/ARCHITECTURE.md` before structural or cross-file code changes.
4. `docs/decisions.md` before reopening an existing decision.
5. `docs/ai-log.md` when relevant. Never edit this file.

## Hard rules

- Never edit `docs/ai-log.md`.
- Never change or skip a test to make it pass.
- Never add a dependency without asking first.
- Never put secrets, passwords, API keys or tokens in the repository or prompt.
- Present a plan and wait for human approval before implementation, refactors
  or bug fixes.
- Complete the smallest relevant checks and report exactly what passed or
  remained unverified.

## Repository map

- `lib/` — application source.
- `test/` — Flutter and Dart tests.
- `android/`, `ios/`, `linux/`, `macos/`, `web/`, `windows/` — platforms.
- `docs/` — product, architecture, implementation and decision records.
- `.agents/skills/` — project-specific agent workflows.
- `pubspec.yaml` — package configuration.
