local gearclass_classColors = {
    WARRIOR     = "|cFFC69B6D",
    PALADIN     = "|cFFF48CBA",
    HUNTER      = "|cFFAAD372",
    ROGUE       = "|cFFFFF468",
    PRIEST      = "|cFFFFFFFF",
    DEATHKNIGHT = "|cFFC41E3A",
    SHAMAN      = "|cFF0070DD",
    MAGE        = "|cFF3FC7EB",
    WARLOCK     = "|cFF8788EE",
    DRUID       = "|cFFFF7C0A",
}

local gearclass_roleLabels = {
    dps   = " (DPS)",
    tank  = " (Tank)",
    heal  = " (Healer)",
}

local gearclass_profiles = {

-- WARRIOR DPS (Arms/Fury): Hit > Expertise > ArP/Str > Crit > Haste > Agility > AP
{ class = "WARRIOR", role = "dps", weights = {
    ITEM_MOD_HIT_RATING_SHORT=10,
    ITEM_MOD_EXPERTISE_RATING_SHORT=9,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=8,
    ITEM_MOD_STRENGTH_SHORT=8,
    ITEM_MOD_CRIT_RATING_SHORT=6,
    ITEM_MOD_HASTE_RATING_SHORT=4,
    ITEM_MOD_AGILITY_SHORT=4,
    ITEM_MOD_ATTACK_POWER_SHORT=3,
    ITEM_MOD_INTELLECT_SHORT=-10, ITEM_MOD_SPELL_POWER_SHORT=-10,
    ITEM_MOD_SPIRIT_SHORT=-9, ITEM_MOD_MANA_REGENERATION_SHORT=-9,
}},

-- WARRIOR TANK: Stamina > Dodge > Defense > Block Value > Agility > Parry > Block Rating > Str
{ class = "WARRIOR", role = "tank", weights = {
    ITEM_MOD_STAMINA_SHORT=10,
    ITEM_MOD_DODGE_RATING_SHORT=9,
    ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=8,
    ITEM_MOD_BLOCK_VALUE_SHORT=7,
    ITEM_MOD_AGILITY_SHORT=6,
    ITEM_MOD_PARRY_RATING_SHORT=6,
    ITEM_MOD_BLOCK_RATING_SHORT=4,
    ITEM_MOD_STRENGTH_SHORT=3,
    ITEM_MOD_EXPERTISE_RATING_SHORT=2,
    ITEM_MOD_HIT_RATING_SHORT=1,
    ITEM_MOD_INTELLECT_SHORT=-10, ITEM_MOD_SPELL_POWER_SHORT=-10,
    ITEM_MOD_SPIRIT_SHORT=-9, ITEM_MOD_MANA_REGENERATION_SHORT=-9,
}},

-- PALADIN HOLY: Intellect > Haste > Mp5 > SpellPower > Crit > Spirit
{ class = "PALADIN", role = "heal", weights = {
    ITEM_MOD_INTELLECT_SHORT=10,
    ITEM_MOD_HASTE_RATING_SHORT=8,
    ITEM_MOD_MANA_REGENERATION_SHORT=7,
    ITEM_MOD_SPELL_POWER_SHORT=6,
    ITEM_MOD_CRIT_RATING_SHORT=5,
    ITEM_MOD_SPIRIT_SHORT=2,
    ITEM_MOD_STRENGTH_SHORT=-10, ITEM_MOD_AGILITY_SHORT=-10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=-10, ITEM_MOD_ATTACK_POWER_SHORT=-9,
    ITEM_MOD_EXPERTISE_RATING_SHORT=-8,
}},

-- PALADIN PROT: Stamina > Agility > Expertise > Dodge > Defense > Parry > Str > Block
{ class = "PALADIN", role = "tank", weights = {
    ITEM_MOD_STAMINA_SHORT=10,
    ITEM_MOD_AGILITY_SHORT=7,
    ITEM_MOD_EXPERTISE_RATING_SHORT=6,
    ITEM_MOD_DODGE_RATING_SHORT=6,
    ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=5,
    ITEM_MOD_PARRY_RATING_SHORT=4,
    ITEM_MOD_STRENGTH_SHORT=3,
    ITEM_MOD_BLOCK_RATING_SHORT=2,
    ITEM_MOD_BLOCK_VALUE_SHORT=2,
    ITEM_MOD_INTELLECT_SHORT=-6, ITEM_MOD_SPELL_POWER_SHORT=-9,
    ITEM_MOD_SPIRIT_SHORT=-8, ITEM_MOD_MANA_REGENERATION_SHORT=-7,
}},

-- PALADIN RET: Hit > Strength > Expertise > Crit > Haste > Agility > ArP > AP
{ class = "PALADIN", role = "dps", weights = {
    ITEM_MOD_HIT_RATING_SHORT=10,
    ITEM_MOD_STRENGTH_SHORT=9,
    ITEM_MOD_EXPERTISE_RATING_SHORT=7,
    ITEM_MOD_CRIT_RATING_SHORT=5,
    ITEM_MOD_HASTE_RATING_SHORT=4,
    ITEM_MOD_AGILITY_SHORT=3,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=2,
    ITEM_MOD_ATTACK_POWER_SHORT=2,
    ITEM_MOD_INTELLECT_SHORT=-7, ITEM_MOD_SPELL_POWER_SHORT=-9,
    ITEM_MOD_SPIRIT_SHORT=-8, ITEM_MOD_MANA_REGENERATION_SHORT=-8,
}},

-- HUNTER: Hit > Agility > Crit > ArP > Intellect > AP > Haste
{ class = "HUNTER", role = "dps", weights = {
    ITEM_MOD_HIT_RATING_SHORT=10,
    ITEM_MOD_AGILITY_SHORT=8,
    ITEM_MOD_CRIT_RATING_SHORT=6,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=5,
    ITEM_MOD_INTELLECT_SHORT=4,
    ITEM_MOD_ATTACK_POWER_SHORT=4,
    ITEM_MOD_HASTE_RATING_SHORT=3,
    ITEM_MOD_STRENGTH_SHORT=-8, ITEM_MOD_SPELL_POWER_SHORT=-10,
    ITEM_MOD_SPIRIT_SHORT=-8, ITEM_MOD_MANA_REGENERATION_SHORT=-8,
}},

-- ROGUE: Agility > Expertise > Hit > Crit > ArP > Haste > AP > Str
{ class = "ROGUE", role = "dps", weights = {
    ITEM_MOD_AGILITY_SHORT=10,
    ITEM_MOD_EXPERTISE_RATING_SHORT=9,
    ITEM_MOD_HIT_RATING_SHORT=8,
    ITEM_MOD_CRIT_RATING_SHORT=7,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=6,
    ITEM_MOD_HASTE_RATING_SHORT=5,
    ITEM_MOD_ATTACK_POWER_SHORT=4,
    ITEM_MOD_STRENGTH_SHORT=3,
    ITEM_MOD_INTELLECT_SHORT=-10, ITEM_MOD_SPELL_POWER_SHORT=-10,
    ITEM_MOD_SPIRIT_SHORT=-9, ITEM_MOD_MANA_REGENERATION_SHORT=-9,
}},

-- PRIEST DISCIPLINE/HOLY: Mp5 > Intellect > SpellPower > Haste > Crit > Spirit
{ class = "PRIEST", role = "heal", weights = {
    ITEM_MOD_MANA_REGENERATION_SHORT=10,
    ITEM_MOD_INTELLECT_SHORT=8,
    ITEM_MOD_SPELL_POWER_SHORT=7,
    ITEM_MOD_HASTE_RATING_SHORT=5,
    ITEM_MOD_CRIT_RATING_SHORT=4,
    ITEM_MOD_SPIRIT_SHORT=4,
    ITEM_MOD_STRENGTH_SHORT=-10, ITEM_MOD_AGILITY_SHORT=-10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=-10, ITEM_MOD_ATTACK_POWER_SHORT=-9,
    ITEM_MOD_EXPERTISE_RATING_SHORT=-9,
}},

-- PRIEST SHADOW: Hit > SpellPower > Crit > Haste > Spirit > Intellect
{ class = "PRIEST", role = "dps", weights = {
    ITEM_MOD_HIT_RATING_SHORT=10,
    ITEM_MOD_SPELL_POWER_SHORT=9,
    ITEM_MOD_CRIT_RATING_SHORT=6,
    ITEM_MOD_HASTE_RATING_SHORT=5,
    ITEM_MOD_SPIRIT_SHORT=4,
    ITEM_MOD_INTELLECT_SHORT=3,
    ITEM_MOD_STRENGTH_SHORT=-10, ITEM_MOD_AGILITY_SHORT=-10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=-10, ITEM_MOD_ATTACK_POWER_SHORT=-9,
    ITEM_MOD_EXPERTISE_RATING_SHORT=-9,
}},

-- DK DPS (Blood/Frost/Unholy): Str > ArP > Hit > Expertise > Crit > Haste > AP
{ class = "DEATHKNIGHT", role = "dps", weights = {
    ITEM_MOD_STRENGTH_SHORT=10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=9,
    ITEM_MOD_HIT_RATING_SHORT=8,
    ITEM_MOD_EXPERTISE_RATING_SHORT=7,
    ITEM_MOD_CRIT_RATING_SHORT=5,
    ITEM_MOD_HASTE_RATING_SHORT=4,
    ITEM_MOD_ATTACK_POWER_SHORT=3,
    ITEM_MOD_INTELLECT_SHORT=-10, ITEM_MOD_SPELL_POWER_SHORT=-10,
    ITEM_MOD_SPIRIT_SHORT=-9, ITEM_MOD_MANA_REGENERATION_SHORT=-9,
}},

-- DK TANK: Stamina > Defense > Agility > Dodge > Parry > Expertise > Str > ArP
{ class = "DEATHKNIGHT", role = "tank", weights = {
    ITEM_MOD_STAMINA_SHORT=10,
    ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=9,
    ITEM_MOD_AGILITY_SHORT=7,
    ITEM_MOD_DODGE_RATING_SHORT=6,
    ITEM_MOD_PARRY_RATING_SHORT=5,
    ITEM_MOD_EXPERTISE_RATING_SHORT=4,
    ITEM_MOD_STRENGTH_SHORT=3,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=2,
    ITEM_MOD_INTELLECT_SHORT=-10, ITEM_MOD_SPELL_POWER_SHORT=-10,
    ITEM_MOD_SPIRIT_SHORT=-9, ITEM_MOD_MANA_REGENERATION_SHORT=-9,
}},

-- SHAMAN ENHANCEMENT: Hit > Expertise > Agility > Intellect > Crit > Haste > Str > SP > AP > ArP
{ class = "SHAMAN", role = "dps", weights = {
    ITEM_MOD_HIT_RATING_SHORT=10,
    ITEM_MOD_EXPERTISE_RATING_SHORT=9,
    ITEM_MOD_AGILITY_SHORT=7,
    ITEM_MOD_INTELLECT_SHORT=6,
    ITEM_MOD_CRIT_RATING_SHORT=5,
    ITEM_MOD_HASTE_RATING_SHORT=4,
    ITEM_MOD_STRENGTH_SHORT=4,
    ITEM_MOD_SPELL_POWER_SHORT=3,
    ITEM_MOD_ATTACK_POWER_SHORT=3,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=2,
    ITEM_MOD_SPIRIT_SHORT=-8, ITEM_MOD_MANA_REGENERATION_SHORT=-7,
}},

-- SHAMAN RESTORATION: Intellect > SpellPower > Haste > Mp5 > Crit (no Spirit!)
{ class = "SHAMAN", role = "heal", weights = {
    ITEM_MOD_INTELLECT_SHORT=10,
    ITEM_MOD_SPELL_POWER_SHORT=9,
    ITEM_MOD_HASTE_RATING_SHORT=7,
    ITEM_MOD_MANA_REGENERATION_SHORT=5,
    ITEM_MOD_CRIT_RATING_SHORT=4,
    ITEM_MOD_SPIRIT_SHORT=-3,  -- Spirit är aktivt värdelöst för shaman
    ITEM_MOD_STRENGTH_SHORT=-10, ITEM_MOD_AGILITY_SHORT=-10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=-10, ITEM_MOD_ATTACK_POWER_SHORT=-9,
    ITEM_MOD_EXPERTISE_RATING_SHORT=-9,
}},

-- MAGE: Hit > Haste > SpellPower > Crit > Intellect > Spirit
{ class = "MAGE", role = "dps", weights = {
    ITEM_MOD_HIT_RATING_SHORT=10,
    ITEM_MOD_HASTE_RATING_SHORT=8,
    ITEM_MOD_SPELL_POWER_SHORT=7,
    ITEM_MOD_CRIT_RATING_SHORT=5,
    ITEM_MOD_INTELLECT_SHORT=4,
    ITEM_MOD_SPIRIT_SHORT=2,
    ITEM_MOD_STRENGTH_SHORT=-10, ITEM_MOD_AGILITY_SHORT=-10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=-10, ITEM_MOD_ATTACK_POWER_SHORT=-10,
    ITEM_MOD_EXPERTISE_RATING_SHORT=-9,
}},

-- WARLOCK: Hit > Haste > SpellPower > Crit > Spirit > Intellect
{ class = "WARLOCK", role = "dps", weights = {
    ITEM_MOD_HIT_RATING_SHORT=10,
    ITEM_MOD_HASTE_RATING_SHORT=8,
    ITEM_MOD_SPELL_POWER_SHORT=7,
    ITEM_MOD_CRIT_RATING_SHORT=5,
    ITEM_MOD_SPIRIT_SHORT=4,
    ITEM_MOD_INTELLECT_SHORT=3,
    ITEM_MOD_STRENGTH_SHORT=-10, ITEM_MOD_AGILITY_SHORT=-10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=-10, ITEM_MOD_ATTACK_POWER_SHORT=-10,
    ITEM_MOD_EXPERTISE_RATING_SHORT=-9,
}},

-- DRUID FERAL CAT: Agility > ArP > Strength > Crit > Expertise > Hit > Haste > AP
{ class = "DRUID", role = "dps", weights = {
    ITEM_MOD_AGILITY_SHORT=10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=9,
    ITEM_MOD_STRENGTH_SHORT=7,
    ITEM_MOD_CRIT_RATING_SHORT=6,
    ITEM_MOD_EXPERTISE_RATING_SHORT=5,
    ITEM_MOD_HIT_RATING_SHORT=5,
    ITEM_MOD_HASTE_RATING_SHORT=3,
    ITEM_MOD_ATTACK_POWER_SHORT=3,
    ITEM_MOD_INTELLECT_SHORT=-9, ITEM_MOD_SPELL_POWER_SHORT=-10,
    ITEM_MOD_SPIRIT_SHORT=-7, ITEM_MOD_MANA_REGENERATION_SHORT=-7,
}},

-- DRUID FERAL TANK: Stamina > Agility > Dodge > Defense > Expertise > Hit > Str
{ class = "DRUID", role = "tank", weights = {
    ITEM_MOD_STAMINA_SHORT=10,
    ITEM_MOD_AGILITY_SHORT=9,
    ITEM_MOD_DODGE_RATING_SHORT=6,
    ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=5,
    ITEM_MOD_EXPERTISE_RATING_SHORT=3,
    ITEM_MOD_HIT_RATING_SHORT=2,
    ITEM_MOD_STRENGTH_SHORT=2,
    ITEM_MOD_INTELLECT_SHORT=-9, ITEM_MOD_SPELL_POWER_SHORT=-10,
    ITEM_MOD_SPIRIT_SHORT=-7, ITEM_MOD_MANA_REGENERATION_SHORT=-7,
}},

-- DRUID RESTORATION: Haste > Spirit > SpellPower > Intellect > Mp5 > Crit
{ class = "DRUID", role = "heal", weights = {
    ITEM_MOD_HASTE_RATING_SHORT=10,
    ITEM_MOD_SPIRIT_SHORT=9,
    ITEM_MOD_SPELL_POWER_SHORT=8,
    ITEM_MOD_INTELLECT_SHORT=6,
    ITEM_MOD_MANA_REGENERATION_SHORT=5,
    ITEM_MOD_CRIT_RATING_SHORT=2,
    ITEM_MOD_STRENGTH_SHORT=-10, ITEM_MOD_AGILITY_SHORT=-10,
    ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT=-10, ITEM_MOD_ATTACK_POWER_SHORT=-9,
    ITEM_MOD_EXPERTISE_RATING_SHORT=-9,
}},

}

local gearclass_armorAllowed = {
    WARRIOR     = { Plate=true },
    PALADIN     = { Plate=true },
    DEATHKNIGHT = { Plate=true },
    HUNTER      = { Mail=true },
    SHAMAN      = { Mail=true },
    ROGUE       = { Leather=true },
    DRUID       = { Leather=true },
    MAGE        = { Cloth=true },
    WARLOCK     = { Cloth=true },
    PRIEST      = { Cloth=true },
}

local gearclass_weaponAllowed = {
    WARRIOR     = { ["Two-Handed Swords"]=true, ["Two-Handed Axes"]=true, ["Two-Handed Maces"]=true, ["One-Handed Swords"]=true, ["One-Handed Axes"]=true, ["One-Handed Maces"]=true, ["Daggers"]=true, ["Fist Weapons"]=true, ["Polearms"]=true },
    PALADIN     = { ["Two-Handed Swords"]=true, ["Two-Handed Axes"]=true, ["Two-Handed Maces"]=true, ["One-Handed Swords"]=true, ["One-Handed Axes"]=true, ["One-Handed Maces"]=true, ["Polearms"]=true },
    DEATHKNIGHT = { ["Two-Handed Swords"]=true, ["Two-Handed Axes"]=true, ["Two-Handed Maces"]=true, ["One-Handed Swords"]=true, ["One-Handed Axes"]=true, ["One-Handed Maces"]=true, ["Polearms"]=true },
    HUNTER      = { ["Bows"]=true, ["Crossbows"]=true, ["Guns"]=true, ["Polearms"]=true, ["Two-Handed Axes"]=true, ["Staves"]=true, ["Daggers"]=true, ["One-Handed Axes"]=true, ["Fist Weapons"]=true },
    ROGUE       = { ["One-Handed Swords"]=true, ["One-Handed Axes"]=true, ["One-Handed Maces"]=true, ["Daggers"]=true, ["Fist Weapons"]=true, ["Bows"]=true, ["Crossbows"]=true, ["Guns"]=true },
    DRUID       = { ["Staves"]=true, ["Two-Handed Maces"]=true, ["One-Handed Maces"]=true, ["Daggers"]=true, ["Fist Weapons"]=true, ["Polearms"]=true },
    SHAMAN      = { ["One-Handed Maces"]=true, ["Two-Handed Maces"]=true, ["One-Handed Axes"]=true, ["Two-Handed Axes"]=true, ["Daggers"]=true, ["Fist Weapons"]=true, ["Staves"]=true },
    MAGE        = { ["Staves"]=true, ["Daggers"]=true, ["One-Handed Swords"]=true, ["Wands"]=true },
    WARLOCK     = { ["Staves"]=true, ["Daggers"]=true, ["One-Handed Swords"]=true, ["Wands"]=true },
    PRIEST      = { ["Staves"]=true, ["Daggers"]=true, ["One-Handed Maces"]=true, ["Wands"]=true },
}

local gearclass_shieldClasses = {
    WARRIOR = true,
    PALADIN = true,
    SHAMAN  = true,
}

local function gearclass_ScoreItem(itemStats, weights)
    local score = 0
    local totalWeightAbs = 0

    for stat, weight in pairs(weights) do
        local value = itemStats[stat]
        if value then
            score = score + value * weight
            totalWeightAbs = totalWeightAbs + math.abs(value * weight)
        end
    end

    if totalWeightAbs == 0 then
        return 0
    end

    return score / totalWeightAbs
end

local function gearclass_GetResults(itemLink)
    if not itemLink then return nil end

    local _, _, _, _, _, itemType, itemSubType = GetItemInfo(itemLink)
    if not itemType then return nil end

    local isArmor  = (itemType == "Armor")
    local isWeapon = (itemType == "Weapon")
    if not isArmor and not isWeapon then return nil end

    local itemStats = {}
    GetItemStats(itemLink, itemStats)

    local scores = {}
    for _, profile in ipairs(gearclass_profiles) do
        local allowed = false
        if isArmor then
            if itemSubType == "Shield" then
                allowed = gearclass_shieldClasses[profile.class] == true
            else
                allowed = gearclass_armorAllowed[profile.class] and gearclass_armorAllowed[profile.class][itemSubType] == true
            end
        elseif isWeapon then
            allowed = gearclass_weaponAllowed[profile.class] and gearclass_weaponAllowed[profile.class][itemSubType] == true
        end

        if allowed then
            local score = gearclass_ScoreItem(itemStats, profile.weights)
            if score > 0 then
                table.insert(scores, { class = profile.class, role = profile.role, score = score })
            end
        end
    end

    if #scores == 0 then return nil end

    table.sort(scores, function(a, b) return a.score > b.score end)

    local threshold = 0.35
    local seen = {}
    local results = {}
    for _, entry in ipairs(scores) do
        if entry.score >= threshold then
            local key = entry.class .. entry.role
            if not seen[key] then
                seen[key] = true
                table.insert(results, entry)
            end
        end
    end

    return results
end

local gearclass_classNames = {
    WARRIOR="Warrior", PALADIN="Paladin", HUNTER="Hunter", ROGUE="Rogue",
    PRIEST="Priest", DEATHKNIGHT="Death Knight", SHAMAN="Shaman",
    MAGE="Mage", WARLOCK="Warlock", DRUID="Druid",
}

local function gearclass_BuildLine(results)
    if not results or #results == 0 then return "" end

    local topScore = results[1].score

    local lines = {}
    local current = {}
    for _, entry in ipairs(results) do
        local color    = gearclass_classColors[entry.class] or "|cFFFFFFFF"
        local name     = gearclass_classNames[entry.class] or entry.class
        local rolePart = gearclass_roleLabels[entry.role] or ""

        local ratio = entry.score / topScore
        local prio  = ""
        if ratio < 0.75 then
            prio = "|cFF888888 (2nd)|r"
        end

        table.insert(current, color .. name .. rolePart .. "|r" .. prio)

        if #current == 2 then
            table.insert(lines, table.concat(current, ", "))
            current = {}
        end
    end

    if #current > 0 then
        table.insert(lines, table.concat(current, ", "))
    end

    return table.concat(lines, ",\n")
end

GameTooltip:HookScript("OnTooltipSetItem", function(self)
    local _, itemLink = self:GetItem()
    if not itemLink then return end

    local results = gearclass_GetResults(itemLink)
    if not results then return end

    self:AddLine("|cFFAAAAAABest for:|r " .. gearclass_BuildLine(results))
    self:Show()
end)