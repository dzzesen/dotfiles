---
name: engram-backup
description: Backs up Engram persistent memory to the private GitHub repository dzzesen/my-engram by exporting new memories as chunks, committing them and pushing. Use when the user asks to "back up memory", "backup engram", "sync memory to git", or accepts an end-of-task memory backup offer.
---

# Back up Engram memory

The live database stays in `~/.engram/` and is never committed. The backup is the
clone at `~/dev/my-engram`, which holds only `.engram/manifest.json` and append-only
gzipped chunks in `.engram/chunks/`. `engram sync` always writes to `./.engram`
relative to the current directory, so run it from the clone.

## Steps

1. If `~/dev/my-engram` is missing, clone it:
   ```sh
   git clone git@github.com:dzzesen/my-engram.git ~/dev/my-engram
   ```
2. Update the clone:
   ```sh
   git -C ~/dev/my-engram pull --ff-only
   ```
3. Export new memories from inside the clone:
   ```sh
   cd ~/dev/my-engram && engram sync --all --include-prompts
   ```
   If it prints `Nothing new to sync`, report that and stop.
4. Commit only the chunk export:
   ```sh
   git -C ~/dev/my-engram add .engram
   git -C ~/dev/my-engram commit -m "sync engram memories YYYY-MM-DD"
   ```
   Use today's date.
5. Push to `main`; this push is the purpose of the skill:
   ```sh
   git -C ~/dev/my-engram push
   ```
6. Report the new chunk ID, the counts `engram sync` printed, and the commit hash.

## Restore

From a fresh clone, run `engram sync --import` inside `~/dev/my-engram`. It rebuilds
sessions, observations, prompts and relations; pins and empty sessions are not
restored.

## Never

- Commit `engram.db`, its `-wal`/`-shm` files, or anything outside `.engram/`.
- Edit or delete existing chunks or `manifest.json` by hand.
- Force-push, amend, or add trailers to the commit.
