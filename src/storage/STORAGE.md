# Character store (src/storage)

## Files Covered

| File | Purpose |
|------|---------|
| `index.ts` | Characters, player profiles and the active profile, saved in localStorage behind an async API |

## What it is

Where characters and profiles are saved on the device. The API is async on purpose, so a hosted backend can implement it later without changing callers. Owned by the live sheet.

- Keys: `ff.characters.v1` (every character on the device), `ff.profiles.v1`, `ff.activeProfile.v1`.
- `listCharacters(ownerId)` returns one player's characters; `listAllCharacters()` is for the admin page (`src/admin`).
- `saveCharacter` stamps `updatedAt` and queues the character for cloud upload (`markCharacterDirty` in `src/sync/outbox`); `deleteCharacter` queues the delete.
- `applyRemoteCharacter` and `removeRemoteCharacter` are for sync only: they store the server's copy without queueing an upload (`src/sync/SYNC.md`).
- `onCharactersChanged(fn)` calls back on every save or delete, in this tab (the `ff:characters-changed` event) or another one (the `storage` event).

## Optimizations and Features

- Every read runs saves through `migrateSubclassIds` (`src/rules/subclass`), so old saves and other devices' copies load the same way.
- A full or blocked localStorage fails silently on write and falls back to the default on read, so the app keeps running offline.
