--[[
    NightRoller.lua – WoW WotLK 3.3.5a (build 12340)
    Visar aktiva Group Loot-rolls i realtid.
    Need / Greed / DE / Pass räknare per item.
]]

NR = NR or {}

-- ============================================================
-- SAVEDVARIABLES – standardvärden
-- ============================================================
local DB_DEFAULTS = {
    enabled      = true,
    scale        = 1.0,
    opacity      = 0.85,
    anchorPoint  = "TOPRIGHT",
    anchorX      = -10,
    anchorY      = -200,
    fadeDelay    = 8,
    showTimerBar = false,   -- minimalistisk standard
    showIcon     = false,   -- minimalistisk standard
    showWinner   = true,
    lockPosition = false,
    frameWidth   = 200,     -- minimalistisk standard
    frameHeight  = 70,      -- minimalistisk standard
}

local function GetDB()
    return NightRollerDB
end

-- ============================================================
-- DATA
-- ============================================================
local Rolls         = {}
local RollFrames    = {}
local ActiveRollIDs = {}

-- ============================================================
-- KONSTANTER
-- ============================================================
local FRAME_PADDING     = 4
local TIMERBAR_TEXTURE  = "Interface\\TargetingFrame\\UI-StatusBar"

local TYPE_COLORS = {
    need  = {r=0.0, g=0.8, b=1.0},
    greed = {r=1.0, g=0.8, b=0.0},
    de    = {r=0.6, g=0.3, b=0.9},
    pass  = {r=0.6, g=0.6, b=0.6},
}

local QUALITY_COLORS = {
    [0] = {0.62, 0.62, 0.62},
    [1] = {1.00, 1.00, 1.00},
    [2] = {0.12, 1.00, 0.00},
    [3] = {0.00, 0.44, 0.87},
    [4] = {0.64, 0.21, 0.93},
    [5] = {1.00, 0.50, 0.00},
}

-- ============================================================
-- HJÄLPFUNKTIONER
-- ============================================================
local function GetQualityColor(quality)
    local c = QUALITY_COLORS[quality] or QUALITY_COLORS[1]
    return c[1], c[2], c[3]
end

local function ExtractItemLink(msg)
    return msg:match("|c%x+|Hitem:[^|]+|h%[.-%]|h|r")
end

local function FindRollIDByItemLink(itemLink)
    local bestID, bestTime = nil, 0
    for id, roll in pairs(Rolls) do
        if roll.itemLink == itemLink and not roll.finished then
            if roll.startTime > bestTime then
                bestTime = roll.startTime
                bestID   = id
            end
        end
    end
    return bestID
end

local function FindRollIDByItemLinkAny(itemLink)
    local searchName = itemLink and itemLink:match("%[(.-)%]")
    local bestID, bestTime = nil, 0
    for id, roll in pairs(Rolls) do
        if roll.itemLink == itemLink then
            if roll.startTime > bestTime then
                bestTime = roll.startTime
                bestID   = id
            end
        elseif searchName and roll.itemName == searchName then
            if roll.startTime > bestTime then
                bestTime = roll.startTime
                bestID   = id
            end
        end
    end
    if GetDB().debug and not bestID then
        DEFAULT_CHAT_FRAME:AddMessage("|cffff4444NightRoller|r: Hittade ingen roll för: " .. (searchName or itemLink or "nil"))
        for id, roll in pairs(Rolls) do
            DEFAULT_CHAT_FRAME:AddMessage("  fanns: [" .. roll.itemName .. "] finished=" .. tostring(roll.finished))
        end
    end
    return bestID
end

local function TextureHide(tex)       tex:SetTexture("") end
local function TextureShowSolid(tex, r, g, b, a) tex:SetTexture(r, g, b, a) end
local function TextureShowPath(tex, path)         tex:SetTexture(path) end

-- ============================================================
-- ROLL-SKAPANDE
-- ============================================================
local function CreateRoll(rollID, rollTime)
    local texture, name, count, quality = GetLootRollItemInfo(rollID)
    local link = GetLootRollItemLink(rollID)
    local duration = (rollTime or 60000) / 1000
    Rolls[rollID] = {
        itemLink  = link    or "",
        itemName  = name    or "Unknown",
        texture   = texture or "Interface\\Icons\\INV_Misc_QuestionMark",
        quality   = quality or 1,
        startTime = GetTime(),
        duration  = duration,
        endTime   = GetTime() + duration,
        players   = {},
        counts    = {need=0, greed=0, de=0, pass=0},
        rolls     = {},
        finished  = false,
        winner    = nil,
        winRoll   = nil,
    }
    table.insert(ActiveRollIDs, rollID)
end

-- ============================================================
-- CONTAINER-FRAME
-- ============================================================
local ContainerFrame

local function EnsureContainerFrame()
    if ContainerFrame then return end
    local db = GetDB()
    ContainerFrame = CreateFrame("Frame", "NightRollerContainer", UIParent)
    ContainerFrame:SetWidth(db.frameWidth)
    ContainerFrame:SetHeight(10)
    ContainerFrame:SetPoint(db.anchorPoint, UIParent, db.anchorPoint, db.anchorX, db.anchorY)
    ContainerFrame:SetFrameStrata("HIGH")
    ContainerFrame:SetScale(db.scale)
    ContainerFrame:SetClampedToScreen(true)
    ContainerFrame:SetMovable(true)
    ContainerFrame:EnableMouse(true)
    ContainerFrame:RegisterForDrag("LeftButton")
    ContainerFrame:SetScript("OnDragStart", function(self)
        if not GetDB().lockPosition then self:StartMoving() end
    end)
    ContainerFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, _, x, y = self:GetPoint()
        local db2 = GetDB()
        db2.anchorPoint = point
        db2.anchorX     = x
        db2.anchorY     = y
    end)
end

local function RepositionFrames()
    if not ContainerFrame then return end
    local db = GetDB()
    ContainerFrame:SetWidth(db.frameWidth)
    local y = 0
    for _, rollID in ipairs(ActiveRollIDs) do
        local f = RollFrames[rollID]
        if f and f:IsShown() then
            f:ClearAllPoints()
            f:SetPoint("TOPLEFT", ContainerFrame, "TOPLEFT", 0, -y)
            y = y + db.frameHeight + FRAME_PADDING
        end
    end
    ContainerFrame:SetHeight(math.max(10, y))
end

local function ApplyVisualSettings()
    local db = GetDB()
    if ContainerFrame then ContainerFrame:SetScale(db.scale) end
    for _, f in pairs(RollFrames) do
        if f.bg then f.bg:SetTexture(0, 0, 0, db.opacity) end
    end
end

local function ApplyAnchor()
    if not ContainerFrame then return end
    local db = GetDB()
    ContainerFrame:ClearAllPoints()
    ContainerFrame:SetPoint(db.anchorPoint, UIParent, db.anchorPoint, db.anchorX, db.anchorY)
end

-- ============================================================
-- ROLL-FRAME SKAPANDE
-- ============================================================
local RemoveRollFrame

local _nameIdx = 0
local function UniqueName(prefix)
    _nameIdx = _nameIdx + 1
    return prefix .. _nameIdx
end

local function CreateRollFrame(rollID)
    EnsureContainerFrame()
    local db = GetDB()

    local f = CreateFrame("Frame", UniqueName("NightRollerRollFrame"), ContainerFrame)
    f:SetWidth(db.frameWidth)
    f:SetHeight(db.frameHeight)
    f:SetFrameStrata("HIGH")

    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints(f)
    f.bg:SetTexture(0, 0, 0, db.opacity)

    f.border = CreateFrame("Frame", nil, f)
    f.border:SetPoint("TOPLEFT",     f, "TOPLEFT",      -1,  1)
    f.border:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT",   1, -1)
    f.border:SetBackdrop({
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets   = {left=3, right=3, top=3, bottom=3},
    })
    f.border:SetBackdropBorderColor(0.4, 0.4, 0.4, 0.9)

    -- Ikon
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetWidth(36)
    f.icon:SetHeight(36)
    f.icon:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -6)

    -- Item-namn
    f.itemText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.itemText:SetPoint("TOPLEFT",  f.icon, "TOPRIGHT",  6, 0)
    f.itemText:SetPoint("TOPRIGHT", f,      "TOPRIGHT", -24, 0)
    f.itemText:SetHeight(16)
    f.itemText:SetJustifyH("LEFT")

    -- Räknare
    f.needText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.needText:SetPoint("TOPLEFT", f.icon, "BOTTOMLEFT", 0, -4)
    f.needText:SetWidth(60)
    f.needText:SetJustifyH("LEFT")

    f.greedText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.greedText:SetPoint("LEFT", f.needText, "RIGHT", 4, 0)
    f.greedText:SetWidth(60)
    f.greedText:SetJustifyH("LEFT")

    f.deText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.deText:SetPoint("TOPLEFT", f.needText, "BOTTOMLEFT", 0, -2)
    f.deText:SetWidth(60)
    f.deText:SetJustifyH("LEFT")

    f.passText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.passText:SetPoint("LEFT", f.deText, "RIGHT", 4, 0)
    f.passText:SetWidth(60)
    f.passText:SetJustifyH("LEFT")

    -- Timer-text: nedre högra hörnet
    f.timerText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.timerText:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -6, 6)
    f.timerText:SetJustifyH("RIGHT")

    -- Timer-bar
    f.timerBarBG = f:CreateTexture(nil, "BACKGROUND")
    f.timerBarBG:SetHeight(4)
    f.timerBarBG:SetPoint("BOTTOMLEFT",  f, "BOTTOMLEFT",   4, 4)
    f.timerBarBG:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)
    f.timerBarBG:SetTexture(0.15, 0.15, 0.15, 0.9)

    f.timerBar = f:CreateTexture(nil, "ARTWORK")
    f.timerBar:SetHeight(4)
    f.timerBar:SetPoint("BOTTOMLEFT", f.timerBarBG, "BOTTOMLEFT", 0, 0)
    f.timerBar:SetTexture(TIMERBAR_TEXTURE)
    f.timerBar:SetVertexColor(0.2, 0.8, 0.2, 1.0)
    f.timerBar:SetWidth(db.frameWidth - 8)
    f.timerBarShown = false

    -- Vinnare-text
    f.winnerText = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.winnerText:SetPoint("BOTTOMLEFT",  f, "BOTTOMLEFT",   6, 6)
    f.winnerText:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -6, 6)
    f.winnerText:SetJustifyH("LEFT")
    f.winnerText:SetText("")

    -- Stäng-knapp
    f.closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    f.closeBtn:SetWidth(18)
    f.closeBtn:SetHeight(18)
    f.closeBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", 3, 3)
    f.closeBtn:SetScript("OnClick", function(self)
        RemoveRollFrame(rollID)
    end)

    -- Ikon-overlay för tooltip (Texture har inte mouse-events i 3.3.5)
    f.iconOverlay = CreateFrame("Frame", nil, f)
    f.iconOverlay:SetWidth(36)
    f.iconOverlay:SetHeight(36)
    f.iconOverlay:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -6)
    f.iconOverlay:EnableMouse(true)
    f.iconOverlay:SetScript("OnEnter", function(self)
        local roll = Rolls[rollID]
        if roll and roll.itemLink ~= "" then
            GameTooltip:SetOwner(f, "ANCHOR_LEFT")
            GameTooltip:SetHyperlink(roll.itemLink)
            GameTooltip:Show()
        end
    end)
    f.iconOverlay:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)

    -- OnUpdate: timer
    f:SetScript("OnUpdate", function(self, elapsed)
        local roll = Rolls[rollID]
        if not roll then
            f.timerText:SetText("")
            return
        end

        if roll.finished then
            local since = math.floor(GetTime() - roll.endTime)
            if since < 0 then since = 0 end
            f.timerText:SetText(since .. "s ago")
            return
        end

        local left
        local apiVal = GetLootRollTimeLeft(rollID)
        if apiVal and apiVal > 0 then
            left = apiVal / 1000
        else
            left = roll.endTime - GetTime()
        end
        if left < 0 then left = 0 end

        f.timerText:SetText(string.format("%.0fs", left))

        if f.timerBarShown then
            local fdb = GetDB()
            local barMaxW  = fdb.frameWidth - 8
            local fraction = roll.duration > 0 and (left / roll.duration) or 0
            fraction = math.max(0, math.min(1, fraction))
            local barW = math.max(1, math.floor(barMaxW * fraction))
            f.timerBar:SetWidth(barW)
            if fraction > 0.5 then
                f.timerBar:SetVertexColor(0.2, 0.8, 0.2, 1.0)
            elseif fraction > 0.25 then
                f.timerBar:SetVertexColor(1.0, 0.8, 0.0, 1.0)
            else
                f.timerBar:SetVertexColor(1.0, 0.2, 0.2, 1.0)
            end
        end
    end)

    RollFrames[rollID] = f
    return f
end

-- ============================================================
-- UPPDATERA ROLL-FRAME
-- ============================================================
local function UpdateRollFrame(rollID)
    local roll = Rolls[rollID]
    if not roll then return end

    local db = GetDB()
    if not db.enabled then
        if RollFrames[rollID] then RollFrames[rollID]:Hide() end
        return
    end

    local f = RollFrames[rollID] or CreateRollFrame(rollID)

    -- Uppdatera storlek vid varje UpdateRollFrame så live-ändringar slår igenom
    f:SetWidth(db.frameWidth)
    f:SetHeight(db.frameHeight)

    -- Ikon
    if db.showIcon then
        TextureShowPath(f.icon, roll.texture)
        f.iconOverlay:Show()
        f.itemText:ClearAllPoints()
        f.itemText:SetPoint("TOPLEFT",  f.icon, "TOPRIGHT",  6, 0)
        f.itemText:SetPoint("TOPRIGHT", f,      "TOPRIGHT", -24, 0)
    else
        TextureHide(f.icon)
        f.iconOverlay:Hide()
        f.itemText:ClearAllPoints()
        f.itemText:SetPoint("TOPLEFT",  f, "TOPLEFT",   6, -6)
        f.itemText:SetPoint("TOPRIGHT", f, "TOPRIGHT", -24, -6)
    end

    -- Item-namn
    local r, g, b = GetQualityColor(roll.quality)
    f.itemText:SetTextColor(r, g, b)
    f.itemText:SetText(roll.itemLink ~= "" and roll.itemLink or roll.itemName)

    -- Räknare
    local c = TYPE_COLORS.need
    f.needText:SetTextColor(c.r, c.g, c.b)
    f.needText:SetText("Need: " .. roll.counts.need)

    c = TYPE_COLORS.greed
    f.greedText:SetTextColor(c.r, c.g, c.b)
    f.greedText:SetText("Greed: " .. roll.counts.greed)

    c = TYPE_COLORS.de
    f.deText:SetTextColor(c.r, c.g, c.b)
    f.deText:SetText("DE: " .. roll.counts.de)

    c = TYPE_COLORS.pass
    f.passText:SetTextColor(c.r, c.g, c.b)
    f.passText:SetText("Pass: " .. roll.counts.pass)

    -- Timer-bar
    if db.showTimerBar and not roll.finished then
        TextureShowSolid(f.timerBarBG, 0.15, 0.15, 0.15, 0.9)
        TextureShowPath(f.timerBar, TIMERBAR_TEXTURE)
        f.timerBarShown = true
    else
        TextureHide(f.timerBarBG)
        TextureHide(f.timerBar)
        f.timerBarShown = false
    end

    -- Avslutad roll
    if roll.finished then
        f.timerText:SetText("")
        TextureHide(f.timerBarBG)
        TextureHide(f.timerBar)
        f.timerBarShown = false
        if roll.winner and db.showWinner then
            if roll.winRoll then
                f.winnerText:SetText("|cff00ff00Won: " .. roll.winner .. " (" .. roll.winRoll .. ")|r")
            else
                f.winnerText:SetText("|cff00ff00Won: " .. roll.winner .. "|r")
            end
        else
            f.winnerText:SetText("")
        end
    else
        f.winnerText:SetText("")
    end

    f:Show()
    RepositionFrames()
end

-- ============================================================
-- TA BORT ROLL-FRAME
-- ============================================================
RemoveRollFrame = function(rollID)
    for i, id in ipairs(ActiveRollIDs) do
        if id == rollID then table.remove(ActiveRollIDs, i); break end
    end
    local f = RollFrames[rollID]
    if f then
        f:Hide()
        f:SetScript("OnUpdate", nil)
        RollFrames[rollID] = nil
    end
    Rolls[rollID] = nil
    RepositionFrames()
end

local function ScheduleRemove(rollID, delay)
    local elapsed = 0
    local ticker = CreateFrame("Frame")
    ticker:SetScript("OnUpdate", function(self, dt)
        elapsed = elapsed + dt
        if elapsed >= delay then
            self:SetScript("OnUpdate", nil)
            RemoveRollFrame(rollID)
        end
    end)
end

-- ============================================================
-- CHAT PARSING
-- ============================================================
local function RegisterChoice(player, rollType, itemLink)
    local rollID = FindRollIDByItemLink(itemLink)
    if not rollID then return end
    local roll = Rolls[rollID]
    if not roll then return end
    if roll.players[player] then return end
    roll.players[player]  = rollType
    roll.counts[rollType] = roll.counts[rollType] + 1
    UpdateRollFrame(rollID)
end

local function RegisterRollValue(player, rollType, rollVal, itemLink)
    local rollID = FindRollIDByItemLink(itemLink)
    if not rollID then return end
    local roll = Rolls[rollID]
    if not roll then return end
    if not roll.rolls then roll.rolls = {} end
    roll.rolls[player] = {type=rollType, value=tonumber(rollVal)}
    if not roll.players[player] then
        roll.players[player]  = rollType
        roll.counts[rollType] = roll.counts[rollType] + 1
        UpdateRollFrame(rollID)
    end
end

local function HandleChatLoot(msg)
    local itemLink = ExtractItemLink(msg)
    if not itemLink then return end

    -- Vinnare
    local winner = msg:match("^(.+) won:")
    if winner then
        winner = winner:gsub("%s+$", "")
        local rollID = FindRollIDByItemLinkAny(itemLink)
        if rollID and Rolls[rollID] then
            local winVal = Rolls[rollID].rolls and Rolls[rollID].rolls[winner] and Rolls[rollID].rolls[winner].value
            Rolls[rollID].winner   = winner
            Rolls[rollID].winRoll  = winVal
            Rolls[rollID].finished = true
            Rolls[rollID].endTime  = GetTime()
            UpdateRollFrame(rollID)
            ScheduleRemove(rollID, GetDB().fadeDelay)
        end
        return
    end

    local playerName = UnitName("player")
    local rollType, player

    if msg:find("Need") then
        rollType = "need"
    elseif msg:find("Greed") then
        rollType = "greed"
    elseif msg:find("Disenchant") then
        rollType = "de"
    elseif msg:find("[Pp]ass") then
        rollType = "pass"
    else
        return
    end

    if msg:match("^You ") then
        player = playerName
    else
        player = msg:match("^(.-)%s+Need")
                 or msg:match("^(.-)%s+Greed")
                 or msg:match("^(.-)%s+Disenchant")
                 or msg:match("^(.-)%s+[Pp]ass")
        if not player or player == "" then return end
    end

    RegisterChoice(player, rollType, itemLink)
end

local function HandleChatSystem(msg)
    local itemLink = ExtractItemLink(msg)

    if itemLink then
        local val, who

        val, who = msg:match("Need Roll %- (%d+).+by (.+)$")
        if val and who then
            RegisterRollValue(who:gsub("%s+$",""), "need", val, itemLink)
            return
        end
        val, who = msg:match("Greed Roll %- (%d+).+by (.+)$")
        if val and who then
            RegisterRollValue(who:gsub("%s+$",""), "greed", val, itemLink)
            return
        end
        val, who = msg:match("Disenchant Roll %- (%d+).+by (.+)$")
        if val and who then
            RegisterRollValue(who:gsub("%s+$",""), "de", val, itemLink)
            return
        end
    end

    local winner = msg:match("^(.+) won:")
    if winner then
        winner = winner:gsub("%s+$", "")
        local link = itemLink or (msg:match("won: (.+)$") or "")
        local rollID = FindRollIDByItemLinkAny(link)
        if rollID and Rolls[rollID] then
            local winVal = Rolls[rollID].rolls and Rolls[rollID].rolls[winner] and Rolls[rollID].rolls[winner].value
            Rolls[rollID].winner   = winner
            Rolls[rollID].winRoll  = winVal
            Rolls[rollID].finished = true
            Rolls[rollID].endTime  = GetTime()
            UpdateRollFrame(rollID)
        end
    end
end

-- ============================================================
-- EVENT-HANTERING
-- ============================================================
local eventFrame = CreateFrame("Frame", "NightRollerEventFrame", UIParent)
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("START_LOOT_ROLL")
eventFrame:RegisterEvent("LOOT_ROLLS_COMPLETE")
eventFrame:RegisterEvent("CHAT_MSG_LOOT")
eventFrame:RegisterEvent("CHAT_MSG_SYSTEM")

eventFrame:SetScript("OnEvent", function(self, event, ...)
    local arg1, arg2 = ...

    if event == "PLAYER_ENTERING_WORLD" then
        if not NightRollerDB then NightRollerDB = {} end
        for k, v in pairs(DB_DEFAULTS) do
            if NightRollerDB[k] == nil then NightRollerDB[k] = v end
        end
        NR.GetDB               = GetDB
        NR.ApplyVisualSettings = ApplyVisualSettings
        NR.ApplyAnchor         = ApplyAnchor
        NR.RefreshAllFrames    = function()
            for id in pairs(Rolls) do UpdateRollFrame(id) end
        end
        NR.ResetPosition = function()
            local db = GetDB()
            db.anchorPoint = DB_DEFAULTS.anchorPoint
            db.anchorX     = DB_DEFAULTS.anchorX
            db.anchorY     = DB_DEFAULTS.anchorY
            ApplyAnchor()
        end
        for rollID in pairs(Rolls) do RemoveRollFrame(rollID) end
        Rolls         = {}
        ActiveRollIDs = {}

    elseif event == "START_LOOT_ROLL" then
        if not GetDB().enabled then return end
        if not arg1 then return end
        CreateRoll(arg1, arg2)
        UpdateRollFrame(arg1)

    elseif event == "LOOT_ROLLS_COMPLETE" then
        if not arg1 or not Rolls[arg1] then return end
        Rolls[arg1].finished = true
        Rolls[arg1].endTime  = GetTime()
        UpdateRollFrame(arg1)
        ScheduleRemove(arg1, GetDB().fadeDelay)

    elseif event == "CHAT_MSG_LOOT" then
        if arg1 then HandleChatLoot(arg1) end

    elseif event == "CHAT_MSG_SYSTEM" then
        if arg1 then HandleChatSystem(arg1) end
    end
end)

-- ============================================================
-- SLASH-KOMMANDON
-- ============================================================
local NR_RAW_LOG = false

SLASH_NIGHTROLLER1 = "/nr"
SLASH_NIGHTROLLER2 = "/nightroller"
SlashCmdList["NIGHTROLLER"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "options" or msg == "config" or msg == "opt" then
        if NR.OpenOptions then NR.OpenOptions() end
    elseif msg == "preview" then
        -- Skapa en fake-roll för att förhandsgranska storleksinställningar
        local fakeID = -1
        if Rolls[fakeID] then RemoveRollFrame(fakeID) end
        Rolls[fakeID] = {
            itemLink  = "|cff0070ddItem|r",
            itemName  = "Preview Item",
            texture   = "Interface\\Icons\\INV_Misc_QuestionMark",
            quality   = 3,
            startTime = GetTime(),
            duration  = 60,
            endTime   = GetTime() + 60,
            players   = {},
            counts    = {need=2, greed=1, de=0, pass=1},
            rolls     = {},
            finished  = false,
            winner    = nil,
            winRoll   = nil,
        }
        table.insert(ActiveRollIDs, fakeID)
        UpdateRollFrame(fakeID)
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffNightRoller|r: Förhandsvisning skapad. /nr preview igen för att stänga.")
    elseif msg == "reset" then
        for rollID in pairs(Rolls) do RemoveRollFrame(rollID) end
        Rolls = {}
        ActiveRollIDs = {}
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffNightRoller|r: Återställt.")
    elseif msg == "debug" then
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffNightRoller|r: Aktiva rolls: " .. #ActiveRollIDs)
        for rollID, roll in pairs(Rolls) do
            DEFAULT_CHAT_FRAME:AddMessage(string.format(
                "  Roll %d: %s | N:%d G:%d D:%d P:%d | done:%s",
                rollID, roll.itemName,
                roll.counts.need, roll.counts.greed, roll.counts.de, roll.counts.pass,
                tostring(roll.finished)))
        end
    elseif msg == "debug2" then
        local db = GetDB()
        db.debug = not db.debug
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffNightRoller|r: Winner-debug " .. (db.debug and "|cff00ff00PÅ|r" or "|cffff0000AV|r"))
    elseif msg == "raw" then
        NR_RAW_LOG = not NR_RAW_LOG
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffNightRoller|r: Raw-loggning " .. (NR_RAW_LOG and "|cff00ff00PÅ|r" or "|cffff0000AV|r"))
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffNightRoller|r: /nr options | /nr preview | /nr reset | /nr debug | /nr raw")
    end
end

local rawFrame = CreateFrame("Frame", "NightRollerRawFrame", UIParent)
rawFrame:RegisterEvent("CHAT_MSG_LOOT")
rawFrame:RegisterEvent("CHAT_MSG_SYSTEM")
rawFrame:SetScript("OnEvent", function(self, event, arg1)
    if not NR_RAW_LOG then return end
    local prefix = event == "CHAT_MSG_LOOT" and "|cffffff00[LOOT]|r" or "|cffaaaaff[SYS]|r"
    DEFAULT_CHAT_FRAME:AddMessage(prefix .. " " .. (arg1 or "nil"))
end)

DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffNightRoller|r laddad. /nr för hjälp.")