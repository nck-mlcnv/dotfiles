-- Monitor-Setup: erst die Regeln für diesen Rechner, dann die Rückfall-Regel.
--
-- Pro Rechner eine Datei monitors/<hostname>.lua (Hostname aus /etc/hostname).
-- Bildschirme dort per "desc:<Beschreibung>" ansprechen, nicht per Port
-- (DP-3, HDMI-A-1 …): Portnamen hängen an GPU, Anschluss und Kabel.
-- Die Beschreibungen zeigt `hyprctl monitors`.
-- VRR nur pro Bildschirm setzen, nicht global über misc.vrr.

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

-- Keine Host-Datei ist normal (anderer Rechner, VM) und wird übersprungen.
-- Fehler in einer vorhandenen Host-Datei sollen dagegen als Config-Fehler
-- auftauchen, deshalb kein pcall um require.
local host = hostname()
if host and package.searchpath("monitors." .. host, package.path) then
    require("monitors." .. host)
end

-- Alles ohne eigene Regel: native Auflösung, automatisch daneben, Skalierung automatisch
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
