# Decisions

Why things are the way they are. Read this before reopening a decision.
Newest first. One entry per decision; do not rewrite old entries, add a new
one that replaces them.

## Entry format

```
## YYYY-MM-DD: short title
- Decision: what was decided, in one sentence.
- Why: the reason, and what it costs.
- Rejected: the alternatives considered and why they lost.
```

## Entries

## 2026-10-26: Remove old Playwright test files

- Decision: Delete tests and test-results directories containing files from another project.
- Why: Clean slate for fresh Playwright installation and test creation; avoids confusion with old test configurations.
- Rejected: Keeping the old files would mix test suites from different projects and potentially cause conflicts.

## 2026-10-26: Create start page

- Decision: Create start_page.dart in project root with CookLogic welcome screen.
- Why: Provides a basic entry point for the CookLogic app to begin development and testing.
- Rejected: Delaying page creation would stall UI development.

## 2026-10-27: Use Flutter widget tests for StartPage testing

- Decision: Test StartPage using Flutter's native flutter_test framework instead of Playwright.
- Why: flutter_test is designed for Dart widgets, runs faster, and can verify widget behavior, text content, and layout directly; Playwright cannot test .dart files as it only works with web pages (HTML/JS).
- Rejected: Using Playwright to test the compiled web output - it only verifies the canvas renders but cannot access widget text or behavior; using Playwright directly on .dart files - not technically possible.

## 2026-11-02: Remove Playwright completely and use only Flutter tests

- Decision: Delete all Playwright test files and dependencies, using only Flutter's native flutter_test framework.
- Why: Playwright (a web testing tool) cannot test Dart widget behavior directly; flutter_test is purpose-built for Flutter widgets, runs faster, and provides better coverage of widget text, behavior, and layout; eliminates unnecessary JavaScript dependencies and complexity for a pure Flutter/Dart project.
- Rejected: Keeping Playwright for web build verification - the overhead of maintaining Node.js, npm, and Playwright dependencies for a Flutter project isn't justified when flutter_test covers all testing needs; using both frameworks - adds complexity without sufficient benefit for this project scope.

## 2026-11-02: Adopt game-like theme for CookLogic

- Decision: Transform CookLogic into a game with XP, levels, and achievements instead of a standard recipe app.
- Why: Makes the app more engaging and unique; aligns with teacher's request for a "complex" project; provides educational value by demonstrating state management, animations, and custom theming in Flutter.
- Rejected: Simple recipe app without gamification - would be less complex and less impressive for the assignment; using a pre-built game engine - would add unnecessary dependencies and complexity.

## 2026-11-02: Use percentage-based matching algorithm

- Decision: Match recipes to ingredients using percentage-based compatibility (e.g., 75% match = 3 of 4 ingredients available).
- Why: Provides flexible results instead of only exact matches; allows users to see partial matches and understand what's missing; more useful for real-world cooking scenarios.
- Rejected: Exact match only - too restrictive, users would rarely find recipes; binary yes/no matching - doesn't provide helpful feedback on what ingredients are missing.

## 2026-11-02: Organize code by feature with models, utils, screens, widgets directories

- Decision: Use feature-based architecture with separate directories for models, utils, screens, widgets, and theme.
- Why: Improves code organization and maintainability; makes it easier to find and modify code; follows Flutter best practices; scales well as the project grows.
- Rejected: Single directory structure - becomes messy as project grows; package-by-layer (all models together, all screens together) - makes it harder to understand feature boundaries.

## 2026-11-02: Use hardcoded sample data for development

- Decision: Use static sample data (SampleData class) instead of integrating with a real API or database for initial development.
- Why: Allows rapid development and testing without backend dependencies; eliminates need for network permissions and API setup; can be replaced with real data later without changing the UI logic.
- Rejected: Integrating with a real API immediately - would slow down development and add complexity; using Firebase from the start - adds authentication and backend setup overhead.

## 2026-11-02: Use setState and callbacks for state management

- Decision: Use Flutter's built-in setState and callback patterns for managing ingredient selection and recipe matching.
- Why: Simple and appropriate for this project's complexity; no need to add external state management packages (Provider, Riverpod, Bloc); demonstrates understanding of Flutter fundamentals.
- Rejected: Using Provider/Riverpod - adds unnecessary complexity for this use case; using Bloc - overkill for a relatively simple state flow.

## 2026-11-02: Use only Flutter-native tooling for development

- Decision: Use Flutter commands (flutter test) exclusively and remove all Node.js/Playwright dependencies, scripts, and configuration files.
- Why: Flutter/Dart projects don't require Node.js, npm, or Playwright; flutter test provides complete widget testing coverage; eliminates unnecessary dependencies and ~100MB of node_modules space; simplifies the project toolchain.
- Rejected: Keeping bin/check - it runs npm test which doesn't apply to Flutter projects; keeping node_modules - contains Playwright dependencies not needed for Flutter; using both Flutter and Playwright tests - adds complexity without benefit.

## 2026-11-02: Use one scrollable per list page

- Decision: Use a single `CustomScrollView` with sliver-based content and an explicitly controlled, draggable scrollbar on the Ingredients and Recipes pages.

- Why: Nested vertical scroll views caused the scrollbar to attach incorrectly and made scrolling unreliable. A single scroll controller gives the page one clear scroll area; the trade-off is a slightly more involved sliver layout.

- Rejected: Keeping a vertical `ListView` inside a `SingleChildScrollView`—it caused controller/scrollbar errors. Relying on browser CSS scrollbars—behavior and appearance vary by browser.

## 2026-11-11: Refactor screen styling and Flutter APIs

- Decision: Use `withValues(alpha: ...)` for color opacity, update the sort dropdown to `initialValue`, reformat code across several screens, adjust the theme’s scaffold surface, and add a VS Code Java null-analysis setting.
- Why: The commit message cites streamlining color assignments and improving readability.
- Rejected: It was not rejected.

## 2026-11-23: Keep material_ui as the Material library import

- Decision: Keep `package:material_ui/material_ui.dart` as the import for all
  Material widgets and icons, and keep `material_ui` as a direct dependency in
  `pubspec.yaml` (pinned to `^1.11.1`).

- Why: On Flutter 3.50 the SDK itself deprecates `package:flutter/material.dart`
  in favor of `package:material_ui/material_ui.dart` (official commit
  `b959896321d`, "Deprecate design libraries", PR flutter/flutter#192957), and
  `dart fix --apply` migrates imports in that direction. The package is Flutter's
  own Material library republished on pub.dev, so the app gets the identical
  `MaterialApp`, `Icons` class and widgets while staying on the SDK-recommended
  path. Cost: unlike the old SDK-bundled import, it is a pub.dev dependency that
  must be version-pinned and will follow the package's release cadence; `flutter
analyze` only reports zero deprecation notices with this import, not the
  SDK-bundled one.

- Rejected: Migrating back to `package:flutter/material.dart` and dropping the
  dependency (tried first, with approval) — `flutter analyze` then flagged all 10
  files with `deprecated_member_use` errors, and the SDK's `dart fix` tool
  migrated everything back, so it was reversed; silencing the
  `deprecated_member_use` lint in `analysis_options.yaml` — hides a real
  deprecation warning and would fight the SDK's own migration tooling.

## 2026-11-25: Start page adapts with size tiers instead of scrolling

- Decision: The StartPage renders without any scroll view. A LayoutBuilder
  picks from three size tiers (compact / regular / large) that set the logo,
  title, text and chip sizes; a FittedBox scale-down remains only as an
  overflow safety net.
- Why: The scroll bar on small phone screens was reported as wrong for a
  start screen, and a first fix using plain uniform scaling made large
  screens look small and empty.
- Rejected: A single always-scaled design (bad on large screens) and a
  separate compact vs. large layout duplication with breakpoints duplicating
  whole widgets (harder to maintain than one tiered size table).

## 2026-11-25: Defer the OS text-scale cap on the start page

- Decision: The StartPage does not yet clamp the system text-scaling factor
  (textScaler), so OS accessibility font sizes can push content larger than
  the design assumes.
- Why: The user did not confirm the cap when offered, so it was not
  implemented without a clear need; the layout still has the FittedBox
  scale-down as an overflow safety net, which limits the visible damage to
  content being scaled down rather than an overflow error. Cost: users with
  very large installed font sizes may see a smaller-than-expected start page.
- Rejected: Clamping textScaler to 1.0–1.3 now — it was offered and skipped in
  the same session; silently applying it — an accessibility-related setting
  should be an explicit decision, not agent-imposed.

## 2026-11-26: Use stateful widget for real-time ingredient substitution

- Decision: Implement ingredient substitution using a StatefulWidget that tracks selected substitutes in local state and updates the recipe display dynamically on the same page.

- Why: Provides immediate visual feedback without page navigation; users can try multiple substitutes and see the impact instantly (match percentage, ingredient status, modified instructions); keeps the implementation simple using Flutter's built-in setState without external dependencies.

- Rejected: Navigating back to ingredients after each substitution - breaks the discovery flow and forces extra clicks; using Provider/Riverpod for state - adds unnecessary complexity for this contained feature; server-side substitution - requires backend and network calls for a client-side feature. Not implemented though, its a good idea for future work.

## 2026-11-26: Verify substitutes online and drop conditional-only swaps

- Decision: All entries in IngredientSubstitutes.\_substitutionMap were
  verified online (21 web searches against AllRecipes, The Spruce Eats, Taste
  of Home, King Arthur Baking, Food Network), and only substitutes valid as
  direct swaps remain; the six misleading entries and five misleading
  individual substitutes were deleted.
- Why: The app shows only substitute names, with no way to display ratio or
  context caveats, so a substitute that works "only at 1/4 dose with acid"
  (baking_powder→baking_soda) or "thickening only" (flour→corn_starch) would
  mislead users into recipe-breaking swaps. Cost: some genuinely useful
  substitution options were lost (e.g., cheese has no substitutes at all
  now), and ingredients like baking powder, flour, cheese, paprika, pepper,
  and salt no longer appear in the substitution feature.
- Rejected: Keeping conditional entries and adding visible caveat notes in
  the substitute chips UI — offered and declined for simplicity; it also
  required map-to-UI changes well beyond a data fix. Keeping the map
  unchanged — a direct 1:1 swap with baking soda or corn starch for flour
  can ruin or fail a recipe, which is worse than offering no substitute.
  Nothing was removed on the agent's judgment alone: every removal was in
  the verification table shown to me before I picked option 1.

## 2026-11-26: Space out shopping list ingredient groups

- Decision: In the recipe detail screen's Shopping List, each missing
  ingredient block (chip plus its "Can substitute:" substitute row) gets
  12px of space below it, and the gap between a chip and its substitute row
  is 10px instead of 8px.
- Why: I sent a screenshot showing the ingredient groups sitting flush
  against each other, which read as one cramped block; the spacing separates
  each ingredient from the next while keeping the chip visually tied to its
  substitute row. Cost: none beyond slightly more vertical space per
  ingredient in a scrollable section.
- Rejected: Larger spacing values — the agent proposed specific pixel values
  (12px between groups, 10px chip-to-substitutes) up front, and I approved
  them without requesting a change; a redesign of the section (e.g., cards or
  caveat text per substitute) — out of scope, the request was spacing only
  and the earlier decision to keep substitute-name-only chips stands.

## 2026-11-26: Upgrade AGP and Gradle to Flutter SDK's minimum versions

- Decision: Bump the Android Gradle Plugin to 9.1.1
  (`android/settings.gradle.kts`) and the Gradle wrapper to 9.5.0
  (`android/gradle/wrapper/gradle-wrapper.properties`) so builds pass the
  updated Flutter SDK's validation.
- Why: The updated Flutter SDK requires AGP >= 9.1.1 and will drop support
  for Gradle < 9.5.0, so `flutter build apk` failed before the change.
  Cost: the first build after the bump downloads the new Gradle distribution
  (~few extra minutes) and pulled in Android SDK Platform 35 and CMake 3.22.1;
  the project is now coupled to the SDK's current minimums instead of old
  known-good versions.
- Rejected: Passing `--android-skip-build-dependency-validation` — only
  bypasses the check and the Gradle warning still stands, so the failure
  would come back; upgrading to newer-than-minimum versions — the minimums
  already satisfy the SDK, and higher versions risk new incompatibilities
  without a reason.

## 2026-11-27: Implement username-only user authentication and recipe contribution

- Decision: Implement a username-only authentication system where users can log in with just a username, add new recipes, and automatically expand the global ingredient list with any new ingredients they include.

- Why: Provides a simple, low-friction way for users to contribute recipes to the app without requiring complex authentication; SharedPreferences offers local storage without backend dependencies; automatic ingredient addition with plural/singular matching (via `_normalizeIngredientName` and `_pluralMap`) ensures the ingredient database grows organically as users add recipes.

- Rejected: Full authentication with passwords/email - adds unnecessary complexity for a local-first app; Firebase/backend storage - introduces server dependencies and network requirements; requiring users to manually add ingredients before using them in recipes - breaks the workflow and discourages contribution; server-side ingredient validation - requires backend infrastructure.

## 2026-11-27: Profile back arrow always lands on the Recipes tab

- Decision: The profile screen gets a leading back-arrow button that pops
  back to the main screens and switches them to the Recipes tab; when the
  profile was opened straight after login (empty navigation stack below), it
  rebuilds the main screens on the Recipes tab instead of popping, and the
  Android system back button goes through the same logic (PopScope).
- Why: The user wanted a way back to the recipes while staying logged in, and
  LoginScreen clears the whole route stack after login, so a plain pop there
  showed a blank white screen. Cost: main.dart's IngredientsPage now reads an
  optional int route argument for the starting tab, which is one more thing
  to know about when touching navigation.
- Rejected: Just popping back without a tab switch (loses the Recipes-tab
  requirement when the profile was opened from the Ingredients tab); making
  LoginScreen keep the main screens in the stack instead of clearing them —
  a wider navigation change beyond the reported bug.

## 2026-11-27: Login registers the user in all_users and as current user

- Decision: Add `UserStorage.loginUser`, which saves the user, upserts them
  into the `all_users` list, and stores their ID as the current user;
  LoginScreen calls it instead of the bare `saveUser`, and profile-screen
  saves use it too so the stored list stays in sync.
- Why: The person icon checks `getAllUsers()` to skip the login screen, but
  `saveUser` never wrote to `all_users`, so every profile press re-asked for
  the username and created a duplicate user (losing the recipe list). Cost:
  user data is now written in two places (single key and list) that
  `loginUser` must keep consistent.
- Rejected: Relying on `current_user_id` alone — `getAllUsers()` would still
  be empty and other flows could not find users; changing logout to keep the
  account (offered by the agent) — declined, logout still deletes the
  account, so a logged-out user signs up fresh.

## 2026-11-27: Cap contributed recipes at 5 per user; profile delete is profile-only

- Decision: A user can contribute at most 5 recipes (the + button blocks with
  a SnackBar at the cap, so there is no path above 5), and each profile
  recipe card has a delete icon with a confirmation dialog that removes the
  recipe only from the user's `recipeIds`.
- Why: The user wanted a clear contribution limit, and deletion had to free
  profile slots without touching shared data: the recipe stays in
  `SampleData.recipes` (still on the Recipes screen) and its ingredients stay
  on the Ingredients screen. Cost: a deleted recipe remains visible to
  everyone on the Recipes screen even though its author removed it from
  their profile, which may look inconsistent.
- Rejected: Deleting the recipe from `SampleData.recipes` too — explicitly
  against the requirement that recipes and ingredients stay on their screens;
  deleting without confirmation — offered and declined in favor of a dialog;
  enforcing the cap inside AddRecipeScreen instead of the + button — blocking
  before opening the form gives a simpler, earlier message.

## 2026-11-28: Ingredient quantities as per-recipe strings; structured input in the contribution form

- Decision: Every recipe can carry an `ingredientQuantities` map on the
  `Recipe` model (ingredient ID -> quantity string like "2 tbsp", "6 pieces",
  "1/2 cup"), all 18 sample recipes got web-researched quantities scaled to
  their serving count, the Add Recipe form collects quantities as an amount
  box plus a unit dropdown (pieces, tsp, tbsp, cup, ml, l, g, kg, pinch,
  clove, slice, to taste), and the recipe detail screen shows "Name —
  quantity" on each ingredient and in the shopping list chips.
- Why: A recipe that only lists ingredient names cannot be actually cooked,
  which was the user's request ("2 spoons or 6 pieces or 4 cups"). Strings
  keep the model and the UI simple, serialize straight into the existing
  SharedPreferences JSON, and the key is optional in `fromJson`, so recipes
  saved before the feature still load unchanged. Cost: quantities cannot be
  converted or scaled between units or serving counts (the app displays the
  stored string as-is); the 18 sample recipes' amounts are standard cookbook
  quantities found online, not taste-checked; the Add Recipe ingredient card
  grew a second row, making the form taller.
- Rejected: One free-text quantity field per ingredient — the user was
  offered both and picked "number box + unit list" for clean, typo-free
  input; a structured numeric amount with a unit enum and conversion math —
  overkill for a recipe app with no scaling feature, and it would complicate
  JSON storage for no current benefit; asking the user to add quantities to
  the existing recipes by hand — the user explicitly asked the agent to look
  them up on the internet instead; blocking the save when an amount is
  empty — an ingredient without a quantity ("to taste", or simply omitted)
  is still valid, so the map just skips it.

## 2026-11-28: Real per-user favorites with no cap

- Decision: The bookmark button on the recipe detail screen actually saves:
  the logged-in user's favorite recipe IDs are stored in SharedPreferences
  under `favorites_<userId>` (new `FavoritesStorage`), tapping toggles
  favorite on/off with the icon switching filled/empty, the profile screen
  gains a Favorites section listing the saved recipes, and there is no limit
  on how many recipes can be favorited.
- Why: The button previously only showed a SnackBar claiming the recipe was
  saved while writing nothing anywhere — a lying interface worse than no
  button, since the user trusts it and later finds no favorites list. A
  per-user keyed list matches the existing `game_progress_<userId>` /
  `contributed_recipes` pattern, so each username keeps its own bookmarks
  and they survive restarts. Cost: one more SharedPreferences key per user;
  a favorite of a recipe that later disappears from the catalog would dangle
  (mitigated: contributed recipes are never deleted from the shared list, so
  no current path creates a dangling favorite).
- Rejected: Keeping the placeholder button with an honest "coming soon"
  label — the user preferred making it real, and the storage pattern already
  existed, so the feature was cheap; a limit on favorites like the
  5-recipe contribution cap — offered as the question, and rejected by the
  user: the cap exists because contributions add shared content (recipes and
  ingredients for everyone), while a favorite is a personal bookmark that
  adds nothing shared, so a full-favorites blocker would be arbitrary;
  storing favorites inside the User model (`favoriteRecipeIds`) — user data
  is written in several places (`loginUser`, profile saves), so coupling the
  bookmark list to it risks profile or logout writes wiping favorites;
  separate add/remove buttons with a confirmation dialog for un-favoriting —
  a single reversible toggle is simpler and un-deleting is one tap away,
  unlike deleting a contributed recipe.

## 2026-11-27: Preserve accounts and favorites on logout

- Decision: Logging out ends the active session but preserves the saved account; logging in again with the same username restores that account and its favorites.
- Why: Deleting the account on logout changed its ID and made ID-keyed favorites inaccessible. The trade-off is that account data remains on the device, and username-only login does not protect it with a password.
- Rejected: Deleting the account on logout, which was the previous decision but lost access to saved data; automatically reopening the first saved profile after logout, which bypassed login and did not restore the active session.

## 2026-12-03: Deploy to GitHub Pages with a full build workflow and a repo-name base-href

- Decision: Replace the upload-only `static.yml` with a complete pipeline in
  `.github/workflows/build_flutter_web.yml` (checkout, Flutter setup, pub
  get, analyze, test, `flutter build web --base-href /cooklogic/`, upload,
  deploy), so every push to main builds the app and deploys it to
  `https://sidoniabacter.github.io/cooklogic/`.
- Why: The old workflow uploaded `./build/web` without ever building it, so
  nothing deployable existed, and the first working build used the default
  base href `/`, so the browser looked for `flutter_bootstrap.js` and
  `manifest.json` at the site root and got 404s — the blank-page symptom.
  Project repositories are served under `/<repo-name>/`, and the repository
  is named `cooklogic` (not `flutter_application_cooklogic`, the local
  folder name, which the first fix wrongly used). Cost: the repo name is
  hardcoded in the workflow, so renaming the repository breaks the site
  silently until the href is updated; and analyze/test now gate every
  deployment, so a failing test stops the site from updating.
- Rejected: Keeping `static.yml` alongside the new workflow — both deploy to
  Pages and the last one to finish wins, making failures impossible to
  attribute; moving the project to a `username.github.io` repository so the
  default base href works — that requires a special repo rename we do not
  control and serves only one site per account; patching the built
  `index.html` by hand instead of using `--base-href` — the flag is the
  supported way and survives rebuilds, while a hand edit would be lost on
  every build. A "No artifacts named github-pages were found" failure in one
  deploy step (run #6) was diagnosed as a transient GitHub artifact-service
  glitch, not a workflow problem — all steps including the upload reported
  success — and was handled by re-running the failed job rather than
  changing the workflow.

## 2026-12-03: Arrow keys scroll every screen through one shared mixin

- Decision: All arrow-key scrolling lives in one shared mixin,
  `lib/widgets/arrow_key_scrolling.dart` (`ArrowKeyScrolling`), applied to
  every screen in the app — including the Add Recipe and Login forms — with
  a global HardwareKeyboard handler, per-key controller mapping, and
  guards that decide which arrows go where.
- Why: The handler had been proven on the ingredients screen (screen-level
  focus approaches silently lost focus to other widgets, so global
  handling is the only reliable path); copying it into seven screens would
  have meant seven copies to keep in sync. The mixin centralizes the
  guards: hidden IndexedStack tabs (`isActive`), covered pushed routes
  (`ModalRoute.isCurrent`), a flag-based typing guard for screens that bind
  their search field, and an automatic check for unbound forms that hands
  the arrows to the text cursor whenever the primary focus sits inside an
  EditableText. Cost: every screen must remember to register/unregister in
  initState/dispose and map its scrollable's controller; two
  StatelessWidget screens (Achievements, StartPage) had to be converted to
  StatefulWidget to use the mixin; a key event consumed by a bound screen
  suppresses Flutter's default arrow-key focus traversal.
- Rejected: Leaving the forms (Add Recipe, Login) out — my first plan, but
  I asked to put the mixin everywhere; done instead via the automatic
  EditableText check so typing is never disturbed. Applying that same
  blanket focus check to screens with a bound field (Ingredients, Recipes
  search) — one existing test caught the regression: their field can
  retain primary focus after tapping elsewhere (e.g. onto a chip) and the
  arrows must scroll again then, so those screens keep the more precise
  flag guard. Copying the handler into each screen instead of a mixin —
  duplication of the guard logic across seven screens with drift risk.

## 2026-12-07: No admin account or bulk-delete mechanism for stored recipes and ingredients

- Decision: The app gets no admin account, no moderation role, and no
  bulk-delete/cleanup mechanism for the stored recipes and ingredients —
  all three list pages (recipes, ingredients, favorites) are left without
  any capacity management beyond what already exists (the 5-recipe
  contribution cap per user and user-initiated deletes of their own
  contributed recipes).
- Why: I asked how "full" the pages can get and whether space must be
  freed. The code check showed the pages render with lazy builder lists
  (SliverChildBuilderDelegate / ListView), so they never fill up — they
  just scroll — and storage is SharedPreferences, where thousands of small
  text records use only a few MB, far below any practical limit. Cost:
  contributed content persists forever by design (contributed recipes and
  ingredients reload at startup), so there is no automatic expiry and no
  way for anyone to remove other people's items; a real cleanup, if ever
  wanted, means clearing app data or reinstalling, which wipes everything
  for all users on the device.
- Rejected: An admin account with rights to delete ingredients or other
  users' recipes — unnecessary for the current single-device scale and it
  would add a new account type, permissions logic, and UI for a problem
  that storage-wise cannot occur; a periodic auto-cleanup of old or
  orphaned items — contributed content surviving restarts is intentional
  (the 2026-11-28 persistence fix exists for that), so auto-deletion would
  undo it; raising or removing the 5-recipe contribution cap as part of
  this — left unchanged, it caps shared content creation, not page
  capacity, and is already a settled decision from 2026-11-27.

## 2026-12-08: Fraction quantities accepted in the Add Recipe form

- Decision: The Amount box accepts plain numbers (2, 0.5, 0,5), fractions
  (1/3) and mixed numbers (1 1/3), validated with a friendly error message,
  and uses the full keyboard so "/" is typeable on phones; amounts are still
  saved as typed strings.
- Why: Cooks write quantities as fractions, and the numeric keyboard had no
  "/" key, so fractions were impossible to enter on phones. Cost: typing a
  plain number takes one extra tap to reach the digit row.
- Rejected: Keeping the numeric keyboard — blocks fractions on phones;
  converting fractions to decimals on save — loses the familiar cooking
  format and adds math the display doesn't need.

## 2026-12-15: Compute recipe match scores once per rebuild with Set lookups

- Decision: The recipes screen computes every recipe's match percentage in
  one pass per rebuild (RecipeMatcher.calculateMatchPercentages, with the
  user's ingredient IDs converted to a Set once and looked up via
  Recipe.calculateMatchPercentageFromSet), and filtering, sorting, the stats
  banner and the visible cards all reuse those precomputed scores instead of
  recalculating them.
- Why: The old build path recomputed each recipe's score 3-4 times per
  rebuild (once for filtering, twice per sort comparison, again in
  getMatchingStats, again on each card) and each calculation scanned the
  selected-ingredients List per required ingredient — invisible at 18
  recipes, but tens of millions of string comparisons per keystroke at the
  10,000-recipe target set on 2026-12-07, causing visible typing lag. Cost:
  one Map<Recipe, double> held per rebuild, and new RecipeMatcher/Recipe
  methods alongside the old list-based ones, which stay for single-shot
  callers like the recipe detail screen.
- Rejected: Debouncing the search field — hides the lag instead of removing
  it and adds input delay; caching scores between rebuilds keyed on the
  selected ingredients — saves little since one pass is already cheap, and
  cache invalidation adds a real bug risk when SampleData changes; replacing
  calculateMatchPercentage's List signature with a Set everywhere — would
  ripple through every caller for no behavior change, so the Set path was
  added alongside and the List version now delegates to it.

# 2026-12-15: Use Romanian comments throughout lib/

- Decision: Write comments for functions and widgets in lib/ in Romanian, despite the existing English convention in docs/conventions.md.
- Why: This makes the code documentation clearer for Romanian-speaking maintainers. The cost is temporarily overriding the project's documented English convention and increasing the amount of bilingual documentation in the repository.
- Rejected: Keeping comments entirely in English — it was not the preference explicitly chosen for this task. Leaving the comments unchanged — the existing request to document every function and widget would remain unresolved.

# 2026-12-15: Consolidate canonical project documentation

- Decision: Use docs/PRODUCT.md, docs/ARCHITECTURE.md, and docs/IMPLEMENTATION.md as the three canonical project documents, while keeping AGENTS.md, CLINE.md, MISTRAL.md, ANTIGRAVITY.md, README.md, docs/decisions.md, docs/ai-log.md, and .agents/skills/.
- Why: A smaller documentation structure separates product requirements, technical architecture, and implementation workflow while reducing duplicated or scattered guidance. The trade-off is that older, specialized documents must be migrated and maintained in consolidated sections.
- Rejected: Keeping every existing documentation file separate in docs/, because it increases navigation overhead and leaves overlapping instructions. Keeping docs/specs/ for routine feature specifications was also rejected in favor of documenting behavior in docs/PRODUCT.md.

## 2026-12-15: Move start_page.dart into lib/screens/

- Decision: Move `lib/start_page.dart` to `lib/screens/start_page.dart` and
  update its three referencing imports (`lib/main.dart`,
  `test/start_page_test.dart`, `test/widget_test.dart`) plus the moved file's
  own relative imports (`../theme/game_theme.dart`,
  `../widgets/arrow_key_scrolling.dart`), so every screen lives in
  `lib/screens/` and every shared widget in `lib/widgets/`.
- Why: The project already follows the separate screens/widgets organization
  (models, utils, screens, widgets, theme, data directories), but the start
  page was still loose in the `lib/` root from its 2026-10-26 creation,
  making it the only file outside the established structure. Cost: none
  beyond the import updates — no behavior changed, confirmed by a clean
  `flutter analyze` and the full 90-test suite passing; the 2026-10-26
  decision entry that says the start page is in the project root is now
  outdated by this entry.
- Rejected: Restructuring further to mirror the emogillion project exactly
  (renaming `utils/` to `logic/`, adding a `common/` folder, splitting
  `app.dart` out of `main.dart`) — declined as unnecessary churn when the
  existing folder layout already serves the same purpose; leaving
  `start_page.dart` in the `lib/` root — rejected because it contradicted
  the otherwise consistent screens/widgets split.

## 2026-12-15: Specify anti-goals and empty states for every screen in PRODUCT.md

- Decision: docs/PRODUCT.md gained an "Anti-goals" section (shared-content
  deletion, fake saves, login walls on browsing, text-editing intent,
  misleading substitutes, data loss, blank screens) and an "Empty states"
  section defining, per screen and for the shared game header, what the user
  sees when its data source is empty — both inserted additively so the
  existing Goals, Non-goals, User flow and Main screens sections were left
  byte-for-byte unchanged.
- Why: The product document described happy-path behavior only; anti-goals
  pin down the failure modes the project already decided against (e.g. the
  fake bookmark button, the misleading substitutes) as hard "never" rules,
  and empty states make the no-data/no-results behavior of all eight screens
  checkable. Cost: most empty-state entries are written as requirements
  derived from decisions.md, not verified against the running app, and two
  first drafts had to be corrected after a code check (Recipe Detail has no
  missing-recipe state because the resolved Recipe object is passed
  directly; Profile is never reached logged out because the person icon
  routes to /login) — so the section can drift from actual behavior until
  the states are tested.
- Rejected: Rewriting or reflowing the existing Goals/Non-goals/User flow
  sections while adding the new ones — declined to avoid contradicting or
  disturbing already-settled content; putting the specification in a
  separate spec file — already rejected by the 2026-12-15 consolidation
  decision that made PRODUCT.md the single home for behavior specs; marking
  every empty-state entry as "implemented" — rejected because only some
  states were verified in code, and the log must not claim unverified
  behavior.

## 2026-12-15: Add app-wide one-shot animations with SDK-only widgets

- Decision: Add polish animations across the app using only Flutter's built-in
  APIs — new shared widgets in `lib/widgets/animations.dart`
  (`StaggeredEntrance`, `PressableScale`, `PopOnChange`), an app-wide
  `pageTransitionsTheme` in `GameTheme`, staggered slide-in entrances on the
  Start, Ingredients, Recipes, Achievements and Login screens, an animated XP
  bar plus points/ingredient-count pops and an animated achievement banner in
  `GameHeader`, a favorite-icon pop and a press-scaled FAB on Recipe Detail —
  with stagger delays implemented inside the animation controller (an
  `Interval`), never with timers.
- Why: The user asked for the app to "look interesting", and the only existing
  animation was one `AnimatedContainer` in the ingredients list. Centralizing
  the animations in one widgets file keeps the screens from each carrying
  animation plumbing, and controller-internal delays mean `pumpAndSettle` in
  the test suite always pumps to a settled state with no leftover timers. The
  change also fixed a latent header bug: the XP progress bar was a fixed
  `200 * progress` px inside a full-width bar, so it could never reach the
  right edge on wide screens; it now fills a fraction of the bar. Cost: no
  visual verification on a real device yet (only `flutter analyze` clean and
  all 90 tests passing), and the entrance offsets/scale effects are small
  design parameters that may need tuning after a hands-on look.
- Rejected: Fade-in entrances for tappable content — a child at opacity 0 is
  not hit-testable, and existing tests tap widgets (PLAY NOW, bookmark) right
  after pumping, so entrances are slide-only; looping/infinite animations
  (pulsing logo, shimmer) — they never settle and would hang `pumpAndSettle`
  in `arrow_key_scroll_pages_test`, `category_bar_keyboard_test` and
  `favorites_test`; a third-party animation package (e.g. flutter_animate) —
  dependencies require explicit approval and the SDK's animation primitives
  covered every effect needed; longer/flashier cascades — durations were kept
  at 120–450 ms so the app stays responsive.

## 2026-12-15: Kitchen rank colors change with player level

- Decision: Centralize all decorative colors in GameTheme and switch the palette through five rank tiers as the player levels up (Sunset Orange levels 1-4, Basil & Herb 5-9, Tomato Harvest 10-19, Ceramic Tile 20-29, Saffron Gold 30+).
- Why: Gives visible long-term progression reward without new screens; tier 1 is byte-identical to the previous orange look, so nothing changes for new players. Costs one static palette lookup per rebuild and a listener in main.dart.
- Rejected: A per-widget Theme inherited widget (bigger refactor of every screen for the same effect); dark palettes (the user dislikes dark colors); letting semantic colors (match-percentage scale, delete icons, warnings) change with the rank, because those meanings must stay recognizable.

## 2026-12-15: Kitchen rank colors change with player level

- Decision: Centralize all decorative colors in GameTheme and switch the palette through five rank tiers as the player levels up (Sunset Orange levels 1-4, Basil & Herb 5-9, Tomato Harvest 10-19, Ceramic Tile 20-29, Saffron Gold 30+).
- Why: Gives visible long-term progression reward without new screens; tier 1 is byte-identical to the previous orange look, so nothing changes for new players. Costs one static palette lookup per rebuild and a listener in main.dart.
- Rejected: A per-widget Theme inherited widget (bigger refactor of every screen for the same effect); dark palettes (the user dislikes dark colors); letting semantic colors (match-percentage scale, delete icons, warnings) change with the rank, because those meanings must stay recognizable.

## 2026-12-15: Kitchen rank colors change with player level

- Decision: Centralize all decorative colors in GameTheme and switch the palette through five rank tiers as the player levels up (Sunset Orange levels 1-4, Basil & Herb 5-9, Tomato Harvest 10-19, Ceramic Tile 20-29, Saffron Gold 30+).
- Why: Gives a visible long-term progression reward without new screens or new dependencies; the palette is defined once per tier in one file, so future color changes are one-line edits. Costs a static palette lookup per rebuild and one listener in main.dart.
- Rejected: A per-widget inherited Theme (bigger refactor of every screen for the same effect); dark palettes (the user dislikes dark colors); olive tones (rejected during palette selection); a manual color toggle (the rank must follow the saved level only); letting semantic colors (match-percentage scale, delete icons, missing-ingredient warnings) change with the rank, because those meanings must stay recognizable. Tier 1 was first spec'd with a gold accent, but the user chose gold #FFD54F explicitly over keeping the current red, so the spec and code now agree.

## 2026-12-17: Visual fridge with magnets and a use-it-up filter

- Decision: The Ingredients screen gains a drawn visual fridge that mirrors
  the live selection on three shelves (tap an item to remove it, hold it to
  jump to the Recipes screen filtered to "cooking with" that ingredient,
  unlocked achievements render as magnets), and the Recipes screen shows a
  "Cooking with: X" banner while that filter is active.
- Why: The plain chip grid gives no spatial feel for the fridge the app
  markets itself on, and the hold-to-cook path answers "what can I actually
  make with this egg right now" in two gestures. Cost: one more widget to
  keep in sync with the selection state, a required new callback on
  IngredientsScreen, and emoji-per-ingredient mapping to maintain for items
  without a category fallback.
- Rejected: Replacing the chip grid with the fridge (the chips remain the
  input surface; the fridge is a read-only mirror); navigating to a separate
  recipes-by-ingredient screen (the in-place filter keeps the flow on one
  screen); animating items between shelves (never settles, breaks
  pumpAndSettle in tests).

## 2026-12-17: Rank-change banner is session-only

- Decision: When a level gain crosses into a new kitchen rank, the game
  header shows a "New kitchen unlocked: <name>" banner, driven by a
  non-persisted announcedRank field on GameState, so it appears only during
  the session in which the change happened.
- Why: The palette change itself is subtle at the moment it happens; the
  banner makes the reward visible without a new screen. Cost: one extra
  GameState field whose lifetime must be understood as in-memory only.
- Rejected: Persisting the flag until the user dismisses it (a stale banner
  would greet every restart); a popup dialog (interrupts play for a purely
  decorative event).

## 2026-12-17: Streak calendar on the Achievements screen

- Decision: The Achievements screen gains a monthly streak calendar (active
  days stamped, today outlined, current and best streak in the header), fed
  by persisted per-user daily-activity records that GameState writes at
  startup for logged-in users.
- Why: Cheap daily-return motivation reusing the existing game_progress
  storage and the app-wide entrance-animation widgets. Cost: the streak only
  updates at app start, so an app left open past midnight does not record
  the new day until the next launch.
- Rejected: A mid-session midnight rollover timer (a permanent timer for a
  once-a-day event, and it never settles in tests); rewarding XP for streaks
  (conflates showing up with playing).

## 2026-12-17: Cook mode instead of a fake points SnackBar

- Decision: The Recipe Detail "Start Cooking!" button opens a full-screen
  cook mode that presents the substitute-adjusted instructions one step at
  a time with a big step card, per-step mm:ss timer and Prev/Next controls;
  it no longer shows a points SnackBar.
- Why: A button that claimed "You earned points!" while a recipe was merely
  opened was a lying interface (the anti-goal the fake bookmark button
  already established). Cost: the step splitting is heuristic — numbered
  instruction strings split cleanly, unusual phrasing falls back to
  sentence splitting.
- Rejected: Awarding XP in cook mode (completion XP already exists and is
  once-per-recipe); keeping the button but making the SnackBar honest
  (worse than making the button real for near-equal effort); a timer that
  starts automatically (a running periodic timer hangs pumpAndSettle in
  tests and starts a countdown nobody asked for).

## 2026-12-17: Receipt-style shopping list view

- Decision: The shopping list can be toggled between the existing chips
  view (with substitutes, the default) and a receipt-style monospace list
  with quantities and perforation styling; the toggle lives in the section
  header.
- Why: The receipt gives a printable-feeling one-glance buy list while the
  chips remain the substitution surface. Cost: one extra widget and a
  toggle state on the detail screen, and the receipt view intentionally
  hides substitutes (they are one toggle away).
- Rejected: Replacing the chips view entirely (would bury the substitution
  feature the app is built around); a share/print action (no export
  requirement exists and platform share sheets are out of scope).

## 2026-12-17: Seasonal accents as fixed decoration on the Start Page

- Decision: A small decorative chip on the Start Page shows the current
  season (spring/summer/autumn/winter icon, fixed color and label) chosen
  by the calendar month, via GameTheme.seasonalAccentFor.
- Why: A cheap "the app is alive" touch that required no new screens or
  dependencies. Cost: the season is calendar-based only, with no
  hemisphere or location awareness, and the chip is untested against real
  device layouts beyond widget tests.
- Rejected: Hooking the accent into the rank palettes (explicitly against
  the settled rank-colors decision — semantic and rank colors must stay
  recognizable and rank-driven); animating the chip in and out on season
  change (a once-per-3-months event nobody will ever see animate).

## 2026-12-17: Chef titles derived from level

- Decision: Show a chef title under the level in the game header, derived
  purely from level ranges (Novice Chopper 1-4, Junior Cook 5-9, Line Cook
  10-19, Sous Chef 20-29, Head Chef 30+).
- Why: Near-zero cost (one pure function in GameState) but big flavor; it
  reinforces progression without any new state to persist. The cost is that
  the title strings are hardcoded in the utility, so renaming a title is a
  code change, not data.
- Rejected: Letting players pick a title - would overlap with the shop's
  cosmetics and could show titles the level does not justify; persisting the
  title as its own saved field - redundant since it is always derivable from
  the level and would risk drifting out of sync.

## 2026-12-17: Coins as a cosmetic-only currency with a small shop

- Decision: Add coins earned on three events only (1 per newly selected
  ingredient, 10 per completed recipe, 25 per achievement), persisted with
  the per-user progress, and a shop screen selling only cosmetics: fridge
  skins, chef hats and a magnet style.
- Why: The header already showed a coin figure, so the currency existed but
  did nothing; a small shop makes it real. The anti-goal is pay-to-win, so
  nothing in the shop touches matching, XP, ranks or semantic colors, and
  the Classic fridge skin stays free and always owned. The header XP badge
  icon changed from the money icon to a star icon so coins remain the only
  money-flavored symbol. Costs: three new optional persistence keys, a
  ValueNotifier repaint path in the header and fridge, and one more screen
  to test.
- Rejected: Coins buying gameplay advantages (extra XP, hints, faster
  timers) - rejected explicitly as pay-to-win; coins buying functional
  items like recipe slots - same anti-goal; spending coins to unequip the
  free Classic skin - would let a player end up in a broken visual state,
  so skins switch and never unequip.

## 2026-12-17: Seasonal spotlight from a static season-to-recipe mapping

- Decision: Give the Start Page's decorative seasonal chip a purpose by
  making it open a SeasonalScreen listing recipes chosen per season via a
  static map in SampleData, with the season key passed as a route argument.
- Why: The chip was purely decorative; the spotlight reuses existing recipe
  detail plumbing and the existing seasonal accent logic, so the cost is
  just the mapping and one list screen.
- Rejected: Computing seasonal recipes by ingredient at match time - would
  couple the spotlight to the match-percentage logic even though these are
  pre-collection recipes with no selection behind them; a full calendar or
  date-range system - overkill for four seasons and sample data.

## 2026-12-17: Sound effects and haptics through a central GameFeedback utility

- Decision: Play a bundled chime (audioplayers) with haptic vibration on
  level-ups, achievement unlocks and perfect matches, all funneled through a
  single GameFeedback utility with a test-event hook.
- Why: Big perceived polish for small effort, and device-only by nature —
  the web build silently skips audio. Centralizing keeps the three trigger
  sites one-line and lets tests observe events without a platform. Cost: one
  new dependency (audioplayers, explicitly approved) and a generated
  placeholder chime asset.
- Rejected: SystemSound.play(SystemSoundType.alert) — zero-dependency and
  considered first, but it can only play the OS alert, not a custom sound;
  triggering feedback from screens for level-ups — would scatter game logic
  into UI, so the events live in GameState where the XP math already is.

## 2026-12-17: Persisted sound toggle and click sounds on all buttons

- Decision: Add a persisted per-user sound setting (default on) toggled by a
  speaker icon in the game header, and play a short quiet click on every
  clickable element — centrally in PressableScale plus explicit call sites
  in the main screens.
- Why: The chime could not be muted, which would eventually annoy players,
  and click feedback makes the interface feel responsive. The header is
  where the coin badge already lives, so the control stays next to what it
  silences. Costs: one more optional persistence key, two bundled audio
  assets, and tap calls scattered across several screens.
- Rejected: A global pointer Listener on MaterialApp — it would also click
  on every scroll-start and drag; putting the toggle in the shop — it is a
  setting, not a cosmetic; vibrating on clicks — too heavy for routine taps.

## 2026-12-17: Center the ingredient list inside the shopping receipt

- Decision: The receipt view's ingredient rows render as a centered block
  (Center + ConstrainedBox, 420px max width) inside the full-width receipt
  card, with names kept left-aligned and quantities right-aligned within
  that block.
- Why: The receipt stretches the full screen width, so on wide windows each
  row's name sat at the far left edge and its quantity at the far right,
  connected by empty space — a screenshot showed "1. Salt" and "to taste" at
  opposite ends of the card. A centered narrow block reads like the text of
  a real paper receipt and keeps the quantities visually grouped. Cost: the
  420px width is a hand-picked constant that may need tuning on very wide
  or very narrow screens, and the centered layout is not pinned by any test
  (the receipt tests still pass but assert nothing about centering).
- Rejected: Centering each line's text separately (`textAlign: center` per
  row) — the quantities would no longer line up with each other, which was
  the point of the table-like rows; making the whole receipt card narrower
  — the wide perforation dot rows are part of the receipt look and were not
  requested to change; aligning names and quantities into a dotted-leader
  line (name .... quantity) — beyond the request, which was centering only.

## 2026-12-21: Simplify EN/RO localization for user content

- Decision: Keep built-in UI and catalog translations in the existing local Romanian dictionary, preserve user-entered source text, and use lightweight MyMemory requests for user-added ingredients, recipes and quantities in the selected language.
- Why: This covers built-in content, favorites and custom contributions without persistent translation storage or chunking. Cost: translations are session-only and may be fetched again after restart; failures and text over 500 UTF-8 bytes remain in the original language; Romanian detection uses diacritics and common words; user text is sent to MyMemory with rate-limit and privacy trade-offs.
- Rejected: Persistent SharedPreferences caching with chunking and request lifecycle machinery — too much complexity for the approved requirement; rewriting Romanian input to English on save — would change the user's saved source text; dictionary-only handling of arbitrary user content — it cannot translate text not already listed; automatically translating every missing UI string — unnecessary network requests for built-in UI already covered by the dictionary.

## 2026-12-21: Ship a debug-signed release APK as version 0.1.0+1

- Decision: Build and distribute the release APK signed with the debug
  keystore, named from the current uncommitted pubspec.yaml version
  0.1.0+1 (dist/CookLogic_0.1.0+1_android_release.apk), instead of
  blocking the release on release signing or a version correction.
- Why: The release build succeeded and the APK was needed now for
  sideloading/testing; no release keystore is configured, and the committed
  pubspec said 1.0.0+1 while the working tree said 0.1.0+1. Cost: the APK
  is not Play Store ready (debug signature), and its version does not
  match the last committed version — both must be fixed before any public
  distribution.
- Rejected: Stopping to configure a proper release keystore/signing config
  first — declined with "Build anyway", acceptable for sideload and
  testing; holding the build until pubspec.yaml is corrected back to
  1.0.0+1 — declined with "Use 0.1.0+1 as-is", keeping your uncommitted
  version change untouched.

## 2026-12-21: Romanian comments extended to lib/ and test/, with full documentation

- Decision: All Dart files in lib/ and test/ now carry Romanian comments: existing English // and /// comments were translated, and every class, named function and widget (including private helpers) gained a /// doc comment in Romanian. This extends the 2026-12-15 decision, which covered lib/ only.
- Why: Consistent documentation for Romanian-speaking maintainers across the whole codebase, tests included. Cost: a large one-time comments-only diff across 56 files, and every future contribution must keep comments in Romanian; pre-existing dart format drift was left untouched to avoid changing code lines.
- Rejected: lib/ only (the 2026-12-15 scope) — the user explicitly asked for lib/ and test/; translating existing comments only — the user chose translate + document all; running dart format repo-wide — it would reformat pre-existing drift and touch code beyond comments.

## 2026-12-22: Generate bulk\_ recipes procedurally to reach 10,000 total

- Decision: Keep the 118 existing recipes (including the locked 100 `catalog_`
  recipes) untouched and add 9,882 procedurally generated `bulk_` recipes
  (seeded `Random`, templates over existing ingredients) so `SampleData.recipes`
  totals exactly 10,000; `bulk_` IDs count as built-in through a prefix check in
  `isBuiltInRecipe`, so Romanian uses the synchronous dictionary and falls back
  to English instead of triggering MyMemory requests.
- Why: `expanded_catalog_test.dart` locks `catalog_` at exactly 100 and may not
  be changed or skipped (hard rule), while the 10,000-recipe target (referenced
  in the 2026-12-15 scoring decision) must be reached without new dependencies.
  Cost: generated recipes have template-like titles and instructions, no
  Romanian translations (they stay English), and ~9,882 extra recipes increase
  per-rebuild match-scoring work, mitigated by the 2026-12-15 single-pass Set
  lookups.
- Rejected: Adding `catalog_` recipes — would break the locked 100-recipe test;
  writing 10,000 literal entries — unmaintainable source; translating `bulk_`
  content via MyMemory — ~10,000 network requests; changing or skipping the
  locked test — forbidden by the hard rules; adding conditional swaps (brown
  sugar ↔ white sugar, flour → corn starch) — verified not direct 1:1, excluded
  per the 2026-11-26 substitute decision.

## 2026-12-22: Rank-colored fridge skins stay equippable after rank-up

- Decision: Add Sunset Orange (150 coins), Tomato Red (200) and Saffron Gold
  (250) fridge skins to the shop with fixed rank-palette colors, so every rank
  look can be bought and equipped at any level; Classic remains free and keeps
  following the active rank palette.
- Why: Classic has no fixed colors, so after leveling past Sunset Orange
  (levels 1-4) the fridge changed with the new rank and the orange look was no
  longer available anywhere in the shop. Mint and Sky already covered the green
  and blue rank looks. Cost: three new shop items and color entries; the
  Classic fridge still changes color with your level by design.
- Rejected: Making Classic a fixed orange — would remove the fridge's
  rank-based color progression; rank-gating purchases — would lock lower-rank
  skins instead of keeping them available; duplicating Mint/Sky as new rank
  items — they already match Basil & Herb and Ceramic Tile.
