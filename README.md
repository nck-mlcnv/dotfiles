# My Dotfiles

```bash
cd ~/dotfiles && ./install.sh
```

`install.sh` installs what it can via pacman/apt, prints what still needs
manual installation, and stows everything except `system/` (see below).

Two profiles:

- `--full` (default on a real desktop) — everything, including the
  Hyprland/waybar/mako/foot desktop stack.
- `--minimal` (default when `/proc/version` mentions WSL) — just the
  shell bits: `zsh`, `tmux`, `starship`, `wallust`. Use this on WSL or any
  headless/non-desktop box. Add `nvim` to `STOW_CORE` in `install.sh` once
  its config lands here.

Auto-detection just picks the sensible default — pass `--minimal`/`--full`
explicitly to override it either way.

After `install.sh` finishes, apply a colorscheme once so wallust's
generated files exist (`tmux`, and on `--full` also `foot`/`mako`/`waybar`
read from these — nothing is generated until this has run at least once):

```bash
wallust cs theme
```

`theme` is the colorscheme shipped in
`wallust/.config/wallust/colorschemes/theme.json`; re-run this any time
you switch schemes or wipe `~/.cache/wallust`. This step is manual on
purpose — `install.sh` does not run it for you.

## Portability notes

Written on Arch + Hyprland; things to check when moving to a new machine
or distro:

- **System package paths differ by distro.** `fzf`, `zsh-autosuggestions`,
  and `zsh-syntax-highlighting` install to different locations on Arch vs.
  Debian/Ubuntu. `zsh/.zshrc` handles this with a `try_source` helper that
  checks both known paths — if a `source` line ever fails with "no such
  file", that's the pattern to extend.
- **Not every package is in every distro's repos.** `install.sh` installs
  `starship` and `wallust` itself (official installer / `cargo install`,
  since neither is in apt) and prints a manual-install list for the rest
  that's missing (lazygit, the whole Hyprland stack on non-Arch systems,
  Nerd Fonts, etc).
- **`wallust`'s generated files don't exist until you apply a colorscheme
  once.** `mako`, `foot`, `tmux`, `waybar`, and `nvim` all `include`/
  `source`/load a file wallust writes (e.g.
  `~/.cache/wallust/tmux-colors.conf`) — run `wallust cs theme` after
  install (see above). `tmux.conf` uses `source-file -q` so it survives a
  missing file, and `nvim`'s `colorscheme.lua` checks `filereadable`
  before loading `~/.config/nvim/colors-wallust.lua`, falling back to a
  transparent background with Neovim's default highlighting; `mako`/
  `foot`'s `include=` isn't guarded the same way and hasn't been verified
  to fail gracefully if it's missing.
- **On WSL, `wallust` doesn't control the terminal's own background.** On
  Arch + foot, `foot-colors.ini` sets foot's background to the same
  wallust color tmux's status bar uses, so they always match. Under WSL
  the terminal is Windows Terminal, which isn't wallust-templated — its
  background is whatever you set manually in its profile. That's why
  `tmux-colors.conf`'s status-style uses `bg=default` instead of
  `bg={{ background }}`: it lets the status bar inherit the real
  terminal background instead of painting a second, possibly-mismatched
  one on top of it. This is harmless on a real Linux/foot setup too,
  since `default` there already resolves to the same color wallust set.
- **`waybar`'s CPU temperature sensor path is hardware-specific, not just
  distro-specific.** `hwmon-path-abs` in
  `waybar/.config/waybar/config.jsonc` is a PCI bus path for this
  machine's AMD k10temp sensor. On different hardware, find the right one
  with `ls /sys/class/hwmon/hwmon*/name` and update it.
- **`system/` is not stowed.** `greetd`'s config belongs in
  `/etc/greetd/config.toml`, a root-owned file outside `$HOME`, so it can't
  be symlinked with the rest — `install.sh` prints the `cp` command to run
  instead. It also expects a `start-hyprland` launch script that isn't
  part of this repo.
