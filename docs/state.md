# State

The agent reads this file first, in every session. Keep it short and current:
it replaces "what were we doing?" at the start of each conversation.

Update it at the end of a work session. Delete what is finished.

## In progress

- Category chip bar input v2 (implemented, uncommitted): after the device
  report that arrow keys did nothing (v1 required tapping the bar first, and
  tapping a chip never focused it), key handling moved to the screen level:
  one KeyboardListener wraps the whole IngredientsScreen body, a screen
  FocusNode requests focus on load, Up/Down/Left/Right scroll the chip bar
  with no click needed, and arrows are left to the text cursor while the
  search box is focused. Tap-to-focus GestureDetector removed; wheel Listener
  unchanged. New test/category_bar_keyboard_test.dart (4 tests: down/up keys,
  search-box exemption, wheel). flutter analyze: no issues. flutter test:
  66/66. Device check pending: open Ingredients and press Up/Down without
  clicking, confirm the bar moves; search box still uses arrows for cursor.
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
