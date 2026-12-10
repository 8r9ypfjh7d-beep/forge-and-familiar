# Forge & Familiar

D&D 5e character manager. React 19 + TypeScript + Vite, Vitest for tests. SRD 5.1 content only.

## General Rules

- Read only the docs and code relevant to the task; follow the tiered docs below.
- Always ask before changing this `CLAUDE.md`.
- When adding or changing a module, update its doc and the Documentation Files list.
- `src/rules/` stays pure TypeScript: no React, no storage, no randomness.
- Saved data is `model/character.ts`; anything computable goes in `rules/`, never stored.
- Commits: one imperative line, ≤50 chars, no body, no trailer.

---

## Architecture

```
index.html              - Vite entry page
src/
    main.tsx            - React root
    App.tsx             - Player profiles, character list, routing between builder and sheet
    index.css           - Global design tokens and shared primitives (.panel, .btn, .chip)
    <area>/             - One folder per area, each holding its own doc: see Documentation Files
plans/                  - Timestamped plan files
```

---

## Documentation Files

Every folder under `src/` has its doc inside it, named after the folder in capitals (`src/party/PARTY.md`). Before touching a folder, read its doc and any doc it says it requires; load only the files it points to. A new folder gets its doc and a row here in the same change.

| Folder | Doc | Covers |
|--------|-----|--------|
| `a11y` | `A11Y.md` | Per-device accessibility settings, screen reader and keyboard plumbing |
| `accounts` | `ACCOUNTS.md` | Activation codes so each friend signs in as themselves; who is DM |
| `admin` | `ADMIN.md` | The admin page for seeing and managing everyone's data |
| `art` | `ART.md` | Portrait, map token and gallery art on the sheet's Art card |
| `backstory` | `BACKSTORY.md` | The backstory helper |
| `builder` | `BUILDER.md` | Character creation wizard, steps and validation |
| `cloud` | `CLOUD.md` | Supabase client, cloud sign-in, database row shapes |
| `combat` | `COMBAT.md` | Combat tracker: initiative, turns, concentration, timers |
| `content` | `CONTENT.md` | The SRD content library for both rules editions |
| `design` | `DESIGN.md` | The Liquid Glass design standard; read before styling |
| `dice` | `README.md` | Virtual dice: rolls, fairness, history, secret rolls |
| `dm` | `DM.md` | DM screen: encounter planning, monsters, quick rules |
| `explain` | `EXPLAIN.md` | "Show the math" for sheet numbers and the undo log |
| `familiar` | `FAMILIAR.md` | The Familiar, the in-app AI assistant |
| `history` | `HISTORY.md` | Homebrew change history and restore |
| `homebrew` | `HOMEBREW.md` | Custom spells, items, feats, races, subclasses and more |
| `i18n` | `I18N.md` | English and Hebrew UI text, right-to-left layout |
| `inventory` | `INVENTORY.md` | The Inventory card: coins, weight, items |
| `list` | `LIST.md` | The Characters page |
| `lore` | `LORE.md` | The campaign codex the DM reveals |
| `maps` | `MAPS.md` | DM battle maps: grid, terrain, fog |
| `model` | `MODEL.md` | Saved Character, CharacterState, UserProfile; read before adding a saved field or changing storage shape |
| `monsters` | `MONSTERS.md` | Shared monster stat block pieces |
| `nav` | `NAV.md` | Top bar and navigation |
| `notes` | `NOTES.md` | Party notes: diaries and pages |
| `npc` | `NPC.md` | NPC sheets built on monster stat blocks |
| `party` | `PARTY.md` | Parties, invite codes, gifts and the stash |
| `planner` | `PLANNER.md` | Build planner to level 20 |
| `portability` | `PORTABILITY.md` | Character files, imports, level snapshots |
| `powerup` | `POWERUP.md` | Super Saiyan strip (Tamir's easter egg) |
| `print` | `PRINT.md` | The printable sheet |
| `pwa` | `PWA.md` | Install and offline use |
| `quickcast` | `QUICKCAST.md` | Pinned spells: data and logic |
| `random` | `RANDOM.md` | Random character, name and backstory hook |
| `requests` | `REQUESTS.md` | Player requests to the DM |
| `rocksense` | `ROCKSENSE.md` | Stone Sense (Roy's easter egg) |
| `rules` | `RULES.md` | The pure rules engine; read for any stat calculation, SRD data or derived value |
| `rulesqa` | `RULESQA.md` | The Library page: search and rules Q&A |
| `schedule` | `SCHEDULE.md` | Picking the next game date |
| `sessions` | `SESSIONS.md` | The DM's session notes |
| `share` | `SHARE.md` | Read-only share links |
| `sheet` | `MODES.md`, `combat/COMBAT_PAGE.md` | The live sheet: story and combat modes, the combat page |
| `spellbook` | `SPELLBOOK.md` | The Spells tab and Spells card |
| `starters` | `STARTERS.md` | Eight pre-made starter heroes |
| `storage` | `STORAGE.md` | Character and profile store (localStorage, async) |
| `supplies` | `SUPPLIES.md` | Ammunition and ration countdowns |
| `sync` | `SYNC.md` | Cloud sync of characters, snapshots, homebrew and NPCs |

---

## Known Tasks

- **Add SRD content** (race, class, item): edit the matching file in `src/rules/data/`, add a test in `src/rules/rules.test.ts`.
- **Add a derived stat**: compute it in `src/rules/derive.ts`, expose it on `DerivedStats`, test it. The dice thread relies on `saves`, `skills`, `attacks`, `initiative` names staying stable.
- **Add a saved field**: update `src/model/character.ts` and `MODEL.md`; bump `CHARACTER_SCHEMA_VERSION` if old saves need migrating.
