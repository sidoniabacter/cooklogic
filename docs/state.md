# State

The agent reads this file first, in every session. Keep it short and current:
it replaces "what were we doing?" at the start of each conversation.

Update it at the end of a work session. Delete what is finished.

## In progress

- Recipe matching performance fix (implemented, uncommitted): the recipes
  screen used to recompute every recipe's match percentage 3-4 times per
  rebuild (filter, sort comparator per comparison, stats banner, each card),
  each time scanning the selected-ingredient List — fine at 18 recipes,
  seconds of jank per keystroke at the 10k-recipe target. Now
  RecipeMatcher.calculateMatchPercentages computes all scores in one pass
  (user ingredients converted to a Set once, Recipe.calculateMatchPercentageFromSet
  does O(1) lookups), findMatchingRecipesFromScores filters+sorts from those
  scores, getMatchingStatsFromScores derives the banner stats from them, and
  the SliverList cards read matchScores[recipe]. Old list-based methods kept
  for the other callers (recipe detail screen calls once per view).
  New tests in test/recipe_matcher_scores_test.dart (6 tests: score equality
  with the legacy path, identical sort order at thresholds 0.0-1.0,
  threshold filtering, stats equality, empty-list handling).
  flutter analyze: no issues. flutter test: 90/90. Device check pending:
  recipes screen behaves as before (scores, order, stats banner) with many
  selected ingredients.

- Fraction quantities in the Add Recipe form (implemented, uncommitted): the
  Amount box now uses the full keyboard (the numeric keyboard has no "/" key,
  so fractions were untypeable on phones), a validator accepts plain numbers
  (2, 0.5, 0,5), fractions (1/3) and mixed numbers (1 1/3),
  rejects anything else including a 0 denominator, and shows a friendly error;
  hint text is "e.g., 2 or 1/3". Amount is still saved as typed (string-based
  quantities decision stands). Validator is the public top-level
  `validateQuantityAmount` in add_recipe_screen.dart, unit-tested in
  test/recipe_quantities_test.dart (8 new tests). flutter analyze: no issues.
  flutter test: 84/84. Device check complete on an Android API 37 phone
  emulator (1080x2400): entered and saved "1/2 cup" and "1 1/3 pieces",
  then confirmed both on the recipe detail screen. The emulator showed a
  handwriting side panel instead of the usual keyboard, so values were
  entered through emulator text injection. Ingredient rows also display a
  47px overflow warning at this phone width; quantity entry and saving still
  worked.
- Arrow-key scrolling on ALL screens (implemented, uncommitted): the proven
  chip-bar/list arrow handling moved into the shared mixin
  `lib/widgets/arrow_key_scrolling.dart` (`ArrowKeyScrolling`): global
  HardwareKeyboard handler, per-key controller mapping
  (`mapArrowKeyToScrollable`, Left/Up scroll backwards), flag-based typing
  guard (`bindInputFocusNode` + TextField onTap/onTapOutside), and guards for
  hidden IndexedStack tabs (`arrowKeysActive` from an `isActive` widget param)
  and covered pushed routes (`ModalRoute.isCurrent`). Wired up on:
  IngredientsScreen (with wheel-over-bar handling) and RecipesScreen (tabs,
  `isActive` passed from main.dart), RecipeDetailScreen, ProfileScreen (the
  favorites section lives here, so it is covered), AchievementsScreen,
  StartPage (converted to StatefulWidget for the mixin; their scrollables got
  controllers), and the two forms AddRecipeScreen and LoginScreen — the mixin
  gained an automatic guard for unbound forms: if no field is bound via
  bindInputFocusNode and the primary focus sits inside an EditableText
  (found via findAncestorStateOfType — the node's own context is a Focus
  widget, not the EditableText), arrows go to the text cursor. Screens with
  a bound field keep the flag guard only, because the field can retain
  primary focus after tapping elsewhere and the arrows must scroll again
  then. New tests in test/arrow_key_scroll_pages_test.dart (7 tests: recipes
  down-scroll + typing guard, recipe detail down-scroll, add recipe +
  login down-scroll and typing guard; form tests use a 480px surface
  because both forms fit at full height and would have nothing to scroll,
  and the add-recipe typing test brings the field back into view before
  tapping since the pre-scroll hides it). flutter analyze: no issues.
  flutter test: 76/76. Device check pending (full restart, not hot reload):
  arrows on every screen; covered screens must not steal them; forms still
  type with arrows.
- Category chip bar input v4 (implemented, committed): arrow keys work with
  no click needed via a HardwareKeyboard.addHandler global handler in
  IngredientsScreen — screen-level KeyboardListener (v2) lost focus silently
  to other widgets (observed in tests), so global handling is the only
  reliable path. Key assignments (user decision 2026-12-03): Left/Right
  scroll the chip bar horizontally, Up/Down scroll the ingredient list
  vertically (new `_scrollIngredientList`, returns unconsumed when the list
  cannot scroll). Typing guard is a tracked flag, not focus inspection: a
  `_searchIntentionalFocus` flag set by the search TextField's onTap, cleared
  by its onTapOutside and on focus loss; arrows are skipped only while that
  flag and the field focus are both true. Wheel over the bar is claimed via
  PointerSignalResolver so the list no longer double-scrolls; when all chips
  fit the wheel passes through to the list. Agent verified in a live Chrome
  session (screenshots before/after arrow presses) before the key re-assign;
  hot reload does NOT register the initState handler — a full restart is
  required. test/category_bar_keyboard_test.dart has 7 tests. flutter
  analyze: no issues. flutter test: 69/69. Device check pending: Up/Down
  scroll the list on the phone.
- Real favorites feature (implemented, committed): the bookmark button on the
  recipe detail screen now actually saves — per-user favorites stored under
  `favorites_<userId>` via the new `lib/utils/favorites_storage.dart` (no cap,
  per my recommendation; the 5-recipe contribution cap is unrelated). Icon
  toggles filled/empty, SnackBar states the real action, no-current-user shows
  "Log in to save favorites". Profile screen has a Favorites section listing
  bookmarked recipes (tap opens the recipe; refreshes on return from detail).
  flutter analyze: only the 2 pre-existing info notices in main.dart.
  flutter test: 61/61 (9 new in test/favorites_test.dart). Device check
  pending: favorite survives restart and appears on the profile screen.
- Ingredient quantities feature (implemented, committed): `Recipe` now has
  `ingredientQuantities` (ingredient ID -> quantity string, e.g. "2 tbsp"),
  optional in JSON so previously saved contributed recipes still load. All 18
  sample recipes have web-researched quantities scaled to their servings. The
  Add Recipe form has an amount field + unit dropdown per ingredient ("to
  taste" needs no amount); recipe detail shows "Name — quantity" and the
  shopping list chips include quantities. flutter analyze: only the 2
  pre-existing info notices in main.dart. flutter test: 52/52 (10 new in
  test/recipe_quantities_test.dart). Device check pending: quantities visible
  in recipe detail and a contributed recipe saving/loading with quantities.
- On-device verification of recipe persistence (committed): contributed
  recipes and their auto-added ingredients now save to SharedPreferences via
  `lib/utils/recipe_storage.dart` (`contributed_recipes` /
  `contributed_ingredients`) and reload into SampleData at startup
  (`_loadStartupData` in main.dart); `SampleData.restoreIngredient` keeps the
  original ingredient IDs. Commit landed 2026-11-28. flutter analyze: only
  the 2 pre-existing info notices in main.dart. flutter test: 42/42 (7 new
  storage tests). Device test pending: add a recipe, fully close the app,
  reopen, confirm it is still there. User must re-enter the 6 web recipes
  (Vegetable Soup, Stuffed Bell Peppers, Zucchini Fritters, Shepherd's Pie,
  Chicken Fried Rice, Greek Cucumber Salad) lost before the fix; all details
  are in the 2026-11-28 chat session.
- Game mechanics integration committed (166d8a6). Still not visually
  confirmed on device: XP surviving restart with the new persistence, separate
  scores per username, achievements screen, "New: <achievement>" banner
  showing only after unlocking (fix deferred as out of scope).

## Open questions

- TODO: questions that block or shape the work, with who can answer them.
- None.

## Rejected proposals

Things the agent proposed and you refused. Writing them here stops the same
proposal from coming back in the next session.

- TODO: YYYY-MM-DD: the proposal, and why it was refused.
- None.
