local targetAlert_HIDE_DELAY = 5
local targetAlert_PADDING = 16
local targetAlert_BTN_HEIGHT = 22
local targetAlert_BTN_SPACING = 4

local targetAlert_enemies = {}
local targetAlert_btnPool = {}
local targetAlert_anchorFrame

-- =====================
-- Saved position
-- =====================
TargetAlertSavedPos = TargetAlertSavedPos or { x = 0, y = 200 }

-- =====================
-- Anchor
-- =====================
targetAlert_anchorFrame = CreateFrame("Frame", "TargetAlertAnchor", UIParent)
targetAlert_anchorFrame:SetSize(10, 10)
targetAlert_anchorFrame:SetPoint("CENTER", UIParent, "CENTER", TargetAlertSavedPos.x, TargetAlertSavedPos.y)
targetAlert_anchorFrame:SetMovable(true)
targetAlert_anchorFrame:EnableMouse(true)
targetAlert_anchorFrame:RegisterForDrag("RightButton")
targetAlert_anchorFrame:SetScript("OnDragStart", targetAlert_anchorFrame.StartMoving)
targetAlert_anchorFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, _, x, y = self:GetPoint()
    TargetAlertSavedPos.x = x
    TargetAlertSavedPos.y = y
end)

-- =====================
-- WeakAuras
-- =====================
local function targetAlert_FireWeakAurasEvent(event, ...)
    if WeakAuras and WeakAuras.ScanEvents then
        WeakAuras.ScanEvents(event, ...)
    end
end

-- =====================
-- Clear all enemies
-- =====================
local function targetAlert_ClearAllEnemies()
    for name in pairs(targetAlert_enemies) do
        targetAlert_enemies[name].btn:Hide()
        targetAlert_enemies[name] = nil
    end
    -- LayoutButtons
end

-- =====================
-- Create a button from pool
-- =====================
local function targetAlert_GetButton()
    for _, b in ipairs(targetAlert_btnPool) do
        if not b:IsShown() then return b end
    end
    local b = CreateFrame("Button", nil, UIParent, "SecureActionButtonTemplate")
    b:SetSize(100, targetAlert_BTN_HEIGHT)
    b:SetAttribute("type", "macro")
    b:SetAttribute("macrotext", "")

    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(b)
    bg:SetTexture(0.15, 0.15, 0.15, 0.85)
    b.bg = bg

    local border = b:CreateTexture(nil, "BORDER")
    border:SetPoint("TOPLEFT", b, "TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 1, -1)
    border:SetTexture(0.8, 0.1, 0.1, 0.9)

    local txt = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    txt:SetPoint("CENTER", b, "CENTER", 0, 0)
    txt:SetJustifyH("CENTER")
    b.txt = txt

    b:SetScript("OnEnter", function(self) self.bg:SetTexture(0.25, 0.25, 0.25, 0.95) end)
    b:SetScript("OnLeave", function(self) self.bg:SetTexture(0.15, 0.15, 0.15, 0.85) end)
    b:RegisterForDrag("RightButton")
    b:SetScript("OnDragStart", function() targetAlert_anchorFrame:StartMoving() end)
    b:SetScript("OnDragStop", function()
        targetAlert_anchorFrame:StopMovingOrSizing()
        local point, _, _, x, y = targetAlert_anchorFrame:GetPoint()
        TargetAlertSavedPos.x = x
        TargetAlertSavedPos.y = y
    end)
    b:SetScript("PreClick", function(self)
        if self.targetName then
            self:SetAttribute("macrotext", "/targetexact "..self.targetName)
        end
    end)
    b:SetScript("PostClick", function(self)
        self:SetAttribute("macrotext", "")
    end)

    b:Hide()
    table.insert(targetAlert_btnPool, b)
    return b
end

-- =====================
-- Update button positions
-- =====================
local function targetAlert_LayoutButtons()
    local shown = {}
    for name, data in pairs(targetAlert_enemies) do
        if data.btn:IsShown() then
            table.insert(shown, data.btn)
        end
    end
    for i, b in ipairs(shown) do
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", targetAlert_anchorFrame, "TOPLEFT", 0, -((i-1) * (targetAlert_BTN_HEIGHT + targetAlert_BTN_SPACING)))
    end
end

-- =====================
-- Add or update enemy
-- =====================
local function targetAlert_AddEnemy(name)
    local now = GetTime()
    if targetAlert_enemies[name] then
        targetAlert_enemies[name].time = now
        return
    end

    local b = targetAlert_GetButton()
    b.targetName = name
    b.txt:SetText("⚠ "..name)
    b:SetWidth(b.txt:GetStringWidth() + targetAlert_PADDING * 2)
    b:Show()

    targetAlert_enemies[name] = { time = now, btn = b }
    targetAlert_LayoutButtons()
    targetAlert_FireWeakAurasEvent("TARGET_ALERT_SHOW", name)
end

-- =====================
-- Remove an enemy
-- =====================
local function targetAlert_RemoveEnemy(name)
    if targetAlert_enemies[name] then
        targetAlert_enemies[name].btn:Hide()
        targetAlert_enemies[name] = nil
        targetAlert_LayoutButtons()
        targetAlert_FireWeakAurasEvent("TARGET_ALERT_HIDE", name)
    end
end

-- =====================
-- Timer: Clear old enemies
-- =====================
local targetAlert_timer = CreateFrame("Frame")
targetAlert_timer:SetScript("OnUpdate", function(self, elapsed)
    local now = GetTime()
    for name, data in pairs(targetAlert_enemies) do
        if (now - data.time) >= targetAlert_HIDE_DELAY then
            targetAlert_RemoveEnemy(name)
        end
    end
end)

-- =====================
-- Combat log
-- =====================
local targetAlert_combatFrame = CreateFrame("Frame")
targetAlert_combatFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
targetAlert_combatFrame:SetScript("OnEvent", function(self, event, timestamp, subevent, sourceGUID, sourceName, sourceFlags, destGUID, destName, destFlags)
    if destGUID ~= UnitGUID("player") then return end
    if sourceGUID == UnitGUID("player") then return end
    if bit.band(sourceFlags, COMBATLOG_OBJECT_REACTION_HOSTILE) == 0 then return end
    if string.sub(sourceGUID, 1, 6) ~= "0x0700" then return end

    targetAlert_AddEnemy(sourceName or "?")
end)

-- =====================
-- Slash command: /targetalert clear
-- =====================
SLASH_TARGETALERT1 = "/targetalert"
SlashCmdList["TARGETALERT"] = function(msg)
    local cmd = string.lower(msg or "")
    if cmd == "clear" then
        for name in pairs(targetAlert_enemies) do
            targetAlert_enemies[name].btn:Hide()
            targetAlert_enemies[name] = nil
        end
        targetAlert_LayoutButtons()
        print("|cff00ff00[TargetAlert]|r All buttons cleared.")
    else
        print("|cff00ff00[TargetAlert]|r Command: /targetalert clear")
    end
end

-- =====================
-- entering world / changing dungeon
-- =====================
local targetAlert_loginFrame = CreateFrame("Frame")
targetAlert_loginFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
targetAlert_loginFrame:RegisterEvent("PLAYER_LEAVING_WORLD")
targetAlert_loginFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" then
        targetAlert_anchorFrame:ClearAllPoints()
        targetAlert_anchorFrame:SetPoint("CENTER", UIParent, "CENTER", TargetAlertSavedPos.x, TargetAlertSavedPos.y)
        for name in pairs(targetAlert_enemies) do
            targetAlert_enemies[name].btn:Hide()
            targetAlert_enemies[name] = nil
        end
        targetAlert_LayoutButtons()
        print("|cff00ff00[TargetAlert]|r loaded! /targetalert clear to clear buttons manually.")
    elseif event == "PLAYER_LEAVING_WORLD" then
        for name in pairs(targetAlert_enemies) do
            targetAlert_enemies[name].btn:Hide()
            targetAlert_enemies[name] = nil
        end
        targetAlert_LayoutButtons()
    end
end)