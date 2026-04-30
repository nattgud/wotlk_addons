NR = NR or {}

local PAD  = 16
local ROW  = 26
local SROW = 52

local Checkboxes = {}
local Sliders    = {}

-- ============================================================
-- WIDGET-HJÄLPFUNKTIONER
-- ============================================================

local function MakeHeader(parent, text, yOffset)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD, yOffset)
    fs:SetText(text)
end

local function MakeDivider(parent, yOffset)
    local t = parent:CreateTexture(nil, "BACKGROUND")
    t:SetHeight(1)
    t:SetPoint("TOPLEFT",  parent, "TOPLEFT",   PAD, yOffset)
    t:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -PAD, yOffset)
    t:SetTexture(0.4, 0.4, 0.4, 0.6)
end

local function MakeCheckbox(parent, label, tooltip, yOffset, getVal, setVal)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD - 2, yOffset)

    local fs = cb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    fs:SetText(label)

    cb:SetScript("OnClick", function(self)
        local checked = (self:GetChecked() == 1)
        setVal(checked)
        if NR.RefreshAllFrames    then NR.RefreshAllFrames()    end
        if NR.ApplyVisualSettings then NR.ApplyVisualSettings() end
    end)

    if tooltip then
        cb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", function(self) GameTooltip:Hide() end)
    end

    table.insert(Checkboxes, {cb=cb, getVal=getVal})
    return cb
end

local _sliderIdx = 0
local function MakeSlider(parent, label, tooltip, minVal, maxVal, step, yOffset, getVal, setVal, fmtFunc)
    fmtFunc = fmtFunc or function(v) return string.format("%.2f", v) end

    local wrap = CreateFrame("Frame", nil, parent)
    wrap:SetWidth(300)
    wrap:SetHeight(46)
    wrap:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD, yOffset)

    local lbl = wrap:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lbl:SetPoint("TOPLEFT", wrap, "TOPLEFT", 0, 0)
    lbl:SetText(label)

    local valText = wrap:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    valText:SetPoint("TOPRIGHT", wrap, "TOPRIGHT", 0, 0)
    valText:SetJustifyH("RIGHT")

    _sliderIdx = _sliderIdx + 1
    local slName = "NightRollerSlider" .. _sliderIdx
    local sl = CreateFrame("Slider", slName, wrap, "OptionsSliderTemplate")
    sl:SetPoint("TOPLEFT",  wrap, "TOPLEFT",  0, -18)
    sl:SetPoint("TOPRIGHT", wrap, "TOPRIGHT", 0, -18)
    sl:SetMinMaxValues(minVal, maxVal)
    sl:SetValueStep(step)

    getglobal(slName .. "Low"):SetText("")
    getglobal(slName .. "High"):SetText("")
    getglobal(slName .. "Text"):SetText("")

    sl.isSettingValue = false

    sl:SetScript("OnValueChanged", function(self)
        if self.isSettingValue then return end
        local raw     = self:GetValue()
        local rounded = math.floor(raw / step + 0.5) * step
        rounded = math.max(minVal, math.min(maxVal, rounded))
        setVal(rounded)
        valText:SetText(fmtFunc(rounded))
        if NR.ApplyVisualSettings then NR.ApplyVisualSettings() end
        if NR.RefreshAllFrames    then NR.RefreshAllFrames()    end
    end)

    if tooltip then
        sl:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip)
            GameTooltip:Show()
        end)
        sl:SetScript("OnLeave", function(self) GameTooltip:Hide() end)
    end

    table.insert(Sliders, {sl=sl, valText=valText, getVal=getVal, fmtFunc=fmtFunc})
    return wrap, sl
end

local function MakeButton(parent, label, tooltip, width, yOffset, xOffset, onClick)
    local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    btn:SetWidth(width or 140)
    btn:SetHeight(22)
    btn:SetPoint("TOPLEFT", parent, "TOPLEFT", xOffset or PAD, yOffset)
    btn:SetText(label)
    btn:SetScript("OnClick", onClick)
    if tooltip then
        btn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip)
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", function(self) GameTooltip:Hide() end)
    end
    return btn
end

-- ============================================================
-- REFRESH
-- ============================================================
local function RefreshWidgets()
    for _, entry in ipairs(Checkboxes) do
        if entry.getVal() then
            entry.cb:SetChecked(1)
        else
            entry.cb:SetChecked(nil)
        end
    end
    for _, entry in ipairs(Sliders) do
        local v = entry.getVal()
        entry.sl.isSettingValue = true
        entry.sl:SetValue(v)
        entry.sl.isSettingValue = false
        entry.valText:SetText(entry.fmtFunc(v))
    end
end

-- ============================================================
-- BYGG PANEL MED SCROLLFRAME
--
-- Scroll via mushjul – ingen scrollbar-widget.
-- UIPanelScrollBarTemplate krachar i 3.3.5 utan matchande
-- ScrollFrame-template (anropar funktioner som inte finns).
-- ============================================================
local function BuildOptionsPanel()
    local panel = CreateFrame("Frame", "NightRollerOptionsPanel", UIParent)
    panel.name  = "NightRoller"

    -- Ren ScrollFrame, ingen template
    local sf = CreateFrame("ScrollFrame", "NightRollerScrollFrame", panel)
    sf:SetPoint("TOPLEFT",     panel, "TOPLEFT",  0,  0)
    sf:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)

    -- Content-frame inuti ScrollFrame
    local content = CreateFrame("Frame", "NightRollerOptionsContent", sf)
    content:SetWidth(500)
    content:SetHeight(1)  -- korrigeras efter att widgets byggts
    sf:SetScrollChild(content)

    -- Mushjul – sätts på sf så att det fungerar när musen är över innehållet
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local cur = self:GetVerticalScroll()
        local max = self:GetVerticalScrollRange()
        local new = cur - delta * 30
        if new < 0   then new = 0   end
        if new > max then new = max end
        self:SetVerticalScroll(new)
    end)

    -- ── Bygg widgets ─────────────────────────────────────────
    local y = -10

    MakeHeader(content, "|cff00ccffNightRoller|r  v1.1", y)
    y = y - 28
    MakeDivider(content, y)
    y = y - 14

    MakeHeader(content, "Allmant", y)
    y = y - ROW
    MakeCheckbox(content, "Aktivera NightRoller", "Slar av/pa addonet helt.", y,
        function() return NR.GetDB and NR.GetDB().enabled end,
        function(v) if NR.GetDB then NR.GetDB().enabled = v end end)
    y = y - ROW
    MakeDivider(content, y)
    y = y - 12

    MakeHeader(content, "Utseende", y)
    y = y - ROW
    MakeSlider(content, "Skala", "Storleken pa roll-frames. 1.0 = normal.",
        0.5, 2.0, 0.05, y,
        function() return NR.GetDB and NR.GetDB().scale or 1.0 end,
        function(v) if NR.GetDB then NR.GetDB().scale = v end end,
        function(v) return string.format("%.2f", v) end)
    y = y - SROW
    MakeSlider(content, "Bredd (px)", "Bredden pa varje roll-ruta.",
        120, 400, 10, y,
        function() return NR.GetDB and NR.GetDB().frameWidth or 200 end,
        function(v) if NR.GetDB then NR.GetDB().frameWidth = v end end,
        function(v) return string.format("%dpx", v) end)
    y = y - SROW
    MakeSlider(content, "Hojd (px)", "Hojden pa varje roll-ruta.",
        50, 160, 5, y,
        function() return NR.GetDB and NR.GetDB().frameHeight or 70 end,
        function(v) if NR.GetDB then NR.GetDB().frameHeight = v end end,
        function(v) return string.format("%dpx", v) end)
    y = y - SROW
    MakeSlider(content, "Opacitet (bakgrund)", "Hur genomskinlig bakgrunden ar.",
        0.1, 1.0, 0.05, y,
        function() return NR.GetDB and NR.GetDB().opacity or 0.85 end,
        function(v) if NR.GetDB then NR.GetDB().opacity = v end end,
        function(v) return string.format("%.0f%%", v * 100) end)
    y = y - SROW
    MakeSlider(content, "Tid att visa avslutad roll (sek)", "Hur lange en avslutad roll visas.",
        2, 30, 1, y,
        function() return NR.GetDB and NR.GetDB().fadeDelay or 8 end,
        function(v) if NR.GetDB then NR.GetDB().fadeDelay = v end end,
        function(v) return string.format("%ds", v) end)
    y = y - SROW
    MakeDivider(content, y)
    y = y - 12

    MakeHeader(content, "Visa / Dolj", y)
    y = y - ROW
    MakeCheckbox(content, "Visa item-ikon", "Visar/doljer ikonen bredvid item-namnet.", y,
        function() return NR.GetDB and NR.GetDB().showIcon end,
        function(v) if NR.GetDB then NR.GetDB().showIcon = v end end)
    y = y - ROW
    MakeCheckbox(content, "Visa timer-bar", "Visar en fargad timer-bar langst ned.", y,
        function() return NR.GetDB and NR.GetDB().showTimerBar end,
        function(v) if NR.GetDB then NR.GetDB().showTimerBar = v end end)
    y = y - ROW
    MakeCheckbox(content, "Visa vinnare", "Visar vinnaren nar en roll ar klar.", y,
        function() return NR.GetDB and NR.GetDB().showWinner end,
        function(v) if NR.GetDB then NR.GetDB().showWinner = v end end)
    y = y - ROW
    MakeDivider(content, y)
    y = y - 12

    MakeHeader(content, "Position", y)
    y = y - ROW
    MakeCheckbox(content, "Las position (forhindra drag)", "Laser frames sa att de inte kan dras.", y,
        function() return NR.GetDB and NR.GetDB().lockPosition end,
        function(v) if NR.GetDB then NR.GetDB().lockPosition = v end end)
    y = y - ROW

    local anchorLbl = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    anchorLbl:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, y)
    anchorLbl:SetText("Ankarpunkt:")
    y = y - ROW

    local anchors = {
        {"Ovre hoger",    "TOPRIGHT",    -10, -200},
        {"Ovre vanster",  "TOPLEFT",      10, -200},
        {"Nedre hoger",   "BOTTOMRIGHT", -10,  200},
        {"Nedre vanster", "BOTTOMLEFT",   10,  200},
    }
    local btnW = 120
    for i, a in ipairs(anchors) do
        local aLabel, aPoint, aX, aY = a[1], a[2], a[3], a[4]
        MakeButton(content, aLabel, nil, btnW, y, PAD + (i-1)*(btnW+4),
            function()
                if not NR.GetDB then return end
                local db = NR.GetDB()
                db.anchorPoint, db.anchorX, db.anchorY = aPoint, aX, aY
                if NR.ApplyAnchor then NR.ApplyAnchor() end
            end)
    end
    y = y - 32

    MakeButton(content, "Aterställ position", nil, 150, y, PAD,
        function() if NR.ResetPosition then NR.ResetPosition() end end)
    y = y - 40

    MakeDivider(content, y)
    y = y - 12

    MakeHeader(content, "Aterställ", y)
    y = y - ROW
    MakeButton(content, "Aterställ alla installningar", nil, 190, y, PAD,
        function() NightRollerDB = nil; ReloadUI() end)
    y = y - 40

    -- Sätt höjd så ScrollFrame vet hur mycket som finns att skrolla
    content:SetHeight(math.abs(y) + 20)

    -- ── Panel-callbacks ───────────────────────────────────────
    panel.refresh = function()
        sf:SetVerticalScroll(0)
        RefreshWidgets()
    end

    panel.okay = function() end

    panel.default = function()
        if not NR.GetDB then return end
        local db = NR.GetDB()
        db.enabled, db.scale, db.opacity        = true, 1.0, 0.85
        db.fadeDelay, db.showIcon               = 8, false
        db.showTimerBar, db.showWinner          = false, true
        db.lockPosition                         = false
        db.frameWidth, db.frameHeight           = 160, 85
        db.anchorPoint, db.anchorX, db.anchorY  = "TOPRIGHT", -10, -200
        if NR.ApplyVisualSettings then NR.ApplyVisualSettings() end
        if NR.ApplyAnchor         then NR.ApplyAnchor()         end
        RefreshWidgets()
    end

    return panel
end

-- ============================================================
-- REGISTRERA & EXPONERA
-- ============================================================
local optPanel = BuildOptionsPanel()
InterfaceOptions_AddCategory(optPanel)

NR.OpenOptions = function()
    InterfaceOptionsFrame_OpenToCategory(optPanel)
    InterfaceOptionsFrame_OpenToCategory(optPanel)
end