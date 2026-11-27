# State

The agent reads this file first, in every session. Keep it short and current:
it replaces "what were we doing?" at the start of each conversation.

Update it at the end of a work session. Delete what is finished.

## In progress

- None. (2026-11-27 session, uncommitted: game mechanics integration —
  GameState progress (points, level, achievements, completed recipes) now
  persists per user via SharedPreferences (`game_progress_<id>`, saved after
  every mutation, loaded at login and on app start); new
  `lib/screens/achievements_screen.dart` on the `/achievements` route,
  opened by tapping the "N Badges" stat on the Recipes screen; contributing
  a recipe now awards XP via `GameState.completeRecipe` (once per recipe).
  flutter analyze: only the 2 pre-existing info notices in main.dart
  (_navigateToLogin async-gap). flutter test: 35/35. Not visually confirmed
  on device yet: XP surviving restart, separate scores per username,
  achievements screen.)

## Open questions

- TODO: questions that block or shape the work, with who can answer them.
- None.

## Rejected proposals

Things the agent proposed and you refused. Writing them here stops the same
proposal from coming back in the next session.

- TODO: YYYY-MM-DD: the proposal, and why it was refused.
- None.
