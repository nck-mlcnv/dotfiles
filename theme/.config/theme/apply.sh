#!/usr/bin/env bash
# Überträgt palette.json auf die Programme außerhalb der Leiste.
# Nach jeder Änderung an palette.json einmal ausführen. Die Leiste liest die
# Datei selbst und braucht das Skript nicht.
#
# wallust:     foot, tmux, Neovim (16 Terminalfarben, Templates in wallust.toml)
# hyprlock:    ~/.config/hypr/hyprlock-colors.conf (per source eingebunden)
# hyprlauncher: ~/.config/hypr/hyprtoolkit.conf
set -euo pipefail

config="${XDG_CONFIG_HOME:-$HOME/.config}"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/theme"
palette="$config/theme/palette.json"

for tool in jq wallust; do
    command -v "$tool" >/dev/null || { echo "apply.sh: $tool fehlt" >&2; exit 1; }
done

jq -e '
    def hex: type == "string" and test("^#[0-9a-fA-F]{6}$");
    ([.bg, .base, .bar, .raised, .surface, .border, .muted, .text, .accent] | all(hex))
    and (.ansi | type == "array" and length == 16 and all(hex))
' "$palette" >/dev/null || {
    echo "apply.sh: $palette ist unvollständig oder enthält ungültige Farben" >&2
    exit 1
}

# Schreibt stdin nach $1. Die Zieldatei wird erst ersetzt, wenn alles da ist.
write() {
    local target=$1 tmp
    mkdir -p "$(dirname "$target")"
    tmp=$(mktemp "$target.XXXXXX")
    cat > "$tmp"
    chmod 644 "$tmp"
    mv -f "$tmp" "$target"
}

# hyprlock: mutedHex steht ohne rgb(), weil es in Pango-Markup eingesetzt wird.
jq -r '
    def rgb: "rgb(" + ltrimstr("#") + ")";
    "# Erzeugt von ~/.config/theme/apply.sh aus palette.json. Nicht von Hand ändern.",
    "$bg = \(.bg | rgb)",
    "$bar = \(.bar | rgb)",
    "$border = \(.border | rgb)",
    "$muted = \(.muted | rgb)",
    "$mutedHex = \(.muted | ltrimstr("#"))",
    "$text = \(.text | rgb)",
    "$accent = \(.accent | rgb)"
' "$palette" | write "$config/hypr/hyprlock-colors.conf"

# hyprlauncher
jq -r '
    def argb: "0xFF" + ltrimstr("#");
    "# Erzeugt von ~/.config/theme/apply.sh aus palette.json. Nicht von Hand ändern.",
    "background = \(.bar | argb)",
    "base = \(.raised | argb)",
    "alternate_base = \(.surface | argb)",
    "text = \(.text | argb)",
    "bright_text = \(.text | argb)",
    "link_text = \(.accent | argb)",
    "accent = \(.accent | argb)",
    "accent_secondary = \(.accent | argb)",
    "rounding_large = 8",
    "rounding_small = 6",
    "font_family = JetBrainsMono Nerd Font",
    "font_family_monospace = JetBrainsMono Nerd Font"
' "$palette" | write "$config/hypr/hyprtoolkit.conf"

# Terminal, tmux, Neovim. wallust ändert auch offene Terminals sofort.
jq '{
    special: {background: .base, foreground: .text, cursor: .text},
    colors: (.ansi | to_entries | map({key: "color\(.key)", value: .value}) | from_entries)
}' "$palette" | write "$cache/wallust-scheme.json"
# wallust legt seinen Cache-Ordner nicht selbst an und warnt sonst beim
# ersten Lauf ("Couldn't create sequence file").
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/wallust"
wallust cs -q -f pywal "$cache/wallust-scheme.json"

# foot: [colors-dark] gibt es erst ab 1.26, [colors] seit 1.28 nicht mehr.
# Das Template nutzt [colors-dark]; für älteres foot (z. B. Ubuntu 24.04
# mit 1.16) wird der Abschnitt hier umbenannt.
foot_colors="$config/foot/colors-wallust.ini"
if command -v foot >/dev/null && [[ -f "$foot_colors" ]]; then
    foot_version=$(foot --version | awk '{print $3}')
    if [[ $(printf '%s\n' "$foot_version" 1.26.0 | sort -V | head -n1) != 1.26.0 ]]; then
        sed -i 's/^\[colors-dark\]$/[colors]/' "$foot_colors"
    fi
fi

# Offene tmux-Sitzungen neu einfärben (wallust.toml kennt keine Hooks).
if command -v tmux >/dev/null && tmux list-sessions >/dev/null 2>&1; then
    tmux source-file "$config/wallust/tmux-colors.conf"
fi
