-- Optionen: Partner verwalten und Meldungsstufe waehlen.
local ADDON, ns = ...
local L, F = ns.L, ns.F

local panel = CreateFrame("Frame")
panel.name = "Syndicator Link"

local function Text(parent, template, point, rel, relPoint, x, y, str)
    local fs = parent:CreateFontString(nil, "ARTWORK", template)
    fs:SetPoint(point, rel, relPoint, x, y)
    if str then fs:SetText(str) end
    return fs
end

local function SetLabel(cb, str)
    local fs = cb.Text or cb.text
    if not fs then
        fs = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        fs:SetPoint("LEFT", cb, "RIGHT", 4, 0)
        cb.Text = fs
    end
    fs:SetText(str)
end

---------------------------------------------------------------- Kopf

local title = Text(panel, "GameFontNormalLarge", "TOPLEFT", panel, "TOPLEFT", 16, -16, "Syndicator Link")
local status = Text(panel, "GameFontHighlight", "TOPLEFT", title, "BOTTOMLEFT", 0, -8)

---------------------------------------------------------------- Meldungsstufe

local vLabel = Text(panel, "GameFontNormal", "TOPLEFT", status, "BOTTOMLEFT", 0, -18, L["Chat messages"])
local LEVELS = {
    {1, L["Minimal"], L["Login status only"]},
    {2, L["Normal"], L["Login status + one message about the first sync per login"]},
    {3, L["All"], L["Additionally every message (partner online/offline, every received batch)"]},
}
local radios = {}
local function RefreshRadios()
    local v = (ns.GetDB() and ns.GetDB().verbosity) or 2
    for i, cb in ipairs(radios) do cb:SetChecked(i == v) end
end
local prev = vLabel
for i, lv in ipairs(LEVELS) do
    local cb = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", i == 1 and -2 or 0, -4)
    SetLabel(cb, lv[2] .. "  |cff999999- " .. lv[3] .. "|r")
    cb:SetScript("OnClick", function() ns.SetVerbosity(lv[1]); RefreshRadios() end)
    radios[i] = cb
    prev = cb
end

---------------------------------------------------------------- Start-Partner

local sLabel = Text(panel, "GameFontNormal", "TOPLEFT", prev, "BOTTOMLEFT", 2, -18, L["Add start partner (character of the other account)"])
local edit = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
edit:SetSize(180, 22)
edit:SetPoint("TOPLEFT", sLabel, "BOTTOMLEFT", 6, -6)
edit:SetAutoFocus(false)
local addBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
addBtn:SetSize(110, 22)
addBtn:SetPoint("LEFT", edit, "RIGHT", 10, 0)
addBtn:SetText(L["Add"])
local function DoAdd()
    local name = edit:GetText():gsub("^%s+", ""):gsub("%s+$", "")
    if name ~= "" then ns.AddSeed(name); edit:SetText(""); edit:ClearFocus() end
end
addBtn:SetScript("OnClick", DoAdd)
edit:SetScript("OnEnterPressed", DoAdd)
edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local syncBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
syncBtn:SetSize(130, 22)
syncBtn:SetPoint("LEFT", addBtn, "RIGHT", 10, 0)
syncBtn:SetText(L["Sync now"])
syncBtn:SetScript("OnClick", function() ns.SyncNow() end)

---------------------------------------------------------------- Partnerliste

local pLabel = Text(panel, "GameFontNormal", "TOPLEFT", edit, "BOTTOMLEFT", -6, -18,
    L["Partners (characters of the other account) - checked = synced"])

local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
scroll:SetPoint("TOPLEFT", pLabel, "BOTTOMLEFT", 0, -8)
scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -34, 12)
local content = CreateFrame("Frame", nil, scroll)
content:SetSize(400, 10)
scroll:SetScrollChild(content)

local ROW_H = 24
local rows = {}

local function GetRow(i)
    local r = rows[i]
    if r then return r end
    r = CreateFrame("CheckButton", nil, content, "UICheckButtonTemplate")
    r:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -(i - 1) * ROW_H)
    r.info = Text(r, "GameFontHighlightSmall", "LEFT", r, "RIGHT", 230, 0)
    r.del = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
    r.del:SetSize(80, 20)
    r.del:SetPoint("LEFT", r, "RIGHT", 330, 0)
    r.del:SetText(L["Remove"])
    r:SetScript("OnClick", function(self)
        ns.SetBlocked(self.partnerName, not self:GetChecked())
        panel.Refresh()
    end)
    r.del:SetScript("OnClick", function(self)
        ns.ClearSeed()
        panel.Refresh()
    end)
    rows[i] = r
    return r
end

local function Entries()
    local DB = ns.GetDB()
    local seen, list = {}, {}
    local function add(name, remote)
        name = ns.Strip(name)
        if not seen[name] then seen[name] = {name = name}; list[#list + 1] = seen[name] end
        if remote then seen[name].remote = true end
    end
    for key in pairs(DB.remote) do add(key, true) end
    if DB.partner then add(DB.partner) ; seen[ns.Strip(DB.partner)].seed = true end
    for name in pairs(DB.blocked) do add(name); seen[name].blocked = true end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

function panel.Refresh()
    local DB = ns.GetDB()
    if not DB then return end
    local active = ns.GetActive()
    local nRemote = 0
    for _ in pairs(DB.remote) do nRemote = nRemote + 1 end
    status:SetText(F("Active partner: %s   |   Synced characters: %d",
        active and ("|cff00ff00" .. active .. "|r") or ("|cffff8800" .. L["none"] .. "|r"), nRemote))
    RefreshRadios()
    local list = Entries()
    for i, e in ipairs(list) do
        local r = GetRow(i)
        r.partnerName = e.name
        r:SetChecked(not e.blocked)
        SetLabel(r, e.name)
        local info = ""
        if e.blocked then info = "|cff999999" .. L["disabled"] .. "|r"
        elseif e.name == active then info = "|cff00ff00" .. L["online (active)"] .. "|r"
        elseif e.seed and not e.remote then info = "|cffffcc00" .. L["start partner, not synced yet"] .. "|r"
        end
        r.info:SetText(info)
        r.del:SetShown(e.seed and not e.remote and not e.blocked)
        r:Show()
    end
    for i = #list + 1, #rows do rows[i]:Hide() end
    content:SetHeight(math.max(10, #list * ROW_H))
end

local acc = 0
panel:SetScript("OnShow", function() panel.Refresh() end)
panel:SetScript("OnUpdate", function(_, elapsed)
    acc = acc + elapsed
    if acc >= 1 then acc = 0; if panel:IsVisible() then panel.Refresh() end end
end)

---------------------------------------------------------------- Registrierung

local category
if Settings and Settings.RegisterCanvasLayoutCategory then
    category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
end

function ns.Open()
    if category and Settings and Settings.OpenToCategory then
        local id = category.GetID and category:GetID() or category.ID or panel.name
        Settings.OpenToCategory(id)
    elseif InterfaceOptionsFrame_OpenToCategory then
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end
