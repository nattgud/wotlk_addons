-- nightnote addon (WotLK 3.3.5)
-- SavedVariables: NightNoteDB

-- ============================================================
-- FRAME
-- ============================================================
nightnoteHoverLink = nil
local nightnoteFrame = CreateFrame("Frame", "nightnoteFrame", UIParent, "UIPanelDialogTemplate")
nightnoteFrame:SetSize(300, 380)
nightnoteFrame:SetPoint("CENTER")
nightnoteFrame:SetMovable(true)
nightnoteFrame:EnableMouse(true)
nightnoteFrame:RegisterForDrag("LeftButton")
nightnoteFrame:SetScript("OnDragStart", nightnoteFrame.StartMoving)
nightnoteFrame:SetScript("OnDragStop", nightnoteFrame.StopMovingOrSizing)
nightnoteFrame:Hide()

local nightnoteTitle = _G[nightnoteFrame:GetName().."DialogText"]
if nightnoteTitle then nightnoteTitle:SetText("nightnote") end

-- ============================================================
-- MINIMAP BUTTON (MBF SAFE)
-- ============================================================
local nightnoteMinimapButton = CreateFrame("Button", "nightnoteButton", Minimap)
nightnoteMinimapButton:SetSize(32,32)
nightnoteMinimapButton:SetFrameStrata("MEDIUM")
nightnoteMinimapButton:SetFrameLevel(8)
nightnoteMinimapButton:RegisterForClicks("LeftButtonUp")
nightnoteMinimapButton:RegisterForDrag("LeftButton")

local nightnoteIcon = nightnoteMinimapButton:CreateTexture(nil, "BACKGROUND")
nightnoteIcon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
nightnoteIcon:SetSize(20,20)
nightnoteIcon:SetPoint("CENTER")

nightnoteMinimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
local function nightnoteUpdateMinimap()
    if not NightNoteDB then return end

    local r = math.rad(NightNoteDB.angle or 225)
    nightnoteMinimapButton:ClearAllPoints()
    nightnoteMinimapButton:SetPoint("CENTER", Minimap, "CENTER",
        math.cos(r)*80,
        math.sin(r)*80
    )
end

nightnoteMinimapButton:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
        local mx, my = Minimap:GetCenter()
        local px, py = GetCursorPosition()
        local s = Minimap:GetEffectiveScale()

        px, py = px/s, py/s
        NightNoteDB.angle = (NightNoteDB and math.deg(math.atan2(py - my, px - mx))) or 225
        nightnoteUpdateMinimap()
    end)
end)

nightnoteMinimapButton:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
end)

nightnoteMinimapButton:SetScript("OnClick", function()
    if nightnoteFrame:IsShown() then
        nightnoteFrame:Hide()
    else
        nightnoteFrame:Show()
    end
end)

-- ============================================================
-- SCROLL
-- ============================================================
local nightnoteScrollFrame = CreateFrame("ScrollFrame", "nightnoteScrollFrame", nightnoteFrame, "UIPanelScrollFrameTemplate")
nightnoteScrollFrame:SetPoint("TOPLEFT", 10, -30)
nightnoteScrollFrame:SetPoint("BOTTOMRIGHT", -28, 50)

local nightnoteContent = CreateFrame("Frame", nil, nightnoteScrollFrame)
nightnoteContent:SetSize(1,1)
nightnoteScrollFrame:SetScrollChild(nightnoteContent)

local NIGHTNOTE_ROW_H = 22
local nightnoteRows = {}
local nightnoteCatIndex = 1

local function nightnoteRender()
    if not NightNoteDB or not NightNoteDB.categories then return end
    
    local cat = NightNoteDB.categories[nightnoteCatIndex]
    local items = cat and cat.items or {}

    for i = 1, #nightnoteRows do
        nightnoteRows[i]:Hide()
    end

    nightnoteContent:SetHeight(math.max(1, #items * NIGHTNOTE_ROW_H))

    -- 🔥 VIKTIG FIX: content måste ha width i WotLK scrollframes
    nightnoteContent:SetWidth(260)

    for i = 1, #items do
        local row = nightnoteRows[i]

        if not row then
            row = CreateFrame("Frame", nil, nightnoteContent)
            row:SetHeight(NIGHTNOTE_ROW_H)
            row:SetWidth(260)
            row:EnableMouse(true)

            row.text = row:CreateFontString(nil, "ARTWORK")
            row.text:SetFont("Fonts\\FRIZQT__.TTF", 12)
            row.text:SetJustifyH("LEFT")
            row.text:SetTextColor(1, 1, 1, 1)

            -- viktig: fyll hela raden korrekt
            row.text:SetPoint("LEFT", row, "LEFT", 4, 0)
            row.text:SetPoint("RIGHT", row, "RIGHT", -22, 0)
            row.text:SetPoint("TOP", row, "TOP", 0, 0)
            row.text:SetPoint("BOTTOM", row, "BOTTOM", 0, 0)

            row.btn = CreateFrame("Button", nil, row, "UIPanelCloseButton")
            row.btn:SetSize(18, 18)
            row.btn:SetPoint("RIGHT", 2, 0)

            nightnoteRows[i] = row
        end

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", nightnoteContent, "TOPLEFT", 0, -(i - 1) * NIGHTNOTE_ROW_H)
        row:SetPoint("TOPRIGHT", nightnoteContent, "TOPRIGHT", 0, -(i - 1) * NIGHTNOTE_ROW_H)

        local value = items[i]

        row.text:SetText(value)

        row:SetScript("OnEnter", function(self)
            if value and string.find(value, "|Hitem:") then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetHyperlink(value)
                GameTooltip:Show()
            end
        end)

        row:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)

        local idx = i
        row.btn:SetScript("OnClick", function()
            table.remove(cat.items, idx)
            nightnoteRender()
        end)

        row:Show()
    end
end

-- ============================================================
-- INPUT (FULL PREFIX)
-- ============================================================
local nightnoteInput = CreateFrame("EditBox", nil, nightnoteFrame, "InputBoxTemplate")
nightnoteInput:SetSize(175,20)
nightnoteInput:SetPoint("BOTTOMLEFT", 14, 16)
nightnoteInput:SetAutoFocus(false)
nightnoteInput:EnableMouse(true)


local function nightnoteAddItem()
    local text = nightnoteInput:GetText()

    if not text or text == "" then return end

    local value = text
    
    local type, itemLink = GetItemInfo(text)
    if itemLink then
        value = itemLink
    end

    local cat = NightNoteDB.categories[nightnoteCatIndex]
    if cat then table.insert(cat.items, value) end

    nightnoteInput:SetText("")
    nightnoteInput:ClearFocus()
    
    nightnoteRender()
end
nightnoteInput:SetScript("OnReceiveDrag", function(self)
    local type, itemLink = GetCursorInfo()

    if type == "item" and itemLink then
        self:SetText(itemLink)
        ClearCursor()
    end
end)

nightnoteInput:SetScript("OnEnterPressed", nightnoteAddItem)


-- CATEGORY

local nightnoteCatBtn = CreateFrame("Button", nil, nightnoteFrame, "UIPanelButtonTemplate")
nightnoteCatBtn:SetSize(80, 22)
nightnoteCatBtn:SetPoint("BOTTOMLEFT", nightnoteInput, "TOPLEFT", 0, 4)
nightnoteCatBtn:SetScript("OnClick", function()
    local cats = NightNoteDB.categories
    nightnoteCatIndex = (nightnoteCatIndex % #cats) + 1
    nightnoteCatBtn:SetText(cats[nightnoteCatIndex].name)
    nightnoteRender()
end)

local nightnoteNewCat = CreateFrame("Button", nil, nightnoteFrame, "UIPanelButtonTemplate")
nightnoteNewCat:SetSize(60, 22)
nightnoteNewCat:SetPoint("LEFT", nightnoteCatBtn, "RIGHT", 2, 0)
nightnoteNewCat:SetText("+ Kat")
nightnoteNewCat:SetScript("OnClick", function()
    StaticPopupDialogs["NIGHTNOTE_NEWCAT"] = {
        text = "Namn pa kategori:", button1 = "OK", button2 = "Avbryt",
        hasEditBox = true, timeout = 0, whileDead = true, hideOnEscape = true,
        OnAccept = function(self)
            local name = self.editBox:GetText()
            if name and name ~= "" then
                table.insert(NightNoteDB.categories, { name = name, items = {} })
                nightnoteCatIndex = #NightNoteDB.categories
                nightnoteCatBtn:SetText(name)
                nightnoteRender()
            end
        end,
    }
    StaticPopup_Show("NIGHTNOTE_NEWCAT")
end)


local nightnoteDelCat = CreateFrame("Button", nil, nightnoteFrame, "UIPanelButtonTemplate")
nightnoteDelCat:SetSize(60, 22)
nightnoteDelCat:SetPoint("LEFT", nightnoteNewCat, "RIGHT", 2, 0)
nightnoteDelCat:SetText("- Kat")
nightnoteDelCat:SetScript("OnClick", function()
    local cats = NightNoteDB.categories
    if #cats <= 1 then return end  -- alltid minst en kategori
    table.remove(cats, nightnoteCatIndex)
    nightnoteCatIndex = math.min(nightnoteCatIndex, #cats)
    nightnoteCatBtn:SetText(cats[nightnoteCatIndex].name)
    nightnoteRender()
end)
-- ============================================================
-- BUTTON
-- ============================================================
local nightnoteAddButton = CreateFrame("Button", nil, nightnoteFrame, "UIPanelButtonTemplate")
nightnoteAddButton:SetSize(60,22)
nightnoteAddButton:SetPoint("LEFT", nightnoteInput, "RIGHT", 4, 0)
nightnoteAddButton:SetText("Add")

nightnoteAddButton:SetScript("OnClick", nightnoteAddItem)

GameTooltip:HookScript("OnTooltipSetItem", function(self)
    local _, link = self:GetItem()
    if not link then return end

    nightnoteHoverLink = link
end)

-- ============================================================
-- INIT
-- ============================================================
local nightnoteInit = CreateFrame("Frame")
nightnoteInit:RegisterEvent("ADDON_LOADED")

nightnoteInit:SetScript("OnEvent", function(self, event, addon)
    if addon ~= "NightNote" then return end

    print("nightnote INIT")

    NightNoteDB = NightNoteDB or {}
    NightNoteDB.categories = NightNoteDB.categories or { { name = "General", items = {} } }
    NightNoteDB.angle = NightNoteDB.angle or 225

    nightnoteUpdateMinimap()
    nightnoteRender()
    if NightNoteDB.categories then
        nightnoteCatBtn:SetText(NightNoteDB.categories[nightnoteCatIndex].name)
    end

    nightnoteMinimapButton:Show()
end)


nightnoteFrame:SetResizable(true)
nightnoteFrame:SetMinResize(200, 250)

local resizeBtn = CreateFrame("Button", nil, nightnoteFrame)
resizeBtn:SetSize(16, 16)
resizeBtn:SetPoint("BOTTOMRIGHT", -4, 4)
resizeBtn:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
resizeBtn:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
resizeBtn:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
resizeBtn:SetScript("OnMouseDown", function() nightnoteFrame:StartSizing("BOTTOMRIGHT") end)
resizeBtn:SetScript("OnMouseUp",   function() nightnoteFrame:StopMovingOrSizing() end)

nightnoteFrame:SetScript("OnSizeChanged", function()
    nightnoteScrollFrame:SetPoint("BOTTOMRIGHT", nightnoteFrame, "BOTTOMRIGHT", -28, 50)
end)

-- SLASH
SLASH_NIGHTNOTE1 = "/nightnote"
SlashCmdList["NIGHTNOTE"] = function()
    if nightnoteFrame:IsShown() then
        nightnoteFrame:Hide()
    else
        nightnoteFrame:Show()
    end
end
local function nightnoteHandleAlt(link)
    if not link then return end
    if not IsAltKeyDown() then return end
    if not nightnoteFrame or not nightnoteFrame:IsShown() then return end

    NightNoteDB = NightNoteDB or {}
    NightNoteDB.categories = NightNoteDB.categories or { { name = "General", items = {} } }

    local cat = NightNoteDB.categories[nightnoteCatIndex]
    if cat then table.insert(cat.items, link) end
    nightnoteRender()
end
hooksecurefunc("HandleModifiedItemClick", function(link)
    nightnoteHandleAlt(link)
end)
