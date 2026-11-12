---
name: engram-snapshot
description: Snapshots the persistent-memory database (~/.engram/engram.db) into git and pushes to origin. Checkpoints the SQLite WAL, commits engram.db, and pushes. Use when the user asks to "snapshot memory", "save memories to git", "backup engram", or "commit and push engram".
---

# Snapshot the engram memory database

The engram persistent-memory store lives at `~/.engram/engram.db` (a git repo with `origin` pointing at Codeberg). This skill checkpoints the WAL into the main db, commits it, and pushes so memories are synced across machines.

## Steps

1. **Checkpoint the WAL** so `engram.db` is a complete snapshot:
   ```sh
   sqlite3 ~/.engram/engram.db "PRAGMA wal_checkpoint(TRUNCATE);"
   ```
   This merges pending writes from `engram.db-wal` into `engram.db` and truncates the WAL. Without it, the committed `engram.db` would be stale.

2. **Check for changes** in `~/.engram`:
   ```sh
   git -C ~/.engram status --short
   ```
   - If only `engram.db` is modified (and the gitignored `-wal`/`-shm` may show as changed but are ignored), proceed.
   - If there are other unrelated modified/untracked files, stop and flag them to the user before committing — do not sweep them into the snapshot commit.

3. **Stage and commit** `engram.db` with a dated message:
   ```sh
   git -C ~/.engram add engram.db
   git -C ~/.engram commit -m "snapshot memory db YYYY-MM-DD"
   ```
   Replace `YYYY-MM-DD` with today's date. Use imperative mood, lowercase first letter, no trailing period, subject ≤72 chars. If there are already staged changes, commit only what's staged (don't add extras). Match the existing commit style in the repo.

4. **If nothing changed** (no staged and no unstaged modifications to `engram.db` after checkpoint), say so and stop — do not make an empty commit.

5. **Push** to `origin`:
   ```sh
   git -C ~/.engram push
   ```
   Pushing is the explicit purpose of this skill (unlike a generic commit skill), so push without asking for confirmation.

6. **Report** the commit hash, branch (`main`), and that it's pushed. Mention if the WAL had significant pending data before checkpoint (e.g. WAL file size > 100KB before checkpoint).

## Never

- Skip the checkpoint — a stale `engram.db` snapshot is worse than none.
- `--force` push. The rebase-based history should always be fast-forward. If a non-ff push is required, stop and ask the user.
- Commit `engram.db-wal` or `engram.db-shm` — they're transient and gitignored.
- Add Co-authored-by / Generated-by / AI trailer lines.
- Use `--no-verify` or amend a previous commit unless explicitly asked.

## Caveats to surface

- If the engram daemon/service is actively running and writing, the db can change mid-snapshot. The checkpoint still produces a valid point-in-time snapshot, but a concurrent write right after `git add` could leave the committed tree slightly out of sync with disk. For a personal memory store this is usually acceptable.
- If the WAL was very large (>1MB) before checkpoint, mention it — it may indicate the daemon hasn't been checkpointing automatically.