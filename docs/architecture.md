# CookLogic - Architecture

Status: approved baseline. What the app does is in [PRODUCT.md](PRODUCT.md);
build and verification instructions are in [IMPLEMENTATION.md](IMPLEMENTATION.md).

## Constraints

- Use plain Flutter and Dart.
- Do not add packages or plugins without explicit approval.
- No state-management package; use `StatefulWidget`, `setState`, callbacks and
  small static utilities.
- Preserve the existing `material_ui` package import and SharedPreferences
  persistence behavior.
- Keep models, data, utilities and widgets separated as described below.

## Package use

The existing dependency manifest uses:

- `flutter`
- `cupertino_icons`
- `material_ui`
- `http`
- `shared_preferences`
- `uuid`
- `flutter_lints`

Package changes require approval before editing `pubspec.yaml`.

## Code layout

```text
lib/
  main.dart                 App entry point and IngredientsPage state owner
  data/
    sample_data.dart        Hardcoded and runtime-restored app data
  models/
    ingredient.dart         Ingredient model
    recipe.dart             Recipe model and matching helpers
    user.dart               Local user model
  screens/
    start_page.dart         Welcome screen with seasonal accent chip
    ingredients_screen.dart Ingredient catalog, selection and visual fridge
    recipes_screen.dart     Match results, use-it-up filter and controls
    recipe_detail_screen.dart One recipe, shopping list, receipt, substitutions and cook mode entry
    cook_mode_screen.dart   Step-by-step cook mode with per-step timer
    add_recipe_screen.dart  Recipe contribution form
    login_screen.dart       Username-only local login
    profile_screen.dart     Favorites and user actions
    achievements_screen.dart Achievement catalog and streak calendar
    shop_screen.dart        Cosmetic shop: buy with coins, equip fridge skins, hats and magnet styles
    seasonal_screen.dart    Seasonal recipe spotlight list opened from the Start Page chip
  theme/
    game_theme.dart         Material 3 look, rank palettes and seasonal accents
  utils/
    game_state.dart         Per-user XP, achievements, rank changes, streaks, coins and cosmetics
    recipe_matcher.dart     Match filtering and sorting
    recipe_storage.dart     Contributed recipe persistence
    favorites_storage.dart  Per-user favorites persistence
    user_storage.dart       Current and registered users
    app_localization.dart   Persisted RO/EN preference and translation lookup
    content_localization.dart Display helpers for built-in and custom content
    my_memory_translation.dart Lightweight MyMemory requests and session translations
    localization_refresh.dart Screen rebuilds on language/cache changes
    recipe_instructions.dart Localized instructions with selected substitutes
    ingredient_substitutes.dart Known ingredient substitutions
    game_feedback.dart      Sound effects (bundled chime and click) and haptics; gated by the persisted sound setting
  widgets/
    language_selector.dart  Compact RO/EN selector for app bars
    game_header.dart        XP, level, rank-change banner and achievements
    arrow_key_scrolling.dart Shared desktop arrow-key behavior
    visual_fridge.dart      Fridge mirror of the ingredient selection
    streak_calendar.dart    Monthly streak calendar grid
    shopping_receipt.dart   Receipt-style shopping list view
    animations.dart         Shared one-shot entrance and pop animations
test/
  *_test.dart               Unit and widget tests
```

## Startup and navigation

`main()` loads the persisted language preference and then runs `CookLogicApp`.
`MaterialApp` owns named routes:

- `/` - `StartPage`
- `/login` - `LoginScreen`
- `/ingredients` - `IngredientsPage`
- `/profile` - `ProfileScreen`
- `/add-recipe` - `AddRecipeScreen`
- `/achievements` - `AchievementsScreen`
- `/shop` - `ShopScreen`
- `/seasonal` - `SeasonalScreen` (takes the season key as a route argument)

`IngredientsPage` owns `_selectedIngredientIds` and `_currentIndex`.
Ingredients and Recipes stay mounted in an `IndexedStack`, while selection is
passed downward and changed upward through callbacks. Navigation carries route
arguments for user IDs and profile tab selection.

## Data flow

```text
SharedPreferences
  -> startup loaders
  -> SampleData / GameState / user and favorites storage

IngredientsPage
  -> IngredientsScreen
  -> selected ingredient IDs
  -> RecipesScreen
  -> RecipeMatcher
  -> RecipeDetailScreen
```

Screens read `SampleData`, models and utilities. Utility classes should avoid
depending on widgets or screens. Data and theme code should not own navigation
or UI state.

## State and persistence

- `_selectedIngredientIds` belongs to `IngredientsPage`.
- `_currentIndex` belongs to `IngredientsPage`.
- The use-it-up filter ingredient ID belongs to `IngredientsPage`; the
  fridge sets it and the recipes screen consumes or clears it.
- `GameState` persists XP, achievements and streaks per user, and exposes
  the session-only announced rank for the header banner.
- `GameState` also persists coins and cosmetics per user (coin balance,
  purchased item IDs and the equipped fridge skin, hat and magnet style)
  and exposes `coinsNotifier` / `cosmeticsNotifier` so the header and
  fridge repaint on purchase. Coins are earned on three events only:
  selecting a new ingredient (`IngredientsScreen`), completing a recipe
  and unlocking an achievement (both inside `GameState`).
- `GameFeedback` centralizes sound and haptic effects. `GameState.addPoints`
  fires the level-up event, `GameState._unlockAchievement` the achievement
  event, and `RecipeDetailScreen` the perfect-match event on entry. Tap
  sounds come from `PressableScale` plus explicit call sites in the
  ingredient, recipe, seasonal, shop, cook-mode and recipe-detail screens.
  A test hook (`GameFeedback.eventSink`) replaces real playback in tests;
  audio errors on unsupported platforms are swallowed.
- `GameState.soundEnabled` persists the mute setting per user and mirrors it
  into `GameFeedback.soundEnabled`; the header's speaker toggle writes it
  through `setSoundEnabled` and listens on `soundNotifier`.
- `SharedPreferences` stores registered users, the current user, favorites,
  progress, contributed recipes and contributed ingredients.
- `AppLocalization` stores the RO/EN choice under `cooklogic_language`, exposes
  `localeNotifier`, and provides `tr()`/`trQuantity()` for display text. Built-in
  dictionary entries remain synchronous. User-added content uses
  `trCustomContent()` and `MyMemoryTranslation`, which keeps session-only
  in-memory translations, deduplicates repeated lookups, supports EN/RO display
  translation, and falls back to the original text on failure. There is no
  persistent translation cache or chunking system. `LocalizationRefreshMixin`
  rebuilds screens when the language or a translation changes.
  `content_localization.dart` applies these display translations without
  changing stored source values.
- MyMemory receives only user-contributed content and custom quantities. Romanian
  detection uses diacritics and common Romanian words; text over 500 UTF-8 bytes
  remains unchanged. This accepts external-service rate limits and privacy
  trade-offs; failed requests never block the app or rewrite local data.
- `SampleData` holds built-in content, captures catalog IDs for display
  localization, and restores runtime contributions at startup.
- Model `fromJson` and `toJson` methods support saved and future-loaded data.

## Recipe matching

Recipes compare required ingredient IDs against selected IDs. Match
percentages are calculated once per rebuild using sets for constant-time
lookups, then reused for filtering, sorting and aggregate statistics.

Ingredient quantities are stored as per-recipe strings. Legacy saved recipes
remain valid when the optional quantity field is missing.

## Keyboard behavior

Desktop and web navigation uses `ArrowKeyScrolling` to map arrow keys to
appropriate scroll controllers. Text fields are guarded so arrow keys continue
editing text instead of scrolling the page.

## Boundaries

- Product requirements belong in `PRODUCT.md`.
- Code structure and runtime dependencies belong here.
- Setup commands, coding workflow and verification belong in
  `IMPLEMENTATION.md`.
- Unchanging historical reasons belong in `decisions.md`.
