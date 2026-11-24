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
- **Ctrl+V paste in zsh needs Wayland + `wl-clipboard`.** The
  `clipboard-paste` widget in `zsh/.zshrc` reads the clipboard with
  `wl-paste` (installed with `--full`). It only binds when `wl-paste`
  exists and only pastes when `$WAYLAND_DISPLAY` is set; otherwise (SSH,
  WSL without WSLg, `--minimal`) Ctrl+V stays zsh's default
  `quoted-insert`. Under WSL, Windows Terminal normally pastes on Ctrl+V
  itself, so zsh never sees it there.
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
- **Monitor layouts are per host.** `hyprland.lua` only does
  `require("monitors")`; `hypr/.config/hypr/monitors/init.lua` then loads
  `monitors/<hostname>.lua` (short name from `/etc/hostname`, returns a list
  of `hl.monitor` rule tables) if that file exists, and always adds the
  catch-all rule (`output = ""`, preferred mode, auto position/scale) for
  anything unlisted. Only `arch-desktop.lua` exists so far: Dell G2724D at
  `0x0` (2560x1440@165, `bitdepth = 10`, needs a 10-bit capable panel) and
  the LG UltraFine 4K to its right at `2560x0` (scale 1.5), both with
  `vrr = 1`. The LG stays "connected" over HDMI even when powered off, so
  it's marked `optional = true`: `SUPER + P` disables and re-enables it in
  Hyprland (no signal, so it drops into standby) and shows a toast via
  `qs ipc call monitors toggled`. That bind is only registered on hosts
  whose file has an optional display. The off state is kept outside the
  repo in `$XDG_STATE_HOME/hypr/optional-monitors-off` and survives
  reloads and reboots — if a display stays dark after login, press
  `SUPER + P` or delete that file. Displays are matched by `desc:` (make,
  model and serial from `hyprctl monitors`), not by port name, so the
  rules survive swapping cables or GPU ports — but they only match those
  exact physical units. VRR is set per monitor rather than via the global
  `misc.vrr`, so unknown displays (laptop panels, VMs, projectors) run
  without it. On a new machine: check `hyprctl monitors`, create
  `monitors/$(cat /etc/hostname).lua`, then `stow -R hypr`.
- **`system/` is not stowed.** `greetd`'s config belongs in
  `/etc/greetd/config.toml`, a root-owned file outside `$HOME`, so it can't
  be symlinked with the rest — `install.sh` prints the `cp` command to run
  instead. It also expects a `start-hyprland` launch script that isn't
  part of this repo.
