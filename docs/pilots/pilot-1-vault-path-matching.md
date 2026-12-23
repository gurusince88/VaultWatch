# Pilot 1 Acceptance Contract: Match The Exact Vault Path, And Add Unit Tests

Effort ID: `pilot-1-vault-path-matching`
Builder: Codex. Reviewer: Claude Code. Base: `main`.

## Goal

VaultWatch must never mistake one vault's sync for another's.

## Problem

`VaultSupervisor.externalSyncPIDs(for:)` decides whether an `ob sync` process belongs to a vault with
`cmd.contains(path)`. A vault at `/Users/me/Notes` therefore also matches a process syncing
`/Users/me/Notes Archive` or `/Users/me/Notes/Work`. From reading the code, two things can go wrong:

- **False block:** the shorter-named vault reports "Another `ob sync` is already running" and stays stopped.
- **Wrong process stopped:** **Take Over** sends SIGTERM to every matching process, including the other vault's.

This has not been reproduced in the running app. Start with a failing test that proves it.

## Acceptance Checklist

1. A failing test shows the false match before the fix, in its own commit.
2. Matching is a pure function that takes process-list text and a vault path and returns PIDs, so
   tests never start `ps` or `ob`.
3. The value after `--path` (including `--path=<value>`) must equal the vault path after stripping
   trailing slashes from both values, preserving root `/`. It ends at the end of the command or at
   a known `ob sync` option (`--continuous`, `--path`, `--help`, or `-h`, matched as complete
   option names). Vault paths may contain spaces and ` -`, which must remain part of the value.
4. Tests cover: exact match; a sibling with the same prefix; a nested vault; a path with spaces; a
   trailing slash; `--continuous` before and after `--path`; `ob sync-status` (not a sync); and
   VaultWatch's own PID.
5. A real duplicate `ob sync` on the same vault is still detected, whether it runs as `ob` or through `node`.
6. A `VaultWatchTests` target exists and `swift test` passes. It also has basic tests for
   `SyncEventParser` prefix order and for loading an older `config.json`.
7. The `Build & Release` workflow runs `swift test` before the build step. Nothing else in it changes.
8. All gates in `AGENTS.md` pass.

## Out Of Scope

- Changing restart timing, shutdown, or the UI.
- `VERSION`, release notes, signing, or publishing.
- Running `./test.sh`. The maintainer runs it before merging.

## Seen While Reading, Not Part Of This Pilot

`ActivityStore.loadHistory` reads the last 1 MB of a log and decodes it as UTF-8 in one go. If that
cut lands inside a multi-byte character, decoding can fail and the history loads empty.
