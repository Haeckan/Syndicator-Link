-- Lokalisierung: Englisch ist der Standard, Deutsch wird fuer deDE-Clients geladen.
-- Die Schluessel sind die englischen Texte; fehlt eine Uebersetzung, wird der Schluessel angezeigt.
local ADDON, ns = ...

local L = setmetatable({}, {__index = function(_, key) return key end})
ns.L = L
ns.F = function(key, ...) return string.format(L[key], ...) end

if GetLocale() == "deDE" then
    local de = {
        -- Meldungsstufen
        ["Minimal"] = "Minimal",
        ["Normal"] = "Normal",
        ["All"] = "Alles",
        -- Chat-Meldungen
        ["First sync with %s - %d character(s) updated"] = "Erster Abgleich mit %s - %d Charakter(e) aktualisiert",
        ["Received: %d character(s) from %s"] = "Empfangen: %d Charakter(e) von %s",
        ["Partner online: %s"] = "Partner online: %s",
        ["Sync with %s - everything up to date"] = "Abgleich mit %s - alles aktuell",
        ["Partner no longer reachable: %s"] = "Partner nicht mehr erreichbar: %s",
        ["Ready - %d synced character(s) loaded, searching for partner"] = "Bereit - %d abgeglichene Charaktere geladen, Partner-Suche läuft",
        ["No partner set yet: /synlink partner <name> or /synlink options"] = "Noch kein Partner eingetragen: /synlink partner <Name> oder /synlink options",
        ["Start partner: %s (all characters of the other account are detected automatically afterwards)"] = "Start-Partner: %s (danach werden alle Charaktere des anderen Accounts automatisch erkannt)",
        ["Sync started with %s"] = "Abgleich gestartet mit %s",
        ["Sync started (searching for partner...)"] = "Abgleich gestartet (suche Partner...)",
        ["Active partner: %s | candidates: %d | synced characters: %d | queue: %d"] = "Aktiver Partner: %s | Kandidaten: %d | Abgeglichene Charaktere: %d | Warteschlange: %d",
        ["Chat level: %s"] = "Meldungsstufe: %s",
        ["/synlink verbose minimal | normal | all"] = "/synlink verbose minimal | normal | alles",
        ["All synced characters removed."] = "Alle abgeglichenen Charaktere entfernt.",
        ["/synlink partner <name> (once) | sync | status | options | verbose minimal/normal/all | reset"] = "/synlink partner <Name> (einmalig) | sync | status | options | verbose minimal/normal/alles | reset",
        -- Optionsseite
        ["Chat messages"] = "Meldungen im Chat",
        ["Login status only"] = "Nur der Status beim Login",
        ["Login status + one message about the first sync per login"] = "Status beim Login + eine Meldung zum ersten Abgleich je Login",
        ["Additionally every message (partner online/offline, every received batch)"] = "Zusätzlich jede Meldung (Partner online/weg, jeder Empfang)",
        ["Add start partner (character of the other account)"] = "Start-Partner hinzufügen (Charakter des anderen Accounts)",
        ["Add"] = "Hinzufügen",
        ["Sync now"] = "Jetzt abgleichen",
        ["Remove"] = "Entfernen",
        ["Partners (characters of the other account) - checked = synced"] = "Partner (Charaktere des anderen Accounts) - Haken = wird abgeglichen",
        ["Active partner: %s   |   Synced characters: %d"] = "Aktiver Partner: %s   |   Abgeglichene Charaktere: %d",
        ["none"] = "keiner",
        ["disabled"] = "deaktiviert",
        ["online (active)"] = "online (aktiv)",
        ["start partner, not synced yet"] = "Start-Partner, noch nicht abgeglichen",
    }
    for k, v in pairs(de) do L[k] = v end
end
