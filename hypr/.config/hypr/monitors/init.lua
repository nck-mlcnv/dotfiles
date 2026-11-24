-- Monitor-Setup: erst die Regeln für diesen Rechner, dann die Rückfall-Regel.
--
-- Pro Rechner eine Datei monitors/<hostname>.lua (Hostname aus /etc/hostname),
-- die eine Liste von hl.monitor-Regeln zurückgibt. Bildschirme dort per
-- "desc:<Beschreibung>" ansprechen, nicht per Port (DP-3, HDMI-A-1 …):
-- Portnamen hängen an GPU, Anschluss und Kabel. Die Beschreibungen zeigt
-- `hyprctl monitors`. VRR nur pro Bildschirm setzen, nicht global über misc.vrr.
--
-- Zusätzliche Felder, die nicht an Hyprland gehen:
--   optional = true   Bildschirm lässt sich mit toggle_optional() ab- und
--                     anschalten (in hyprland.lua auf SUPER + P, nur auf
--                     Rechnern mit mindestens einem optionalen Bildschirm).
--                     Abgeschaltet bekommt er kein Signal mehr und geht von
--                     selbst in Standby; seine Workspaces wandern auf die
--                     übrigen Bildschirme. Der Zustand liegt in
--                     $XDG_STATE_HOME/hypr/optional-monitors-off und übersteht
--                     Reloads und Neustarts.
--   label = "…"       Anzeigename für die Meldung in der Quickshell-Leiste.

local M = {}

local LOCAL_KEYS = { optional = true, label = true }

local function hostname()
    local f = io.open("/etc/hostname")
    if not f then
        return nil
    end
    local line = f:read("l")
    f:close()
    -- Nur den Kurznamen, falls dort ein FQDN steht ("host.example.org")
    return line and line:match("^%s*([^.%s]+)")
end

local STATE_DIR = (os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")) .. "/hypr"
local STATE_FILE = STATE_DIR .. "/optional-monitors-off"

local function read_optional_off()
    local f = io.open(STATE_FILE)
    if f then
        f:close()
        return true
    end
    return false
end

-- Nur Persistenz: Schlägt das Schreiben fehl, gilt der Zustand bis zum nächsten Reload.
local function write_optional_off(off)
    if not off then
        os.remove(STATE_FILE)
        return
    end
    local f = io.open(STATE_FILE, "w")
    if not f then
        os.execute(string.format("mkdir -p %q", STATE_DIR))
        f = io.open(STATE_FILE, "w")
    end
    if f then
        f:close()
    end
end

local function shell_quote(s)
    return "'" .. s:gsub("'", [['\'']]) .. "'"
end

local optional = {}
local optional_off = read_optional_off()

local function apply(spec, off)
    local rule = {}
    for k, v in pairs(spec) do
        if not LOCAL_KEYS[k] then
            rule[k] = v
        end
    end
    -- Immer ausdrücklich setzen: Hyprland übernimmt weggelassene Felder aus der
    -- vorigen Regel für denselben Bildschirm, ein abgeschalteter bliebe sonst aus.
    rule.disabled = spec.disabled == true or (spec.optional == true and off)
    hl.monitor(rule)
end

-- Toast in der Quickshell-Leiste (IpcHandler "monitors" in overlay/DeviceWatcher.qml).
-- Läuft Quickshell nicht, schlägt nur dieser Aufruf fehl.
local function notify(off)
    local names = {}
    for _, spec in ipairs(optional) do
        table.insert(names, spec.label or spec.output:gsub("^desc:", ""))
    end
    hl.exec_cmd("qs ipc call monitors toggled " .. tostring(off) .. " " .. shell_quote(table.concat(names, ", ")))
end

-- Keine Host-Datei ist normal (anderer Rechner, VM) und wird übersprungen.
-- Fehler in einer vorhandenen Host-Datei sollen dagegen als Config-Fehler
-- auftauchen, deshalb kein pcall um require.
local host = hostname()
if host and package.searchpath("monitors." .. host, package.path) then
    local specs = require("monitors." .. host)
    assert(type(specs) == "table", "monitors/" .. host .. ".lua muss eine Liste von Monitor-Regeln zurückgeben")
    for _, spec in ipairs(specs) do
        if spec.optional then
            table.insert(optional, spec)
        end
        apply(spec, optional_off)
    end
end

-- Alles ohne eigene Regel: native Auflösung, automatisch daneben, Skalierung automatisch
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Ob dieser Rechner optionale Bildschirme hat (sonst wird kein Shortcut gebunden)
function M.has_optional()
    return #optional > 0
end

-- Alle optionalen Bildschirme dieses Rechners ab- bzw. wieder anschalten
function M.toggle_optional()
    if #optional == 0 then
        return
    end
    optional_off = not optional_off
    write_optional_off(optional_off)
    for _, spec in ipairs(optional) do
        apply(spec, optional_off)
    end
    notify(optional_off)
end

return M
