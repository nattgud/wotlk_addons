-- GS_Estimator: Estimates GearScore + role for enemy faction players

local GSEST_PLAYER_FACTION = UnitFactionGroup("player")

local GSEST_CLASS_BASE_HP = {
    WARRIOR     = 9316,
    PALADIN     = 8908,
    HUNTER      = 7804,
    ROGUE       = 7396,
    PRIEST      = 6924,
    DEATHKNIGHT = 9540,
    SHAMAN      = 7748,
    MAGE        = 6740,
    WARLOCK     = 7300,
    DRUID       = 7918,
}

local GSEST_CLASS_BASE_MANA = {
    PALADIN  = 4592,
    PRIEST   = 5016,
    SHAMAN   = 5338,
    MAGE     = 5456,
    WARLOCK  = 5644,
    DRUID    = 5338,
    HUNTER   = 4396,
}

local GSEST_DEFAULT_BASE_HP   = 7800
local GSEST_DEFAULT_BASE_MANA = 5000
local GSEST_ROLE_COLOR        = { Tank="|cff4fc3f7", Healer="|cff81c784", DPS="|cfff48fb1" }

-- GS per extra stamina point at level 80, calibrated against real data.
-- Warrior 31k HP -> GS 6300: extra stam ~2168, GS gain ~5300 -> 2.45 GS/stam
-- Healers/DPS stack less stam per ilvl so their ratio is higher (more GS per stam point).
local GSEST_GS_PER_STAM = { Tank=2.45, Healer=3.8, DPS=4.2 }

-- HP multiplier for forms/stances that inflate displayed HP
local GSEST_ROLE_HP_BOOST = { Tank=1.0, Healer=1.0, DPS=1.0 }

-- Auras that conclusively identify a spec.
local GSEST_SPEC_AURAS = {
    -- Priest
    { id=15473,  class="PRIEST",      role="DPS",    spec="Shadow",      hpBoost=1.0  },
    -- Druid forms
    { id=5487,   class="DRUID",       role="Tank",   spec="Bear",        hpBoost=1.25 },
    { id=9634,   class="DRUID",       role="Tank",   spec="Bear",        hpBoost=1.25 },
    { id=768,    class="DRUID",       role="DPS",    spec="Cat",         hpBoost=1.0  },
    { id=24858,  class="DRUID",       role="DPS",    spec="Moonkin",     hpBoost=1.0  },
    { id=33891,  class="DRUID",       role="Healer", spec="Tree",        hpBoost=1.0  },
    -- Paladin
    { id=25780,  class="PALADIN",     role="Tank",   spec="Prot",        hpBoost=1.0  },
    -- Warrior stances
    { id=2457,   class="WARRIOR",     role="DPS",    spec="Arms/Fury",   hpBoost=1.0  },
    { id=2458,   class="WARRIOR",     role="DPS",    spec="Fury",        hpBoost=1.0  },
    { id=71,     class="WARRIOR",     role="Tank",   spec="Prot",        hpBoost=1.0  },
    -- Shaman
    { id=53817,  class="SHAMAN",      role="DPS",    spec="Enhancement", hpBoost=1.0  },
    -- Death Knight presences
    { id=48263,  class="DEATHKNIGHT", role="Tank",   spec="Frost",       hpBoost=1.0  },
    { id=48266,  class="DEATHKNIGHT", role="Tank",   spec="Blood",       hpBoost=1.0  },
    { id=48265,  class="DEATHKNIGHT", role="DPS",    spec="Unholy",      hpBoost=1.0  },
}

local function GSEST_UnitHasAura(unit, spellId)
    local i = 1
    while true do
        local _, _, _, _, _, _, _, _, _, _, id = UnitAura(unit, i, "HELPFUL")
        if not id then break end
        if id == spellId then return true end
        i = i + 1
    end
    i = 1
    while true do
        local _, _, _, _, _, _, _, _, _, _, id = UnitAura(unit, i, "HARMFUL")
        if not id then break end
        if id == spellId then return true end
        i = i + 1
    end
    return false
end

local function GSEST_DetectSpecFromAuras(unit, class)
    for _, a in ipairs(GSEST_SPEC_AURAS) do
        if a.class == class and GSEST_UnitHasAura(unit, a.id) then
            return { role=a.role, spec=a.spec, conf=1.0, hpBoost=a.hpBoost }
        end
    end
    return nil
end

local function GSEST_LevelFactor(level)
    if level >= 80 then return 1.0 end
    if level <= 1  then return 0.01 end
    if level <= 60 then return 0.01 + (level - 1) / 59 * 0.25
    else                return 0.26 + (level - 60) / 20 * 0.74
    end
end

local function GSEST_GSColor(gs)
    if gs >= 5500 then return "|cffff8000"
    elseif gs >= 4500 then return "|cffa335ee"
    elseif gs >= 3000 then return "|cff0070dd"
    elseif gs >= 1500 then return "|cff1eff00"
    else return "|cff9d9d9d"
    end
end

-- role is used to pick the correct stam->GS conversion rate
local function GSEST_EstimateGS(level, maxHP, class, hpBoost, role)
    if not level or level < 1 then return nil end
    level   = math.min(level, 80)
    hpBoost = hpBoost or 1.0
    role    = role or "DPS"

    local baseHP     = (GSEST_CLASS_BASE_HP[class] or GSEST_DEFAULT_BASE_HP) * GSEST_LevelFactor(level)
    local gsPerStam  = GSEST_GS_PER_STAM[role] or 2.6

    if level < 80 then
        local hpRatio = maxHP and (maxHP / math.max(1, baseHP * hpBoost)) or 1
        hpRatio = math.max(0.5, math.min(2.0, hpRatio))
        local center = math.floor((level / 80) * 2000 * hpRatio)
        local spread = math.floor(center * 0.4)
        return math.max(0, center - spread), center + spread, center
    end

    local adjustedHP = (maxHP or baseHP) / hpBoost
    local extraStam  = math.max(0, adjustedHP - baseHP) / 10
    local center     = math.min(6000, 1000 + math.floor(extraStam * gsPerStam))

    -- Spread is tighter when we know the role (aura hit), wider when guessing
    local spread = (role ~= "DPS" and hpBoost == 1.0) and 250 or 350
    return math.max(0, center - spread), math.min(6000, center + spread), center
end

local function GSEST_GetMyGS()
    if GearScore_GetScore then
        local gs = GearScore_GetScore(UnitName("player"), "player")
        if gs and gs > 0 then return gs end
    end
    local _, _, center = GSEST_EstimateGS(
        UnitLevel("player"), UnitHealthMax("player"),
        select(2, UnitClass("player")), 1.0, "DPS")
    return center
end

local function GSEST_DetectRolesFromStats(class, level, maxHP, maxMana, powerType)
    level = math.min(level or 1, 80)
    local baseHP   = (GSEST_CLASS_BASE_HP[class]   or GSEST_DEFAULT_BASE_HP)   * GSEST_LevelFactor(level)
    local baseMana = (GSEST_CLASS_BASE_MANA[class] or GSEST_DEFAULT_BASE_MANA) * GSEST_LevelFactor(level)
    local hpRatio   = maxHP   and maxHP   / math.max(1, baseHP)  or 1.0
    local manaRatio = maxMana and maxMana / math.max(1, baseMana) or 1.0
    local hasMana   = (powerType == 0)
    local hasRage   = (powerType == 1)
    local hasEnergy = (powerType == 3)
    local roles = {}

    if class == "WARRIOR" then
        if     hpRatio >= 1.5 then roles = { {role="Tank",conf=0.80}, {role="DPS",conf=0.35} }
        elseif hpRatio >= 1.2 then roles = { {role="Tank",conf=0.55}, {role="DPS",conf=0.55} }
        else                       roles = { {role="DPS",conf=0.80},  {role="Tank",conf=0.25} }
        end
    elseif class == "DEATHKNIGHT" then
        if     hpRatio >= 1.5 then roles = { {role="Tank",conf=0.80}, {role="DPS",conf=0.30} }
        elseif hpRatio >= 1.2 then roles = { {role="Tank",conf=0.60}, {role="DPS",conf=0.55} }
        else                       roles = { {role="DPS",conf=0.80},  {role="Tank",conf=0.25} }
        end
    elseif class == "ROGUE"   then roles = { {role="DPS",conf=0.98} }
    elseif class == "HUNTER"  then roles = { {role="DPS",conf=0.97} }
    elseif class == "MAGE" or class == "WARLOCK" then roles = { {role="DPS",conf=0.98} }
    elseif class == "PRIEST" then
        if     manaRatio <= 0.85 then roles = { {role="DPS",conf=0.75},    {role="Healer",conf=0.35} }
        elseif manaRatio >= 1.15 then roles = { {role="Healer",conf=0.80}, {role="DPS",conf=0.25} }
        else                          roles = { {role="Healer",conf=0.60}, {role="DPS",conf=0.55} }
        end
    elseif class == "PALADIN" then
        if     hpRatio >= 1.5   then roles = { {role="Tank",conf=0.80},   {role="DPS",conf=0.25} }
        elseif manaRatio >= 1.3 then roles = { {role="Healer",conf=0.75}, {role="DPS",conf=0.30} }
        elseif hpRatio >= 1.2   then roles = { {role="Tank",conf=0.55},   {role="DPS",conf=0.50} }
        else                         roles = { {role="DPS",conf=0.65}, {role="Healer",conf=0.40}, {role="Tank",conf=0.30} }
        end
    elseif class == "SHAMAN" then
        if     manaRatio <= 0.75 then roles = { {role="DPS",conf=0.80},    {role="Healer",conf=0.25} }
        elseif manaRatio >= 1.2  then roles = { {role="Healer",conf=0.75}, {role="DPS",conf=0.30} }
        else                          roles = { {role="DPS",conf=0.60},    {role="Healer",conf=0.50} }
        end
    elseif class == "DRUID" then
        if     hasRage and hpRatio >= 1.3   then roles = { {role="Tank",conf=0.90},   {role="DPS",conf=0.15} }
        elseif hasEnergy                    then roles = { {role="DPS",conf=0.90},    {role="Tank",conf=0.15} }
        elseif hasMana and manaRatio >= 1.2 then roles = { {role="Healer",conf=0.75}, {role="DPS",conf=0.35} }
        elseif hasMana                      then roles = { {role="DPS",conf=0.55},    {role="Healer",conf=0.55} }
        else                                     roles = { {role="DPS",conf=0.60}, {role="Tank",conf=0.50}, {role="Healer",conf=0.40} }
        end
    else
        roles = { {role="DPS",conf=0.50}, {role="Healer",conf=0.40}, {role="Tank",conf=0.30} }
    end

    local out = {}
    for _, r in ipairs(roles) do
        if r.conf >= 0.30 then table.insert(out, r) end
    end
    table.sort(out, function(a,b) return a.conf > b.conf end)
    return out
end

local function GSEST_IsEnemyPlayer(unit)
    if not UnitExists(unit)   then return false end
    if not UnitIsPlayer(unit) then return false end
    local faction = UnitFactionGroup(unit)
    return faction and faction ~= GSEST_PLAYER_FACTION
end

GameTooltip:HookScript("OnTooltipSetUnit", function(self)
    local _, unit = self:GetUnit()
    if not unit or not GSEST_IsEnemyPlayer(unit) then return end

    local level     = UnitLevel(unit)
    local maxHP     = UnitHealthMax(unit)
    local maxMana   = UnitManaMax(unit)
    local powerType = UnitPowerType(unit)
    local _, class  = UnitClass(unit)

    if level == -1 then level = 80 end

    local auraMatch = GSEST_DetectSpecFromAuras(unit, class)
    local hpBoost   = auraMatch and auraMatch.hpBoost or 1.0
    local role      = auraMatch and auraMatch.role or "DPS"

    local gsMin, gsMax, gsCenter = GSEST_EstimateGS(level, maxHP, class, hpBoost, role)
    if not gsCenter then return end

    -- Line 1: GS range + role
    if auraMatch then
        local col = GSEST_ROLE_COLOR[auraMatch.role] or "|cffffffff"
        self:AddLine(GSEST_GSColor(gsCenter) .. "GS " .. gsMin .. "-" .. gsMax .. "|r"
            .. "  " .. col .. auraMatch.spec .. " 100%|r")
    else
        local roles = GSEST_DetectRolesFromStats(class, level, maxHP, maxMana, powerType)
        local bestRole = (#roles > 0) and roles[1].role or "DPS"
        gsMin, gsMax, gsCenter = GSEST_EstimateGS(level, maxHP, class, 1.0, bestRole)

        if #roles <= 1 then
            local roleStr = ""
            if #roles == 1 then
                local r = roles[1]
                roleStr = "  " .. (GSEST_ROLE_COLOR[r.role] or "|cffffffff")
                       .. r.role .. " " .. math.floor(r.conf * 100) .. "%|r"
            end
            self:AddLine(GSEST_GSColor(gsCenter) .. "GS " .. gsMin .. "-" .. gsMax .. "|r" .. roleStr)
        else
            for _, r in ipairs(roles) do
                local col = GSEST_ROLE_COLOR[r.role] or "|cffffffff"
                local rMin, rMax, rCenter = GSEST_EstimateGS(level, maxHP, class, 1.0, r.role)
                self:AddLine(col .. r.role .. " " .. math.floor(r.conf * 100) .. "%  "
                    .. GSEST_GSColor(rCenter) .. "GS " .. rMin .. "-" .. rMax .. "|r")
            end
        end
    end

    -- Line 2: diff vs. self
    local myGS = GSEST_GetMyGS()
    if myGS then
        local diff = gsCenter - myGS
        local sign = diff >= 0 and "+" or ""
        local col
        if     diff >  2000 then col = "|cffff4444"
        elseif diff >  1000 then col = "|cffffaa00"
        elseif diff >   500 then col = "|cffffff00"
        elseif diff >  -500 then col = "|cff6699ff"
        elseif diff > -1000 then col = "|cff66ff66"
        else                     col = "|cff44ff44"
        end
        self:AddLine(col .. sign .. diff .. "|r")
    end

    self:Show()
end)