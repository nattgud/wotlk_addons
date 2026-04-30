--[[
    TooltipAlerterDB – Hover Rule Engine
    WoW 3.3.5a (Wrath of the Lich King)
]]--

-------------------------------------------------------------------------------
-- SAVED VARIABLES
-------------------------------------------------------------------------------
TooltipAlerterDB = TooltipAlerterDB or {}
TooltipAlerterDB.rules    = TooltipAlerterDB.rules    or {}
TooltipAlerterDB.autoSell = TooltipAlerterDB.autoSell or {}

-------------------------------------------------------------------------------
-- MATCHERS
-------------------------------------------------------------------------------
local MATCHERS = {
    exact = function(input, value)
        return input:lower() == value:lower()
    end,
    partial = function(input, value)
        return input:lower():find(value:lower(), 1, true) ~= nil
    end,
    regex = function(input, value)
        return input:lower():match(value:lower()) ~= nil
    end,
}

-------------------------------------------------------------------------------
-- ACTIONS
-------------------------------------------------------------------------------
local function FireRule(rule, payload)
    local msg = "TooltipAlerter: " .. (rule.name or "?")

    if rule.actions.raidwarning and RaidNotice_AddMessage and RaidWarningFrame then
        RaidNotice_AddMessage(RaidWarningFrame, msg, ChatTypeInfo["RAID_WARNING"])
    end

    if rule.actions.chat and rule.actions.chat.enabled then
        SendChatMessage(msg, rule.actions.chat.channel or "SAY")
    end

    if rule.actions.weakauras and WeakAuras and WeakAuras.ScanEvents then
        WeakAuras.ScanEvents("TTA_RULE_TRIGGER", rule, payload)
    end
end

-------------------------------------------------------------------------------
-- RULE EVALUATION
-------------------------------------------------------------------------------
local function EvaluateRules(payload)
    local lines = payload.lines
    if not lines or #lines == 0 then return end

    for _, rule in ipairs(TooltipAlerterDB.rules) do
        if rule.enabled and rule.value and rule.value ~= "" and MATCHERS[rule.match] then
            local linesToCheck = (rule.matchScope == "any") and lines or { lines[1] }
            for _, line in ipairs(linesToCheck) do
                if MATCHERS[rule.match](line, rule.value) then
                    FireRule(rule, payload)
                    break
                end
            end
        end
    end
end

-------------------------------------------------------------------------------
-- TOOLTIP SCANNER
-------------------------------------------------------------------------------
local function ScanTooltip(tooltip)
    local ttName = tooltip:GetName()
    if not ttName then return end

    local lines = {}
    for i = 1, tooltip:NumLines() do
        local region = _G[ttName .. "TextLeft" .. i]
        if region then
            local text = region:GetText()
            if text and text:match("%S") then  -- ignorera tomma / whitespace-only rader
                lines[#lines + 1] = text
            end
        end
    end

    if #lines == 0 then return end

    EvaluateRules({ lines = lines, tooltip = tooltip })
end

-------------------------------------------------------------------------------
-- TOOLTIP HOOKS
-------------------------------------------------------------------------------
local function TooltipHandler(self)
    ScanTooltip(self)
end

GameTooltip:HookScript("OnTooltipSetItem",  TooltipHandler)
GameTooltip:HookScript("OnTooltipSetUnit",  TooltipHandler)
GameTooltip:HookScript("OnTooltipSetSpell", TooltipHandler)
GameTooltip:HookScript("OnTooltipSetQuest", TooltipHandler)

if ItemRefTooltip then
    ItemRefTooltip:HookScript("OnTooltipSetItem", TooltipHandler)
end

-------------------------------------------------------------------------------
-- GUI STATE  (läses live via OnTextChanged, aldrig via GetText vid knapptryck)
-------------------------------------------------------------------------------
local guiState = {
    name       = "",
    value      = "",
    match      = "partial",
    matchScope = "name",
    chatChannel = "SAY",
}

-------------------------------------------------------------------------------
-- GUI HELPERS
-------------------------------------------------------------------------------
local function MakeLabel(parent, text, x, y)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetText(text)
    return fs
end

local function MakeEditBox(parent, x, y, w)
    local eb = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    eb:SetSize(w or 220, 20)
    eb:SetPoint("TOPLEFT", x, y)
    eb:SetAutoFocus(false)
    eb:SetMaxLetters(255)
    return eb
end

local dropCount = 0
local function MakeDropdown(parent, x, y, options, defaultIndex, onChange)
    dropCount = dropCount + 1
    local dd = CreateFrame("Frame", "TooltipAlerterDD" .. dropCount, parent, "UIDropDownMenuTemplate")
    dd:SetPoint("TOPLEFT", x, y)
    UIDropDownMenu_SetWidth(dd, 120)
    UIDropDownMenu_Initialize(dd, function()
        for i, opt in ipairs(options) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = opt
            info.func = function()
                UIDropDownMenu_SetSelectedID(dd, i)
                onChange(opt)
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    UIDropDownMenu_SetSelectedID(dd, defaultIndex or 1)
    return dd
end

local function MakeCheckButton(parent, label, x, y, default)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", x, y)
    cb:SetSize(24, 24)
    cb:SetChecked(default ~= false)
    local fs = cb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    fs:SetText(label)
    return cb
end

-------------------------------------------------------------------------------
-- MAIN FRAME
-------------------------------------------------------------------------------
local gui = CreateFrame("Frame", "TooltipAlerterGUI", UIParent)
gui:SetSize(580, 520)
gui:SetPoint("CENTER")
gui:SetBackdrop({
    bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 8, right = 8, top = 8, bottom = 8 },
})
gui:Hide()
gui:SetMovable(true)
gui:EnableMouse(true)
gui:RegisterForDrag("LeftButton")
gui:SetScript("OnDragStart", gui.StartMoving)
gui:SetScript("OnDragStop",  gui.StopMovingOrSizing)

-- Title
local titleFS = gui:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
titleFS:SetPoint("TOP", 0, -14)
titleFS:SetText("TooltipAlerter – Hover Rules")

-- Close
local closeBtn = CreateFrame("Button", nil, gui, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -4, -4)
closeBtn:SetScript("OnClick", function() gui:Hide() end)

-------------------------------------------------------------------------------
-- INPUTS
-------------------------------------------------------------------------------
MakeLabel(gui, "Rule Name:",   20, -46)
MakeLabel(gui, "Match Value:", 20, -76)

local nameBox = MakeEditBox(gui, 110, -46, 220)
nameBox:SetScript("OnTextChanged", function(self)
    guiState.name = self:GetText() or ""
end)
nameBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
nameBox:SetScript("OnEnterPressed",  function(self) self:ClearFocus() end)

local valueBox = MakeEditBox(gui, 110, -76, 220)
valueBox:SetScript("OnTextChanged", function(self)
    guiState.value = self:GetText() or ""
end)
valueBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
valueBox:SetScript("OnEnterPressed",  function(self) self:ClearFocus() end)

-------------------------------------------------------------------------------
-- DROPDOWNS
-------------------------------------------------------------------------------
MakeLabel(gui, "Match Type:",  20, -114)
MakeLabel(gui, "Match Scope:", 20, -152)

MakeDropdown(gui, 110, -104, { "partial", "exact", "regex" }, 1, function(v)
    guiState.match = v
end)

MakeDropdown(gui, 110, -142, { "name", "any line" }, 1, function(v)
    guiState.matchScope = (v == "any line") and "any" or "name"
end)

-------------------------------------------------------------------------------
-- ACTION CHECKBOXES
-------------------------------------------------------------------------------
MakeLabel(gui, "Actions:", 20, -184)

local cbRaidWarn = MakeCheckButton(gui, "Raid Warning", 20,  -200)
local cbChat     = MakeCheckButton(gui, "Chat",        160,  -200)
local cbWA       = MakeCheckButton(gui, "WeakAuras",   260,  -200)

MakeLabel(gui, "Channel:", 20, -232)
MakeDropdown(gui, 80, -222, { "SAY", "YELL", "PARTY", "RAID", "GUILD" }, 1, function(v)
    guiState.chatChannel = v
end)

-------------------------------------------------------------------------------
-- ADD RULE BUTTON
-------------------------------------------------------------------------------
local addBtn = CreateFrame("Button", nil, gui, "UIPanelButtonTemplate")
addBtn:SetSize(110, 24)
addBtn:SetPoint("TOPLEFT", 430, -228)
addBtn:SetText("Add Rule")
addBtn:SetScript("OnClick", function()
    local name  = guiState.name:match("^%s*(.-)%s*$")
    local value = guiState.value:match("^%s*(.-)%s*$")

    if name == "" then
        print("[TooltipAlerter] Rule needs a name.")
        return
    end
    if value == "" then
        print("[TooltipAlerter] Rule needs a match value.")
        return
    end

    local rule = {
        enabled    = true,
        name       = name,
        match      = guiState.match,
        matchScope = guiState.matchScope,
        value      = value,
        actions    = {
            raidwarning = cbRaidWarn:GetChecked() and true or false,
            chat = {
                enabled = cbChat:GetChecked() and true or false,
                channel = guiState.chatChannel,
            },
            weakauras = cbWA:GetChecked() and true or false,
        },
    }

    table.insert(TooltipAlerterDB.rules, rule)
    print(string.format("[TooltipAlerter] Added rule '%s' (%s / %s / '%s')",
        rule.name, rule.match, rule.matchScope, rule.value))

    -- Rensa fält
    nameBox:SetText("")
    valueBox:SetText("")
    guiState.name  = ""
    guiState.value = ""

    RefreshList()
end)

-------------------------------------------------------------------------------
-- RULE LIST
-------------------------------------------------------------------------------
local scrollFrame = CreateFrame("ScrollFrame", "TooltipAlerterScroll", gui, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT",  20, -262)
scrollFrame:SetPoint("BOTTOMRIGHT", -36, 12)

local scrollChild = CreateFrame("Frame")
scrollChild:SetSize(500, 1)
scrollFrame:SetScrollChild(scrollChild)

local ROW_HEIGHT = 22
local rows = {}

local function GetOrCreateRow(i)
    if rows[i] then return rows[i] end

    local row = CreateFrame("Button", nil, scrollChild)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT",  0, -(i - 1) * ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", 0, -(i - 1) * ROW_HEIGHT)

    -- Bakgrund vid hover
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")

    local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("LEFT", 4, 0)
    label:SetPoint("RIGHT", -4, 0)
    label:SetJustifyH("LEFT")
    row.label = label

    -- Vänsterklick = ta bort
    row:SetScript("OnClick", function(self)
        if self.ruleIndex then
            local removed = TooltipAlerterDB.rules[self.ruleIndex]
            table.remove(TooltipAlerterDB.rules, self.ruleIndex)
            print("[TooltipAlerter] Removed rule: " .. (removed and removed.name or "?"))
            RefreshList()
        end
    end)

    rows[i] = row
    return row
end

function RefreshList()
    local count = #TooltipAlerterDB.rules
    scrollChild:SetHeight(math.max(1, count * ROW_HEIGHT))

    for i = 1, math.max(count, #rows) do
        local row = GetOrCreateRow(i)
        local rule = TooltipAlerterDB.rules[i]
        if rule then
            local scope = rule.matchScope == "any" and "any" or "name"
            row.label:SetText(string.format(
                "|cffFFD700[%s]|r  %s  |cff888888%s / scope:%s / \"%s\"|r",
                rule.enabled and "ON" or "OFF",
                rule.name or "?",
                rule.match or "?",
                scope,
                rule.value or ""
            ))
            row.ruleIndex = i
            row:Show()
        else
            row:Hide()
            row.ruleIndex = nil
        end
    end
end

-------------------------------------------------------------------------------
-- SLASH COMMAND
-------------------------------------------------------------------------------
SLASH_TooltipAlerter1 = "/TTA"
SlashCmdList["TooltipAlerter"] = function()
    if gui:IsShown() then
        gui:Hide()
    else
        RefreshList()
        gui:Show()
    end
end