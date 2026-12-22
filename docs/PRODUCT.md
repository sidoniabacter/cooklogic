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
- Award a cosmetic coin currency and let users spend it in a shop.
- Provide login/profile, favorites and achievement screens.
- Support keyboard and pointer navigation on desktop and mobile layouts.
- Support Romanian and English interface localization with a persisted choice.

## Non-goals

- Server-side authentication or account synchronization.
- An admin system or bulk recipe-management workflow.
- New dependencies beyond the approved Flutter and Dart packages already used.
- Replacing local SharedPreferences persistence with a backend.
- A send or publish workflow that is not represented in the current UI.

## Anti-goals

Anti-goals are outcomes that would actively harm the product even though they
might look like features. The app must never do these.

- Never delete shared content silently: removing a contributed recipe from a
  profile must never also remove it from the Recipes screen or the catalog.
- Never show a control that claims to have saved something without actually
  persisting it (the original fake bookmark button is the reference example).
- Never block the user from browsing because they are not logged in; login is
  only required for contributing, favoriting and progress.
- Never break text-editing intent: arrow keys must always reach the text
  cursor when a text field has focus.
- Never present a misleading substitute (conditional-only swaps such as
  baking powder -> baking soda); substitutes must be valid direct swaps only.
- Never lose persisted data (users, favorites, progress, contributed recipes
  and ingredients) on restart, logout or auto-cleanup.
- Never leave a screen blank when its data source is empty; always render a
  defined empty state with a next action where one exists.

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
- Shows a small seasonal accent chip (icon plus season label) near the
  subtitle, derived from the current calendar month; tapping it opens the
  seasonal recipe spotlight for that season.
- The PLAY NOW action opens the ingredient screen.

### Language selection

- The Start Page and the main Ingredients/Recipes app bars include an RO/EN
  selector.
- English is the default. The selected language is saved locally and restored
  on startup; a missing or invalid saved value falls back to English.
- Changing the selector translates all UI text and catalog content, including
  ingredient and recipe names, categories, descriptions, instructions,
  quantities, achievements, cosmetics, ranks, and season labels, and rebuilds
  the visible screens immediately.
- Built-in UI and catalog content use the local Romanian dictionary. User-added
  ingredients and recipes use one lightweight MyMemory request for the selected
  language, while the original saved text stays unchanged. Translations last
  for the current session and work whether or not a user is logged in.
- If a request fails, or text exceeds MyMemory's single-request size limit,
  the original text remains visible. Romanian input can be shown in English;
  Romanian detection uses diacritics and common Romanian words.
- Search and sorting use localized display text as well as canonical values.
- Custom user-contributed text is translated for display only; canonical IDs,
  matching, and saved source data are not rewritten by localization.

### Seasonal spotlight

- Lists the recipes chosen for the current season (spring, summer, autumn
  or winter), opened from the Start Page's seasonal chip.
- Each entry shows category, prep time and servings; tapping one opens the
  normal Recipe Detail screen with an empty selection.
- The season-to-recipe mapping is static in the sample data; contributed
  recipes never appear in the spotlight.

### Cosmetic shop

- Opens from the coin badge in the game header.
- Sells only cosmetics: fridge skins (Classic is free and always owned and
  follows the current kitchen-rank palette; Mint, Sky, Sunset Orange, Tomato
  Red and Saffron Gold are bought with coins and keep their own colors at any
  level, including lower-rank skins after a rank-up), chef hats shown next to
  the level, and a star magnet style.
- Buying spends real coins; equipping a hat or magnet style toggles it, and
  fridge skins switch between owned skins (the Classic skin can always be
  re-equipped, never unequipped).
- Nothing in the shop changes gameplay, match scores, XP rules, rank
  palettes or semantic colors.

### Ingredients

- Shows ingredients grouped into categories.
- Supports search, category chips and tap-to-select behavior.
- Mirrors the current selection live in the visual fridge above the search
  bar: selected ingredients appear as items on drawn shelves, tapping a
  fridge item removes it from the selection and holding one starts the
  "cook with this" filter on the Recipes screen. The fridge also displays
  the player's unlocked achievements as magnets. The fridge's shelf colors
  and magnet style follow the cosmetics equipped in the shop.
- Reports selection changes upward to `IngredientsPage`.
- Prevents switching to Recipes when nothing is selected.

### Recipes

- Ranks recipes against the selected ingredient IDs.
- Supports match-threshold, sorting and search controls.
- Shows aggregate matching statistics.
- Reuses previously computed match scores during rebuilds.
- When a "cook with this" filter is active from the fridge, shows a
  "Cooking with: <ingredient>" banner and only recipes that use that
  ingredient; the banner's close button (and deselecting the ingredient)
  clears the filter.
- The built-in catalog holds exactly 10,000 recipes: the hand-written and
  `catalog_` recipes plus procedurally generated `bulk_` recipes that reuse
  only existing ingredients. Generated recipes have no Romanian dictionary
  entries, so they stay in English when Romanian is selected.

### Recipe Detail

- Shows the recipe match, shopping list and cooking instructions.
- Displays per-recipe ingredient quantities.
- Supports ingredient substitutions.
- The shopping list can be shown either as chips with substitutes (default)
  or as a receipt-style shopping list; the header toggle button switches
  between the two views.
- The Start Cooking! action opens the cook mode screen, which presents the
  (substitute-adjusted) instructions one step at a time with a per-step
  timer; it does not award points by itself.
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
- Shows the streak calendar for the current month at the top of the list:
  days on which the app was opened are stamped, today is outlined, and the
  current and best streaks are shown in the header.
- Displays newly unlocked achievements through the existing game header rules.

## Empty states

Every screen must define what the user sees when its data source is empty.
Empty states never replace error handling; they cover the valid "no data yet"
or "no results" situations.

### Start Page

- No empty state: the start page always shows full content. It must render
  correctly at compact, regular and large size tiers with no scroll view.

### Ingredients

- Empty catalog: if no ingredients exist at all, show a centered message
  ("No ingredients available yet") with a hint that contributing recipes
  adds new ingredients.
- Empty fridge: when nothing is selected, the visual fridge shows its
  "Your fridge is hungry" empty state with a hint to add ingredients below;
  the fridge never renders as a blank box.
- No search results: when the search text or category filter matches
  nothing, keep the search field and category chips visible and show a
  message naming the active filter ("No ingredients match '<query>'") with
  a clear-filter affordance.

### Recipes

- No ingredients selected: the recipes content is not shown; the user is
  routed to the Ingredients screen (existing guard). The message explains
  that at least one ingredient is needed to find recipes.
- No matching recipes: when at least one ingredient is selected but the
  match threshold filters out everything, show a message that no recipe
  meets the current match percentage, plus a hint to lower the threshold
  slider or select more ingredients. Keep the threshold, sort and search
  controls visible.
- No search results: same treatment as Ingredients, naming the query.
- Use-it-up filter with no matches: when the "cook with this" filter is
  active but no recipe uses the ingredient, the use-it-up banner stays
  visible and the no-matching-recipes message explains the list is empty;
  closing the banner or deselecting the ingredient restores the full list.

### Recipe Detail

- No empty state: the screen always receives the resolved recipe object
  directly from the caller, so there is no missing-recipe lookup to fail.
  A 0% match is a normal state, not an empty one: the card still shows the
  full ingredient and shopping-list breakdown.
- The shopping list section (chips or receipt) only exists when at least
  one ingredient is missing; with everything available, the section is not
  rendered and neither view nor toggle appears.
- Cook mode with empty instructions: the step list falls back to a single
  "Start cooking!" step so the screen is never blank.

### Add Recipe

- Not logged in: the form is not shown; the user is prompted to log in
  first, with a path to the Login screen.
- Contribution cap reached (5 recipes): opening the + action is blocked
  with a SnackBar explaining the five-recipe limit; the form never opens
  past the cap.
- Empty ingredient picker: the form always has at least the sample
  ingredient catalog available; if the user has added no own ingredients,
  no extra empty-state message is needed beyond the normal list.

### Login

- No empty state: the login screen always shows the username form. Its
  only empty-adjacent state is the error message for an empty username.

### Profile

- No empty state for access: the profile screen is only ever opened with a
  logged-in user; when no user is active, the header person icon routes to
  the Login screen instead of showing an empty profile.
- No favorites: the Favorites section shows a short message ("No favorites
  yet") with a hint that the bookmark button on any recipe saves one.
- No contributed recipes: the Contributed section shows a short message
  with a hint about the + button and the five-recipe limit.

### Achievements

- No progress yet: show the full achievement list with locked states; do
  not hide locked achievements.
- Zero streak: the streak calendar shows an empty month grid with a hint
  to open the app daily to grow the streak; no streak is faked.
- All achievements unlocked: show a congratulatory message above the list.

### Game header (all screens)

- Zero XP / level 1: show the header normally with level 1 and an empty
  XP bar; the header is never hidden for new users.

## Game behavior

- Ingredient selection, recipe discovery and completed recipes award XP.
- XP, levels and achievements are persisted per local user.
- Recipe view and completion effects must follow once-per-recipe rules.
- Favorites are stored separately for each user and are not capped.
- Contributed recipes are capped at five per user.
- Daily activity (opening the app while logged in) feeds a streak calendar:
  consecutive active days grow the streak, a missed day resets it to one,
  and the best streak is tracked; the streak data persists with the rest of
  the per-user progress.
- The player earns coins alongside XP: 1 per newly selected ingredient,
  10 per completed recipe and 25 per unlocked achievement. Coins buy only
  cosmetics in the shop; they never affect matching or XP.
- Level-ups, achievement unlocks and perfect matches play a short chime and
  a small vibration. The chime is a bundled audio asset; on platforms
  without audio playback (web) the effects are silently skipped.
- Clickable elements also play a short, quiet click: everything wrapped in
  the shared press-scale animation, plus ingredient tiles, recipe cards,
  shop actions, cook-mode controls, the coin badge and the favorite and
  receipt toggles. Clicks carry no vibration.
- A speaker icon in the game header mutes and unmutes all sounds. The
  setting is persisted with the per-user progress and defaults to on;
  unmuting plays a confirmation click, muting is silent.
- The game header shows the chef title derived from the level (Novice
  Chopper 1-4, Junior Cook 5-9, Line Cook 10-19, Sous Chef 20-29, Head
  Chef 30+), plus the equipped hat next to the level badge and a coin
  badge that opens the shop.
- When a level gain crosses into a new kitchen rank, the game header shows
  a "New kitchen unlocked" banner once, during the session in which the
  change happened; the banner never persists and never shows on later runs.

## Kitchen rank colors

- The app's color palette changes automatically with the player's level as a
  visible progression reward. There is no manual toggle.
- Ranks, shown by name in the game header next to the level:
  - Level 1-4, Sunset Orange: primary #FF6B35, secondary #FFA726,
    background #FFF8E1 -> #FFECB3 (the colors currently implemented).
  - Level 5-9, Basil & Herb: primary #66BB6A, secondary #A5D6A7,
    background #F2FBF3 -> #D9F0DC.
  - Level 10-19, Tomato Harvest: primary #E53935, secondary #EF9A9A,
    background #FFF3F2 -> #FFDBD8.
  - Level 20-29, Ceramic Tile: primary #4FC3F7, secondary #9EDCF9,
    background #F0FAFE -> #D6F0FA.
  - Level 30+, Saffron Gold: primary #EFB000, secondary #F5C542,
    background #FFFDF2 -> #FFF0BF. On-primary text is dark brown #4E342E
    for this rank only.
- Each rank defines an accent for highlights: gold #FFD54F (tier 1),
  tomato #E53935 (green, blue and gold ranks), herb green #66BB6A
  (tomato rank).
- What changes per rank: primary, secondary, accent, background gradient
  and derived gradients/shadows. What never changes: error red, XP green,
  coin gold, star yellow, the match-percentage scale, missing-ingredient
  warnings and delete buttons.
- The active rank is derived from the persisted level; it applies on app
  start and immediately when the level increases. Changing rank never
  resets or alters any persisted progress.
- A rank change shows a one-time "New kitchen unlocked" banner in the game
  header (session only, see Game behavior).
- Seasonal accents are separate from the rank system: a fixed color, icon
  and label chosen by the calendar month, shown only as a decorative chip
  on the Start Page. They never override rank palettes or the semantic
  colors listed above.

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
