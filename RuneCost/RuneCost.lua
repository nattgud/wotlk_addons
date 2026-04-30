-- DK rune cost
-- SavedVariables: RuneCostDB
RuneCostDB = RuneCostDB or {}

local runecost_BLOOD  = 1
local runecost_FROST  = 2
local runecost_UNHOLY = 3

local runecost_dotColors = {
    [runecost_BLOOD]  = { r=1,   g=0,   b=0 },
    [runecost_FROST]  = { r=0.2, g=0.6, b=1 },
    [runecost_UNHOLY] = { r=0,   g=0.8, b=0 },
}

local runecost_dotAnchors = {
    [runecost_BLOOD]  = { point="TOPLEFT",     x=1,  y=-1 },
    [runecost_FROST]  = { point="BOTTOMLEFT",  x=1,  y=1  },
    [runecost_UNHOLY] = { point="BOTTOMRIGHT", x=-1, y=1  },
}

local runecost_overlays = {}

-- Hidden tooltip used for scanning
local runecost_scanTooltip = CreateFrame("GameTooltip", "RuneCostScanTooltip", UIParent, "GameTooltipTemplate")
runecost_scanTooltip:SetOwner(UIParent, "ANCHOR_NONE")

local function runecost_ParseTooltipForRunes()
    local runes = {}
    for i = 1, runecost_scanTooltip:NumLines() do
        local line = _G["RuneCostScanTooltipTextLeft"..i]
        if line then
            local text = line:GetText()
            if text then
                if text:find("1 Blood")  then runes[runecost_BLOOD]  = true end
                if text:find("1 Frost")  then runes[runecost_FROST]  = true end
                if text:find("1 Unholy") then runes[runecost_UNHOLY] = true end
            end
        end
    end
    return runes
end

local function runecost_ScanSpellbook()
    local i = 1
    while true do
        local name, rank = GetSpellName(i, BOOKTYPE_SPELL)
        if not name then break end

        local _, _, _, _, _, powerType = GetSpellInfo(name, rank)
        if powerType == 5 then -- costs runes
            local spellID
            -- Get spell ID via action slot workaround using spell name+rank
            -- We use the scan tooltip directly with booktype
            runecost_scanTooltip:ClearLines()
            runecost_scanTooltip:SetSpell(i, BOOKTYPE_SPELL)

            -- Get spellID from GetSpellInfo
            local info = { GetSpellInfo(name, rank) }
            -- In 3.3.5 GetSpellInfo doesn't return spellID, so we key by name+rank
            local key = name .. (rank ~= "" and ("-"..rank) or "")

            if not RuneCostDB[key] then
                local runes = runecost_ParseTooltipForRunes()
                if next(runes) then
                    RuneCostDB[key] = runes
                end
            end
        end
        i = i + 1
    end
end

local function runecost_GetSpellID(button)
    if not button then return nil end
    local actionType, _, _, id = GetActionInfo(button.action)
    if actionType == "spell" then
        return id
    end
    return nil
end

local function runecost_GetSpellKey(spellID)
    local name, rank = GetSpellInfo(spellID)
    if not name then return nil end
    return name .. (rank and rank ~= "" and ("-"..rank) or "")
end

local function runecost_UpdateButton(i)
    local button = _G["BT4Button"..i]
    if not button then return end

    if runecost_overlays[i] then
        for _, pair in pairs(runecost_overlays[i]) do
            pair.border:Hide()
            pair.dot:Hide()
        end
    end
    runecost_overlays[i] = runecost_overlays[i] or {}

    local spellID = runecost_GetSpellID(button)
    if not spellID then return end

    local key = runecost_GetSpellKey(spellID)
    if not key then return end

    local reqs = RuneCostDB[key]
    if not reqs then return end

    for runeType, _ in pairs(reqs) do
        if not runecost_overlays[i][runeType] then
            local border = button:CreateTexture(nil, "OVERLAY")
            border:SetWidth(12)
            border:SetHeight(12)
            border:SetTexture(0, 0, 0, 1)

            local dot = button:CreateTexture(nil, "OVERLAY")
            dot:SetWidth(10)
            dot:SetHeight(10)

            runecost_overlays[i][runeType] = { border=border, dot=dot }
        end

        local pair   = runecost_overlays[i][runeType]
        local color  = runecost_dotColors[runeType]
        local anchor = runecost_dotAnchors[runeType]

        pair.border:ClearAllPoints()
        pair.border:SetPoint(anchor.point, button, anchor.point, anchor.x, anchor.y)
        pair.border:Show()

        pair.dot:SetTexture(color.r, color.g, color.b, 1)
        pair.dot:ClearAllPoints()
        pair.dot:SetPoint("CENTER", pair.border, "CENTER")
        pair.dot:Show()
    end
end

local function runecost_UpdateAllButtons()
    for i = 1, 64 do
        runecost_UpdateButton(i)
    end
end

local runecost_frame = CreateFrame("Frame")
runecost_frame:RegisterEvent("PLAYER_LOGIN")
runecost_frame:RegisterEvent("PLAYER_ENTERING_WORLD")
runecost_frame:RegisterEvent("LEARNED_SPELL_IN_TAB")
runecost_frame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")

runecost_frame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" or event == "LEARNED_SPELL_IN_TAB" then
        runecost_ScanSpellbook()
        runecost_UpdateAllButtons()
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ACTIONBAR_SLOT_CHANGED" then
        runecost_UpdateAllButtons()
    end
end)