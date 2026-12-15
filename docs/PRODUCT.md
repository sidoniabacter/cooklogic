# CookLogic - Product

Status: implemented baseline with features in progress or pending device
verification.

CookLogic is a recipe app with a game-like theme. It helps a user collect the
ingredients they have on hand, find matching recipes and track game progress.

## Goals

- Browse, search and categorize the ingredient catalog.
- Select ingredients owned by the user.
- Match and rank recipes by the percentage of required ingredients available.
- Show available ingredients and missing shopping-list items.
- Support substitutions, recipe quantities and fractions.
- Contribute recipes and ingredients to the local app data.
- Keep per-user favorites and progress.
- Award XP, levels and achievements for user actions.
- Provide login/profile, favorites and achievement screens.
- Support keyboard and pointer navigation on desktop and mobile layouts.

## Non-goals

- Server-side authentication or account synchronization.
- An admin system or bulk recipe-management workflow.
- New dependencies beyond the approved Flutter and Dart packages already used.
- Replacing local SharedPreferences persistence with a backend.
- A send or publish workflow that is not represented in the current UI.

## User flow

1. Start Page presents the product and opens the ingredient collection.
2. Collect Ingredients lets the user search, filter, select and remove
   ingredients.
3. Find Recipes switches to the matching-recipes view once at least one
   ingredient is selected.
4. Discover Recipes filters and sorts matches by threshold, name or score.
5. Recipe Detail shows quantities, available and missing ingredients,
   substitutions, instructions and a favorite control.
6. Profile supports per-user information, favorites and navigation to
   contributed recipes.
7. Login uses a username-only local account model.

## Main screens

### Start Page

- Displays the CookLogic introduction and game features.
- Adapts between narrow and wide layouts.
- The PLAY NOW action opens the ingredient screen.

### Ingredients

- Shows ingredients grouped into categories.
- Supports search, category chips and tap-to-select behavior.
- Reports selection changes upward to `IngredientsPage`.
- Prevents switching to Recipes when nothing is selected.

### Recipes

- Ranks recipes against the selected ingredient IDs.
- Supports match-threshold, sorting and search controls.
- Shows aggregate matching statistics.
- Reuses previously computed match scores during rebuilds.

### Recipe Detail

- Shows the recipe match, shopping list and cooking instructions.
- Displays per-recipe ingredient quantities.
- Supports ingredient substitutions.
- Awards recipe XP according to the game-state rules.

### Add Recipe

- Lets a logged-in user contribute a recipe.
- Supports ingredient selection, amounts, units and fractional quantities.
- Accepts plain numbers, decimal values and fractions or mixed fractions.
- Saves the contribution and its new ingredients on the device.

### Login and Profile

- Login creates or finds a username in local storage.
- Profile lists favorites and contributed recipes.
- Logout restores the user state rules defined in [decisions.md](decisions.md).

### Achievements

- Shows available achievements and their game progress.
- Displays newly unlocked achievements through the existing game header rules.

## Game behavior

- Ingredient selection, recipe discovery and completed recipes award XP.
- XP, levels and achievements are persisted per local user.
- Recipe view and completion effects must follow once-per-recipe rules.
- Favorites are stored separately for each user and are not capped.
- Contributed recipes are capped at five per user.

## Quality requirements

- The app starts and remains usable on supported Flutter devices and browsers.
- Data persists across app restarts for users, favorites, progress,
  contributed recipes and contributed ingredients.
- Keyboard arrows must not interfere while an editable text field has intent.
- Recipe match scoring must remain responsive for large recipe lists.
- UI behavior must be verified by Flutter widget tests where practical.
- Device-only behavior must be labeled as unverified until manually checked.

## Out of scope

- Remote databases or live account authentication.
- Production moderation or administrative recipe deletion.
- External API-backed recipe or ingredient content.
- Cloud synchronization or cross-device backup.

## Feature decisions

The complete historical rationale is in [decisions.md](decisions.md). Existing
product decisions include username-only local login, setState/callback state
management, hardcoded development data, plain SharedPreferences persistence,
percentage matching, per-recipe string quantities and per-user favorites.
