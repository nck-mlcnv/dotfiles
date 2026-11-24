# My Dotfiles

```bash
cd ~/dotfiles && ./install.sh
```

`install.sh` installs what it can via pacman/apt, prints what still needs
manual installation, and stows everything except `system/` (see below).

Two profiles:

- `--full` (default on a real desktop) — everything, including the
  Hyprland/quickshell/foot desktop stack.
- `--minimal` (default when `/proc/version` mentions WSL) — just the
  shell bits: `zsh`, `tmux`, `starship`, `wallust`, `theme`, `nvim`. Use
  this on WSL or any headless/non-desktop box.

Auto-detection just picks the sensible default — pass `--minimal`/`--full`
explicitly to override it either way.

After `install.sh` finishes, apply the palette once so the generated
color files exist (`tmux`/`nvim`, and on `--full` also `foot`, `hyprlock`
and `hyprlauncher` read from these — nothing is generated until this has
run at least once):

```bash
~/.config/theme/apply.sh
```

The single source of colors is `theme/.config/theme/palette.json`.
`apply.sh` (needs `jq` and `wallust`) writes the hyprlock/hyprlauncher
color files directly and feeds the 16 terminal colors to wallust for
foot/tmux/nvim. Re-run it after editing the palette or wiping
`~/.cache/theme`. The quickshell bar reads `palette.json` itself and picks
up changes live, so it doesn't need the script. This step is manual on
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
  that's missing (lazygit, the whole Hyprland stack and quickshell on
  non-Arch systems, Nerd Fonts, etc).
- **The nvim config needs a recent Neovim and a build toolchain.**
  nvim-treesitter (main branch) requires Neovim >= 0.12, `tree-sitter-cli`
  >= 0.26.1 and a C compiler; telescope-fzf-native builds with `make`;
  blink.cmp compiles its fuzzy matcher with `cargo`; Telescope's live grep
  needs `ripgrep`; mason needs `unzip`/`curl`. Arch ships all of it (Rust
  via rustup). Debian/Ubuntu's `neovim` and `tree-sitter-cli` are too old,
  so `install.sh` leaves them out of the apt list and prints where to get
  them instead. lazy.nvim clones itself and every plugin on the first
  `nvim` start, so that first launch needs network access.
- **Generated color files don't exist until you run `apply.sh` once.**
  `foot`, `tmux`, `nvim`, and `hyprlock` all `include`/`source`/load a
  file that `~/.config/theme/apply.sh` writes, directly or via wallust
  (e.g. `~/.config/wallust/tmux-colors.conf`,
  `~/.config/hypr/hyprlock-colors.conf`) — run it after install (see
  above). `tmux.conf` uses `source-file -q` so it survives a missing
  file, and `nvim`'s `colorscheme.lua` checks `filereadable` before
  loading `~/.config/nvim/colors-wallust.lua`, falling back to a
  transparent background with Neovim's default highlighting; `foot`'s
  `include=` and hyprlock's `source =` aren't guarded the same way and
  haven't been verified to fail gracefully if the file is missing. When
  `~/.config/hypr` etc. are stowed as folded directory symlinks, these
  files land inside the repo — `.gitignore` keeps them out of git.
- **foot's color section name depends on the foot version.** `[colors-dark]`
  exists since foot 1.26; the old `[colors]` was deprecated in 1.26 and
  removed in 1.28, so no single name works everywhere (Ubuntu 24.04 ships
  1.16 and fails with "invalid section name: colors-dark"). The wallust
  template `wallust/.config/wallust/templates/foot-colors.ini` uses
  `[colors-dark]`, and `apply.sh` renames it to `[colors]` in the
  generated file when `foot --version` is older than 1.26. Running
  `wallust` directly (not via `apply.sh`) skips that fix.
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
- **quickshell's temperature and GPU readings assume AMD hardware.**
  `quickshell/.config/quickshell/scripts/system-stats.sh` looks up the
  CPU sensor by hwmon name `k10temp` (label `Tctl`), the GPU sensor by
  `amdgpu` (label `edge`), and GPU load via `gpu_busy_percent` under
  `/sys/class/drm`. The lookup is by name, so `hwmonN` renumbering across
  reboots is fine, but on Intel (`coretemp`) or NVIDIA these values come
  back as `null`. Check `cat /sys/class/hwmon/hwmon*/name` and adjust the
  `find_temp_file` calls in that script.
- **`hyprland.lua`'s monitor block is for this machine's display.** The
  `DP-3` rule pins 2560x1440@165 with `vrr = 1` and `bitdepth = 10` (needs
  a 10-bit capable panel). Any other output falls through to the
  catch-all rule (`output = ""`, preferred mode, auto position/scale), so
  on new hardware check `hyprctl monitors` and adjust or drop the `DP-3`
  block.
- **`system/` is not stowed.** `greetd`'s config belongs in
  `/etc/greetd/config.toml`, a root-owned file outside `$HOME`, so it can't
  be symlinked with the rest — `install.sh` prints the `cp` command to run
  instead. It also expects a `start-hyprland` launch script that isn't
  part of this repo.

## Ubuntu 24.04 notes

What it took to get this running on Ubuntu 24.04 LTS (NVIDIA RTX 4060 Ti,
driver 580) after `./install.sh`. The shell side and foot work. The
Hyprland desktop doesn't yet, see the last point.

1. **Neovim >= 0.12** from the official tarball (unpacked to
   `/opt/nvim-linux-x86_64`), since apt's `neovim` is too old.
2. **Rust, wallust and tree-sitter-cli.** `install.sh` skips wallust when
   there's no `cargo`, so on a fresh Ubuntu nothing gets themed:
   ```bash
   curl https://sh.rustup.rs -sSf | sh
   source ~/.cargo/env
   cargo install wallust tree-sitter-cli
   ~/.config/theme/apply.sh
   ```
3. **JetBrainsMono Nerd Font, the Nerd Fonts build.** The plain JetBrains Mono
   from jetbrains.com registers as `JetBrains Mono`, so foot's
   `JetBrainsMono Nerd Font` silently falls back to another font:
   ```bash
   mkdir -p ~/.local/share/fonts/JetBrainsMonoNerd && cd "$_"
   curl -LO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
   unzip JetBrainsMono.zip '*.ttf' && rm JetBrainsMono.zip
   fc-cache -f
   fc-match "JetBrainsMono Nerd Font"   # must name a *NerdFont* file
   ```
4. **zsh as login shell:** `chsh -s /usr/bin/zsh`, then log out and back in.
5. **A Wayland session.** foot is Wayland-only. On NVIDIA, GDM's udev rule
   (`/usr/lib/udev/rules.d/61-gdm.rules`) sets `PreferredDisplayServer=xorg`,
   so plain "Ubuntu" at login is X11. Click your user name, then the gear
   icon, and pick **"Ubuntu on Wayland"**. To make Wayland the default, run
   `sudo ln -s /dev/null /etc/udev/rules.d/61-gdm.rules` and reboot. Check
   it with `echo $XDG_SESSION_TYPE`.
6. **Old foot (1.16).** It needs `[colors]` instead of `[colors-dark]`;
   `apply.sh` now handles this, see the foot bullet under Portability notes.
   A missing `~/.cache/wallust` used to make wallust warn "Couldn't create
   sequence file"; `apply.sh` creates it now.
7. **Still open: Hyprland and quickshell.** Neither is packaged for 24.04,
   and `hyprland.lua` uses the Lua config that only very recent Hyprland
   understands, so it has to be built from source. Until it runs, don't
   install `system/greetd/config.toml` or enable greetd, since it launches
   `start-hyprland`. On this NVIDIA card, quickshell's temperature and GPU
   readings will also be empty (see Portability notes).
