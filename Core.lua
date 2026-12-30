-- SyndicatorLink: gleicht SYNDICATOR_DATA.Characters zwischen zwei Accounts ab.
-- Transport: Addon-Whisper an einen Charakter des anderen Accounts (gleicher Realm/Fraktion).
-- Ablauf: Hello (Hashes) -> Request (fehlende/geaenderte Chars) -> Data (komprimiert, gechunkt).

local ADDON, ns = ...
local L, F = ns.L, ns.F
local LibSerialize = LibStub("LibSerialize")
local LibDeflate = LibStub("LibDeflate")

local PREFIX = "SynLink"
local PROTO = 1
local CHUNK = 220          -- Nutzdaten pro Addon-Nachricht (Limit 255 inkl. Header)
local SEND_INTERVAL = 0.25 -- Sekunden zwischen Nachrichten
local HELLO_INTERVAL = 120 -- periodischer Hello (zugleich Lebenszeichen)
local DISCOVER_INTERVAL = 60 -- Partnersuche, solange kein Partner aktiv ist
local TIMEOUT = 300        -- ohne Lebenszeichen: Partner gilt als weg, neu suchen
local STALE = 60           -- unvollstaendige Uebertragungen verwerfen

local DB
local queue = {}
local inbox = {}
local msgId = 0
local active          -- aktuell erreichbarer Charakter des anderen Accounts (Name ohne Realm)
local lastHeard = 0
local probed = {}     -- [Name] = Zeitpunkt der letzten Anfrage (zum Unterdruecken von Offline-Meldungen)
local requested = {}  -- [key] = Zeitpunkt der Anforderung (keine Doppelanforderungen)
local recvKeys, recvToken = {}, 0
local reported = false -- erster Abgleich dieses Logins schon gemeldet?

local function Print(...) print("|cff55ccff[SynLink]|r", ...) end
-- Meldungsstufen: 1 = Minimal, 2 = Normal, 3 = Alles
local function Say(level, ...) if ((DB and DB.verbosity) or 2) >= level then Print(...) end end

local function Strip(name) return name and (name:match("^([^%-]+)") or name) end

local function Chars()
    return SYNDICATOR_DATA and SYNDICATOR_DATA.Characters
end

local function IsRemote(key) return DB.remote[key] ~= nil end

-- Alle moeglichen Partner: Seed (/synlink partner) + alle bekannten Chars des anderen Accounts.
local function Candidates()
    local set = {}
    if DB.partner then set[Strip(DB.partner)] = true end
    for key in pairs(DB.remote) do set[Strip(key)] = true end
    for key in pairs(Chars() or {}) do
        if not IsRemote(key) then set[Strip(key)] = nil end -- eigene Chars nie
    end
    set[UnitName("player")] = nil
    for name in pairs(DB.blocked) do set[name] = nil end
    return set
end

---------------------------------------------------------------- Serialisierung

local function Pack(typ, payload)
    local ser = LibSerialize:Serialize({PROTO, typ, payload})
    local comp = LibDeflate:CompressDeflate(ser, {level = 6})
    return LibDeflate:EncodeForWoWAddonChannel(comp)
end

local function Unpack(enc)
    local comp = LibDeflate:DecodeForWoWAddonChannel(enc)
    if not comp then return end
    local ser = LibDeflate:DecompressDeflate(comp)
    if not ser then return end
    local ok, msg = LibSerialize:Deserialize(ser)
    if ok and type(msg) == "table" and msg[1] == PROTO then return msg[2], msg[3] end
end

local function HashOf(data)
    return LibDeflate:Adler32(LibSerialize:SerializeEx({stable = true}, data))
end

---------------------------------------------------------------- Senden

local function Enqueue(target, typ, payload, probe)
    if not target then return end
    local enc = Pack(typ, payload)
    msgId = (msgId + 1) % 10000
    local n = math.ceil(#enc / CHUNK)
    for i = 1, n do
        queue[#queue + 1] = {
            target = target, probe = probe,
            text = string.format("%d|%d|%d|%s", msgId, i, n, enc:sub((i - 1) * CHUNK + 1, i * CHUNK)),
        }
    end
end

local function Locked()
    return C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()
end

local function Pump()
    if Locked() then return end
    -- Nachrichten an einen nicht mehr aktiven Partner verwerfen (ausser Pings/Antworten)
    while queue[1] and not queue[1].probe and queue[1].target ~= active do table.remove(queue, 1) end
    local item = queue[1]
    if not item then return end
    probed[item.target] = GetTime()
    local res = C_ChatInfo.SendAddonMessage(PREFIX, item.text, "WHISPER", item.target)
    local throttled = Enum and Enum.SendAddonMessageResult and res == Enum.SendAddonMessageResult.AddonMessageThrottle
    if not throttled then table.remove(queue, 1) end
end

local function LocalHashes()
    local out = {}
    for key, data in pairs(Chars() or {}) do
        if not IsRemote(key) then out[key] = HashOf(data) end
    end
    return out
end

local function SendHello(wantReply)
    if not active then return end
    Enqueue(active, "H", {hashes = LocalHashes(), reply = wantReply})
end

-- Alle bekannten Kandidaten anpingen; wer antwortet, wird zum aktiven Partner.
local function Discover()
    for name in pairs(Candidates()) do Enqueue(name, "P", {}, true) end
end

---------------------------------------------------------------- Empfangen

local function Inject(key)
    local chars = Chars()
    if chars and DB.remote[key] then chars[key] = DB.remote[key].data end
end

local function FlushReceived()
    local n = recvKeys.n or 0
    recvKeys = {}
    if n == 0 then return end
    if not reported then
        reported = true
        Say(2, F("First sync with %s - %d character(s) updated", active or "?", n))
    else
        Say(3, F("Received: %d character(s) from %s", n, active or "?"))
    end
end

local function OnMessage(typ, p, sender)
    if active ~= sender then Say(3, F("Partner online: %s", sender)) end
    active, lastHeard = sender, GetTime()
    if typ == "P" then
        Enqueue(sender, "A", {}, true)
        SendHello(true)
    elseif typ == "A" then
        SendHello(true)
    elseif typ == "H" then
        local need, waiting = {}, false
        for key, hash in pairs(p.hashes or {}) do
            local mine = Chars() and Chars()[key]
            if not DB.blocked[Strip(key)] and (not mine or IsRemote(key)) then -- eigene Chars nie ueberschreiben
                local pending = requested[key] and GetTime() - requested[key] < 60
                if pending then waiting = true end
                if not pending and (not DB.remote[key] or DB.remote[key].hash ~= hash) then
                    need[#need + 1] = key
                    requested[key] = GetTime()
                end
            end
        end
        for key in pairs(DB.remote) do -- beim Partner geloeschte Chars entfernen
            if p.hashes and not p.hashes[key] then
                DB.remote[key] = nil
                if Chars() then Chars()[key] = nil end
            end
        end
        if #need > 0 then Enqueue(active, "R", {keys = need})
        elseif not waiting and not reported then reported = true; Say(2, F("Sync with %s - everything up to date", active)) end
        if p.reply then SendHello(false) end
    elseif typ == "R" then
        local hashes = LocalHashes()
        for _, key in ipairs(p.keys or {}) do
            if hashes[key] then
                Enqueue(active, "D", {key = key, hash = hashes[key], data = Chars()[key]})
            end
        end
    elseif typ == "D" then
        local key, data = p.key, p.data
        if type(key) ~= "string" or type(data) ~= "table" or type(data.details) ~= "table" then return end
        if DB.blocked[Strip(key)] then return end
        local mine = Chars() and Chars()[key]
        if mine and not IsRemote(key) then return end
        DB.remote[key] = {hash = p.hash, data = data}
        Inject(key)
        requested[key] = nil
        if not recvKeys[key] then recvKeys[key] = true; recvKeys.n = (recvKeys.n or 0) + 1 end
        recvToken = recvToken + 1
        local tok = recvToken
        C_Timer.After(3, function() if tok == recvToken then FlushReceived() end end)
    end
end

local function OnChunk(text, sender)
    local now = GetTime()
    for k, v in pairs(inbox) do if now - v.t > STALE then inbox[k] = nil end end
    local id, i, n, data = text:match("^(%d+)|(%d+)|(%d+)|(.*)$")
    i, n = tonumber(i), tonumber(n)
    if not id or not i or not n or n > 400 then return end
    local key = sender .. id
    local box = inbox[key] or {t = now, parts = {}, n = n, got = 0}
    inbox[key] = box
    if not box.parts[i] then box.parts[i] = data; box.got = box.got + 1 end
    if box.got == box.n then
        inbox[key] = nil
        local typ, payload = Unpack(table.concat(box.parts))
        if typ and type(payload) == "table" then OnMessage(typ, payload, sender) end
    end
end

---------------------------------------------------------------- Setup

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("CHAT_MSG_ADDON")
f:RegisterEvent("PLAYER_LOGOUT")

f:SetScript("OnEvent", function(_, event, a, b, c, d)
    if event == "ADDON_LOADED" and a == ADDON then
        SyndicatorLinkDB = SyndicatorLinkDB or {}
        DB = SyndicatorLinkDB
        DB.remote = DB.remote or {}
        DB.blocked = DB.blocked or {}
        DB.verbosity = DB.verbosity or 2
        -- Gespeicherte Fremd-Chars sofort in Syndicators Daten einspeisen
        for key in pairs(DB.remote) do Inject(key) end
    elseif event == "PLAYER_LOGIN" then
        C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
        C_Timer.NewTicker(SEND_INTERVAL, Pump)
        C_Timer.NewTicker(HELLO_INTERVAL, function()
            if active and GetTime() - lastHeard > TIMEOUT then Say(3, F("Partner no longer reachable: %s", active)); active = nil end
            if active then SendHello(true) else Discover() end
        end)
        C_Timer.NewTicker(DISCOVER_INTERVAL, function() if not active then Discover() end end)
        C_Timer.After(15, Discover)
        local n = 0
        for _ in pairs(DB.remote) do n = n + 1 end
        if DB.partner or n > 0 then
            Say(1, F("Ready - %d synced character(s) loaded, searching for partner", n))
        else
            Say(1, L["No partner set yet: /synlink partner <name> or /synlink options"])
        end
    elseif event == "CHAT_MSG_ADDON" then
        if a ~= PREFIX or not DB then return end
        if issecretvalue and (issecretvalue(b) or issecretvalue(d)) then return end
        local sender = Strip(d)
        if not Candidates()[sender] then return end -- nur Chars des anderen Accounts
        OnChunk(b, sender)
    elseif event == "PLAYER_LOGOUT" then
        -- Fremd-Chars wieder aus Syndicators Datei entfernen; sie liegen in SyndicatorLinkDB
        -- und werden beim naechsten Login neu eingespeist.
        for key in pairs(DB.remote) do
            if Chars() then Chars()[key] = nil end
        end
    end
end)

-- Offline-Meldungen unterdruecken, wenn wir nur einen Kandidaten angepingt haben
if ChatFrame_AddMessageEventFilter and ERR_CHAT_PLAYER_NOT_FOUND_S then
    local esc = ERR_CHAT_PLAYER_NOT_FOUND_S:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
    local pat = "^" .. esc:gsub("%%%%s", "(.+)") .. "$"
    ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", function(_, _, msg)
        local name = msg:match(pat)
        local t = name and probed[Strip(name)]
        if t and GetTime() - t < 15 and Candidates()[Strip(name)] then return true end
    end)
end

function ns.GetDB() return DB end
function ns.GetActive() return active end
ns.Candidates = Candidates
ns.Strip = Strip

function ns.SetBlocked(name, blocked)
    if blocked then
        DB.blocked[name] = true
        for key in pairs(DB.remote) do
            if Strip(key) == name then
                DB.remote[key] = nil
                if Chars() then Chars()[key] = nil end
            end
        end
        if active == name then active = nil end
    else
        DB.blocked[name] = nil
        if active then SendHello(true) else Discover() end
    end
end

function ns.AddSeed(name)
    DB.partner = name
    DB.blocked[Strip(name)] = nil
    Discover()
end

function ns.ClearSeed() DB.partner = nil end

function ns.SyncNow()
    if active then SendHello(true) else Discover() end
end

function ns.SetVerbosity(v) DB.verbosity = v end

SLASH_SYNLINK1 = "/synlink"
SlashCmdList.SYNLINK = function(msg)
    local cmd, arg = msg:match("^(%S*)%s*(.-)$")
    cmd = cmd:lower()
    if cmd == "partner" and arg ~= "" then
        DB.partner = arg
        Print(F("Start partner: %s (all characters of the other account are detected automatically afterwards)", arg))
        Discover()
    elseif cmd == "sync" then
        if active then SendHello(true) else Discover() end
        Print(active and F("Sync started with %s", active) or L["Sync started (searching for partner...)"])
    elseif cmd == "status" or cmd == "" then
        local n, c = 0, 0
        for _ in pairs(DB.remote) do n = n + 1 end
        for _ in pairs(Candidates()) do c = c + 1 end
        Print(F("Active partner: %s | candidates: %d | synced characters: %d | queue: %d", active or "-", c, n, #queue))
    elseif cmd == "options" or cmd == "optionen" then
        if ns.Open then ns.Open() end
    elseif cmd == "verbose" or cmd == "meldungen" then
        local map = {minimal = 1, normal = 2, all = 3, alles = 3, ["1"] = 1, ["2"] = 2, ["3"] = 3}
        local v = map[arg:lower()]
        if v then DB.verbosity = v; Print(F("Chat level: %s", ({L["Minimal"], L["Normal"], L["All"]})[v]))
        else Print(L["/synlink verbose minimal | normal | all"]) end
    elseif cmd == "reset" then
        for key in pairs(DB.remote) do if Chars() then Chars()[key] = nil end end
        wipe(DB.remote)
        active = nil
        Print(L["All synced characters removed."])
    else
        Print(L["/synlink partner <name> (once) | sync | status | options | verbose minimal/normal/all | reset"])
    end
end
