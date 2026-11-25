# Architecture

How the main parts connect. Read this before adding a module or changing how
parts talk to each other. Describe the shape, not every file.

## Parts

Every file under `lib/`, with its responsibility:

```
lib/
├── main.dart                     App entry point; owns selected-ingredient state and tab switching
├── start_page.dart               Welcome screen; PLAY NOW navigates to /ingredients
├── models/
│   ├── ingredient.dart           Ingredient: id, name, optional category; JSON helpers
│   └── recipe.dart               Recipe: required ingredients, match-percentage math,
│                                 missing/available ingredient helpers, JSON helpers
├── data/
│   └── sample_data.dart          The single data source: 36 hardcoded ingredients and
│                                 12 recipes, plus category/ID lookup helpers
├── screens/
│   ├── ingredients_screen.dart   Ingredient catalog: search, category chips, tap-to-select
│   ├── recipes_screen.dart       Matched recipes: threshold slider, sort, search, stats banner
│   └── recipe_detail_screen.dart One recipe: match %, shopping list, instructions
├── widgets/
│   └── game_header.dart          XP bar, level, points badge, achievement banner
├── theme/
│   └── game_theme.dart           GameTheme: Material 3 ThemeData, gradients, colors
└── utils/
    ├── game_state.dart           GameState: in-memory XP/level/achievements (static class)
    └── recipe_matcher.dart       RecipeMatcher: filters, groups, and sorts recipes by match
```

## How they connect

### Startup and navigation

`main()` → `CookLogicApp` (MaterialApp, applies `GameTheme.themeData`) →
named route `/` → `StartPage`. `PLAY NOW` pushes `/ingredients`, which builds
`IngredientsPage` from `main.dart`.

`IngredientsPage` is the hub. It keeps two pieces of state:

- `_selectedIngredientIds` — the ingredient IDs the player has collected.
- `_currentIndex` — which tab is visible (0 = ingredients, 1 = recipes),
  switched by the bottom navigation bar or the `Find Recipes` action button.
  The bar refuses the Recipes tab while nothing is selected.

Both screens stay alive inside an `IndexedStack`, so selection survives
tab switches. They receive the selection downward, and report changes back up
through the `onIngredientsChanged` callback — plain `setState` propagation,
no state-management package.

### Data flow

```
SampleData.ingredients ──→ IngredientsScreen (read-only catalog)
                                  │  selection reported up via callback
                                  ▼
IngredientsPage (selectedIngredientIds) ──→ RecipesScreen
                                  │                │
                                  │                ▼
                                  │        RecipeMatcher.findMatchingRecipes()
                                  │        (filters + sorts SampleData.recipes)
                                  │                │  tap on recipe card
                                  │                ▼
                                  │        GameState.completeRecipe()  ← XP awarded once per recipe
                                  │        Navigator.push → RecipeDetailScreen
                                  ▼
                            GameHeader (reads GameState directly for XP/level/badges)
```

Direction of dependencies: `screens` read `data`, call `utils`, and use
`widgets`, `theme`, and `models`. `models` depend only on each other. `data`,
`theme`, and `utils` do not import widgets or screens.

### Game state

`GameState` is a static class, so it acts as one global in-memory object:
points, level, completed recipes, and achievements. Points are awarded once
per recipe (the `NEW` badge marks recipes not yet viewed). Nothing persists:
closing the app resets XP, level, and achievements. Not every achievement is
wired to its trigger yet — `ten_ingredients` is checked from ingredient
selection counts (`IngredientsScreen` and `GameHeader` both call
`GameState.checkIngredientCount`), while the count-based achievements
(`five_recipes`, `quick_cook`, `breakfast_master`) are only evaluated inside
`completeRecipe`.

## Data

All app data lives in `lib/data/sample_data.dart` as hardcoded tests/development
content: ingredient IDs are string slugs (for example `egg`), and recipes
reference them by `requiredIngredientIds`. The `SampleData` lookups
(`findIngredientById`, `getIngredientCategories`, ...) are the intended access
path; screens never mutate the lists. Player progress (selection, XP,
achievements) lives only in memory, owned by `IngredientsPage` for selection
and by `GameState` for XP. The `fromJson`/`toJson` methods on the models exist
for future file or API loading but are unused today.

## What does not belong here

How to start the project (docs/dev-environment.md) and why a choice was made
(docs/decisions.md).
