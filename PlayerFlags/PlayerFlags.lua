-- PlayerFlags v1.1
-- Flagga spelare som ban, alert, caution, friend eller note.
-- /pf för att öppna GUI

PlayerFlagsDB = PlayerFlagsDB or {}

-- ============================================================
-- KONSTANTER
-- ============================================================

local FLAGS = {
    ban     = { label = "BAN",     color = "|cffff2020", r = 1,    g = 0.13, b = 0.13, priority = 1 },
    alert   = { label = "ALERT",   color = "|cffff9900", r = 1,    g = 0.60, b = 0,    priority = 2 },
    caution = { label = "CAUTION", color = "|cffff6600", r = 1,    g = 0.40, b = 0,    priority = 3 },
    friend  = { label = "FRIEND",  color = "|cff00dd66", r = 0,    g = 0.87, b = 0.40, priority = 4 },
    note    = { label = "NOTE",    color = "|cffaaaaff", r = 0.67, g = 0.67, b = 1,    priority = 5 },
}
local FLAG_ORDER = { "ban", "alert", "caution", "friend", "note" }

local WINDOW_W  = 500
local WINDOW_H  = 460
local ROW_H     = 26
local LIST_ROWS = 12

-- ============================================================
-- HJÄLPFUNKTIONER
-- ============================================================

-- Normalisera namn: ta bort realm-suffix och trim whitespace.
-- Gör BARA första bokstaven versal och resten lowercase för konsistens,
-- vilket stämmer med hur WoW lagrar spelarnamn (enkla latinska namn).
-- Returnerar nil om name är tom eller bara whitespace.
local function NormalizeName(name)
    if type(name) ~= "string" then return nil end
    name = name:match("^([^%-]+)") or name   -- ta bort -Realm
    name = name:match("^%s*(.-)%s*$")        -- trim whitespace
    if name == "" then return nil end
    -- WoW-spelarnamn är alltid Firstname (en stor bokstav, resten små).
    -- Vi normaliserar till detta format så DB-uppslag alltid matchar.
    return name:sub(1, 1):upper() .. name:sub(2):lower()
end

-- Hämta post från DB. Returnerar tabellen {flag, note} eller nil.
local function GetFlag(name)
    local norm = NormalizeName(name)
    if not norm then return nil end
    local entry = PlayerFlagsDB[norm]
    if not entry then return nil end
    -- Säkra att note alltid finns, även i gamla SavedVariables
    entry.note = entry.note or ""
    return entry
end

-- Spara eller ta bort flagga. flagType=nil tar bort posten.
local function SetFlag(name, flagType, note)
    local norm = NormalizeName(name)
    if not norm then return false end
    if flagType == nil then
        PlayerFlagsDB[norm] = nil
    else
        PlayerFlagsDB[norm] = { flag = flagType, note = note or "" }
    end
    return true
end

-- ============================================================
-- SCREEN FLASH
-- ============================================================

local flashFrame  -- skapas en gång, återanvänds

local function EnsureFlash()
    if flashFrame then return end
    flashFrame = CreateFrame("Frame", "PlayerFlagsFlash", UIParent)
    flashFrame:SetAllPoints(UIParent)
    flashFrame:SetFrameStrata("TOOLTIP")
    flashFrame:EnableMouse(false)   -- blockera INTE klick
    local tex = flashFrame:CreateTexture(nil, "BACKGROUND")
    tex:SetAllPoints(flashFrame)
    tex:SetTexture(1, 0, 0, 0)
    flashFrame.tex = tex
    flashFrame:Hide()
    flashFrame:SetScript("OnUpdate", function(self)
        local a = self.tex:GetAlpha()
        if a > 0.02 then
            self.tex:SetAlpha(a - 0.02)
        else
            self.tex:SetAlpha(0)
            self:Hide()
        end
    end)
end

local function ShowFlash(r, g, b)
    EnsureFlash()
    flashFrame.tex:SetTexture(r, g, b, 0.80)
    flashFrame.tex:SetAlpha(0.90)
    flashFrame:Show()
end

-- ============================================================
-- ALERT-SYSTEM
-- ============================================================

local alertThrottle = {}  -- [key] = GetTime() för senaste alert

local function BigAlert(name, flagType, context)
    local f = FLAGS[flagType]
    if not f then return end

    -- Throttle: en notis per (namn+kontext) per 10 sekunder
    local key = name .. "\031" .. context
    local now = GetTime()
    if alertThrottle[key] and (now - alertThrottle[key]) < 10 then return end
    alertThrottle[key] = now

    local data    = GetFlag(name)
    local noteStr = (data and data.note ~= "") and (" - " .. data.note) or ""
    local msg     = f.color .. "[PlayerFlags] " .. f.label .. ": " .. name .. noteStr .. "|r  (" .. context .. ")"

    print(msg)

    if flagType == "ban" then
        ShowFlash(1, 0, 0)
        UIErrorsFrame:AddMessage(msg, 1, 1, 1, 1, 5)
    elseif flagType == "alert" then
        ShowFlash(1, 0.55, 0)
        UIErrorsFrame:AddMessage(msg, 1, 1, 1, 1, 5)
    end
    -- caution: bara chattmeddelande, ingen skärmblinkring
end

-- ============================================================
-- EVENTS
-- ============================================================

local eventFrame = CreateFrame("Frame", "PlayerFlagsEventFrame", UIParent)
eventFrame:RegisterEvent("ADDON_LOADED")
-- WotLK 3.3.5 använder dessa events för gruppsförändringar:
eventFrame:RegisterEvent("PARTY_MEMBERS_CHANGED")
eventFrame:RegisterEvent("RAID_ROSTER_UPDATE")
-- Chat
eventFrame:RegisterEvent("CHAT_MSG_SAY")
eventFrame:RegisterEvent("CHAT_MSG_YELL")
eventFrame:RegisterEvent("CHAT_MSG_PARTY")
eventFrame:RegisterEvent("CHAT_MSG_RAID")
eventFrame:RegisterEvent("CHAT_MSG_RAID_WARNING")
eventFrame:RegisterEvent("CHAT_MSG_WHISPER")
eventFrame:RegisterEvent("CHAT_MSG_CHANNEL")
eventFrame:RegisterEvent("CHAT_MSG_GUILD")
-- Interaktion
eventFrame:RegisterEvent("TRADE_SHOW")
eventFrame:RegisterEvent("PARTY_INVITE_REQUEST")
-- Mouseover: triggas en gång per ny unit under musen
eventFrame:RegisterEvent("UPDATE_MOUSEOVER_UNIT")

-- Skanna alla gruppmedlemmar och varna om flaggade finns
local function ScanGroup()
    local isRaid = GetNumRaidMembers() > 0
    local n      = isRaid and GetNumRaidMembers() or GetNumPartyMembers()
    local prefix = isRaid and "raid" or "party"
    for i = 1, n do
        local name = UnitName(prefix .. i)
        if name then
            local data = GetFlag(name)
            if data and FLAGS[data.flag] and FLAGS[data.flag].priority <= 3 then
                BigAlert(name, data.flag, "i din grupp")
            end
        end
    end
end

eventFrame:SetScript("OnEvent", function(self, event, arg1, arg2)
    -- ADDON_LOADED: initiera DB
    if event == "ADDON_LOADED" then
        if arg1 == "PlayerFlags" then
            PlayerFlagsDB = PlayerFlagsDB or {}
            print("|cffaaaaff[PlayerFlags]|r inläst. Skriv /pf för att öppna GUI.")
        end

    -- Gruppsförändringar
    elseif event == "PARTY_MEMBERS_CHANGED" or event == "RAID_ROSTER_UPDATE" then
        ScanGroup()

    -- Chattmeddelanden: varna vid ban och alert
    elseif event == "CHAT_MSG_SAY"    or event == "CHAT_MSG_YELL"
        or event == "CHAT_MSG_PARTY"  or event == "CHAT_MSG_RAID"
        or event == "CHAT_MSG_RAID_WARNING" or event == "CHAT_MSG_WHISPER"
        or event == "CHAT_MSG_CHANNEL" or event == "CHAT_MSG_GUILD" then
        local sender = arg2
        if sender then
            local data = GetFlag(sender)
            if data and FLAGS[data.flag] and FLAGS[data.flag].priority <= 2 then
                BigAlert(sender, data.flag, "i chatten")
            end
        end

    -- Trade: stäng om motparten är bannad.
    -- I WotLK finns inget rent "trade target"-unit; vi kollar target.
    elseif event == "TRADE_SHOW" then
        local tradeName = UnitName("target")
        if tradeName then
            local data = GetFlag(tradeName)
            if data and data.flag == "ban" then
                CloseTrade()
                BigAlert(tradeName, "ban", "försökte trade")
            end
        end

    -- Grupinbjudan: avvisa om avsändaren är bannad
    elseif event == "PARTY_INVITE_REQUEST" then
        local inviter = arg1
        if inviter then
            local data = GetFlag(inviter)
            if data and data.flag == "ban" then
                DeclineGroup()
                BigAlert(inviter, "ban", "skickade grupinbjudan")
            end
        end

    -- Mouseover: triggas EN gång per ny unit under musen.
    -- Korrekt ställe för hover-alert.
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        local name = UnitName("mouseover")
        if name then
            local data = GetFlag(name)
            if data and FLAGS[data.flag] and FLAGS[data.flag].priority <= 2 then
                BigAlert(name, data.flag, "hover")
            end
        end
    end
end)

-- ============================================================
-- TOOLTIP-HOOK
-- ============================================================

-- Lägger bara till flagg-raden i tooltipet.
-- Alert vid hover hanteras via UPDATE_MOUSEOVER_UNIT-eventet.
GameTooltip:HookScript("OnTooltipSetUnit", function(self)
    -- GetUnit() ger rätt unit oavsett om det är världsobjekt,
    -- gruppram, portraitram eller namnskylt.
    local unit = select(2, self:GetUnit())
    if not unit then
        unit = "mouseover"
    end
    local name = UnitName(unit)
    if not name then return end
    local data = GetFlag(name)
    if not data then return end
    local f = FLAGS[data.flag]
    if not f then return end
    local noteStr = data.note ~= "" and (": " .. data.note) or ""
    self:AddLine(f.color .. "[ " .. f.label .. " ]" .. noteStr .. "|r")
    self:Show()
end)

-- ============================================================
-- GUI
-- ============================================================

local GUI = { main = nil, selectedFlag = "ban", flagBtns = {}, rows = {} }

-- Hjälpfunktion: skapa en enkel knapp med hover-effekt
local function MakeButton(parent, w, h, text)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(w, h)
    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture(0.13, 0.13, 0.15, 0.95)
    btn._bg = bg
    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetTexture(1, 1, 1, 0.07)
    local lbl = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetAllPoints()
    lbl:SetText(text or "")
    lbl:SetTextColor(0.85, 0.85, 0.85)
    btn.label = lbl
    btn:SetScript("OnEnter", function() bg:SetTexture(0.22, 0.22, 0.27, 0.95) end)
    btn:SetScript("OnLeave", function() bg:SetTexture(0.13, 0.13, 0.15, 0.95) end)
    return btn
end

-- Uppdatera visuellt vilken flaggknapp som är vald
local function UpdateFlagButtons()
    for _, b in pairs(GUI.flagBtns) do
        local fd = FLAGS[b.flagType]
        if fd then
            if b.flagType == GUI.selectedFlag then
                b._bg:SetTexture(fd.r * 0.50, fd.g * 0.50, fd.b * 0.50, 1)
            else
                b._bg:SetTexture(fd.r * 0.22, fd.g * 0.22, fd.b * 0.22, 0.95)
            end
        end
    end
end

-- Spara-logik (används av både knapp och Enter-tangent)
local function DoSave()
    local name = NormalizeName(GUI.nameBox:GetText() or "")
    if not name then
        print("|cffff4444[PlayerFlags]|r Ange ett giltigt spelarnamn.")
        return
    end
    local note = (GUI.noteBox:GetText() or ""):match("^%s*(.-)%s*$")
    SetFlag(name, GUI.selectedFlag, note)
    GUI.nameBox:SetText("")
    GUI.noteBox:SetText("")
    GUI:Refresh()
    local fd = FLAGS[GUI.selectedFlag]
    print(fd.color .. "[PlayerFlags]|r " .. name .. " flaggad som " .. fd.label
          .. (note ~= "" and (" - " .. note) or ""))
end

-- Bygg hela GUI-fönstret (kallas bara en gång)
local function BuildGUI()
    if GUI.main then return end

    -- Huvudfönster
    local main = CreateFrame("Frame", "PlayerFlagsMainFrame", UIParent)
    main:SetSize(WINDOW_W, WINDOW_H)
    main:SetPoint("CENTER")
    main:SetFrameStrata("DIALOG")
    main:SetMovable(true)
    main:EnableMouse(true)
    main:RegisterForDrag("LeftButton")
    main:SetScript("OnDragStart", main.StartMoving)
    main:SetScript("OnDragStop",  main.StopMovingOrSizing)
    main:SetClampedToScreen(true)
    main:Hide()

    -- Bakgrund
    local bg = main:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture(0.07, 0.07, 0.09, 0.97)

    -- Kantlinjer
    local function BorderLine(p1, p2, vert)
        local t = main:CreateTexture(nil, "OVERLAY")
        if vert then t:SetWidth(1) else t:SetHeight(1) end
        t:SetPoint(p1)
        t:SetPoint(p2)
        t:SetTexture(0.45, 0.35, 0.60, 0.70)
    end
    BorderLine("TOPLEFT",    "TOPRIGHT",    false)
    BorderLine("BOTTOMLEFT", "BOTTOMRIGHT", false)
    BorderLine("TOPLEFT",    "BOTTOMLEFT",  true)
    BorderLine("TOPRIGHT",   "BOTTOMRIGHT", true)

    -- Titelrad
    local titleBar = CreateFrame("Frame", nil, main)
    titleBar:SetPoint("TOPLEFT",  1, -1)
    titleBar:SetPoint("TOPRIGHT", -1, -1)
    titleBar:SetHeight(26)
    local titleBg = titleBar:CreateTexture(nil, "BACKGROUND")
    titleBg:SetAllPoints()
    titleBg:SetTexture(0.15, 0.09, 0.25, 1)
    local titleTxt = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    titleTxt:SetPoint("LEFT", 10, 0)
    titleTxt:SetText("|cffcc99ff[PlayerFlags]|r  \226\128\148  Spelarflaggor")

    -- Stängknapp
    local closeBtn = MakeButton(main, 22, 20, "X")
    closeBtn:SetPoint("TOPRIGHT", -3, -3)
    closeBtn.label:SetTextColor(1, 0.4, 0.4)
    closeBtn:SetScript("OnClick", function() main:Hide() end)

    -- Etikettfunktion
    local function Label(text, x, y)
        local fs = main:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetPoint("TOPLEFT", x, y)
        fs:SetText(text)
        fs:SetTextColor(0.58, 0.52, 0.72)
        return fs
    end

    -- Namnfält
    Label("SPELARNAMN", 10, -36)
    local nameBox = CreateFrame("EditBox", "PlayerFlagsNameBox", main, "InputBoxTemplate")
    nameBox:SetSize(198, 22)
    nameBox:SetPoint("TOPLEFT", 10, -54)
    nameBox:SetAutoFocus(false)
    nameBox:SetMaxLetters(50)
    GUI.nameBox = nameBox

    -- Knapp: fyll i target
    local targetBtn = MakeButton(main, 88, 22, "< Målet")
    targetBtn:SetPoint("LEFT", nameBox, "RIGHT", 4, 0)
    targetBtn.label:SetTextColor(0.65, 0.85, 1)
    targetBtn:SetScript("OnClick", function()
        local n = UnitName("target")
        if n then
            nameBox:SetText(NormalizeName(n) or n)
        else
            print("|cffaaaaff[PlayerFlags]|r Inget mål valt.")
        end
    end)

    -- Flaggknappar
    Label("FLAGGA", 10, -84)
    GUI.flagBtns = {}
    for i, ft in ipairs(FLAG_ORDER) do
        local fd  = FLAGS[ft]
        local btn = CreateFrame("Button", nil, main)
        btn:SetSize(72, 22)
        btn:SetPoint("TOPLEFT", 8 + (i - 1) * 78, -102)

        local bbg = btn:CreateTexture(nil, "BACKGROUND")
        bbg:SetAllPoints()
        bbg:SetTexture(fd.r * 0.22, fd.g * 0.22, fd.b * 0.22, 0.95)
        btn._bg = bbg

        local bhl = btn:CreateTexture(nil, "HIGHLIGHT")
        bhl:SetAllPoints()
        bhl:SetTexture(1, 1, 1, 0.07)

        -- Vänster accent-stripe
        local stripe = btn:CreateTexture(nil, "ARTWORK")
        stripe:SetSize(3, 22)
        stripe:SetPoint("LEFT", 0, 0)
        stripe:SetTexture(fd.r, fd.g, fd.b, 0.85)

        local lbl = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        lbl:SetPoint("LEFT", 6, 0)
        lbl:SetPoint("RIGHT", 0, 0)
        lbl:SetJustifyH("CENTER")
        lbl:SetText(fd.label)
        lbl:SetTextColor(fd.r, fd.g, fd.b)

        btn.flagType = ft
        btn:SetScript("OnClick", function()
            GUI.selectedFlag = ft
            UpdateFlagButtons()
        end)
        GUI.flagBtns[ft] = btn
    end
    UpdateFlagButtons()  -- sätt startmarkering på BAN

    -- Anteckningsfält
    Label("ANTECKNING (valfri)", 10, -132)
    local noteBox = CreateFrame("EditBox", "PlayerFlagsNoteBox", main, "InputBoxTemplate")
    noteBox:SetSize(368, 22)
    noteBox:SetPoint("TOPLEFT", 10, -150)
    noteBox:SetAutoFocus(false)
    noteBox:SetMaxLetters(120)
    GUI.noteBox = noteBox

    -- Spara-knapp
    local saveBtn = MakeButton(main, 88, 26, "Spara")
    saveBtn:SetPoint("LEFT", noteBox, "RIGHT", 6, 0)
    saveBtn.label:SetTextColor(0.45, 1, 0.50)
    saveBtn:SetScript("OnClick", DoSave)

    -- Enter i namnfältet = spara
    nameBox:SetScript("OnEnterPressed", DoSave)
    -- Tab i namnfältet = hoppa till anteckningsfältet
    nameBox:SetScript("OnTabPressed", function()
        noteBox:SetFocus()
    end)
    -- Enter i anteckningsfältet = spara
    noteBox:SetScript("OnEnterPressed", DoSave)

    -- Separator
    local sep = main:CreateTexture(nil, "OVERLAY")
    sep:SetPoint("TOPLEFT",  6, -186)
    sep:SetPoint("TOPRIGHT", -6, -186)
    sep:SetHeight(1)
    sep:SetTexture(0.40, 0.30, 0.55, 0.45)

    -- Kolumnrubriker
    local function ColHeader(text, x)
        local fs = main:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetPoint("TOPLEFT", x, -195)
        fs:SetText(text)
        fs:SetTextColor(0.48, 0.42, 0.62)
        return fs
    end
    ColHeader("SPELARE",    14)
    ColHeader("FLAGGA",     196)
    ColHeader("ANTECKNING", 272)

    -- ScrollFrame
    local scrollFrame = CreateFrame("ScrollFrame", "PlayerFlagsScroll", main, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT",     6, -212)
    scrollFrame:SetPoint("BOTTOMRIGHT", -26, 6)

    local scrollChild = CreateFrame("Frame", nil, scrollFrame)
    scrollChild:SetWidth(WINDOW_W - 36)
    scrollChild:SetHeight(LIST_ROWS * ROW_H)
    scrollFrame:SetScrollChild(scrollChild)
    GUI.scrollChild = scrollChild

    -- Bygg rad-pool
    GUI.rows = {}
    for i = 1, LIST_ROWS + 4 do
        local row = CreateFrame("Frame", nil, scrollChild)
        row:SetSize(WINDOW_W - 36, ROW_H)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
        row:Hide()

        -- Zebra-bakgrund
        local rowBg = row:CreateTexture(nil, "BACKGROUND")
        rowBg:SetAllPoints()
        rowBg:SetTexture(1, 1, 1, (i % 2 == 0) and 0.03 or 0)

        -- Hover
        local hl = row:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetTexture(1, 1, 1, 0.05)

        -- Flaggfärgad stripe
        local stripe = row:CreateTexture(nil, "ARTWORK")
        stripe:SetSize(3, ROW_H - 2)
        stripe:SetPoint("LEFT", 2, 0)
        row._stripe = stripe

        -- Namntext
        local nameFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        nameFS:SetPoint("LEFT", 10, 0)
        nameFS:SetWidth(178)
        nameFS:SetJustifyH("LEFT")
        nameFS:SetTextColor(0.90, 0.90, 0.90)
        row.nameFS = nameFS

        -- Flaggtext
        local flagFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        flagFS:SetPoint("LEFT", 193, 0)
        flagFS:SetWidth(72)
        flagFS:SetJustifyH("LEFT")
        row.flagFS = flagFS

        -- Anteckningstext
        local noteFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        noteFS:SetPoint("LEFT", 268, 0)
        noteFS:SetWidth(145)
        noteFS:SetJustifyH("LEFT")
        noteFS:SetTextColor(0.58, 0.58, 0.62)
        row.noteFS = noteFS

        -- Edit-knapp
        local editBtn = MakeButton(row, 40, 18, "Edit")
        editBtn:SetPoint("RIGHT", -46, 0)
        editBtn.label:SetTextColor(0.55, 0.82, 1)
        row.editBtn = editBtn

        -- Ta bort-knapp
        local remBtn = MakeButton(row, 40, 18, "X")
        remBtn:SetPoint("RIGHT", -2, 0)
        remBtn.label:SetTextColor(1, 0.38, 0.38)
        row.remBtn = remBtn

        GUI.rows[i] = row
    end

    GUI.main = main

    -- OnShow: uppdatera listan varje gång fönstret öppnas
    main:SetScript("OnShow", function() GUI:Refresh() end)
end

-- Uppdatera listan (kan anropas när som helst)
function GUI:Refresh()
    if not GUI.main then return end

    -- Bygg sorterad lista från DB
    local list = {}
    for name, data in pairs(PlayerFlagsDB) do
        -- Säkra data-integritet
        if type(data) == "table" and FLAGS[data.flag] then
            table.insert(list, {
                name = name,
                flag = data.flag,
                note = data.note or "",
            })
        end
    end
    table.sort(list, function(a, b)
        local pa = FLAGS[a.flag].priority
        local pb = FLAGS[b.flag].priority
        if pa ~= pb then return pa < pb end
        return a.name < b.name
    end)

    GUI.scrollChild:SetHeight(math.max(#list, LIST_ROWS) * ROW_H)

    for i, row in ipairs(GUI.rows) do
        local entry = list[i]
        if entry then
            local fd = FLAGS[entry.flag]
            row.nameFS:SetText(entry.name)
            row.flagFS:SetText(fd.color .. fd.label .. "|r")
            row.noteFS:SetText(entry.note)
            row._stripe:SetTexture(fd.r, fd.g, fd.b, 0.85)

            -- Fånga lokal kopia för closures
            local eName = entry.name
            local eFlag = entry.flag
            local eNote = entry.note

            row.editBtn:SetScript("OnClick", function()
                GUI.nameBox:SetText(eName)
                GUI.noteBox:SetText(eNote)
                GUI.selectedFlag = eFlag
                UpdateFlagButtons()
                GUI.nameBox:SetFocus()
            end)

            row.remBtn:SetScript("OnClick", function()
                SetFlag(eName, nil)
                GUI:Refresh()
            end)

            row:Show()
        else
            -- Rensa rader som inte längre används
            row.nameFS:SetText("")
            row.flagFS:SetText("")
            row.noteFS:SetText("")
            row._stripe:SetTexture(0, 0, 0, 0)
            row:Hide()
        end
    end
end

-- Öppna/stäng GUI
local function ToggleGUI()
    BuildGUI()
    if GUI.main:IsShown() then
        GUI.main:Hide()
    else
        GUI.main:Show()  -- OnShow anropar Refresh
    end
end

-- ============================================================
-- SLASH-KOMMANDON
-- ============================================================

local function HandleSlash(msg)
    msg = msg or ""
    local cmd, rest = msg:match("^(%S+)%s*(.*)")
    if not cmd or cmd == "" then
        ToggleGUI()
        return
    end
    cmd  = cmd:lower()
    rest = rest or ""

    if cmd == "help" then
        print("|cffaaaaff[PlayerFlags] Kommandon:|r")
        print("  /pf                              öppna/stäng GUI")
        print("  /pf flag <namn> <flagga> [text]  flagga en spelare")
        print("  /pf remove <namn>                ta bort flagga")
        print("  /pf check <namn>                 visa flagga för spelare")
        print("  /pf list                         lista alla flaggade")
        print("  Flaggor: ban  alert  caution  friend  note")

    elseif cmd == "flag" then
        local name, flagType, noteArg = rest:match("^(%S+)%s+(%S+)%s*(.*)")
        if not name or not flagType then
            print("|cffff4444[PlayerFlags]|r Användning: /pf flag <namn> <flagga> [anteckning]")
            return
        end
        flagType = flagType:lower()
        if not FLAGS[flagType] then
            print("|cffff4444[PlayerFlags]|r Okänd flagga '" .. flagType .. "'. Giltiga: ban, alert, caution, friend, note")
            return
        end
        local norm = NormalizeName(name)
        if not norm then
            print("|cffff4444[PlayerFlags]|r Ogiltigt spelarnamn.")
            return
        end
        SetFlag(norm, flagType, noteArg)
        local fd = FLAGS[flagType]
        print(fd.color .. "[PlayerFlags]|r " .. norm .. " flaggad som " .. fd.label
              .. ((noteArg and noteArg ~= "") and (" - " .. noteArg) or ""))
        if GUI.main and GUI.main:IsShown() then GUI:Refresh() end

    elseif cmd == "remove" then
        local name = rest:match("^(%S+)")
        if not name then
            print("|cffff4444[PlayerFlags]|r Användning: /pf remove <namn>")
            return
        end
        local norm = NormalizeName(name)
        if not norm then
            print("|cffff4444[PlayerFlags]|r Ogiltigt spelarnamn.")
            return
        end
        if PlayerFlagsDB[norm] then
            SetFlag(norm, nil)
            print("|cffaaaaff[PlayerFlags]|r Flagga borttagen för " .. norm)
        else
            print("|cffaaaaff[PlayerFlags]|r " .. norm .. " är inte flaggad.")
        end
        if GUI.main and GUI.main:IsShown() then GUI:Refresh() end

    elseif cmd == "check" then
        local name = rest:match("^(%S+)")
        if not name then
            print("|cffff4444[PlayerFlags]|r Användning: /pf check <namn>")
            return
        end
        local data = GetFlag(name)
        if data then
            local fd = FLAGS[data.flag]
            if fd then
                print(fd.color .. "[PlayerFlags]|r " .. NormalizeName(name) .. ": " .. fd.label
                      .. (data.note ~= "" and (" - " .. data.note) or ""))
            end
        else
            print("|cffaaaaff[PlayerFlags]|r " .. (NormalizeName(name) or name) .. " är inte flaggad.")
        end

    elseif cmd == "list" then
        local count = 0
        for name, data in pairs(PlayerFlagsDB) do
            local fd = FLAGS[data.flag]
            if fd then
                print(fd.color .. "  " .. name .. " [" .. fd.label .. "]"
                      .. (data.note ~= "" and (" - " .. data.note) or "") .. "|r")
                count = count + 1
            end
        end
        if count == 0 then
            print("|cffaaaaff[PlayerFlags]|r Inga flaggor sparade.")
        else
            print("|cffaaaaff[PlayerFlags]|r " .. count .. " spelare flaggade totalt.")
        end

    else
        -- Okänt kommando: öppna GUI istället för att ge fel
        ToggleGUI()
    end
end

SLASH_PLAYERFLAGS1 = "/pf"
SLASH_PLAYERFLAGS2 = "/playerflag"
SlashCmdList["PLAYERFLAGS"] = HandleSlash
