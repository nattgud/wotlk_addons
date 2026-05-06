-- DeathTracker 3.3.5 (Complete Fixed Version)

local CFG = {
    fontTitle = 10, fontTab = 9, fontUI = 9,
    maxCards = 40, eliteBossThreshold = 45,
}

-- Global för SavedVariables
DeathTrackerDB = DeathTrackerDB or {}

local deathLog = {}
local settings = {
    trackMobs = false, trackPlayers = false, trackElites = false, trackBosses = false,
    autoCombat = false, autoDungeon = false, autoRaid = false, autoHide = false,
}

local FONT = STANDARD_TEXT_FONT
local COL = {
    bg={0.05,0.05,0.07,0.95}, border={0.3,0.3,0.3,1}, title={1,0.82,0,1},
    tabAct={1,0.82,0,1}, tabInact={0.5,0.5,0.5,1}
}

------------------------------------------------------------------------
-- 1. Main Window & Resize
------------------------------------------------------------------------
local win = CreateFrame("Frame", "DeathTrackerWin", UIParent)
win:SetSize(350, 320)
win:SetPoint("CENTER")
win:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8", 
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", 
    tile = true, tileSize = 16, edgeSize = 12, 
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
win:SetBackdropColor(COL.bg[1], COL.bg[2], COL.bg[3], COL.bg[4])
win:SetBackdropBorderColor(COL.border[1], COL.border[2], COL.border[3], 1)
win:EnableMouse(true)
win:SetMovable(true)
win:SetResizable(true)
win:SetMinResize(250, 200)
win:RegisterForDrag("LeftButton")

-- Spara position/storlek när man slutar dra/ändra storlek
win:SetScript("OnDragStart", win.StartMoving)
win:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    DeathTrackerDB.pos = {p=point, rp=relPoint, x=x, y=y}
end)

-- Resize Grip
local resizeGrip = CreateFrame("Button", nil, win)
resizeGrip:SetSize(16, 16)
resizeGrip:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -2, 2)
resizeGrip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
resizeGrip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
resizeGrip:SetScript("OnMouseDown", function() win:StartSizing("BOTTOMRIGHT") end)
resizeGrip:SetScript("OnMouseUp", function() 
    win:StopMovingOrSizing()
    DeathTrackerDB.size = {w=win:GetWidth(), h=win:GetHeight()}
end)

local title = win:CreateFontString(nil, "OVERLAY")
title:SetFont(FONT, CFG.fontTitle, "OUTLINE")
title:SetPoint("TOPLEFT", 12, -8)
title:SetTextColor(COL.title[1], COL.title[2], COL.title[3])
title:SetText("DEATH TRACKER")

------------------------------------------------------------------------
-- 2. Panels (Scroll & Settings)
------------------------------------------------------------------------
local scroll = CreateFrame("ScrollFrame", "DTScroll", win, "UIPanelScrollFrameTemplate")
scroll:SetPoint("TOPLEFT", 8, -50)
scroll:SetPoint("BOTTOMRIGHT", -28, 10)
local content = CreateFrame("Frame", nil, scroll)
content:SetSize(310, 1)
scroll:SetScrollChild(content)

local settingsPanel = CreateFrame("Frame", nil, win)
settingsPanel:SetAllPoints()
settingsPanel:Hide()

------------------------------------------------------------------------
-- 3. Tab Logic (Måste definieras före CreateTab anropas)
------------------------------------------------------------------------
local activeTab = 1
local tabs = {}

local function UpdateTabs()
    if activeTab == 3 then
        scroll:Hide()
        settingsPanel:Show()
    else
        settingsPanel:Hide()
        scroll:Show()
        -- Här anropas din Render-funktion om du har en
        if win.Render then win.Render() end
    end
    for i, tab in ipairs(tabs) do
        local c = (i == activeTab) and COL.tabAct or COL.tabInact
        tab.text:SetTextColor(c[1], c[2], c[3])
    end
end

local function CreateTab(id, label, x)
    local t = CreateFrame("Button", nil, win)
    t:SetSize(80, 20)
    t:SetPoint("TOPLEFT", x, -25)
    local text = t:CreateFontString(nil, "OVERLAY")
    text:SetFont(FONT, CFG.fontTab, "OUTLINE")
    text:SetPoint("CENTER")
    text:SetText(label)
    t.text = text
    t:SetScript("OnClick", function() activeTab = id; UpdateTabs() end)
    tabs[id] = t
end

CreateTab(1, "Party/Raid", 10)
CreateTab(2, "Enemies", 95)
CreateTab(3, "Settings", 180)

------------------------------------------------------------------------
-- 4. Settings UI
------------------------------------------------------------------------
local function CreateCB(label, x, y, key, isAuto)
    local name = "DT_CB_"..key
    local cb = CreateFrame("CheckButton", name, settingsPanel, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", x, y)
    cb:SetSize(22, 22)
    local txt = _G[name.."Text"]
    txt:SetText(label)
    txt:SetFont(FONT, 9)
    txt:SetWidth(110)
    txt:SetJustifyH("LEFT")
    if isAuto then txt:SetTextColor(0.4, 0.8, 1) else txt:SetTextColor(1, 1, 1) end
    
    -- Ladda värde från sparat läge
    cb:SetScript("OnShow", function(self) self:SetChecked(settings[key]) end)
    cb:SetScript("OnClick", function(self) settings[key] = self:GetChecked() end)
end

-- Separator linje
local vLine = settingsPanel:CreateTexture(nil, "ARTWORK")
vLine:SetWidth(1); vLine:SetHeight(120)
vLine:SetPoint("TOP", settingsPanel, "TOP", 0, -75)
vLine:SetTexture(0.3, 0.3, 0.3, 0.5)

-- Kolumner
CreateCB("Track Mobs", 20, -80, "trackMobs")
CreateCB("Track Elites", 20, -105, "trackElites")
CreateCB("Track Players", 20, -130, "trackPlayers")
CreateCB("Track Bosses", 20, -155, "trackBosses")

CreateCB("Show: Combat", 185, -80, "autoCombat", true)
CreateCB("Show: Dungeon", 185, -105, "autoDungeon", true)
CreateCB("Show: Raid", 185, -130, "autoRaid", true)
CreateCB("Hide on Leave", 185, -155, "autoHide", true)

local clearBtn = CreateFrame("Button", nil, settingsPanel)
clearBtn:SetSize(140, 24); clearBtn:SetPoint("BOTTOM", settingsPanel, "BOTTOM", 0, 25)
clearBtn:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8", edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", edgeSize=10})
clearBtn:SetBackdropColor(0.4, 0.05, 0.05, 0.9)
local ct = clearBtn:CreateFontString(nil, "OVERLAY")
ct:SetFont(FONT, 9, "OUTLINE"); ct:SetPoint("CENTER"); ct:SetText("WIPE ALL DATA")
clearBtn:SetScript("OnClick", function() deathLog = {}; print("DT: Logs cleared.") end)

------------------------------------------------------------------------
-- 5. SavedVariables & Persistence
------------------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGOUT")
f:RegisterEvent("PLAYER_REGEN_DISABLED")
f:RegisterEvent("PLAYER_REGEN_ENABLED")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("PLAYER_ENTERING_WORLD")

f:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == "DeathTracker" then
        -- Ladda Inställningar
        if DeathTrackerDB.settings then settings = DeathTrackerDB.settings end
        -- Ladda Position
        if DeathTrackerDB.pos then
            local p = DeathTrackerDB.pos
            win:ClearAllPoints()
            win:SetPoint(p.p, UIParent, p.rp, p.x, p.y)
        end
        -- Ladda Storlek
        if DeathTrackerDB.size then
            win:SetSize(DeathTrackerDB.size.w, DeathTrackerDB.size.h)
        end
        UpdateTabs()
    elseif event == "PLAYER_LOGOUT" then
        DeathTrackerDB.settings = settings
    elseif event == "PLAYER_REGEN_DISABLED" then
        if settings.autoCombat then win:Show() end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if settings.autoHide then win:Hide() end
    elseif event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_ENTERING_WORLD" then
        local _, it = IsInInstance()
        if (settings.autoDungeon and it == "party") or (settings.autoRaid and it == "raid") then
            win:Show()
        elseif settings.autoHide and it == "none" then
            win:Hide()
        end
    end
end)

------------------------------------------------------------------------
-- 6. Slash & Init
------------------------------------------------------------------------
SLASH_DEATHTRACKER1 = "/dt"
SlashCmdList["DEATHTRACKER"] = function() if win:IsShown() then win:Hide() else win:Show() end end

win:Hide() -- Starta dold