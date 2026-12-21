# CookLogic

CookLogic is a recipe app with a game-like theme: you collect the ingredients
you have on hand, and the app finds recipes you can cook with them. Selecting
ingredients, finding recipes, and completing recipes earns XP, level-ups, and
achievements.

Built with plain Flutter and Dart.

## How the app works

1. **Start page** — the welcome screen with logo and game features; the
   `PLAY NOW` button opens the ingredient collection.
2. **Collect Ingredients** — browse the ingredient catalog, filter by category
   or search, and tap to select what you have.
3. **Discover Recipes** — recipes that match your selection, ranked by match
   percentage. Adjust the minimum match threshold, sort, and search.
4. **Recipe detail** — open a recipe to see match percentage, which
   ingredients you have, a shopping list of missing ones, and instructions.
   First-time visitors earn XP for the recipe.

## Run it

Requires the Flutter SDK (Dart SDK `^3.13.5`; see `pubspec.yaml`).

```
flutter pub get
flutter run
```

Choose a device or emulator when prompted (Android, iOS, Windows, web, ...).

## Run the checks

```
flutter analyze
flutter test
```

`flutter test` runs the widget tests in `test/`. Details and rules for saying
"it works" live in [Implementation](docs/IMPLEMENTATION.md).

## Screenshots

Screenshots live in `screenshots/`.

| **Collect Ingredients** | **Discover Recipes** |
| --- | --- |
| ![Collect Ingredients](screenshots/ingredients.png) | ![Discover Recipes](screenshots/recipes.png) |

| **Recipe Detail** | **Cook Mode** |
| --- | --- |
| ![Recipe Detail](screenshots/recipe_detail.png) | ![Cook Mode](screenshots/cook_mode.png) |

| **Add Recipe** | **Login** |
| --- | --- |
| ![Add Recipe](screenshots/add_recipe.png) | ![Login](screenshots/login.png) |

| **Achievements** | **Profile** |
| --- | --- |
| ![Achievements](screenshots/achievements.png) | ![Profile](screenshots/profile.png) |

## Repository map

| Path                 | What it holds                                              |
| -------------------- | ---------------------------------------------------------- |
| `lib/`               | The Flutter app source (`main.dart` is the entry point).   |
| `test/`              | Flutter widget tests.                                      |
| `docs/`               | Canonical product, architecture and implementation docs.   |
| `docs/PRODUCT.md`      | What the app does, who it serves, and required behavior.   |
| `docs/ARCHITECTURE.md` | The blueprint: folders, state, data flow and boundaries.   |
| `docs/IMPLEMENTATION.md` | Setup, status, workflow, conventions and verification. |
| `.agents/skills/`    | Project-specific agent skills.                             |
| `pubspec.yaml`       | Package configuration and dependencies.                   |
| `android/`, `ios/`, `linux/`, `macos/`, `web/`, `windows/` | Flutter platform folders. |

`lib/` itself is organized into `models/`, `data/`, `screens/`, `widgets/`,
`theme/`, and `utils/` — see [Architecture](docs/ARCHITECTURE.md) for what
each part does and how data and navigation flow between them.

## Agent documentation

This repository is set up for AI coding agents: `AGENTS.md` is the entry point.
The canonical project documentation is in `docs/PRODUCT.md`,
`docs/ARCHITECTURE.md` and `docs/IMPLEMENTATION.md`. Historical and
human-maintained records remain in `docs/ai-log.md` and `docs/decisions.md`.
