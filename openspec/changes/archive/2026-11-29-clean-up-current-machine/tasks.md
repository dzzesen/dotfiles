# Tasks

## 1. Verify and switch file defaults

- [x] 1.1 Check the live user session, installed desktop entries, and current associations. Present the proposed Loupe image types and mpv WebM change, the existing Dux Files folder and browser defaults to preserve, and the rollback plan. Verify the proposed types come from the installed desktop entries and obtain approval before changing defaults.
- [x] 1.2 Back up the affected user association file or record that it did not exist, then apply only the approved image and WebM defaults. Verify all selected types, preserve folder and HTTP/HTTPS defaults and unrelated association entries, and confirm a representative image and WebM open in Loupe and mpv in the user's normal session. Stop before related uninstalls if any check fails.
- [x] 1.3 Verify the install reason for `mpv`; if it is still a dependency, obtain approval to mark it explicitly installed and do so without reinstalling it. Verify Pacman lists `mpv` as explicit and `install.sh` already keeps it.

## 2. Remove retired apps in reviewed batches

- [x] 2.1 Use the exact-removal and rollback checks in `design.md` for `aichat` and `neovim`. Show the preview and obtain approval for the actual installed subset before removal. Verify the approved packages are absent, the `ai` and `aia` shortcuts stay retired, and Vim, Zed, and any affected update-editor workflow remain usable.
- [x] 2.2 Recheck Dux Files, Loupe, and mpv before previewing `luciole-git`, `dolphin`, `gwenview`, and `haruna`. Obtain approval for the exact removal set. Verify only those packages were removed, `mpv` remains explicit, Dux Files still opens folders, images and WebM still open in the selected apps, and Plasma and shared settings are unchanged.
- [x] 2.3 Preview `cachyos-micro-settings`, `micro`, `nano-syntax-highlighting`, `nano`, `kate`, and `konsole`, checking companion package dependencies. Obtain approval for the exact removal set and verify removals, local editor data preservation, and continued availability of Kitty, Vim, and Zed.
- [x] 2.4 Preview `kdenlive`, `steam`, and `widelands` without dependency removal and obtain approval for the exact set. Verify those packages are absent, OBS Studio and graphics packages remain, and no game saves, libraries, projects, Windows data, or user profiles were targeted.
- [x] 2.5 Establish a working Claude Desktop Code session and verify a rollback source for `claude-code`. Preview the standalone CLI removal by itself and obtain separate approval. After removal, verify the CLI package is absent, Desktop and its shared agent settings remain intact, and a new Desktop Code session works. If not, stop and offer rollback.

## 3. Verify the integrated result

- [x] 3.1 Compare verified live package state and file defaults with `install.sh` and the approved plan. Leave already-correct inventory lines alone and update them only if verified outcomes require it. Report completed, failed, or deferred operations; confirm no privileged profile, boot/storage, Plasma/KWallet, or local data cleanup occurred. Keep any later app-specific settings cleanup separate.
