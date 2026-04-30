-------------------------------------------------------------------------------
-- MoteMenu.lua  v1.1
-- Quick emote launcher for WoW WotLK 3.3.5
-- Public API: MoteMenu_RunEmote(emote [, targetName])
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
-- EMOTE DATA  (242 emotes, 8 categories, 2-4 subcategories each)
-------------------------------------------------------------------------------
local CATEGORIES = {
    {
        name = "Greeting",
        subs = {
            { name = "Formal",    emotes = { "bow","curtsey","salute","kneel","introduce","welcome","greet","hail" } },
            { name = "Casual",    emotes = { "hello","wave","bye","going","brb","nod","beckon","highfive" } },
            { name = "Affection", emotes = { "hug","kiss","holdhand","pat","cuddle","comfort","tickle","massage","soothe","pet" } },
            { name = "Farewell",  emotes = { "thank","congratulate","encourage","commend","luck","praise","applaud","clap","cheer","yw" } },
        },
    },
    {
        name = "Mood",
        subs = {
            { name = "Positive",   emotes = { "happy","love","proud","smile","blush","grin","smirk","amaze","awe" } },
            { name = "Negative",   emotes = { "sad","angry","cry","frown","regret","blame","pity","jealous","bored" } },
            { name = "Physical",   emotes = { "tired","cold","hungry","thirsty","scared","nervous","sweat","embarrass","shy" } },
            { name = "Expressive", emotes = { "sigh","groan","mutter","whine","shout","laugh","giggle","chuckle","guffaw" } },
        },
    },
    {
        name = "Combat",
        subs = {
            { name = "Aggressive", emotes = { "charge","taunt","challenge","brandish","roar","growl","snarl","threaten" } },
            { name = "Tactical",   emotes = { "incoming","openfire","warn","enemy","signal","ready","point","go" } },
            { name = "Retreat",    emotes = { "flee","surrender","duck","cower","cringe","panic","mercy","plead" } },
        },
    },
    {
        name = "Social",
        subs = {
            { name = "Friendly",    emotes = { "offer","truce","promise","jk","agree","disagree","veto","object" } },
            { name = "Romantic",    emotes = { "flirt","wink","dance","sexy","charm","moan","purr","lick" } },
            { name = "Interactive", emotes = { "drink","eat","chug","crack","flex","shimmy","shake","pounce" } },
            { name = "Game",        emotes = { "victory","ding","healme","helpme","oom","lost","hurry","wait" } },
        },
    },
    {
        name = "Humor",
        subs = {
            { name = "Silly",   emotes = { "chicken","moon","nosepick","bonk","poke","bounce","ruffle","twiddle" } },
            { name = "Rude",    emotes = { "fart","burp","rude","rasp","mock","insult","snub","spit" } },
            { name = "Animal",  emotes = { "moo","bark","squeal","hiss","bite","scratch","sniff","drool" } },
            { name = "Showoff", emotes = { "rofl","golfclap","violin","eye","shakefist","flop","cackle","gloat" } },
        },
    },
    {
        name = "Reaction",
        subs = {
            { name = "Surprise",   emotes = { "surprised","gasp","boggle","facepalm","blink","faint","blank","stare" } },
            { name = "Dismissive", emotes = { "confused","shudder","rolleyes","shrug","scoff","snicker","smack","crossarms" } },
            { name = "Body",       emotes = { "yawn","hiccup","sneeze","cough","fidget","snort","slap","pinch" } },
            { name = "Observe",    emotes = { "peer","look","search","gaze","listen","eyebrow","suspicious","shifty" } },
        },
    },
    {
        name = "RP",
        subs = {
            { name = "Contemplative", emotes = { "think","ponder","curious","idea","talkq","doubt","absent","badfeeling" } },
            { name = "Spiritual",     emotes = { "pray","praise","mourn","grovel","beg","bleed","plead","regret" } },
            { name = "Action",        emotes = { "work","sing","sleep","laydown","map","pulse","backpack","arm" } },
            { name = "Character",     emotes = { "talk","talkex","whistle","snap","raise","breath","bashful","calm" } },
        },
    },
    {
        name = "Other",
        subs = {
            { name = "Misc",        emotes = { "sit","stand","mountspecial","train","punch","scold","glower","pout" } },
            { name = "Expressions", emotes = { "no","shoo","silence","tap","glare","scowl","object","warn" } },
            { name = "More",        emotes = { "coverears","headache","stink","crack","crossarms","ruffle","revenge","shiver" } },
            { name = "Extra",       emotes = { "sneak","fidget","smack","wink","tease","snicker","pounce","point" } },
        },
    },
}

-- Flat lookup for validation
local EMOTE_VALID = {}
for _, cat in ipairs(CATEGORIES) do
    for _, sub in ipairs(cat.subs) do
        for _, e in ipairs(sub.emotes) do
            EMOTE_VALID[e] = true
        end
    end
end

-------------------------------------------------------------------------------
-- STATE
-------------------------------------------------------------------------------
local MM         = {}
local currentCat = 1
local currentSub = 1

-------------------------------------------------------------------------------
-- PUBLIC API
-- MoteMenu_RunEmote(emote [, targetName])
--
-- NOTE (WotLK 3.3.5): DoEmote() automatically directs the emote at the
-- player's current target. The targetName argument is accepted for API
-- compatibility but is not needed — simply having a target selected is
-- sufficient. Passing a second argument to DoEmote() is not supported in
-- this client version and is intentionally omitted to avoid silent failures.
-------------------------------------------------------------------------------
function MoteMenu_RunEmote(emote, targetName)
    if type(emote) ~= "string" or emote == "" then
        return false, "MoteMenu_RunEmote: emote must be a non-empty string"
    end

    emote = strlower(strtrim(emote))

    if not EMOTE_VALID[emote] then
        return false, "MoteMenu_RunEmote: unknown emote '" .. emote .. "'"
    end

    -- DoEmote uses current target automatically in WotLK 3.3.5
    DoEmote(strupper(emote))

    -- Update usage stats
    if MoteMenuDB and MoteMenuDB.usageCount then
        MoteMenuDB.usageCount[emote] = (MoteMenuDB.usageCount[emote] or 0) + 1
    end

    return true
end

-------------------------------------------------------------------------------
-- FAVORITES  (top 8 by usage count)
-------------------------------------------------------------------------------
local function GetFavorites()
    local counts = (MoteMenuDB and MoteMenuDB.usageCount) or {}
    local list   = {}
    for emote, count in pairs(counts) do
        if EMOTE_VALID[emote] and count > 0 then
            list[#list + 1] = { emote = emote, count = count }
        end
    end
    table.sort(list, function(a, b) return a.count > b.count end)
    local favs = {}
    for i = 1, math.min(8, #list) do
        favs[i] = list[i].emote
    end
    return favs
end

-------------------------------------------------------------------------------
-- UI CONSTANTS  (compact)
-------------------------------------------------------------------------------
local PAD     = 3     -- gap between elements
local TITLE_H = 18    -- title bar
local BTN_H   = 18    -- all buttons same height
local COLS    = 5     -- emote grid columns
local FRAME_W = 400   -- window width
local INNER_W = FRAME_W - PAD * 2

-- Colours
local C_BG        = { 0.08, 0.08, 0.10, 0.96 }
local C_TITLE     = { 0.05, 0.05, 0.07, 1.00 }
local C_TAB_N     = { 0.18, 0.18, 0.22, 1.00 }
local C_TAB_A     = { 0.20, 0.45, 0.80, 1.00 }  -- active: clear blue
local C_TAB_A_BDR = { 0.45, 0.70, 1.00, 1.00 }  -- active tab border
local C_FAV_BG    = { 0.2, 0.2, 0, 1.00 }  -- warm gold tint
local C_FAV_BDR   = { 1, 1, 0, 0.90 }  -- gold border
local C_BTN_N     = { 0.20, 0.20, 0.26, 1.00 }
local C_BTN_H     = { 0.30, 0.52, 0.85, 1.00 }
local C_BORDER    = { 0.5, 0.5, 0.5, 0.85 }

-------------------------------------------------------------------------------
-- HELPERS
-------------------------------------------------------------------------------
local function Cap(s)
    return s:sub(1,1):upper() .. s:sub(2)
end

local function ApplyBackdrop(f, r, g, b, a)
    f:SetBackdrop({
        bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    f:SetBackdropColor(r, g, b, a)
    f:SetBackdropBorderColor(unpack(C_BORDER))
end

local function SetTabColor(btn, active)
    btn.isActive = active
    if active then
        btn:SetBackdropColor(unpack(C_TAB_A))
        btn:SetBackdropBorderColor(unpack(C_TAB_A_BDR))
    else
        btn:SetBackdropColor(unpack(C_TAB_N))
        btn:SetBackdropBorderColor(unpack(C_BORDER))
    end
end

local function MakeEmoteBtn(parent)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetHeight(BTN_H)
    ApplyBackdrop(btn, unpack(C_BTN_N))
    btn:SetNormalFontObject("GameFontNormalSmall")
    btn:SetScript("OnClick", function(self)
        if self.emote then
            MoteMenu_RunEmote(self.emote)
            mainFrame:Hide()
        end
    end)
    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(unpack(C_BTN_H))
        if self.emote then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText("/" .. self.emote, 1, 1, 1)
            GameTooltip:Show()
        end
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(C_BTN_N))
        GameTooltip:Hide()
    end)
    return btn
end

local function MakeTabBtn(parent, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetHeight(BTN_H)
    ApplyBackdrop(btn, unpack(C_TAB_N))
    btn:SetNormalFontObject("GameFontNormalSmall")
    btn:SetScript("OnClick", onClick)
    btn:SetScript("OnEnter", function(self)
        if not self.isActive then
            self:SetBackdropColor(0.25, 0.28, 0.36, 1)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        if self.isActive then
            self:SetBackdropColor(unpack(C_TAB_A))
            self:SetBackdropBorderColor(unpack(C_TAB_A_BDR))
        else
            self:SetBackdropColor(unpack(C_TAB_N))
            self:SetBackdropBorderColor(unpack(C_BORDER))
        end
        GameTooltip:Hide()
    end)
    return btn
end

-------------------------------------------------------------------------------
-- FRAME REFERENCES
-------------------------------------------------------------------------------
mainFrame      = nil
local favArea
local favBtns  = {}
local catTabs  = {}
local subTabs  = {}
local emoteBtns = {}
local emoteArea

-- Compute Y offsets from top (negative = downward)
-- Row heights: title, fav-label, fav-row, cat-row1, cat-row2, sub-row, emotes, bottom-pad
local function RowY(titleH, favLblH, favH, catH1, catH2, subH)
    -- returns table of cumulative Y offsets (negative)
    local y = {}
    y.title   = 0
    y.favLbl  = -(titleH + PAD)
    y.fav     = y.favLbl - favLblH - 1
    y.cat1    = y.fav - favH - PAD
    y.cat2    = y.cat1 - BTN_H - PAD
    y.sub     = y.cat2 - BTN_H - PAD
    y.emotes  = y.sub  - BTN_H - PAD
    return y
end

local ROWS  -- computed once in BuildMainFrame
local FAV_H = BTN_H + PAD * 2   -- favArea height: just one row of buttons + padding

-------------------------------------------------------------------------------
-- BUILD
-------------------------------------------------------------------------------
local function BuildMainFrame()
    ROWS = RowY(TITLE_H, 12, FAV_H, BTN_H, BTN_H, BTN_H)

    -- Outer frame (height set dynamically)
    mainFrame = CreateFrame("Frame", "MoteMenuFrame", UIParent)
    mainFrame:SetWidth(FRAME_W)
    mainFrame:SetHeight(200)   -- placeholder; set properly in Refresh
    mainFrame:SetFrameStrata("HIGH")
    mainFrame:SetMovable(true)
    mainFrame:EnableMouse(true)
    mainFrame:RegisterForDrag("LeftButton")
    mainFrame:SetScript("OnDragStart", mainFrame.StartMoving)
    mainFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local s = self:GetEffectiveScale()
        MoteMenuDB.pos.x = self:GetLeft() * s
        MoteMenuDB.pos.y = self:GetTop()  * s
    end)
    ApplyBackdrop(mainFrame, unpack(C_BG))
    tinsert(UISpecialFrames, "MoteMenuFrame")

    -- Title bar
    local titleBar = CreateFrame("Frame", nil, mainFrame)
    titleBar:SetHeight(TITLE_H)
    titleBar:SetPoint("TOPLEFT",  mainFrame, "TOPLEFT",  0, 0)
    titleBar:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", 0, 0)
    ApplyBackdrop(titleBar, unpack(C_TITLE))
    local titleTxt = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    titleTxt:SetPoint("LEFT", titleBar, "LEFT", 6, 0)
    titleTxt:SetText("MoteMenu")
    local closeBtn = CreateFrame("Button", nil, mainFrame, "UIPanelCloseButton")
    closeBtn:SetWidth(18); closeBtn:SetHeight(18)
    closeBtn:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", 1, 1)
    closeBtn:SetScript("OnClick", function() mainFrame:Hide() end)

    -- Favorites label
    local favLbl = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    favLbl:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PAD, ROWS.favLbl)
    favLbl:SetText("|cffffcc00\226\152\133 Favorites|r")

    -- Favorites area (fixed height = one row)
    favArea = CreateFrame("Frame", nil, mainFrame)
    favArea:SetHeight(FAV_H)
    favArea:SetPoint("TOPLEFT",  mainFrame, "TOPLEFT",  PAD, ROWS.fav)
    favArea:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -PAD, ROWS.fav)
    ApplyBackdrop(favArea, unpack(C_FAV_BG))
    favArea:SetBackdropBorderColor(unpack(C_FAV_BDR))

    local favBtnW = math.floor((INNER_W - 7*PAD) / 8)
    for i = 1, 8 do
        local btn = MakeEmoteBtn(favArea)
        btn:SetWidth(favBtnW)
        btn:SetPoint("TOPLEFT", favArea, "TOPLEFT", (i-1)*(favBtnW+PAD)+PAD, -PAD)
        btn:Hide()
        favBtns[i] = btn
    end

    -- Category tabs (2 rows of 4)
    local catW = math.floor((INNER_W - 3*PAD) / 4)
    for i, cat in ipairs(CATEGORIES) do
        local col = (i-1) % 4
        local row = math.floor((i-1) / 4)
        local y   = (row == 0) and ROWS.cat1 or ROWS.cat2
        local tab = MakeTabBtn(mainFrame, function()
            currentCat = i
            currentSub = 1
            MM.RefreshCatTabs()
            MM.RefreshSubTabs()
            MM.RefreshEmotes()
        end)
        tab:SetWidth(catW)
        tab:SetText(cat.name)
        tab:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PAD + col*(catW+PAD), y)
        catTabs[i] = tab
    end

    -- Sub tabs (up to 4, positioned in RefreshSubTabs)
    for i = 1, 4 do
        local tab = MakeTabBtn(mainFrame, function(self)
            currentSub = self.subIndex
            MM.RefreshSubTabs()
            MM.RefreshEmotes()
        end)
        tab:Hide()
        subTabs[i] = tab
    end

    -- Emote area + buttons
    emoteArea = CreateFrame("Frame", nil, mainFrame)
    local emBtnW = math.floor((INNER_W - (COLS-1)*PAD) / COLS)
    for i = 1, 12 do
        local btn = MakeEmoteBtn(emoteArea)
        btn:SetWidth(emBtnW)
        btn:Hide()
        emoteBtns[i] = btn
    end

    mainFrame:Hide()
end

-------------------------------------------------------------------------------
-- RESIZE helper: set frame height to fit content
-------------------------------------------------------------------------------
local function ResizeFrame(numEmotes)
    local rows       = math.max(1, math.ceil(numEmotes / COLS))
    local emoteAreaH = rows * BTN_H + (rows-1) * PAD
    local totalH     = TITLE_H
        + PAD + 12 + 1       -- fav label
        + FAV_H + PAD        -- fav row
        + BTN_H + PAD        -- cat row 1
        + BTN_H + PAD        -- cat row 2
        + BTN_H + PAD        -- sub row
        + emoteAreaH         -- emotes
        + PAD                -- bottom
    mainFrame:SetHeight(totalH)

    -- anchor emote area
    emoteArea:ClearAllPoints()
    emoteArea:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PAD, ROWS.emotes)
    emoteArea:SetWidth(INNER_W)
    emoteArea:SetHeight(emoteAreaH)
end

-------------------------------------------------------------------------------
-- REFRESH
-------------------------------------------------------------------------------
function MM.RefreshCatTabs()
    for i, tab in ipairs(catTabs) do
        SetTabColor(tab, i == currentCat)
    end
end

function MM.RefreshSubTabs()
    local cat     = CATEGORIES[currentCat]
    local numSubs = #cat.subs
    local subW    = math.floor((INNER_W - (numSubs-1)*PAD) / numSubs)

    for i = 1, 4 do
        local tab = subTabs[i]
        if i <= numSubs then
            tab.subIndex = i
            tab:SetText(cat.subs[i].name)
            tab:SetWidth(subW)
            tab:ClearAllPoints()
            tab:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", PAD+(i-1)*(subW+PAD), ROWS.sub)
            SetTabColor(tab, i == currentSub)
            tab:Show()
        else
            tab:Hide()
        end
    end
end

function MM.RefreshEmotes()
    local sub    = CATEGORIES[currentCat].subs[currentSub]
    local emotes = sub and sub.emotes or {}
    local emBtnW = math.floor((INNER_W - (COLS-1)*PAD) / COLS)

    for i, btn in ipairs(emoteBtns) do
        local emote = emotes[i]
        if emote then
            btn.emote = emote
            btn:SetText(Cap(emote))
            btn:SetWidth(emBtnW)
            local col = (i-1) % COLS
            local row = math.floor((i-1) / COLS)
            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", emoteArea, "TOPLEFT",
                col*(emBtnW+PAD), -(row*(BTN_H+PAD)))
            btn:Show()
        else
            btn.emote = nil
            btn:Hide()
        end
    end

    ResizeFrame(#emotes)
end

function MM.RefreshFavorites()
    local favs    = GetFavorites()
    local favBtnW = math.floor((INNER_W - 7*PAD) / 8)
    for i, btn in ipairs(favBtns) do
        local emote = favs[i]
        if emote then
            btn.emote = emote
            btn:SetText(Cap(emote))
            btn:SetWidth(favBtnW)
            btn:Show()
        else
            btn.emote = nil
            btn:Hide()
        end
    end
end

function MM.Refresh()
    MM.RefreshFavorites()
    MM.RefreshCatTabs()
    MM.RefreshSubTabs()
    MM.RefreshEmotes()
end

-------------------------------------------------------------------------------
-- TOGGLE
-------------------------------------------------------------------------------
function MM.Toggle()
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        MM.RefreshFavorites()
        mainFrame:Show()
    end
end

-------------------------------------------------------------------------------
-- KEYBINDING
-------------------------------------------------------------------------------
local function RegisterKeybind()
    _G["BINDING_NAME_MOTEMENU_TOGGLE"]            = "Toggle MoteMenu"
    _G["BINDING_HEADER_MOTEMENU_BINDINGS_HEADER"] = "MoteMenu"
end

function MoteMenu_ToggleBinding()
    if mainFrame then MM.Toggle() end
end

-------------------------------------------------------------------------------
-- INIT
-------------------------------------------------------------------------------
local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("ADDON_LOADED")
initFrame:RegisterEvent("PLAYER_LOGIN")
initFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == "MoteMenu" then
        MoteMenuDB             = MoteMenuDB or {}
        MoteMenuDB.usageCount  = MoteMenuDB.usageCount or {}
        MoteMenuDB.pos         = MoteMenuDB.pos        or {}
        RegisterKeybind()
        BuildMainFrame()
        MM.Refresh()

    elseif event == "PLAYER_LOGIN" then
        if not mainFrame then return end
        local pos = MoteMenuDB.pos
        if pos and pos.x and pos.y then
            local s = mainFrame:GetEffectiveScale()
            mainFrame:ClearAllPoints()
            mainFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos.x/s, pos.y/s)
        else
            mainFrame:ClearAllPoints()
            mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        end
    end
end)

-------------------------------------------------------------------------------
-- SLASH COMMANDS
-------------------------------------------------------------------------------
SLASH_MOTEMENU1 = "/motemenu"
SLASH_MOTEMENU2 = "/mm"
SlashCmdList["MOTEMENU"] = function(msg)
    msg = strtrim(strlower(msg or ""))
    if msg == "" then
        if mainFrame then MM.Toggle() end
    elseif msg == "reset" then
        MoteMenuDB.pos = {}
        mainFrame:ClearAllPoints()
        mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        print("|cff88aaff[MoteMenu]|r Position reset.")
    elseif msg == "help" then
        print("|cff88aaff[MoteMenu]|r Commands: /mm  |  /mm reset  |  /mm <emote>")
        print("  Keybind: Key Bindings > Addons > MoteMenu")
    else
        local ok, err = MoteMenu_RunEmote(msg)
        if not ok then
            print("|cff88aaff[MoteMenu]|r " .. (err or "Unknown. Try /mm help"))
        end
    end
end