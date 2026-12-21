# CookLogic - Implementation

The app requirements are in [PRODUCT.md](PRODUCT.md). The code design is in
[ARCHITECTURE.md](ARCHITECTURE.md).

## Status

The implementation has many features in place, but several device checks remain:

- Match score calculations, fractions, favorites and arrow-key scrolling are
  implemented and have focused tests.
- User, recipe, ingredient, favorite and game-progress persistence is
  implemented through SharedPreferences.
- Contributed recipes and quantities reload on startup.
- Real Android, phone and browser checks are still required for layouts,
  persistence, keyboard behavior and visual overflow.
- The app should be fully restarted after adding keyboard handlers or changing
  startup persistence behavior.

Before marking a task complete, record exactly what was analyzed, tested and
checked manually.

## Requirements

- Flutter SDK and a compatible Dart SDK. The package declares Dart `^3.13.5`.
- Android, Chrome or another supported platform/emulator for manual checks.
- No additional package may be installed without approval.

## Run locally

From the repository root:

```powershell
flutter pub get
flutter run
```

Choose a device or browser when Flutter prompts. If dependencies are already
installed, `flutter run` can be used directly.

Stop the running app with `q` in the Flutter terminal or by closing the
emulator/device process.

## Verification

Run the full checks:

```powershell
flutter analyze
flutter test
```

Both commands must pass before claiming the code is complete. If the app is
running, use a full restart rather than hot reload when startup code or
keyboard handlers changed.

For a focused behavior, run the smallest relevant test first:

```powershell
flutter test test/<test_file>.dart
```

Never weaken or delete a test to obtain a passing result. If a test or
requirement is ambiguous, stop and ask.

## Manual checks

- With Romanian selected, check a custom recipe and ingredient while logged in
  and logged out. Automated translation tests use `MockClient`; real MyMemory
  network behavior and session-only translations still require a manual check.
  Text over the single-request size limit remains unchanged.
- Restart the app and confirm persisted users, favorites, progress and
  contributed data survive.
- Try the Add Recipe fraction and mixed-fraction forms.
- Check recipe detail quantities and shopping-list quantities.
- Verify arrow-key scrolling on every screen and confirm text fields still
  accept arrow keys.
- Test the app at common phone widths and wide browser widths.
- Check light, dark and large-text layouts that affect existing screens.

## Conventions

- Follow the existing Dart and Flutter style.
- Format Dart source with `dart format`.
- Keep code, comments and commit messages clear and in English unless an
  existing decision specifies otherwise.
- Use descriptive widget, model and utility names that match nearby code.
- Avoid unrelated cleanup in feature or fix changes.
- Make behavior measurable and testable.
- Keep public project documentation synchronized with implemented behavior.

## Workflow

For each change:

1. Read this document and [ARCHITECTURE.md](ARCHITECTURE.md) when relevant.
2. Read [PRODUCT.md](PRODUCT.md) to confirm behavior and scope.
3. Present or update a plan and wait for approval when changing code.
4. Implement the smallest complete change.
5. Update directly related documentation.
6. Run focused tests, then `flutter analyze` and `flutter test`.
7. Report successful and unverified checks separately.

Feature specifications should be represented in `PRODUCT.md` unless a temporary
specification is explicitly requested. Do not create a new docs/specs folder
for routine feature work.

## Hard rules

- Never edit `docs/ai-log.md`.
- Never change or skip a test to make it pass.
- Never add a dependency without approval.
- Never commit secrets or credentials.
- Never claim device behavior was checked unless it was actually checked.

## Current implementation risks

- SharedPreferences is local device storage, not cloud persistence.
- Username-only authentication is not real security or account verification.
- Startup data restoration mutates shared sample data and must remain ordered
  before screens read it.
- Match calculations should avoid recomputing scores for the full recipe list
  multiple times per rebuild.
- Large text, phone widths and keyboard views can expose overflow on dense
  screens.
- Arrow-key handling must remain shared and protect text-editing intent.
