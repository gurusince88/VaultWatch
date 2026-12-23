# VaultWatch — agent guide

For any coding agent in this repo (Claude Code reads it through `CLAUDE.md`; Codex and Cursor
read it directly). A macOS 13+ menu bar app that supervises `ob sync` for Obsidian vaults.
SwiftUI, Swift Package, no dependencies. `README.md` has the feature list and the module table.

## Hard rules

1. **Do not touch a live vault.** Never run `./test.sh`, `./build.sh --install`, `ob sync`,
   `ob sync-setup`, or `ob login` unless the maintainer asks in this session. They restart real
   syncing, and `test.sh --activity` writes to and deletes from a real vault that syncs to other devices.
2. **Do not stop processes you did not start.** No `pkill VaultWatch`, no `kill` on an `ob` process.
3. **Do not release.** Never change `VERSION` or create a `v*` tag. A new `VERSION` on `main`
   publishes a GitHub Release automatically.
4. **Do not push to `main`, and never force-push.** Work on a branch; the maintainer merges.
5. Never handle Obsidian credentials. Login stays in Terminal, by design.
6. Never commit real vault names, note titles, home-folder paths, or log excerpts. Use made-up ones.

## Things that are easy to break

- **All mutable state in `VaultSupervisor` belongs to its `queue`.** UI callbacks go out on the main queue.
- **Quitting must not orphan `ob`:** SIGTERM first, wait, SIGKILL only as a last resort.
- **One `ob sync` per vault.** Two syncs on one vault can conflict and damage notes.
- **Activity comes from parsing `ob` log text.** Prefix order in `SyncEventParser` matters.
- **Old `config.json` files must keep loading.** New settings need a default in `init(from:)`.
- `build.sh` must keep working with the bash 3.2 that ships with macOS.

## How work flows

| Step | Who | Output |
|---|---|---|
| 1. Contract | Maintainer approves | `docs/pilots/<effort>.md` with a numbered checklist |
| 2. Build | Agent A, own worktree and branch | Small commits, gates green |
| 3. Review | Agent B, **a different vendor's model**, read-only | Findings with `file:line`, or "no findings" |
| 4. Fix | Agent A | Each finding fixed, or answered with a reason |
| 5. Merge | Maintainer | Pull request into `main` |

Stay inside the contract. Note other problems in the pull request instead of fixing them. The pull
request says what changed, what was tested, and what a human still needs to check.

**Reviewer:** read the contract, then `git diff origin/main...HEAD`. Do not edit files. Look for, in
order: two syncs on one vault, a signal sent to the wrong process, orphaned `ob`, state touched off
its queue, behavior the contract did not ask for, missing tests. Skip style.

## Gates

Run these before saying the work is done, and report the real results.

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer   # swift test needs full Xcode
git diff --check
swift build -c release
swift test        # once the test target from pilot 1 exists
./build.sh        # assembles build/VaultWatch.app only; never add --install
```

`./test.sh` is the maintainer's end-to-end check on a real vault. Ask for it in the pull request
when supervisor behavior changes.
