-- NODE TOOLTIP
local function GetProfessionSkill(name)
    for i = 1, GetNumSkillLines() do
        local skillName, _, _, skillRank = GetSkillLineInfo(i)
        if skillName == name then
            return skillRank
        end
    end
end
local required = {

-- MINING
["Copper Vein"] = { prof="Mining", skill=1 },
["Tin Vein"] = { prof="Mining", skill=65 },
["Silver Vein"] = { prof="Mining", skill=75 },
["Iron Deposit"] = { prof="Mining", skill=125 },
["Gold Vein"] = { prof="Mining", skill=155 },
["Mithril Deposit"] = { prof="Mining", skill=175 },
["Truesilver Deposit"] = { prof="Mining", skill=210 },
["Small Thorium Vein"] = { prof="Mining", skill=230 },
["Rich Thorium Vein"] = { prof="Mining", skill=255 },
["Fel Iron Deposit"] = { prof="Mining", skill=275 },
["Adamantite Deposit"] = { prof="Mining", skill=325 },
["Rich Adamantite Deposit"] = { prof="Mining", skill=350 },
["Khorium Vein"] = { prof="Mining", skill=375 },
["Cobalt Deposit"] = { prof="Mining", skill=350 },
["Rich Cobalt Deposit"] = { prof="Mining", skill=375 },
["Saronite Deposit"] = { prof="Mining", skill=400 },
["Rich Saronite Deposit"] = { prof="Mining", skill=425 },
["Titanium Vein"] = { prof="Mining", skill=450 },

-- HERBALISM
["Peacebloom"] = { prof="Herbalism", skill=1 },
["Silverleaf"] = { prof="Herbalism", skill=1 },
["Earthroot"] = { prof="Herbalism", skill=15 },
["Mageroyal"] = { prof="Herbalism", skill=50 },
["Briarthorn"] = { prof="Herbalism", skill=70 },
["Stranglekelp"] = { prof="Herbalism", skill=85 },
["Bruiseweed"] = { prof="Herbalism", skill=100 },
["Wild Steelbloom"] = { prof="Herbalism", skill=115 },
["Grave Moss"] = { prof="Herbalism", skill=120 },
["Kingsblood"] = { prof="Herbalism", skill=125 },
["Liferoot"] = { prof="Herbalism", skill=150 },
["Fadeleaf"] = { prof="Herbalism", skill=160 },
["Goldthorn"] = { prof="Herbalism", skill=170 },
["Khadgar's Whisker"] = { prof="Herbalism", skill=185 },
["Wintersbite"] = { prof="Herbalism", skill=195 },
["Firebloom"] = { prof="Herbalism", skill=205 },
["Purple Lotus"] = { prof="Herbalism", skill=210 },
["Arthas' Tears"] = { prof="Herbalism", skill=220 },
["Sungrass"] = { prof="Herbalism", skill=230 },
["Blindweed"] = { prof="Herbalism", skill=235 },
["Ghost Mushroom"] = { prof="Herbalism", skill=245 },
["Gromsblood"] = { prof="Herbalism", skill=250 },
["Golden Sansam"] = { prof="Herbalism", skill=260 },
["Dreamfoil"] = { prof="Herbalism", skill=270 },
["Mountain Silversage"] = { prof="Herbalism", skill=280 },
["Plaguebloom"] = { prof="Herbalism", skill=285 },
["Icecap"] = { prof="Herbalism", skill=290 },
["Black Lotus"] = { prof="Herbalism", skill=300 },

-- TBC
["Felweed"] = { prof="Herbalism", skill=300 },
["Dreaming Glory"] = { prof="Herbalism", skill=315 },
["Ragveil"] = { prof="Herbalism", skill=325 },
["Terocone"] = { prof="Herbalism", skill=325 },
["Ancient Lichen"] = { prof="Herbalism", skill=340 },
["Netherbloom"] = { prof="Herbalism", skill=350 },
["Nightmare Vine"] = { prof="Herbalism", skill=365 },
["Mana Thistle"] = { prof="Herbalism", skill=375 },

-- WOTLK
["Goldclover"] = { prof="Herbalism", skill=350 },
["Tiger Lily"] = { prof="Herbalism", skill=375 },
["Talandra's Rose"] = { prof="Herbalism", skill=385 },
["Adder's Tongue"] = { prof="Herbalism", skill=400 },
["Frozen Herb"] = { prof="Herbalism", skill=400 },
["Icethorn"] = { prof="Herbalism", skill=435 },
["Lichbloom"] = { prof="Herbalism", skill=425 },
}
GameTooltip:HookScript("OnShow", function(self)
    local name = GameTooltipTextLeft1:GetText()
    if not name then return end

    local req = required[name]
    if not req then return end
    local skill = GetProfessionSkill(req.prof)
    if not skill then return end

    local offset = skill - req.skill

    if offset < 0 then
        self:AddLine("|cffff0000--" .. req.skill .. "--")
    elseif offset <= 24 then
        self:AddLine("|cffff7f00(" .. req.skill .. ") 100%|r")
    elseif offset <= 49 then
        self:AddLine("|cffffff00(" .. req.skill .. ") 75%|r")
    elseif offset <= 74 then
        local chance = math.floor((75 - offset) / 25 * 50)
        self:AddLine(string.format("|cff1eff00(%d) %d%%|r", req.skill, chance))
    else
        self:AddLine("|cffaaaaaa(" .. req.skill .. ")|r")
    end

    self:Show()
end)













-- SKINNING mobs tooltip

local skinData = {

-- =============================================
-- LEATHERWORKING – SKINNING MATERIALS
-- =============================================

-- ---------- CLASSIC ----------
[2934] = {
    name = "Ruined Leather Scraps", skill = 1,
    zones = {
        { zone = "Durotar", tip = "Mottled Boars 88%, Scorpids 88%, Raptors/Tigers 60%" },
        { zone = "Teldrassil", tip = "Thistle Boars 88%, Nightsabers 60%" },
        { zone = "Dun Morogh", tip = "Boars 60%, Bears 60%, Wolves 60%" },
        { zone = "Mulgore", tip = "Plainstriders 60%, Wolves 60%, Kodos 60%" },
        { zone = "Elwynn Forest", tip = "Boars 60%, Wolves 60%, Bears 60%" },
    }
},

[2318] = {
    name = "Light Leather", skill = 1,
    zones = {
        { zone = "The Barrens", tip = "Kodos 72%, Zhevras 72%, Thunderhawks 72%" },
        { zone = "Darkshore", tip = "Bears 72%, Moonstalkers 72%, Foreststriders 60%" },
        { zone = "Loch Modan", tip = "Bears 72%, Boars 72%, Crocolisks 60%" },
        { zone = "Stonetalon Mountains", tip = "Cliff Stormers 72%, Young Pridewings 72%, Raging Cliff Stormers 72%" },
        { zone = "Duskwood", tip = "Dire Wolves 72%, Ravagers 60%" },
    }
},

[783] = {
    name = "Light Hide", skill = 1,
    zones = {
        { zone = "Dun Morogh", tip = "Mangeclaw 10%" },
        { zone = "The Barrens", tip = "Deviate Coilers 7%, Deviate Lurkers 7%, Deviate Slayers 7%" },
        { zone = "Darkshore", tip = "Foreststriders 5%, Threshers 5%" },
        { zone = "Stonetalon Mountains", tip = "Antlered Coursers 5%, Basilisks 5%" },
    }
},

[2319] = {
    name = "Medium Leather", skill = 75,
    zones = {
        { zone = "Thousand Needles", tip = "Hyenas 73%, Serpents 73%, Basilisks 73%" },
        { zone = "Ashenvale", tip = "Bears 73%, Wolves 73%, Shadowhorn Stags 50%" },
        { zone = "Duskwood", tip = "Worgen 73%, Ravagers 50%" },
        { zone = "Stranglethorn Vale", tip = "Panthers 73%, Raptors 73%, Tigers 73%" },
        { zone = "Wetlands", tip = "Razormaws 73%, Raptors 50%, Crocolisks 50%" },
    }
},

[4232] = {
    name = "Medium Hide", skill = 75,
    zones = {
        { zone = "Ashenvale", tip = "Mystlash Flayers 20%" },
        { zone = "Stranglethorn Vale", tip = "Panthers 5%, Raptors 5%, Tigers 5%" },
        { zone = "Alterac Mountains", tip = "Yetis 4%, Mountain Lions 4%" },
        { zone = "Desolace", tip = "Hyenas 5%, Basilisks 4%" },
    }
},

[4234] = {
    name = "Heavy Leather", skill = 150,
    zones = {
        { zone = "Dustwallow Marsh", tip = "Crocolisks 77%, Raptors 77%, Noxious Beasts 77%" },
        { zone = "Stranglethorn Vale", tip = "Panthers 77%, Tigers 77%, Crocolisks 77%" },
        { zone = "Desolace", tip = "Kodos 77%, Hyenas/Bonepaws 77%, Basilisks 77%" },
        { zone = "Badlands", tip = "Coyotes 77%, Ridge Stalkers 77%" },
        { zone = "Swamp of Sorrows", tip = "Jaguars 77%, Panthers 77%, Crocolisks 77%" },
    }
},

[4235] = {
    name = "Heavy Hide", skill = 150,
    zones = {
        { zone = "Dustwallow Marsh", tip = "Dragonkin 5%, Crocolisks/Raptors 3%" },
        { zone = "Swamp of Sorrows", tip = "Dragonkin 5%, Murk Slitherers 5%" },
        { zone = "Feralas", tip = "Wolves 4%, Hippogryphs 3%, Yetis 3%" },
        { zone = "Badlands", tip = "Coyotes 4%" },
        { zone = "The Hinterlands", tip = "Wolves 4%" },
    }
},

[8167] = {
    name = "Turtle Scale", skill = 150,
    zones = {
        { zone = "Azshara", tip = "Tortoises 50%" },
        { zone = "Tanaris", tip = "Snapjaws 50%, Surf Gliders 50%" },
        { zone = "The Hinterlands", tip = "Snapjaws 50%" },
    }
},

[8154] = {
    name = "Scorpid Scale", skill = 150,
    zones = {
        { zone = "Tanaris", tip = "Scorpids 40%" },
        { zone = "Blasted Lands", tip = "Scorpids 40%" },
        { zone = "Burning Steppes", tip = "Scorpids 20%" },
    }
},

[4304] = {
    name = "Thick Leather", skill = 200,
    zones = {
        { zone = "Blasted Lands", tip = "Black Slayers 100%, Bonepickers 100%, Felbeasts 77%" },
        { zone = "Un'Goro Crater", tip = "Ravasaurs 77%, Pterrordax 76%, Diemetradons 75%" },
        { zone = "Azshara", tip = "Tortoises 77%, Hippogryphs 76%, Stagwings 75%" },
        { zone = "Feralas", tip = "Ironfur Bears 76%, Wolves 72%, Hippogryphs 50%" },
        { zone = "The Hinterlands", tip = "Snapjaws 77%, Wolves 72%, Silvermanes 70%" },
    }
},

[8169] = {
    name = "Thick Hide", skill = 200,
    zones = {
        { zone = "Burning Steppes", tip = "Worgs 5%, Scorpids 5%" },
        { zone = "Silithus", tip = "Scorpids 5%" },
        { zone = "Blasted Lands", tip = "Hyenas 5%" },
        { zone = "The Hinterlands", tip = "Wolves 5%" },
    }
},

[8170] = {
    name = "Rugged Leather", skill = 250,
    zones = {
        { zone = "Eastern Plaguelands", tip = "Plaguebats 81%, Plaguehounds 80%, Plagued Swine 79%" },
        { zone = "Winterspring", tip = "Yetis 80%, Shardtooth Bears 65%, Frostsabers 58%" },
        { zone = "Burning Steppes", tip = "Worgs 80%, Dragonkin 68%" },
        { zone = "Western Plaguelands", tip = "Diseased Bears 65%" },
    }
},

[8171] = {
    name = "Rugged Hide", skill = 250,
    zones = {
        { zone = "Winterspring", tip = "Chimaeras 6%, Ravagers 6%, Frostsabers 5%" },
        { zone = "Eastern Plaguelands", tip = "Plaguebats 5%, Plaguehounds 5%" },
        { zone = "Burning Steppes", tip = "Worgs 5%, Dragonkin 5%" },
        { zone = "Western Plaguelands", tip = "Diseased Bears 5%" },
    }
},

[15414] = {
    name = "Red Dragonscale", skill = 250,
    zones = {
        { zone = "Wetlands", tip = "Dragonspawn/Scalebanes/Wyrmkin 25%" },
        { zone = "Blackrock Spire", tip = "Chromatic Dragonspawn/Elite Guards 7%" },
    }
},

[15412] = {
    name = "Green Dragonscale", skill = 250,
    zones = {
        { zone = "Swamp of Sorrows", tip = "Dragonkin 15%" },
        { zone = "Blackrock Spire", tip = "Chromatic Dragonspawn/Elite Guards 7%" },
    }
},

[15415] = {
    name = "Blue Dragonscale", skill = 250,
    zones = {
        { zone = "Winterspring", tip = "Whelps/Broodlings 3%" },
        { zone = "Blackrock Spire", tip = "Chromatic Dragonspawn/Elite Guards 7%, Whelps 3%" },
    }
},

[15416] = {
    name = "Black Dragonscale", skill = 250,
    zones = {
        { zone = "Burning Steppes", tip = "Dragonspawn/Wyrmkin 12%, Drakes 10%" },
        { zone = "Blackwing Lair", tip = "Death Talon 35%" },
        { zone = "Blackrock Spire", tip = "Rage Talon 25%, Chromatic Dragonspawn 7%" },
    }
},

[15417] = {
    name = "Devilsaur Leather", skill = 250,
    zones = {
        { zone = "Un'Goro Crater", tip = "Devilsaurs 100%" },
    }
},

-- ---------- LEATHERWORKING – EXTRA MATERIAL (CLASSIC) ----------

[7971] = {
    name = "Black Pearl", skill = 0,
    zones = {
        { zone = "Dustwallow Marsh", tip = "Threshers 52%, Snapjaws/Crawlers 31%" },
        { zone = "Azshara", tip = "Wavethrashers 44%, Naga 41%, Tortoises 32%" },
        { zone = "Feralas", tip = "Hatecrest Naga 33%" },
        { zone = "Swamp of Sorrows", tip = "Crawlers/Murlocs 34%" },
    }
},

[8153] = {
    name = "Wildvine", skill = 0,
    zones = {
        { zone = "The Hinterlands", tip = "Vilebranch 8-9%, Witherbark 7%" },
        { zone = "Stranglethorn Vale", tip = "Skullsplitter 6%, Zanzil 7%" },
    }
},

[7078] = {
    name = "Essence of Fire", skill = 0,
    zones = {
        { zone = "Molten Core", tip = "Flamewakers 9-11%" },
        { zone = "Un'Goro Crater", tip = "Elementals 3%" },
        { zone = "Felwood", tip = "Elementals 3%" },
    }
},

[7076] = {
    name = "Essence of Earth", skill = 0,
    zones = {
        { zone = "Molten Core", tip = "Lava Surgers 8%, Annihilators/Reavers 7%" },
        { zone = "Burning Steppes", tip = "Obsidian Elementals 4%" },
        { zone = "Felwood", tip = "Infernal Bodyguards 4%" },
        { zone = "Un'Goro Crater", tip = "Stone Guardians 4%" },
    }
},

[7082] = {
    name = "Essence of Water", skill = 0,
    zones = {
        { zone = "Felwood", tip = "Toxic Horrors 7%" },
        { zone = "Eastern Plaguelands", tip = "Blighted Horrors 5%, Plague Monstrosities 4%" },
        { zone = "Winterspring", tip = "Watery Invaders 5%" },
        { zone = "Dire Maul", tip = "Hydrospawn 11%" },
    }
},

[7080] = {
    name = "Essence of Air", skill = 0,
    zones = {
        { zone = "Silithus", tip = "Whirling Invaders 12%, Cyclone Warriors 11%, Dust Stormers 7%" },
        { zone = "Feralas", tip = "Whirling Invaders 12%, Dust Stormers 7%" },
    }
},

[12808] = {
    name = "Essence of Undeath", skill = 0,
    zones = {
        { zone = "Eastern Plaguelands", tip = "Scourge Warders 85%" },
        { zone = "Stratholme", tip = "Undead mobs 2-3%" },
        { zone = "Scholomance", tip = "Risen/Spectral mobs 2-3%" },
    }
},

[18512] = {
    name = "Larval Acid", skill = 0,
    zones = {
        { zone = "Ruins of Ahn'Qiraj", tip = "Silicate Feeders 23%" },
        { zone = "Eastern Plaguelands", tip = "Carrion Devourers 7%" },
        { zone = "Western Plaguelands", tip = "Carrion Grubs 4%" },
    }
},

-- ---------- OUTLAND ----------
[21887] = {
    name = "Knothide Leather", skill = 275,
    zones = {
        { zone = "Terokkar Forest", tip = "Sabercats 80%, Ravagers 80%" },
        { zone = "Netherstorm", tip = "Aether Rays 80%, Talbuks 50%, Raptors 50%" },
        { zone = "Shadowmoon Valley", tip = "Sabercats 80%, Diemetradons 50%, Serpents 45%" },
        { zone = "Blade's Edge Mountains", tip = "Raptors/Ravagers 50%, Lynx 50%, Worgs 50%" },
        { zone = "Nagrand", tip = "Talbuks 50%, Elekk 50%, Wolves 50%" },
    }
},

[23793] = {
    name = "Heavy Knothide Leather", skill = 275,
    zones = {
        { zone = "Terokkar Forest", tip = "Sabercats 80%, Ravagers 80%" },
        { zone = "Netherstorm", tip = "Aether Rays 80%, Talbuks 50%, Raptors 50%" },
        { zone = "Shadowmoon Valley", tip = "Sabercats 80%, Diemetradons 50%, Serpents 45%" },
        { zone = "Blade's Edge Mountains", tip = "Raptors/Ravagers 50%, Lynx 50%, Worgs 50%" },
        { zone = "Nagrand", tip = "Talbuks 50%, Elekk 50%, Wolves 50%" },
    }
},

[25700] = {
    name = "Fel Scales", skill = 275,
    zones = {
        { zone = "Hellfire Peninsula", tip = "Ravagers 20%, Hatchlings 20%" },
        { zone = "Zangarmarsh", tip = "Threshalisk/Stompers 20%, Basilisks 20%" },
        { zone = "Terokkar Forest", tip = "Basilisks 20%, Ravagers 20%" },
        { zone = "Blade's Edge Mountains", tip = "Basilisks 20%" },
        { zone = "Netherstorm", tip = "Basilisks 20%" },
    }
},

[25707] = {
    name = "Fel Hide", skill = 310,
    zones = {
        { zone = "Shadowmoon Valley", tip = "Spawn of Uvuros 15%, Warp Chasers 15%" },
        { zone = "Netherstorm", tip = "Artifact Seekers 15%, Warp Chasers 15%" },
        { zone = "Blade's Edge Mountains", tip = "Void Terrors 15%, Wrath Hounds 15%" },
        { zone = "Hellfire Peninsula", tip = "Helboars 5%" },
        { zone = "Terokkar Forest", tip = "Warp Stalkers 5%, Warp Hunters 5%" },
    }
},

[25708] = {
    name = "Thick Clefthoof Leather", skill = 300,
    zones = {
        { zone = "Nagrand", tip = "Clefthoofs 30%, Calves 10%" },
        { zone = "Shadowmoon Valley", tip = "Elekk Demolishers 30%" },
    }
},

[29539] = {
    name = "Cobra Scales", skill = 340,
    zones = {
        { zone = "Shadowmoon Valley", tip = "Serpents 10%" },
        { zone = "Nagrand", tip = "Twilight Serpents 10%" },
    }
},

[29547] = {
    name = "Wind Scales", skill = 340,
    zones = {
        { zone = "Shadowmoon Valley", tip = "Dragonhawks 20%" },
        { zone = "Blade's Edge Mountains", tip = "Scalewings/Serpents 20%" },
        { zone = "Netherstorm", tip = "Swiftwing Shredders 20%" },
    }
},

[29548] = {
    name = "Nether Dragonscales", skill = 350,
    zones = {
        { zone = "Blade's Edge Mountains", tip = "Drakes/Dreadwings 30%" },
        { zone = "Shadowmoon Valley", tip = "Netherwing Drakes/Whelps 30%" },
        { zone = "Netherstorm", tip = "Nether Drakes 30%" },
    }
},

-- OUTLAND – EXTRA MATERIAL FÖR LW
[21884] = {
    name = "Primal Fire", skill = 0,
    zones = {
        { zone = "Hellfire Peninsula", tip = "Fel Sparks 35%" },
        { zone = "Nagrand", tip = "Fire-Souls 35%" },
        { zone = "Blade's Edge Mountains", tip = "Vile Fire-Souls 35%, Searing Elementals 26%" },
        { zone = "Shadowmoon Valley", tip = "Fire Spirits 26%" },
    }
},

[22452] = {
    name = "Primal Earth", skill = 0,
    zones = {
        { zone = "Netherstorm", tip = "Thunderers/Rumblers 20%" },
        { zone = "Nagrand", tip = "Rumblers 18%, Earth-Hearts 16%, Crushers 13%" },
        { zone = "Blade's Edge Mountains", tip = "Rumblers 18%" },
        { zone = "Shadowmoon Valley", tip = "Earth Spirits 18%" },
    }
},

[21885] = {
    name = "Primal Water", skill = 0,
    zones = {
        { zone = "Nagrand", tip = "Wave-Spirits 33%, Lake Surgers 19%, Muck Spawns 18%" },
        { zone = "Terokkar Forest", tip = "Skettis Surgers 33%, Shimmerscale Eels 17%" },
        { zone = "Shadowmoon Valley", tip = "Skettis Surgers 33%, Water Spirits 25%" },
        { zone = "Zangarmarsh", tip = "Elementals 15%, Eels/Marshfang 19%" },
    }
},

[22451] = {
    name = "Primal Air", skill = 0,
    zones = {
        { zone = "Nagrand", tip = "Wind-Rippers 34%, Dust Howlers 18%, Cyclones 18%" },
        { zone = "Shadowmoon Valley", tip = "Air Spirits 25%" },
    }
},

[23572] = {
    name = "Primal Nether", skill = 0,
    zones = {
        { zone = "Black Morass", tip = "Aeonus 100%" },
        { zone = "Shattered Halls", tip = "Kargath Bladefist 100%" },
        { zone = "The Arcatraz", tip = "Harbinger Skyriss 100%" },
        { zone = "Sethekk Halls", tip = "Talon King Ikiss 100%" },
        { zone = "Blood Furnace", tip = "Keli'dan the Breaker 100%" },
    }
},

[22456] = {
    name = "Primal Shadow", skill = 0,
    zones = {
        { zone = "Hellfire Peninsula", tip = "Voidwalkers 20%" },
        { zone = "Nagrand", tip = "Voidspawns 18%" },
        { zone = "Netherstorm", tip = "Arconus 26%" },
        { zone = "The Arcatraz", tip = "Negaton 30%" },
    }
},

-- ---------- NORTHREND ----------
[33568] = {
    name = "Borean Leather", skill = 350,
    zones = {
        { zone = "Sholazar Basin", tip = "Mammoths/Rhinos 99%, Crocolisks 99%, Cobras 99%" },
        { zone = "The Storm Peaks", tip = "Mammoths/Rhinos 99%, Worgs 99%, Bears 99%" },
        { zone = "Zul'Drak", tip = "Leopards 99%, Basilisks 99%, Bats 99%" },
        { zone = "Icecrown", tip = "Worgs 99%, Plaguehounds 99%" },
        { zone = "Grizzly Hills", tip = "Leopards 99%, Bears 99%" },
    }
},

[44128] = {
    name = "Arctic Fur", skill = 350,
    zones = {
        { zone = "Grizzly Hills", tip = "Bears, Wolves, Serpents 1%" },
        { zone = "Dragonblight", tip = "Bears, Mammoths, Jormungar 1%" },
        { zone = "Borean Tundra", tip = "Mammoths, Rhinos, Wolves 1%" },
        { zone = "Howling Fjord", tip = "Worgs, Shoveltusks, Rams 1%" },
        { zone = "Sholazar Basin", tip = "Mammoths, Rhinos, Crocolisks 1%" },
    }
},

[38557] = {
    name = "Icy Dragonscale", skill = 400,
    zones = {
       { zone = "Dragonblight", tip = "Azure Scalebane 25%, Dragonblight Mage Hunters 15%" },
        { zone = "Sholazar Basin", tip = "Primordial Drakes/Hatchlings 25%" },
        { zone = "Borean Tundra", tip = "Drakonid Supplicants 15%, Mage Hunters 15%" },
        { zone = "Icecrown", tip = "Proto-Drakes 25%" },
        { zone = "The Obsidian Sanctum", tip = "Onyx 25%" },
    }
},

[38561] = {
    name = "Jormungar Scale", skill = 400,
    zones = {
        { zone = "The Storm Peaks", tip = "Jormungar 25%" },
        { zone = "Dragonblight", tip = "Jormungar 15%" },
        { zone = "Borean Tundra", tip = "Tundra Crawlers 15%" },
    }
},

[44501] = {
    name = "Nerubian Chitin", skill = 400,
    zones = {
        { zone = "Azjol-Nerub", tip = "Anub'ar 25%" },
        { zone = "Ahn'kahet: The Old Kingdom", tip = "Ahn'kahar 25%" },
        { zone = "Icecrown", tip = "Forgotten Depths 25%" },
        { zone = "Zul'Drak", tip = "Hath'ar 25%, Raptors 25%" },
        { zone = "Borean Tundra", tip = "Nerub'ar 6%" },
    }
},

-- NORTHREND – EXTRA MATERIAL FÖR LW
[36860] = {
    name = "Eternal Fire", skill = 0,
    zones = {
        { zone = "Dragonblight", tip = "Flame Revenants 99%, Raging Flames 25%" },
        { zone = "The Storm Peaks", tip = "Seething Revenants 25%, Wailing Winds 25%" },
        { zone = "Borean Tundra", tip = "Raging Boilers 16%" },
        { zone = "Halls of Lightning", tip = "Unbound Firestorms 26%" },
    }
},

[35624] = {
    name = "Eternal Earth", skill = 0,
    zones = {
        { zone = "Dragonblight", tip = "Earthbound Revenants 99%, Chilled Earth Elementals 28%" },
        { zone = "Wintergrasp", tip = "Earthbound Revenants 99%, Chilled Earth Elementals 28%" },
        { zone = "Sholazar Basin", tip = "Lifeblood Elementals 20%, Perch Guardians 20%" },
        { zone = "Grizzly Hills", tip = "Runic Golems 15%" },
        { zone = "Howling Fjord", tip = "Iron Rune Golems 15%, Earth Elementals 14%" },
    }
},

[35622] = {
    name = "Eternal Water", skill = 0,
    zones = {
        { zone = "Wintergrasp", tip = "Water Revenants 100%, Glacial Spirits 25%" },
        { zone = "Dragonblight", tip = "Water Revenants 100%, Glacial Spirits 25%, Ice Revenants 14%" },
        { zone = "Sholazar Basin", tip = "Water Revenants 100%, Aqueous Spirits 20%" },
        { zone = "The Storm Peaks", tip = "Eternal Watchers 26%, Icebound Revenants 24%" },
        { zone = "Zul'Drak", tip = "Water Spirits 25%, Frozen Earth 22%" },
        { zone = "Borean Tundra", tip = "Frozen Elementals 15%, Boiling Spirits 17%" },
    }
},

[35623] = {
    name = "Eternal Air", skill = 0,
    zones = {
        { zone = "Dragonblight", tip = "Tempest Revenants 100%, Whispering Winds 27%" },
        { zone = "The Storm Peaks", tip = "Scions of Storm 24%, Stormriders 24%" },
        { zone = "Sholazar Basin", tip = "Storm Revenants 21%" },
        { zone = "Grizzly Hills", tip = "Lightning Sentries 19%, Howling Cyclones 18%" },
        { zone = "Borean Tundra", tip = "Enraged Tempests 15%, Steam Ragers 15%" },
    }
},

[35627] = {
    name = "Eternal Shadow", skill = 0,
    zones = {
        { zone = "Borean Tundra", tip = "Shadow Revenants 99%, Wandering Shadows 26%" },
        { zone = "Sholazar Basin", tip = "Shadow Revenants 99%, Wandering Shadows 26%" },
        { zone = "Wintergrasp", tip = "Shadow Revenants 99%, Wandering Shadows 26%" },
        { zone = "Dragonblight", tip = "Deathbringer Revenants 15%" },
    }
},

[35625] = {
    name = "Eternal Life", skill = 0,
    zones = {
        { zone = "Sholazar Basin", tip = "Mature Lashers 100%, Living Lashers 26.8%, Servants of Freya 26.5%" },
        { zone = "Borean Tundra", tip = "Mature Lashers 100%, Living Lashers 26.8%" },
        { zone = "Crystalsong Forest", tip = "Unbound Ancients 27.3%" },
        { zone = "Zul'Drak", tip = "Mossy Rampagers 22.8%" },
    }
},


-- =============================================
-- JEWELCRAFTING
-- =============================================

-- ---------- CLASSIC – GEMS ----------
[774] = {
    name = "Malachite", skill = 1,
    zones = {
        { zone = "Durotar", tip = "Copper Vein" },
        { zone = "Elwynn Forest", tip = "Copper Vein" },
        { zone = "Loch Modan", tip = "Copper Vein" },
        { zone = "Dun Morogh", tip = "Copper Vein" },
        { zone = "Westfall", tip = "Copper Vein" },
    }
},

[818] = {
    name = "Tigerseye", skill = 1,
    zones = {
        { zone = "Durotar", tip = "Copper Vein" },
        { zone = "Elwynn Forest", tip = "Copper Vein" },
        { zone = "Loch Modan", tip = "Copper Vein" },
        { zone = "Dun Morogh", tip = "Copper Vein" },
        { zone = "Westfall", tip = "Copper Vein" },
    }
},

[1210] = {
    name = "Shadowgem", skill = 1,
    zones = {
        { zone = "Arathi Highlands", tip = "Tin Vein" },
        { zone = "Silverpine Forest", tip = "Tin Vein" },
        { zone = "Loch Modan", tip = "Tin Vein" },
        { zone = "Duskwood", tip = "Tin Vein" },
        { zone = "Westfall", tip = "Tin Vein" },
    }
},

[1705] = {
    name = "Lesser Moonstone", skill = 1,
    zones = {
        { zone = "Arathi Highlands", tip = "Tin Vein, Iron Vein" },
        { zone = "Alterac Mountains", tip = "Iron Vein" },
        { zone = "Duskwood", tip = "Tin Vein, Iron Vein" },
        { zone = "Badlands", tip = "Iron Vein" },
        { zone = "Desolace", tip = "Iron Vein" },
    }
},

[1206] = {
    name = "Moss Agate", skill = 1,
    zones = {
        { zone = "Arathi Highlands", tip = "Tin Vein" },
        { zone = "Silverpine Forest", tip = "Tin Vein" },
        { zone = "Loch Modan", tip = "Tin Vein" },
        { zone = "Duskwood", tip = "Tin Vein" },
        { zone = "Westfall", tip = "Tin Vein" },
    }
},

[1529] = {
    name = "Jade", skill = 1,
    zones = {
        { zone = "Arathi Highlands", tip = "Iron Vein" },
        { zone = "Alterac Mountains", tip = "Iron Vein" },
        { zone = "Badlands", tip = "Iron Vein" },
        { zone = "Desolace", tip = "Iron Vein" },
        { zone = "Thousand Needles", tip = "Iron Vein" },
    }
},

[7909] = {
    name = "Aquamarine", skill = 1,
    zones = {
        { zone = "Arathi Highlands", tip = "Mithril Vein" },
        { zone = "Burning Steppes", tip = "Mithril Vein" },
        { zone = "Alterac Mountains", tip = "Mithril Vein" },
        { zone = "Badlands", tip = "Mithril Vein" },
        { zone = "The Hinterlands", tip = "Mithril Vein" },
    }
},

[7910] = {
    name = "Star Ruby", skill = 1,
    zones = {
        { zone = "Burning Steppes", tip = "Mithril Vein, Thorium Vein" },
        { zone = "Arathi Highlands", tip = "Mithril Vein" },
        { zone = "Eastern Plaguelands", tip = "Mithril Vein, Thorium Vein" },
        { zone = "Alterac Mountains", tip = "Mithril Vein" },
        { zone = "Badlands", tip = "Mithril Vein" },
    }
},

[12800] = {
    name = "Azerothian Diamond", skill = 1,
    zones = {
        { zone = "Un'Goro Crater / Winterspring / Burning Steppes", tip = "Rich Thorium Vein" },
    }
},

[12364] = {
    name = "Huge Emerald", skill = 1,
    zones = {
        { zone = "Winterspring / Burning Steppes / Silithus", tip = "Rich Thorium Vein" },
    }
},

[12363] = {
    name = "Arcane Crystal", skill = 1,
    zones = {
        { zone = "Un'Goro / Winterspring / Burning Steppes / Silithus", tip = "Rich Thorium Vein (sällsynt)" },
    }
},

[12799] = {
    name = "Large Opal", skill = 1,
    zones = {
        { zone = "Winterspring / Burning Steppes / Eastern Plaguelands", tip = "Rich Thorium Vein" },
    }
},

-- CLASSIC – PEARLS
[5500] = {
    name = "Small Lustrous Pearl", skill = 0,
    zones = {
        { zone = "Hillsbrad Foothills / Wetlands / Darkshore", tip = "Clams" },
    }
},

[5498] = {
    name = "Iridescent Pearl", skill = 0,
    zones = {
        { zone = "Stranglethorn Vale / Tanaris / Azshara", tip = "Giant Clams" },
    }
},

[7286] = {
    name = "Black Pearl", skill = 0,
    zones = {
        { zone = "Stranglethorn Vale / Tanaris / Azshara", tip = "Giant Clams (sällsynt)" },
    }
},

[11754] = {
    name = "Golden Pearl", skill = 0,
    zones = {
        { zone = "Azshara / Tanaris / Stranglethorn Vale", tip = "Giant Clams (mycket sällsynt)" },
    }
},

-- ---------- OUTLAND – GEMS ----------
[23077] = {
    name = "Flame Spessarite", skill = 300,
    zones = {
        { zone = "Hellfire Peninsula / Zangarmarsh / Nagrand", tip = "Fel Iron Deposit, Adamantite Deposit" },
    }
},

[23079] = {
    name = "Deep Peridot", skill = 300,
    zones = {
        { zone = "Zangarmarsh / Terokkar Forest", tip = "Fel Iron Deposit, Adamantite Deposit" },
    }
},

[23080] = {
    name = "Shadow Draenite", skill = 300,
    zones = {
        { zone = "Shadowmoon Valley / Terokkar Forest", tip = "Fel Iron Deposit, Adamantite Deposit" },
    }
},

[23107] = {
    name = "Azure Moonstone", skill = 300,
    zones = {
        { zone = "Nagrand / Blade's Edge Mountains", tip = "Adamantite Deposit" },
    }
},

[23108] = {
    name = "Golden Draenite", skill = 300,
    zones = {
        { zone = "Nagrand / Netherstorm", tip = "Adamantite Deposit" },
    }
},

[23078] = {
    name = "Blood Garnet", skill = 300,
    zones = {
        { zone = "Hellfire Peninsula / Zangarmarsh", tip = "Fel Iron Deposit" },
    }
},

-- OUTLAND – RARE GEMS (prospekta Adamantite)
[24027] = {
    name = "Talasite", skill = 350,
    zones = {
        { zone = "Nagrand / Netherstorm", tip = "Adamantite Deposit (sällsynt prospecting)" },
    }
},

[24026] = {
    name = "Nightseye", skill = 350,
    zones = {
        { zone = "Shadowmoon Valley / Nagrand", tip = "Adamantite Deposit (sällsynt prospecting)" },
    }
},

[24025] = {
    name = "Living Ruby", skill = 350,
    zones = {
        { zone = "Nagrand / Blade's Edge Mountains", tip = "Adamantite Deposit (sällsynt prospecting)" },
    }
},

[24024] = {
    name = "Noble Topaz", skill = 350,
    zones = {
        { zone = "Nagrand / Netherstorm", tip = "Adamantite Deposit (sällsynt prospecting)" },
    }
},

[24023] = {
    name = "Dawnstone", skill = 350,
    zones = {
        { zone = "Nagrand / Netherstorm", tip = "Adamantite Deposit (sällsynt prospecting)" },
    }
},

[24028] = {
    name = "Crimson Spinel", skill = 375,
    zones = {
        { zone = "Shadowmoon Valley / Netherstorm", tip = "Khorium Vein" },
    }
},

[24029] = {
    name = "Lionseye", skill = 375,
    zones = {
        { zone = "Shadowmoon Valley / Netherstorm", tip = "Khorium Vein" },
    }
},

[24030] = {
    name = "Pyrestone", skill = 375,
    zones = {
        { zone = "Shadowmoon Valley / Netherstorm", tip = "Khorium Vein" },
    }
},

[24031] = {
    name = "Seaspray Emerald", skill = 375,
    zones = {
        { zone = "Shadowmoon Valley / Netherstorm", tip = "Khorium Vein" },
    }
},

[24032] = {
    name = "Empyrean Sapphire", skill = 375,
    zones = {
        { zone = "Shadowmoon Valley / Netherstorm", tip = "Khorium Vein" },
    }
},

[24033] = {
    name = "Shadowsong Amethyst", skill = 375,
    zones = {
        { zone = "Shadowmoon Valley / Netherstorm", tip = "Khorium Vein" },
    }
},

-- ---------- NORTHREND – GEMS ----------
[36917] = {
    name = "Bloodstone", skill = 350,
    zones = {
        { zone = "Borean Tundra / Howling Fjord", tip = "Cobalt Deposit" },
    }
},

[36918] = {
    name = "Chalcedony", skill = 350,
    zones = {
        { zone = "Borean Tundra / Howling Fjord", tip = "Cobalt Deposit" },
    }
},

[36919] = {
    name = "Dark Jade", skill = 350,
    zones = {
        { zone = "Dragonblight / Zul'Drak", tip = "Cobalt Deposit, Saronite Deposit" },
    }
},

[36920] = {
    name = "Huge Citrine", skill = 350,
    zones = {
        { zone = "Dragonblight / Grizzly Hills", tip = "Saronite Deposit" },
    }
},

[36921] = {
    name = "Shadow Crystal", skill = 350,
    zones = {
        { zone = "Icecrown / Storm Peaks", tip = "Saronite Deposit" },
    }
},

[36922] = {
    name = "Sun Crystal", skill = 350,
    zones = {
        { zone = "Sholazar Basin / Storm Peaks", tip = "Saronite Deposit" },
    }
},

-- NORTHREND – RARE GEMS (prospekta Titanium)
[36923] = {
    name = "Scarlet Ruby", skill = 400,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36925] = {
    name = "Eternal Shadow", skill = 400,
    zones = {
        { zone = "Icecrown", tip = "Shadow Elementals" },
    }
},

[36926] = {
    name = "Sky Sapphire", skill = 400,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36928] = {
    name = "Autumn's Glow", skill = 400,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36929] = {
    name = "Forest Emerald", skill = 400,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36927] = {
    name = "Twilight Opal", skill = 400,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36930] = {
    name = "Monarch Topaz", skill = 400,
    zones = {
        { zone = "Ulduar", tip = "Pure Saronite Deposit" },
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36932] = {
    name = "Ametrine", skill = 450,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36933] = {
    name = "Cardinal Ruby", skill = 450,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36934] = {
    name = "Eye of Zul", skill = 450,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36935] = {
    name = "Majestic Zircon", skill = 450,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36936] = {
    name = "Dreadstone", skill = 450,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

[36937] = {
    name = "King's Amber", skill = 450,
    zones = {
        { zone = "Icecrown",        tip = "Titanium Ore (prospecting) (~240)" },
        { zone = "Sholazar Basin",  tip = "Titanium Ore (prospecting) (~112)" },
        { zone = "The Storm Peaks", tip = "Titanium Ore (prospecting) (~104)" },
    }
},

-- =============================================
-- ENCHANTING
-- =============================================

[10940] = {
    name = "Strange Dust", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "5-15" },
    }
},
[10938] = {
    name = "Lesser Magic Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "5-15" },
    }
},
[10939] = {
    name = "Greater Magic Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "16-20" },
    }
},
[10978] = {
    name = "Small Glimmering Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "16-20" },
    }
},
[10998] = {
    name = "Lesser Astral Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "21-25" },
    }
},
[11082] = {
    name = "Greater Astral Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "26-30" },
    }
},
[11083] = {
    name = "Soul Dust", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "26-35" },
    }
},
[11138] = {
    name = "Small Glowing Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "31-35" },
    }
},
[11134] = {
    name = "Lesser Mystic Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "31-35" },
    }
},
[11135] = {
    name = "Greater Mystic Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "36-40" },
    }
},
[11137] = {
    name = "Vision Dust", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "36-45" },
    }
},
[11139] = {
    name = "Large Glowing Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "36-45" },
    }
},
[11175] = {
    name = "Lesser Nether Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "41-45" },
    }
},
[11176] = {
    name = "Dream Dust", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "46-55" },
    }
},
[11177] = {
    name = "Small Radiant Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "46-50" },
    }
},
[11178] = {
    name = "Large Radiant Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "51-60" },
    }
},
[16202] = {
    name = "Lesser Eternal Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "51-55" },
    }
},
[16203] = {
    name = "Greater Eternal Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "56-60" },
    }
},
[16204] = {
    name = "Illusion Dust", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "56-65" },
    }
},
[14343] = {
    name = "Small Brilliant Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "56-60" },
    }
},
[14344] = {
    name = "Large Brilliant Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "61-65" },
    }
},
[22445] = {
    name = "Arcane Dust", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "61-115" },
    }
},
[22447] = {
    name = "Lesser Planar Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "61-99" },
    }
},
[22446] = {
    name = "Greater Planar Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "100-120" },
    }
},
[22448] = {
    name = "Small Prismatic Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "61-99" },
    }
},
[22449] = {
    name = "Large Prismatic Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "100-120" },
    }
},
[34054] = {
    name = "Infinite Dust", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "130-200" },
    }
},
[34056] = {
    name = "Lesser Cosmic Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "130-164" },
    }
},
[34055] = {
    name = "Greater Cosmic Essence", skill = 1,
    zones = {
        { zone = "|cff1eff00Green|r", tip = "165-200" },
    }
},
[34053] = {
    name = "Small Dream Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "130-164" },
    }
},
[34052] = {
    name = "Dream Shard", skill = 1,
    zones = {
        { zone = "|cff0070ddBlue|r", tip = "165-200" },
    }
},

}
 
GameTooltip:HookScript("OnTooltipSetItem", function(self)
    local _, link = self:GetItem()
    if not link then return end
 
    local itemID = tonumber(link:match("item:(%d+)"))
    if not itemID then return end
 
    local info = skinData[itemID]
    if not info then return end
 
    for _, entry in ipairs(info.zones) do
        local line = "|cffffd700  • " .. entry.zone .. "|r"
        if entry.tip then
            line = line .. " |cffaaaaaa– " .. entry.tip .. "|r"
        end
        self:AddLine(line)
    end
 
    self:Show()
end)
 
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
    print("|cff00ff96SNodeTip|r loaded! Hover nodes and materials for farming tips.")
end)