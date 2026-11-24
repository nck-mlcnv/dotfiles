# Working in this repo

Stow-managed dotfiles for Arch + Hyprland, plus a minimal shell-only
profile used on WSL. Each top-level dir (`zsh`, `tmux`, `hypr`, ...) is a
stow package; `system/` is the one exception (root-owned files, not
stowed — see below).

## Distro-agnostic configs

- Never hardcode a `/usr/share/...`-style system path for a plugin/tool
  directly in a config. Arch and Debian/Ubuntu ship the same packages at
  different paths (e.g. `/usr/share/fzf/` vs `/usr/share/doc/fzf/examples/`,
  `/usr/share/zsh/plugins/x/` vs `/usr/share/x/`). Use the `try_source`
  helper pattern in `zsh/.zshrc` — try each known path, silently continue
  if none exist.
- Guard aliases/`eval` calls that depend on a specific tool or distro with
  `command -v <tool> >/dev/null &&` (see `pacclean`, `lg`, `vim`, the
  `starship init` line in `zsh/.zshrc`). A missing binary should never
  break shell startup or throw an error on another distro.
- `source-file`/`include` directives that depend on generated state (e.g.
  wallust's tmux cache) should degrade quietly on a fresh install where
  that state doesn't exist yet (`tmux source-file -q ...`).

## install.sh

Single source of truth for "what needs to be installed where." When
adding a new dependency:

- Same package name on both distros → add to `CORE_PACMAN`/`CORE_APT` (or
  `DESKTOP_*`) as appropriate.
- Different name per distro (like `mako` vs `mako-notifier`) → add the
  right name to each array.
- Not packaged on one or both distros (AUR-only, cargo install, curl
  script, build-from-source) → do NOT silently skip it. Add it to the
  printed manual-install section instead, with a one-line install hint.

Two profiles, decided by `STOW_CORE` vs `STOW_DESKTOP` at the top of the
script:

- **`STOW_CORE`** — works with no display/compositor (WSL, headless).
  Currently `zsh tmux starship wallust theme nvim`.
- **`STOW_DESKTOP`** — needs Hyprland/a real desktop (`foot gtk hypr
  quickshell`). New desktop-only configs go here, not in core.

When you touch `install.sh`, re-run the stub-command smoke test before
calling it done: fake `sudo`/`pacman`/`apt-get`/`stow` on `PATH` that just
echo their args, then run `--minimal`, `--full`, and no-flag against them
to confirm the package/stow lists build correctly. Never actually invoke
sudo/pacman/apt on the user's behalf — that's the user's call to run.

## `system/`

Files under `system/` (e.g. `greetd/config.toml`) belong in root-owned
system locations (`/etc/...`), not `$HOME`, so they're deliberately
excluded from the stow loop in `install.sh`. If you add something new
here, don't add it to `STOW_CORE`/`STOW_DESKTOP` — instead print the
manual `cp`/`ln` command the user needs to run, same as the existing
greetd note at the bottom of `install.sh`.

## Hardware-specific values

Some config values are tied to *this machine*, not just this distro —
e.g. the per-host monitor rules in `hypr/.config/hypr/monitors/<hostname>.lua`,
or quickshell's `scripts/system-stats.sh` looking up AMD-only sensor names
(`k10temp`, `amdgpu`). If you add something similarly
machine-specific, flag it in the README's "Portability notes" section so
it's not mistaken for a plain distro difference.

Monitor rules never go into `hyprland.lua` itself: put them in that
host's `monitors/<hostname>.lua`, which returns a list of rule tables
(not direct `hl.monitor` calls — `monitors/init.lua` applies them). Match
displays by `desc:` rather than port name (`DP-3`, `HDMI-A-1` move with
cables/GPUs), set `vrr` per monitor instead of the global `misc.vrr`, and
mark displays that should be switchable with `SUPER + P` as
`optional = true` (plus a short `label` for the Quickshell toast) instead
of adding new binds — the bind only exists on hosts that have one.
`monitors/init.lua` owns the catch-all rule.

## Shortcuts

`SHORTCUTS.md` documents every keybinding actually configured in this
repo. Any change to keybindings in `hypr/.config/hypr/hyprland.lua`,
`tmux/.tmux.conf`, the `[key-bindings]` section of
`foot/.config/foot/foot.ini`, the custom `bindkey` lines in `zsh/.zshrc`, or the
nvim keymaps (`vim.keymap.set` calls and the blink.cmp preset under
`nvim/.config/nvim/lua/`) must be reflected there in the same change —
don't leave it to a separate pass. Only document bindings this repo
actually sets, not upstream defaults of the tool being configured.

## README

Keep the "Portability notes" section current — it's the checklist for
"what to watch out for when moving this to a new machine." When you fix a
portability gotcha (a hardcoded path, a missing package, a
distro/hardware assumption), add or update a bullet there rather than
letting the fix speak for itself in the diff.
