# Character list (src/list)

## Files Covered

| File | Purpose |
|------|---------|
| `CharacterList.tsx` | The Characters page: one card per character of the active player, "+ New character", the empty state, and each card's "⋯" menu |
| `list.css` | Its layout: the heroes grid, cards and the menu panel |

## What it is

The page a player lands on to pick a character. `App.tsx` passes the active `UserProfile`, their characters and one callback per action; the page itself stores nothing.

- Tapping a card opens its sheet (`onOpen`). Each card has one Edit button whose label follows the edit request state (`EditState` from `src/requests`: Edit, Edit requested, Ask to edit).
- The rarer tools sit in the card's "⋯" menu: Levels, Plan (`src/planner`), Print (`src/print`), Export (`src/portability`), Share (`src/share`) and Delete, which asks to confirm.
- With no characters it shows one "Build your first" button. Import and Starter heroes (`src/starters`) stay as quiet links in both states.
- Text comes from the `list.*` keys in `src/i18n`.

## Optimizations and Features

- The "⋯" panel stays mounted while hidden (`hidden`, not unmounted), so Export and Share finish after the menu closes and Share can still say "Copied".
- The menu closes on an outside tap or Escape, and Escape returns focus to the "⋯" button.
