#!/usr/bin/env bash
# Installs the packages these dotfiles assume are present, then stows them.
# Written for Arch (pacman) and Debian/Ubuntu (apt).
#
# Usage:
#   ./install.sh              auto-detect profile (minimal under WSL, full otherwise)
#   ./install.sh --minimal    shell-only: zsh, tmux, starship, wallust, theme, nvim (no desktop apps)
#   ./install.sh --full       everything, including the Hyprland desktop stack
set -euo pipefail

cd "$(dirname "$0")"

# Packages that make sense with no desktop/compositor (e.g. WSL).
# `theme` holds palette.json + apply.sh (needs jq and wallust); it colors
# tmux/foot/nvim too, so it belongs here rather than in the desktop stack.
# nvim's plugins need ripgrep (Telescope live grep), a C compiler + make
# (treesitter parsers, telescope-fzf-native), tree-sitter-cli, and
# unzip/curl (mason). apt's neovim and tree-sitter-cli are too old for
# nvim-treesitter, so on apt both are printed as manual installs instead.
STOW_CORE=(zsh tmux starship wallust theme nvim)
CORE_PACMAN=(stow zsh tmux neovim fzf zsh-autosuggestions zsh-syntax-highlighting lazygit jq ripgrep tree-sitter-cli base-devel unzip curl)
CORE_APT=(stow zsh tmux fzf zsh-autosuggestions zsh-syntax-highlighting jq ripgrep build-essential unzip curl)

# Hyprland desktop stack — needs a real display, skip these under WSL.
STOW_DESKTOP=(foot gtk hypr quickshell)
DESKTOP_PACMAN=(hyprland hyprpaper hypridle hyprlock quickshell udiskie btop easyeffects foot playerctl pavucontrol blueman qt6ct papirus-icon-theme network-manager-applet greetd wl-clipboard)
DESKTOP_APT=(udiskie btop easyeffects foot playerctl pavucontrol blueman qt6ct papirus-icon-theme network-manager-gnome greetd wl-clipboard)

PROFILE=""
case "${1:-}" in
--minimal | --wsl) PROFILE=minimal ;;
--full | --desktop) PROFILE=full ;;
"") ;;
*)
	echo "Usage: $0 [--minimal|--full]" >&2
	exit 1
	;;
esac
if [[ -z "$PROFILE" ]]; then
	if grep -qi microsoft /proc/version 2>/dev/null; then
		PROFILE=minimal
	else
		PROFILE=full
	fi
fi
echo "==> Profile: $PROFILE"

if command -v pacman >/dev/null; then
	PKG_MGR=pacman
elif command -v apt-get >/dev/null; then
	PKG_MGR=apt
else
	echo "No pacman or apt-get found — install packages manually, see README.md." >&2
	exit 1
fi

STOW_PKGS=("${STOW_CORE[@]}")
if [[ "$PKG_MGR" == pacman ]]; then
	PKGS=("${CORE_PACMAN[@]}")
else
	PKGS=("${CORE_APT[@]}")
fi
if [[ "$PROFILE" == full ]]; then
	STOW_PKGS+=("${STOW_DESKTOP[@]}")
	if [[ "$PKG_MGR" == pacman ]]; then
		PKGS+=("${DESKTOP_PACMAN[@]}")
	else
		PKGS+=("${DESKTOP_APT[@]}")
	fi
fi

echo "==> Installing packages via $PKG_MGR"
case "$PKG_MGR" in
pacman) sudo pacman -S --needed "${PKGS[@]}" ;;
apt)
	sudo apt-get update
	sudo apt-get install -y "${PKGS[@]}"
	;;
esac

# Neither Arch's official repos nor apt ship these two reliably (apt: not
# at all; Arch: starship is in extra, wallust is AUR-only) — install both
# the same way regardless of distro, and skip if already present.
echo
echo "==> starship / wallust"
if command -v starship >/dev/null; then
	echo "--> starship already installed, skipping"
else
	echo "--> Installing starship via official installer"
	curl -sS https://starship.rs/install.sh | sh -s -- -y
fi

if command -v wallust >/dev/null; then
	echo "--> wallust already installed, skipping"
elif command -v cargo >/dev/null; then
	echo "--> Installing wallust via cargo"
	cargo install wallust
else
	echo "--> wallust needs Rust/cargo (https://rustup.rs) or an AUR helper"
	echo "      cargo install wallust   (or AUR: yay -S wallust)"
fi

cat <<EOF

==> Not covered above — not in every distro's default repos, install manually:

  lazygit           https://github.com/jesseduffield/lazygit#installation
                    (Arch: covered above via pacman)
  JetBrainsMono Nerd Font
                    https://www.nerdfonts.com/font-downloads
                    (Arch AUR: yay -S ttf-jetbrains-mono-nerd)
EOF

cat <<'EOF'
  Rust/cargo        blink.cmp (nvim) compiles its fuzzy matcher with
                    `cargo build --release` when lazy.nvim installs it:
                    https://rustup.rs
EOF

if [[ "$PKG_MGR" == apt ]]; then
	cat <<'EOF'
  neovim >= 0.12, tree-sitter-cli >= 0.26.1
                    Needed by nvim-treesitter; Debian/Ubuntu repos ship older
                    versions. Neovim: tarball/AppImage from
                    https://github.com/neovim/neovim/releases
                    tree-sitter-cli: cargo install tree-sitter-cli
EOF
fi

if [[ "$PROFILE" == full ]]; then
	cat <<'EOF'
  hyprlauncher      app launcher bound to Super+R in hypr/.config/hypr/hyprland.lua;
                    install your own or AUR: yay -S hyprlauncher
  zen               browser bound to Super+B in hypr/.config/hypr/hyprland.lua;
                    https://zen-browser.app (tarball to /opt/zen, symlink as
                    /usr/local/bin/zen). AUR/Flatpak builds may use another
                    command name, adjust `browser` in hyprland.lua then
  hyprshutdown      optional — Super+M keybind already falls back to hyprctl exit
                    if this isn't installed, see hyprland.lua
  adw-gtk3 theme    https://github.com/lassekongo83/adw-gtk3
                    (Arch AUR: yay -S adw-gtk-theme)
EOF
	if [[ "$PKG_MGR" == apt ]]; then
		cat <<'EOF'
  hyprland, hyprpaper, hypridle, hyprlock
                    Not packaged for Ubuntu/Debian. Build from source, see
                    https://wiki.hyprland.org/Getting-Started/Installation/
                    or use a distro that ships them (Arch, Fedora).
  quickshell        bar, popups and notifications (started as `qs` from
                    hyprland.lua). Not packaged for Ubuntu/Debian, build from
                    source: https://quickshell.org
EOF
	fi
fi

echo
echo "==> Stowing: ${STOW_PKGS[*]}"
for pkg in "${STOW_PKGS[@]}"; do
	stow --restow "$pkg"
done

cat <<'EOF'

==> One manual step left: apply the theme palette once, otherwise
    tmux/foot/nvim/hyprlock have nothing to `include`/`source`:
      ~/.config/theme/apply.sh
EOF

if [[ "$PROFILE" == full ]]; then
	cat <<'EOF'

==> system/ was NOT stowed — those are root-owned system files, not $HOME
    dotfiles. Copy manually, e.g.:
      sudo cp system/greetd/config.toml /etc/greetd/config.toml
    That config also runs a `start-hyprland` launch script (referenced via
    tuigreet --cmd) that isn't part of this repo — install tuigreet
    (AUR: yay -S greetd-tuigreet) and make sure start-hyprland exists on
    PATH for the greeter user before enabling greetd.
EOF
fi
