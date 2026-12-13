# Shortcuts-Übersicht

Alle Tastenkürzel, die in diesem Repo konfiguriert sind. Bei Änderungen an
`hypr/.config/hypr/hyprland.lua`, `tmux/.tmux.conf`, `zsh/.zshrc` oder den
Keymaps unter `nvim/.config/nvim/lua/` bitte hier mit nachziehen.

## Hyprland

`mainMod` = `SUPER` (Windows-Taste)

| Shortcut | Aktion |
|---|---|
| `SUPER + Q` | Terminal öffnen (`foot`) |
| `SUPER + C` | Fenster schließen |
| `SUPER + M` | `hyprshutdown` (falls installiert), sonst Hyprland beenden |
| `SUPER + E` | Dateimanager öffnen (`thunar`) |
| `SUPER + V` | Fenster floaten (toggle) |
| `SUPER + R` | Launcher öffnen (`hyprlauncher`) |
| `SUPER + I` | „Wach bleiben“: automatischen Ruhezustand aus-/einschalten, mit Meldung. Solange er aus ist, zeigt die Leiste eine Kaffeetasse. Der Bildschirm geht weiterhin nach 10 min aus. Nach einem Neustart wieder normal |
| `SUPER + P` | Optionale Bildschirme ab-/anschalten, mit Meldung in der Leiste. Nur auf Rechnern mit `optional = true` in `monitors/<hostname>.lua` (auf `arch-desktop`: der LG). Zustand bleibt über Reloads und Neustarts erhalten |
| `SUPER + SHIFT + P` | Pseudo-Tiling |
| `SUPER + J` | Split umschalten (nur Dwindle-Layout) |
| `SUPER + B` | Browser öffnen (`zen`) |
| `SUPER + F` | Vollbild (toggle) |
| `SUPER + ←/→/↑/↓` | Fokus zwischen Fenstern bewegen |
| `SUPER + 0–9` | Zu Workspace 0–9 wechseln |
| `SUPER + SHIFT + 0–9` | Aktives Fenster zu Workspace 0–9 verschieben |
| `SUPER + S` | Scratchpad-Workspace `magic` togglen |
| `SUPER + SHIFT + S` | Aktives Fenster in Scratchpad `magic` verschieben |
| `SUPER + Mausrad hoch/runter` | Zum nächsten/vorherigen Workspace wechseln |
| `SUPER + linke Maustaste + ziehen` | Fenster verschieben |
| `SUPER + rechte Maustaste + ziehen` | Fenster resizen |

### Multimedia-Tasten

| Taste | Aktion |
|---|---|
| `XF86AudioRaiseVolume` | Lautstärke +5 % |
| `XF86AudioLowerVolume` | Lautstärke −5 % |
| `XF86AudioMute` | Stummschalten togglen |
| `XF86AudioMicMute` | Mikrofon stummschalten togglen |
| `XF86AudioNext` | Nächster Titel (`playerctl`) |
| `XF86AudioPrev` | Vorheriger Titel (`playerctl`) |
| `XF86AudioPlay` / `XF86AudioPause` | Play/Pause (`playerctl`) |

### Quickshell-Leiste (Maus, keine globalen Shortcuts)

| Aktion | Effekt |
|---|---|
| Klick auf Workspace-Zahl | Zu diesem Workspace wechseln |
| Scroll hoch/runter über Workspaces | Vorheriger/nächster Workspace auf diesem Monitor |
| Klick auf Uhr | Kalender-Popup |
| Klick auf Systemwerte (CPU, RAM, …) | System-Popup |
| Klick auf Glocke / Lautstärke / Bluetooth / Netzwerk / Power | Jeweiliges Popup |
| Klick auf Kaffeetasse (nur bei „Wach bleiben“ sichtbar) | Automatischen Ruhezustand wieder einschalten |
| Schalter „Wach bleiben“ im Power-Popup | Automatischen Ruhezustand aus-/einschalten |
| Klick auf freie Stelle der Leiste | Offenes Popup schließen |
| `Esc` | Offenes Popup schließen |
| `Enter` / `Esc` im WLAN-Passwortfeld | Verbinden / nur die Eingabe abbrechen |
| Klick auf Benachrichtigung (Toast oder Zentrale) | Standardaktion der Benachrichtigung |

## tmux

Prefix ist auf `Ctrl + A` umgelegt (statt `Ctrl + B`).

| Shortcut | Aktion |
|---|---|
| `Ctrl + A` | Prefix (danach die folgenden Kombinationen) |
| `Prefix` dann `\|` | Horizontal splitten (im aktuellen Pfad) |
| `Prefix` dann `-` | Vertikal splitten (im aktuellen Pfad) |
| Maus | aktiviert (Panes/Windows klick- und resizebar) |

Alle Standard-tmux-Shortcuts (Fenster wechseln, Pane navigieren, etc.)
gelten weiterhin unter dem neuen Prefix `Ctrl + A`.

## zsh

Emacs-Keymap (`bindkey -e`) als Basis, zusätzlich:

| Shortcut | Aktion |
|---|---|
| `Entf` | Zeichen löschen |
| `Strg + →` / `Strg + ←` | Wort vor/zurück |
| `Alt + →` / `Alt + ←` | Wort vor/zurück |
| `Pos1` (Home) | Zeilenanfang |
| `Ende` (End) | Zeilenende |
| `Strg + Entf` | Wort nach rechts löschen |
| `Strg + Backspace` | Wort nach links löschen |
| `Bild ↑` (PgUp) | Rückwärts in der History suchen |
| `Bild ↓` (PgDn) | Vorwärts in der History suchen |

Zusätzlich bindet `fzf` beim Sourcen seiner `key-bindings.zsh` (siehe
`try_source`-Aufrufe in `zsh/.zshrc`) die üblichen fzf-Shortcuts:

| Shortcut | Aktion |
|---|---|
| `Strg + R` | Fuzzy-Suche in der Shell-History |
| `Strg + T` | Fuzzy-Datei-Auswahl, Pfad in die Kommandozeile einfügen |
| `Alt + C` | Fuzzy-Verzeichniswechsel (`cd`) |

## Neovim

Leader ist `Leertaste`.

| Shortcut | Modus | Aktion |
|---|---|---|
| `Leader` dann `p` `v` | Normal | Dateibrowser öffnen (netrw, `:Ex`) |
| `Leader` dann `p` `f` | Normal | Telescope: Dateien suchen |
| `Leader` dann `p` `s` | Normal | Telescope: Live-Grep im Projekt |
| `Strg + P` | Normal | Telescope: Git-Dateien suchen (inkl. versteckter) |
| `Esc` | Normal | Suchmarkierung ausblenden (`:nohlsearch`) |

Die Autovervollständigung `blink.cmp` nutzt das `default`-Preset (siehe
`keymap = { preset = 'default' }` in `lua/plugins/plugins.lua`):

| Shortcut | Modus | Aktion |
|---|---|---|
| `Strg + Leertaste` | Insert | Menü öffnen, nochmal: Doku ein-/ausblenden |
| `Strg + Y` | Insert | Vorschlag übernehmen |
| `Strg + E` | Insert | Menü abbrechen |
| `Strg + N` / `Strg + P`, `↓` / `↑` | Insert | Nächster/vorheriger Vorschlag |
| `Strg + F` / `Strg + B` | Insert | Doku-Fenster runter/hoch scrollen |
| `Tab` / `Shift + Tab` | Insert | Im Snippet zum nächsten/vorherigen Platzhalter |
