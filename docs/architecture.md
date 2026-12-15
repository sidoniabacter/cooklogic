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
- `shared_preferences`
- `uuid`
- `flutter_lints`

Package changes require approval before editing `pubspec.yaml`.

## Code layout

```text
lib/
  main.dart                 App entry point and IngredientsPage state owner
  start_page.dart           Welcome screen
  data/
    sample_data.dart        Hardcoded and runtime-restored app data
  models/
    ingredient.dart         Ingredient model
    recipe.dart             Recipe model and matching helpers
    user.dart               Local user model
  screens/
    ingredients_screen.dart Ingredient catalog and selection
    recipes_screen.dart     Match results and recipe controls
    recipe_detail_screen.dart One recipe, shopping list and substitutions
    add_recipe_screen.dart  Recipe contribution form
    login_screen.dart       Username-only local login
    profile_screen.dart     Favorites and user actions
    achievements_screen.dart Achievement catalog
  theme/
    game_theme.dart         Material 3 look and game colors
  utils/
    game_state.dart         Per-user XP and achievements
    recipe_matcher.dart     Match filtering and sorting
    recipe_storage.dart     Contributed recipe persistence
    favorites_storage.dart  Per-user favorites persistence
    user_storage.dart       Current and registered users
    ingredient_substitutes.dart Known ingredient substitutions
  widgets/
    game_header.dart        XP, level and achievement display
    arrow_key_scrolling.dart Shared desktop arrow-key behavior
test/
  *_test.dart               Unit and widget tests
```

## Startup and navigation

`main()` runs `CookLogicApp`. `MaterialApp` owns named routes:

- `/` - `StartPage`
- `/login` - `LoginScreen`
- `/ingredients` - `IngredientsPage`
- `/profile` - `ProfileScreen`
- `/add-recipe` - `AddRecipeScreen`
- `/achievements` - `AchievementsScreen`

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
- `GameState` persists XP and achievements per user.
- `SharedPreferences` stores registered users, the current user, favorites,
  progress, contributed recipes and contributed ingredients.
- `SampleData` holds built-in content and restores runtime contributions at
  startup.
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
