# Package inventory

Package lists for rebuilding the system. They record what is installed, not a ready-made installer; installation scripting is intentionally deferred.

| File | Source |
|---|---|
| `pacman.txt` | Explicitly installed packages (`pacman -Qqe`). Dependencies are resolved by pacman. |
| `aur.txt` | Foreign/AUR packages (`pacman -Qqem`). |
| `cargo.txt` | Global cargo tools (`cargo install --locked`). |
| `npm.txt` | Global npm tools (`npm install -g --prefix ~/.local`). |
| `pnpm.txt` | Global pnpm tools (`pnpm add -g` after deploying the home Dotter profile). |
| `uv.txt` | uv tools (`uv tool install`). |
| `mise.txt` | Global mise tools (`mise use -g`). |

The tool files accept `#` comments and blank lines. `pacman.txt` and `aur.txt` are raw command output.

## Regenerating pacman and AUR lists

```sh
pacman -Qqe > packages/pacman.txt
```

```sh
pacman -Qqem > packages/aur.txt
```

## Inspecting tool-manager lists

```sh
cargo install --list
```

```sh
npm ls -g --depth=0
```

```sh
pnpm ls -g --depth=0
```

```sh
uv tool list
```

```sh
mise ls --global
```

Tool-manager lists are maintained by hand; add a package name when you install one.

## Restoring global pnpm tools

After deploying the home Dotter profile, run from the repository root:

```sh
awk 'NF && $1 !~ /^#/ { print $1 }' packages/pnpm.txt | xargs -r pnpm add -g
```

pnpm puts executables in `~/.local/bin`. Check the installed packages with `pnpm list -g --depth=0`.
