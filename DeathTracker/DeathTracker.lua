-- DeathTracker
-- Two-tab death tracker: Party/Raid and Enemies
-- All cards always expanded

------------------------------------------------------------------------
-- Config
------------------------------------------------------------------------
local CFG = {
    window             = 5,
    maxEvents          = 30,
    topN               = 5,
    maxCards           = 40,
    eliteBossThreshold = 45,
    fontTitle          = 8,   -- "DEATH TRACKER"-titeln
    fontTab            = 8,   -- fliknamnen
    fontCardName       = 9,   -- namn på den döde i kortet
    fontCardTag        = 8,   -- ALLY / MOB / BOSS-taggen
    fontCardTime       = 8,   -- "5s ago" uppe till höger
    fontData           = 8,   -- datarader (rank, spell, dmg, tid, killing blow)
    fontUI             = 8,   -- Track-label, checkboxar, CLEAR-knappen
}

------------------------------------------------------------------------
-- State
------------------------------------------------------------------------
local dmgLog      = {}
local memberGuids = {}
local enemyGuids  = {}
local enemyFlags  = {}
local deathLog    = {}   -- {name, isEnemy, enemyType, time, hits[]}
local knownBosses = {}   -- guid -> name, populated by boss frame scanner
local enemyFirstHit = {} -- guid -> timestamp of first damage hit

local settings = {
    trackMobs      = false,
    trackPlayers   = false,   -- enemy faction players (PvP)
    trackElites    = false,   -- elite NPCs (non-boss)
    trackBosses    = false,
}

------------------------------------------------------------------------
-- Bit flags (WotLK 3.3.5)
------------------------------------------------------------------------
local F_PLAYER      = 0x00000400
local F_NPC         = 0x00000800
local F_HOSTILE     = 0x00000040
local F_FRIENDLY    = 0x00000010

------------------------------------------------------------------------
-- Damage logging
------------------------------------------------------------------------
local function logDmg(guid, amount, source, spell)
    if not dmgLog[guid] then dmgLog[guid] = {} end
    local t = dmgLog[guid]
    table.insert(t, {time=GetTime(), amount=amount, source=source, spell=spell})
    if #t > CFG.maxEvents then table.remove(t, 1) end
end

local function buildHits(guid)
    local log = dmgLog[guid]
    if not log or #log == 0 then
        return {{rank="-", spell="No damage data.", dmg="", time=0, isKB=false, col="grey"}}
    end
    local now, recent = GetTime(), {}
    for _, e in ipairs(log) do
        if (now - e.time) <= CFG.window then table.insert(recent, e) end
    end
    if #recent == 0 then
        return {{rank="-", spell="No hits in last "..CFG.window.."s.", dmg="", time=0, isKB=false, col="grey"}}
    end
    local lastHit = log[#log]
    table.sort(recent, function(a,b) return a.amount > b.amount end)
    local hits = {}
    for i = 1, math.min(CFG.topN, #recent) do
        local e   = recent[i]
        local what = e.spell
            and string.format('"%s" (%s)', e.spell, e.source)
            or  string.format('Melee (%s)', e.source)
        local ago = math.floor(now - e.time)
        local col = i==1 and "r1" or i==2 and "r2" or i==3 and "r3" or "grey"
        table.insert(hits, {
            rank = i,
            spell = what,
            dmg   = e.amount,
            time  = ago,
            isKB = (e == lastHit),
            col  = col,
        })
    end
    return hits
end

-- enemyType: "mob", "elite", "player", "boss"
local function pushDeath(name, guid, isEnemy, enemyType)
    table.insert(deathLog, 1, {
        name      = name,
        isEnemy   = isEnemy,
        enemyType = enemyType,
        time      = GetTime(),
        hits      = buildHits(guid),
    })
    while #deathLog > CFG.maxCards do table.remove(deathLog) end
    dmgLog[guid] = nil
end

------------------------------------------------------------------------
-- Visual constants
------------------------------------------------------------------------
local FONT = "Fonts\\FRIZQT__.TTF"

local COL = {
    bg        = {0.03, 0.03, 0.05, 0.96},
    border    = {0.28, 0.24, 0.16, 1},
    title     = {0.90, 0.80, 0.52, 1},
    tabAct    = {0.90, 0.80, 0.52, 1},
    tabInact  = {0.40, 0.38, 0.32, 1},
    sep       = {0.28, 0.24, 0.16, 0.7},
    subtext   = {0.48, 0.48, 0.48, 1},
    white     = {1.00, 1.00, 1.00, 1},
    green     = {0.28, 1.00, 0.44, 1},
    -- enemy type colours
    ally      = {0.38, 0.76, 1.00, 1},
    mob       = {0.80, 0.55, 0.20, 1},
    pvp       = {1.00, 0.30, 0.30, 1},
    elite     = {0.20, 0.80, 0.60, 1},
    boss      = {0.80, 0.20, 0.90, 1},
    -- rank colours
    r1        = {1.00, 0.26, 0.26, 1},
    r2        = {1.00, 0.54, 0.10, 1},
    r3        = {1.00, 1.00, 0.18, 1},
    grey      = {0.50, 0.50, 0.50, 1},
    -- card backgrounds/borders
    cardAlly  = {0.04, 0.07, 0.13, 0.97},
    cardMob   = {0.10, 0.08, 0.03, 0.97},
    cardPvP   = {0.13, 0.03, 0.03, 0.97},
    cardElite = {0.03, 0.11, 0.09, 0.97},
    cardBoss  = {0.10, 0.03, 0.12, 0.97},
    brdAlly   = {0.14, 0.22, 0.40, 1},
    brdMob    = {0.45, 0.30, 0.06, 1},
    brdPvP    = {0.50, 0.10, 0.10, 1},
    brdElite  = {0.08, 0.50, 0.36, 1},
    brdBoss   = {0.55, 0.10, 0.60, 1},
}

local function sc(fs, k) local c=COL[k]; fs:SetTextColor(c[1],c[2],c[3],c[4] or 1) end
local function mkLine(p, k)
    local t=p:CreateTexture(nil,"ARTWORK"); local c=COL[k]
    t:SetHeight(1)
    t:SetTexture(c[1],c[2],c[3],c[4] or 1)
    return t
end

-- card style by type
local CARD_STYLE = {
    ally   = {bg="cardAlly",  brd="brdAlly",  tag="ALLY",   col="ally"},
    mob    = {bg="cardMob",   brd="brdMob",   tag="MOB",    col="mob"},
    player = {bg="cardPvP",   brd="brdPvP",   tag="PLAYER", col="pvp"},
    elite  = {bg="cardElite", brd="brdElite", tag="ELITE",  col="elite"},
    boss   = {bg="cardBoss",  brd="brdBoss",  tag="BOSS",   col="boss"},
}

local function cardStyle(entry)
    if not entry.isEnemy then return CARD_STYLE.ally end
    return CARD_STYLE[entry.enemyType] or CARD_STYLE.mob
end

------------------------------------------------------------------------
-- Adaptive column layout
--
-- Columns (left → right), each with a minimum and preferred width:
--   rank   : "#1"        – min 14,  pref 20   – drop first if very narrow
--   spell  : description – min 60,  pref ∞    – always shown, takes remaining space
--   dmg    : damage num  – min 36,  pref 52   – always shown
--   time   : "-Xs"       – min 28,  pref 36   – drop second
--
-- Breakpoints (card inner width = frame width − 14 for padding):
--   ≥ 220  → all 5 columns
--   ≥ 180  → rank + spell + dmg + time  (drop kb)
--   ≥ 130  → rank + spell + dmg         (drop kb + time)
--   <  130 → spell + dmg only           (drop kb + time + rank)
------------------------------------------------------------------------

-- Returns a layout table for the given inner card width
local function getLayout(innerW)
    -- Fixed column widths that scale slightly with available space
    local W = {}

    if innerW >= 220 then
        W.showRank = true
        W.showTime = true

        W.rankW  = 20
        W.dmgW   = math.min(60, math.floor(innerW * 0.16))
        W.timeW  = math.min(40, math.floor(innerW * 0.12))

        W.spellW = innerW - W.rankW - W.dmgW - W.timeW - 4

    elseif innerW >= 180 then
        W.showRank = true
        W.showTime = true

        W.rankW  = 20
        W.dmgW   = math.min(56, math.floor(innerW * 0.17))
        W.timeW  = math.min(38, math.floor(innerW * 0.13))

        W.spellW = innerW - W.rankW - W.dmgW - W.timeW - 4

    elseif innerW >= 130 then
        W.showRank = true
        W.showTime = false

        W.rankW  = 18
        W.dmgW   = math.min(52, math.floor(innerW * 0.18))
        W.timeW  = 0

        W.spellW = innerW - W.rankW - W.dmgW - 2

   else
        W.showRank = false
        W.showTime = false

        W.rankW  = 0
        W.dmgW   = math.min(44, math.floor(innerW * 0.30))
        W.timeW  = 0

        W.spellW = innerW - W.dmgW - 2
    end

    -- Clamp spellW so it never goes negative
    W.spellW = math.max(W.spellW, 20)

    return W
end

------------------------------------------------------------------------
-- Main window
------------------------------------------------------------------------
local win = CreateFrame("Frame","DeathTrackerWin",UIParent)
win:SetSize(360, 260)
win:SetPoint("CENTER")
win:SetMovable(true); win:SetResizable(true)
win:EnableMouse(true)
win:RegisterForDrag("LeftButton")
win:SetScript("OnDragStart", win.StartMoving)
win:SetScript("OnDragStop",  win.StopMovingOrSizing)
win:SetClampedToScreen(true)
win:SetFrameStrata("MEDIUM")

win:SetBackdrop({
    bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 10, insets={left=3,right=3,top=3,bottom=3},
})
local c=COL.bg;     win:SetBackdropColor(c[1],c[2],c[3],c[4])
local b=COL.border; win:SetBackdropBorderColor(b[1],b[2],b[3],b[4])

-- Title
local titleFS = win:CreateFontString(nil,"OVERLAY")
titleFS:SetFont(FONT,CFG.fontTitle,"OUTLINE"); sc(titleFS,"title")
titleFS:SetText("DEATH  TRACKER")
titleFS:SetPoint("TOPLEFT",win,"TOPLEFT",6,-5)

local closeBtn = CreateFrame("Button",nil,win,"UIPanelCloseButton")
closeBtn:SetSize(16,16); closeBtn:SetPoint("TOPRIGHT",win,"TOPRIGHT",-1,-1)
closeBtn:SetScript("OnClick", function() win:Hide() end)

local topSep = mkLine(win,"sep")
topSep:SetPoint("TOPLEFT",win,"TOPLEFT",5,-18)
topSep:SetPoint("TOPRIGHT",win,"TOPRIGHT",-5,-18)

------------------------------------------------------------------------
-- Tabs: Party/Raid | Enemies
------------------------------------------------------------------------
local activeTab = 1
local tabs = {}

local tabBar = CreateFrame("Frame",nil,win)
tabBar:SetHeight(16)
tabBar:SetPoint("TOPLEFT",win,"TOPLEFT",5,-20)
tabBar:SetPoint("TOPRIGHT",win,"TOPRIGHT",-5,-20)

local tabSep = mkLine(win,"sep")
tabSep:SetPoint("TOPLEFT",win,"TOPLEFT",5,-36)
tabSep:SetPoint("TOPRIGHT",win,"TOPRIGHT",-5,-36)

local TAB_NAMES = {"Party / Raid", "Enemies"}

local function setActiveTab(idx)
    activeTab = idx
    for i,t in ipairs(tabs) do
        sc(t.fs, i==activeTab and "tabAct" or "tabInact")
        if i==activeTab then t.line:Show() else t.line:Hide() end
    end
    if win.Render then win.Render() end
end

for i,name in ipairs(TAB_NAMES) do
    local btn = CreateFrame("Button",nil,tabBar)
    btn:SetSize(80,16)
    btn:SetPoint("LEFT",tabBar,"LEFT",(i-1)*82+4,0)
    local fs = btn:CreateFontString(nil,"OVERLAY")
    fs:SetFont(FONT,CFG.fontTab,"OUTLINE"); fs:SetText(name); fs:SetPoint("CENTER")
    local line = btn:CreateTexture(nil,"OVERLAY")
    line:SetHeight(2)
    line:SetPoint("BOTTOMLEFT",btn,"BOTTOMLEFT",2,0)
    line:SetPoint("BOTTOMRIGHT",btn,"BOTTOMRIGHT",-2,0)
    local lc=COL.tabAct; line:SetTexture(lc[1],lc[2],lc[3],1)
    btn:SetScript("OnClick", function() setActiveTab(i) end)
    tabs[i] = {btn=btn, fs=fs, line=line}
end

------------------------------------------------------------------------
-- Bottom bar: two rows – enemy type filters (row 1) + clear (row 2)
------------------------------------------------------------------------

-- Separator above the bottom bar (one row = ~20px)
local botSep = mkLine(win,"sep")
botSep:SetPoint("BOTTOMLEFT", win,"BOTTOMLEFT",  5, 22)
botSep:SetPoint("BOTTOMRIGHT",win,"BOTTOMRIGHT", -5, 22)

-- ── Single row: label + checkboxes + clear ───────────────────────────
local filterBar = CreateFrame("Frame",nil,win)
filterBar:SetHeight(20)
filterBar:SetPoint("BOTTOMLEFT", win,"BOTTOMLEFT",  6, 2)
filterBar:SetPoint("BOTTOMRIGHT",win,"BOTTOMRIGHT", -6, 2)

local filterLbl = filterBar:CreateFontString(nil,"OVERLAY")
filterLbl:SetFont(FONT,CFG.fontUI,"OUTLINE"); sc(filterLbl,"subtext")
filterLbl:SetText("")
filterLbl:SetPoint("LEFT",filterBar,"LEFT",2,0)

local checkboxes = {}
local function makeCheck(parent,label,xOff,getF,setF)
    local cb = CreateFrame("CheckButton",nil,parent,"UICheckButtonTemplate")
    cb:SetSize(13,13); cb:SetPoint("LEFT",parent,"LEFT",xOff,0)
    cb:SetChecked(getF())
    local lbl=cb:CreateFontString(nil,"OVERLAY"); lbl:SetFont(FONT,CFG.fontUI,"OUTLINE")
    sc(lbl,"subtext"); lbl:SetText(label); lbl:SetPoint("LEFT",cb,"RIGHT",1,0)
    cb:SetScript("OnClick",function(self) setF(self:GetChecked()) end)
    table.insert(checkboxes, {cb=cb, getF=getF})
end

local function refreshCheckboxes()
    for _,c in ipairs(checkboxes) do c.cb:SetChecked(c.getF()) end
end

-- Checkboxes packed tightly after "Track:" label (~38px wide)
makeCheck(filterBar,"Mobs",    0, function() return settings.trackMobs    end, function(v) settings.trackMobs=v    end)
makeCheck(filterBar,"Elites",  40, function() return settings.trackElites  end, function(v) settings.trackElites=v  end)
makeCheck(filterBar,"Players", 88, function() return settings.trackPlayers end, function(v) settings.trackPlayers=v end)
makeCheck(filterBar,"Bosses", 140, function() return settings.trackBosses  end, function(v) settings.trackBosses=v  end)

-- Clear button on the same row, right-aligned
local clearBtn = CreateFrame("Button",nil,filterBar)
clearBtn:SetSize(36,13); clearBtn:SetPoint("RIGHT",filterBar,"RIGHT",-10,0)
clearBtn:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=6,
    insets={left=2,right=2,top=2,bottom=2}})
clearBtn:SetBackdropColor(0.16,0.04,0.04,1)
clearBtn:SetBackdropBorderColor(0.42,0.10,0.10,1)
local clearFS=clearBtn:CreateFontString(nil,"OVERLAY")
clearFS:SetFont(FONT,CFG.fontUI,"OUTLINE"); sc(clearFS,"pvp"); clearFS:SetText("CLEAR")
clearFS:SetPoint("CENTER")
clearBtn:SetScript("OnClick",function() deathLog={}; win.Render() end)

-- Resize grip
local grip=CreateFrame("Button",nil,win); grip:SetSize(14,14)
grip:SetPoint("BOTTOMRIGHT",win,"BOTTOMRIGHT",-3,3)
local gt=grip:CreateTexture(nil,"OVERLAY"); gt:SetAllPoints()
gt:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
grip:SetScript("OnMouseDown",function() win:StartSizing("BOTTOMRIGHT") end)
grip:SetScript("OnMouseUp",  function() win:StopMovingOrSizing() end)

------------------------------------------------------------------------
-- Scroll / card canvas
------------------------------------------------------------------------
local scrollFrame = CreateFrame("ScrollFrame","DTScroll",win,"UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT",    win,"TOPLEFT",  5,-38)
scrollFrame:SetPoint("BOTTOMRIGHT",win,"BOTTOMRIGHT",-25,26)

local canvas = CreateFrame("Frame",nil,scrollFrame)
canvas:SetWidth(scrollFrame:GetWidth()); canvas:SetHeight(1)
scrollFrame:SetScrollChild(canvas)

------------------------------------------------------------------------
-- Card rendering  (always expanded, adaptive columns)
------------------------------------------------------------------------
local CARD_PAD = 3
local HDR_H    = 14
local ROW_H    = 12
local CARD_GAP = 3

-- Left padding inside a card frame (accounts for backdrop inset)
local INNER_PAD_L = 6
local INNER_PAD_R = 6

local cardPool = {}

local function getCard(idx)
    if cardPool[idx] then return cardPool[idx] end
    local c = {}
    c.frame = CreateFrame("Frame",nil,canvas)
    c.frame:SetBackdrop({
        bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize=8, insets={left=2,right=2,top=2,bottom=2},
    })
    c.nameFS=c.frame:CreateFontString(nil,"OVERLAY"); c.nameFS:SetFont(FONT,CFG.fontCardName,"OUTLINE")
    c.tagFS =c.frame:CreateFontString(nil,"OVERLAY"); c.tagFS:SetFont(FONT,CFG.fontCardTag,"OUTLINE")
    c.timeFS=c.frame:CreateFontString(nil,"OVERLAY"); c.timeFS:SetFont(FONT,CFG.fontCardTime,"OUTLINE"); sc(c.timeFS,"subtext")
    c.timeFS:SetPoint("RIGHT",c.frame,"RIGHT",-6,0); c.timeFS:SetHeight(HDR_H)
    c.rows={}
    for r=1,CFG.topN do
        local row={}
        row.rank =c.frame:CreateFontString(nil,"OVERLAY"); row.rank:SetFont(FONT,CFG.fontData,"OUTLINE")
        row.spell=c.frame:CreateFontString(nil,"OVERLAY"); row.spell:SetFont(FONT,CFG.fontData,"OUTLINE"); row.spell:SetJustifyH("LEFT")
        row.dmg  =c.frame:CreateFontString(nil,"OVERLAY"); row.dmg:SetFont(FONT,CFG.fontData,"OUTLINE"); row.dmg:SetJustifyH("RIGHT")
        row.time =c.frame:CreateFontString(nil,"OVERLAY"); row.time:SetFont(FONT,CFG.fontData,"OUTLINE"); row.time:SetJustifyH("RIGHT")
        c.rows[r]=row
    end
    cardPool[idx]=c; return c
end

local function timeAgo(t)
    local s=math.floor(GetTime()-t)
    if s<60    then return s.."s ago" end
    if s<3600  then return math.floor(s/60).."m ago" end
    return math.floor(s/3600).."h ago"
end

local function renderCard(c, entry, yTop)
    local sty   = cardStyle(entry)
    local f     = c.frame
    local nHits = #entry.hits
    local totalH = HDR_H + nHits*ROW_H + 4

    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", canvas,"TOPLEFT",  CARD_PAD, -yTop)
    f:SetPoint("TOPRIGHT",canvas,"TOPRIGHT",-CARD_PAD, -yTop)
    f:SetHeight(totalH)

    local bg=COL[sty.bg]; f:SetBackdropColor(bg[1],bg[2],bg[3],bg[4] or 1)
    local br=COL[sty.brd]; f:SetBackdropBorderColor(br[1],br[2],br[3],br[4] or 1)

    -- Compute available inner width for data rows
    -- frame width is dynamic; use scrollFrame width minus card side padding and inner padding
    local frameW = scrollFrame:GetWidth() - CARD_PAD * 2
    local innerW = frameW - INNER_PAD_L - INNER_PAD_R
    local layout = getLayout(innerW)

    local yHeader = -2

    -- name (takes space between left edge and tag)
    c.nameFS:ClearAllPoints()
    c.nameFS:SetPoint("TOPLEFT",  f, "TOPLEFT",  8, yHeader)
    c.nameFS:SetPoint("TOPRIGHT", c.tagFS, "TOPLEFT", -6, 0)
    sc(c.nameFS, sty.col)
    c.nameFS:SetText(entry.name)

    -- tag
    c.tagFS:ClearAllPoints()
    c.tagFS:SetPoint("TOPRIGHT", c.timeFS, "TOPLEFT", -8, yHeader)
    sc(c.tagFS, sty.col)
    c.tagFS:SetText(sty.tag)

    -- time-ago
    c.timeFS:ClearAllPoints()
    c.timeFS:SetPoint("TOPRIGHT", f, "TOPRIGHT", -INNER_PAD_R, yHeader)
    c.timeFS:SetText(timeAgo(entry.time))

    -- hit rows
    for r=1,CFG.topN do
        local row=c.rows[r]; local hit=entry.hits[r]
        if hit then
            local yRow = -(HDR_H + (r-1)*ROW_H + 2)
            local xCursor = INNER_PAD_L  -- left cursor (offset from frame left)

            -- ── rank ──────────────────────────────────────────────────
            if layout.showRank then
                row.rank:ClearAllPoints()
                row.rank:SetPoint("TOPLEFT", f, "TOPLEFT", xCursor, yRow)
                row.rank:SetWidth(layout.rankW)
                row.rank:SetHeight(ROW_H)
                sc(row.rank, hit.col)
                row.rank:SetText(hit.rank=="-" and "-" or "#"..hit.rank)
                row.rank:Show()
                xCursor = xCursor + layout.rankW + 2
            else
                row.rank:Hide()
            end

            -- ── spell (takes remaining space) ─────────────────────────
            -- We anchor spell from left and give it a fixed width derived from layout
            row.spell:ClearAllPoints()
            row.spell:SetPoint("TOPLEFT", f, "TOPLEFT", xCursor, yRow)
            row.spell:SetWidth(math.max(layout.spellW, 20))
            row.spell:SetHeight(ROW_H)
            sc(row.spell, hit.col)
            row.spell:SetText(hit.spell)
            row.spell:Show()

            -- Right-side columns: anchored from RIGHT of frame
            local xRight = INNER_PAD_R

            -- ── time ──────────────────────────────────────────────────
            if layout.showTime then
                row.time:ClearAllPoints()
                row.time:SetPoint("TOPRIGHT", f, "TOPRIGHT", -xRight, yRow)
                row.time:SetWidth(layout.timeW)
                row.time:SetHeight(ROW_H)
                sc(row.time, hit.col)
                row.time:SetText(hit.time and hit.time > 0 and ("-"..hit.time.."s") or "")
                row.time:Show()
                xRight = xRight + layout.timeW + 2
            else
                row.time:Hide()
            end

            -- ── dmg ───────────────────────────────────────────────────
            row.dmg:ClearAllPoints()
            row.dmg:SetPoint("TOPRIGHT", f, "TOPRIGHT", -xRight, yRow)
            row.dmg:SetWidth(layout.dmgW)
            row.dmg:SetHeight(ROW_H)
            sc(row.dmg, hit.col)
            row.dmg:SetText(hit.dmg or "")
            row.dmg:Show()
        else
            row.rank:Hide(); row.spell:Hide(); row.dmg:Hide(); row.time:Hide();
        end
    end
    f:Show()
    return totalH
end

------------------------------------------------------------------------
-- Render
------------------------------------------------------------------------
local emptyFS

function win.Render()
    -- Update canvas width to match current scrollFrame size (window may have been resized)
    canvas:SetWidth(scrollFrame:GetWidth())

    local filtered = {}
    for _, e in ipairs(deathLog) do
        if activeTab==1 and not e.isEnemy then
            table.insert(filtered, e)
        elseif activeTab==2 and e.isEnemy then
            table.insert(filtered, e)
        end
    end

    for i=#filtered+1,#cardPool do
        if cardPool[i] then cardPool[i].frame:Hide() end
    end

    if not emptyFS then
        emptyFS=canvas:CreateFontString(nil,"OVERLAY")
        emptyFS:SetFont(FONT,8,"OUTLINE"); sc(emptyFS,"subtext")
        emptyFS:SetPoint("TOP",canvas,"TOP",0,-30)
    end

    if #filtered==0 then
        local msg = activeTab==2
            and "No enemy deaths recorded.\nEnable Mobs / Elites / Players / Bosses below."
            or  "No deaths recorded."
        emptyFS:SetText(msg); emptyFS:Show()
        canvas:SetHeight(60); scrollFrame:UpdateScrollChildRect()
        return
    end
    emptyFS:Hide()

    local cursor = CARD_GAP
    for i,entry in ipairs(filtered) do
        local c=getCard(i)
        cursor = cursor + renderCard(c,entry,cursor) + CARD_GAP
    end
    canvas:SetHeight(math.max(cursor, scrollFrame:GetHeight()))
    scrollFrame:UpdateScrollChildRect()
    scrollFrame:SetVerticalScroll(0)
end

-- Refresh time-ago labels every 60s, re-render on window resize, scan boss frames
local ticker=CreateFrame("Frame"); local elapsed=0; local bossElapsed=0
local lastWidth = 0
ticker:SetScript("OnUpdate",function(self,dt)
    elapsed=elapsed+dt
    if elapsed>=1 then elapsed=0; if win:IsShown() then win.Render() end end

    -- Re-render if window width changed (user is resizing)
    local w = win:GetWidth()
    if w ~= lastWidth then
        lastWidth = w
        if win:IsShown() then win.Render() end
    end

    bossElapsed=bossElapsed+dt
    if bossElapsed>=0.1 then
        bossElapsed=0
        if UnitAffectingCombat("player") then
            for i=1,4 do
                local uid="boss"..i
                local g=UnitGUID(uid)
                local n=UnitName(uid)
                if g and n and not knownBosses[g] then
                    knownBosses[g]=n
                end
            end
        end
    end
end)

setActiveTab(1)
win:Hide()

------------------------------------------------------------------------
-- Group refresh
------------------------------------------------------------------------
local function refreshGroup()
    memberGuids={}
    memberGuids[UnitGUID("player")]=UnitName("player")
    local prefix,count
    if GetNumRaidMembers()>0 then prefix,count="raid",GetNumRaidMembers()
    else prefix,count="party",GetNumPartyMembers() end
    for i=1,count do
        local g,n=UnitGUID(prefix..i),UnitName(prefix..i)
        if g and n then memberGuids[g]=n end
    end
end

------------------------------------------------------------------------
-- Classify an enemy unit
------------------------------------------------------------------------
local enemyClass = {}   -- guid -> raw type, populated at first damage hit

local function getRawType(flags, dstGUID)
    if bit.band(flags, F_HOSTILE) == 0 then return nil end

    local isPlayer = bit.band(flags, F_PLAYER) ~= 0
    local isNPC    = bit.band(flags, F_NPC)    ~= 0

    if isPlayer then return "player" end

    if isNPC then
        if knownBosses[dstGUID] then return "boss" end

        for _, uid in ipairs({"boss1","boss2","boss3","boss4"}) do
            if UnitGUID(uid) == dstGUID then
                return "boss"
            end
        end

        local cl = nil
        for _, uid in ipairs({"target","focus","mouseover",
                               "party1target","party2target",
                               "party3target","party4target"}) do
            if UnitGUID(uid) == dstGUID then
                cl = UnitClassification(uid)
                break
            end
        end

        if cl == "worldboss" or cl == "rareelite" then
            return "boss"
        end
        if cl == "elite" then
            return "elite"
        end
        return "mob"
    end

    return nil
end

local function isTracked(rawType)
    if rawType == "boss"   then return settings.trackBosses  end
    if rawType == "elite"  then return settings.trackElites  end
    if rawType == "player" then return settings.trackPlayers end
    if rawType == "mob"    then return settings.trackMobs    end
    return false
end

------------------------------------------------------------------------
-- Combat log
------------------------------------------------------------------------
local DMG_EVENTS={
    SWING_DAMAGE=true, SPELL_DAMAGE=true,
    SPELL_PERIODIC_DAMAGE=true, RANGE_DAMAGE=true, ENVIRONMENTAL_DAMAGE=true,
}

local cFrame=CreateFrame("Frame")
cFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
cFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
cFrame:RegisterEvent("ADDON_LOADED")
cFrame:SetScript("OnEvent",function(self,event,...)
    if event=="ADDON_LOADED" then
        local addonName = select(1,...)
        if addonName == "DeathTracker" then
            if DeathTrackerDB then
                if DeathTrackerDB.knownBosses then knownBosses = DeathTrackerDB.knownBosses end
                if DeathTrackerDB.settings then
                    for k,v in pairs(DeathTrackerDB.settings) do settings[k]=v end
                end
                refreshCheckboxes()
            end
        end
        return
    end

    if event=="PLAYER_ENTERING_WORLD" then
        if DeathTrackerDB then
            if DeathTrackerDB.knownBosses then knownBosses = DeathTrackerDB.knownBosses end
            if DeathTrackerDB.settings then
                for k,v in pairs(DeathTrackerDB.settings) do settings[k]=v end
            end
            refreshCheckboxes()
        end
        refreshGroup()
        return
    end

    local _,subevent,srcGUID,srcName,_,dstGUID,dstName,dstFlags = select(1,...)

    -- Scan boss frames on every event so we never miss a one-shot boss
    for i=1,4 do
        local uid="boss"..i
        local g=UnitGUID(uid)
        local n=UnitName(uid)
        if g and n then knownBosses[g]=n end
    end

    -- Damage tracking
    if DMG_EVENTS[subevent] then
        local isMember  = memberGuids[dstGUID]
        local rawType   = not isMember and getRawType(dstFlags or 0, dstGUID)

        if isMember or rawType then
            local amount, spell
            if subevent=="SWING_DAMAGE" then
                amount=select(9,...)
            elseif subevent=="ENVIRONMENTAL_DAMAGE" then
                spell=select(9,...); amount=select(10,...); srcName="Environment"
            else
                spell=select(10,...); amount=select(12,...)
            end
            if amount and amount>0 then
                logDmg(dstGUID, amount, srcName or "Unknown", spell)
                if rawType then
                    enemyGuids[dstGUID] = dstName
                    enemyFlags[dstGUID] = dstFlags
                    if not enemyFirstHit[dstGUID] then
                        enemyFirstHit[dstGUID] = GetTime()
                    end
                    local prev = enemyClass[dstGUID]
                    if not prev or (rawType == "boss" and prev ~= "boss") then
                        enemyClass[dstGUID] = rawType
                    end
                end
            end
        end
    end

    -- Death
    if subevent=="UNIT_DIED" then
        local mName=memberGuids[dstGUID]
        if mName then
            pushDeath(mName, dstGUID, false, nil)
            win.Render()
            if not win:IsShown() then win:Show() end
            return
        end
        local eName=enemyGuids[dstGUID]
        if eName then
            local rawType = enemyClass[dstGUID]
            if not rawType then
                rawType = getRawType(enemyFlags[dstGUID] or 0, dstGUID)
            end
            if rawType == "elite" then
                local firstHit = enemyFirstHit[dstGUID]
                local elapsed = firstHit and (GetTime() - firstHit) or -1
                if firstHit and elapsed >= CFG.eliteBossThreshold then
                    rawType = "boss"
                    knownBosses[dstGUID] = eName
                end
            end
            if rawType and isTracked(rawType) then
                pushDeath(eName, dstGUID, true, rawType)
                win.Render()
                if not win:IsShown() then win:Show() end
            end
            enemyGuids[dstGUID]    = nil
            enemyFlags[dstGUID]    = nil
            enemyClass[dstGUID]    = nil
            enemyFirstHit[dstGUID] = nil
        end
    end
end)

local gFrame=CreateFrame("Frame")
gFrame:RegisterEvent("PARTY_MEMBERS_CHANGED")
gFrame:RegisterEvent("RAID_ROSTER_UPDATE")
gFrame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
gFrame:SetScript("OnEvent",function(self, event)
    if event=="INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        for i=1,4 do
            local uid="boss"..i
            local g=UnitGUID(uid)
            local n=UnitName(uid)
            if g and n then
                knownBosses[g]=n
            end
        end
    else
        refreshGroup()
    end
end)

local saveFrame=CreateFrame("Frame")
saveFrame:RegisterEvent("PLAYER_LOGOUT")
saveFrame:SetScript("OnEvent",function()
    DeathTrackerDB = DeathTrackerDB or {}
    DeathTrackerDB.knownBosses = knownBosses
    DeathTrackerDB.settings    = settings
end)

------------------------------------------------------------------------
-- Slash command
------------------------------------------------------------------------
SLASH_DEATHTRACKER1="/dt"
SlashCmdList["DEATHTRACKER"]=function(msg)
    if msg=="clear" then
        deathLog={}; win.Render()

    elseif msg=="boss" then
        for i=1,4 do
            local uid="boss"..i
            local g=UnitGUID(uid)
            local n=UnitName(uid)
            local cl=g and UnitClassification(uid) or "n/a"
            print(string.format("[DT] %s: guid=%s name=%s cl=%s", uid, tostring(g), tostring(n), cl))
        end

    elseif msg=="target" then
        local g=UnitGUID("target")
        local n=UnitName("target")
        local cl=g and UnitClassification("target") or "n/a"
        print(string.format("[DT] target: guid=%s name=%s cl=%s", tostring(g), tostring(n), cl))

    elseif msg=="cache" then
        local count=0
        for guid,raw in pairs(enemyClass) do
            local name=enemyGuids[guid] or "?"
            print(string.format("[DT] cache: %s (%s) = %s", name, guid, raw))
            count=count+1
        end
        if count==0 then print("[DT] cache: empty") end

    elseif msg:match("^fake") then
        local t=msg:match("^fake%s+(%S+)") or "ally"
        local isEnemy = (t~="ally")
        table.insert(deathLog,1,{
            name="Test_"..t, isEnemy=isEnemy, enemyType=isEnemy and t or nil,
            time=GetTime(),
            hits={{rank=1,spell='"Fireball" from Mage',dmg=12345,time=2,isKB=true,col="r1"}},
        })
        win.Render(); if not win:IsShown() then win:Show() end

    elseif win:IsShown() then win:Hide()
    else win:Show() end
end