-- =========================================================
-- EXCLUSION ZONE: armor gameplay (Zone Skirmish only).
-- Every drawn kit (script_look.lua) belongs to an armor FAMILY; the family's numbers
-- are the balance table below, the only place to tune them.
--
--   protection   a fraction of each physical hit it soaks up (0.45 = 45%)
--   durability   how much damage it can soak up in total before it breaks
--   speed        multiplier on walking speed
--   bulk         a fraction of combat skill (CBT) taken off while worn (0.20 = 20% less)
--   radiation, anomaly   reserved: stored and shown nowhere yet
--   powered      an exoskeleton: bulk is always 0
--
-- How it plugs into the game (qm.toml, one-line patches that call in here):
--   * a hit on a soldier (bullets, vehicle guns, blast fragments, melee): armorHit
--     takes the armor's share off the damage and wears the armor by that much;
--   * hit chance and melee skill: getEffectiveCombat (skill less the bulk share, never stored);
--   * walking speed: getArmorSpeed.
-- The armor lives on the soldier (unit.ezArmor = { kit, family, dur, max }), so it is
-- saved with the Classic save. The kit still comes from EZ.kitFor (script_skirmish.lua).
-- =========================================================
local EZ = exclusionZone
local T = rawget(_G, "threeFE")

-- ---------------------------------------------------------------- balance table
-- Starting numbers, to be tested in game, built on the game's own: a soldier has 100 HP
-- and a rifle hit averages 42 (a Classic rifleman's AK-74 rolls 0-85).
--   * Protection is set from the owner's targets for rifle hits to kill a 100 HP soldier
--     (hits = 100 / (42 x (1 - protection))): unarmored 2.4, Sunrise 5, Berill 8,
--     SKAT-9 11, Exoskeleton 16. The other suits sit between, in the old table's order.
--   * Durability counts damage soaked. A wearer dies when about 100 gets through, by which
--     time the armor has soaked 100 x p / (1 - p); durability is about 1.6 times that, so a
--     suit outlasts a soldier's first life and wears out for a veteran who is healed.
--   * Bulk is a share of combat skill, so it hurts a skill-45 rifleman and a skill-6
--     German by the same fraction.
EZ.ARMOR_FAMILIES = {
    banditJacket = { name = "Bandit Jacket",        protection = 0.06, durability = 10,  speed = 1.00, bulk = 0.00, radiation = 0, anomaly = 0, powered = false },
    trenchCoat   = { name = "Leather Trench Coat",  protection = 0.10, durability = 18,  speed = 1.00, bulk = 0.00, radiation = 0, anomaly = 0, powered = false },
    wind         = { name = "Wind of Freedom",      protection = 0.30, durability = 70,  speed = 0.98, bulk = 0.02, radiation = 0, anomaly = 0, powered = false },
    soldier      = { name = "Soldier Uniform",      protection = 0.34, durability = 82,  speed = 0.97, bulk = 0.02, radiation = 0, anomaly = 0, powered = false },
    sunrise      = { name = "Sunrise",              protection = 0.52, durability = 175, speed = 0.95, bulk = 0.05, radiation = 0, anomaly = 0, powered = false },
    cs3a         = { name = "CS-3a",                protection = 0.52, durability = 180, speed = 0.95, bulk = 0.05, radiation = 0, anomaly = 0, powered = false },
    cs2          = { name = "CS-2",                 protection = 0.58, durability = 220, speed = 0.90, bulk = 0.07, radiation = 0, anomaly = 0, powered = false },
    seva         = { name = "SEVA",                 protection = 0.45, durability = 130, speed = 0.90, bulk = 0.07, radiation = 0, anomaly = 0, powered = false },
    nighthunter  = { name = "STS-N Nighthunter",    protection = 0.58, durability = 225, speed = 0.92, bulk = 0.07, radiation = 0, anomaly = 0, powered = false },
    guardian     = { name = "Guardian of Freedom",  protection = 0.62, durability = 260, speed = 0.88, bulk = 0.10, radiation = 0, anomaly = 0, powered = false },
    berill       = { name = "Berill-5M",            protection = 0.70, durability = 375, speed = 0.85, bulk = 0.12, radiation = 0, anomaly = 0, powered = false },
    cs1          = { name = "CS-1",                 protection = 0.70, durability = 385, speed = 0.83, bulk = 0.12, radiation = 0, anomaly = 0, powered = false },
    ibaz         = { name = "IBAz",                 protection = 0.74, durability = 455, speed = 0.78, bulk = 0.16, radiation = 0, anomaly = 0, powered = false },
    skat9        = { name = "SKAT-9",               protection = 0.78, durability = 565, speed = 0.75, bulk = 0.20, radiation = 0, anomaly = 0, powered = false },
    exoskeleton  = { name = "Exoskeleton",          protection = 0.85, durability = 900, speed = 0.60, bulk = 0.00, radiation = 0, anomaly = 0, powered = true  },
}

-- Every registered kit -> its family. Variants inherit the family's numbers; there are
-- no faction bonuses.
EZ.KIT_ARMOR = {
    ezSunrise = "sunrise", ezDuty = "sunrise", ezFreedom = "sunrise", ezMercSunrise = "sunrise", ezMonolith = "sunrise",
    ezSEVA = "seva", ezEcologists = "seva", ezClearSky = "seva", ezMonolithScientific = "seva",
    ezEcoSEVA = "seva", ezSSP99M = "seva", ezEcoSilver = "exoskeleton", ezEcoAmber = "exoskeleton",
    ezExo = "exoskeleton", ezDutyExo = "exoskeleton", ezFreedomExo = "exoskeleton", ezMilitary = "exoskeleton",
    ezMercenaries = "exoskeleton", ezMonolithExo = "exoskeleton",
    ezWind = "wind", ezGuardian = "guardian",
    ezBandits = "banditJacket", ezTrenchCoat = "trenchCoat",
    ezSoldier = "soldier",
    ezBerill = "berill", ezDutyBerill = "berill", ezMercBerill = "berill",
    ezBulat = "skat9", ezDutyBulat = "skat9", ezMonolithSkat = "skat9", ezMercSkat = "skat9", ezLootedSkat = "skat9",
    ezFreedomSkat = "skat9", ezCS12p = "skat9",
    ezIBAz = "ibaz", ezNighthunter = "nighthunter",
    ezCS1 = "cs1", ezCS2 = "cs2", ezCS3a = "cs3a", ezCS3b = "cs3a",
}

-- Optional per-kit changes to its family's numbers, e.g. ezMonolithExo = { protection = 0.62 }.
-- Display names only. Variants inherit their family's balance.
EZ.ARMOR_OVERRIDES = {
    ezCS3b = {name = "CS-3b"},
    ezEcoSEVA = {name = "Combat SEVA"},
    ezSSP99M = {name = "SSP-99M"},
    ezEcoSilver = {name = "Silver Exoskeleton"},
    ezEcoAmber = {name = "Amber Exoskeleton"},
}

local STAT_KEYS = { "name", "protection", "durability", "speed", "bulk", "radiation", "anomaly", "powered" }

-- ---------------------------------------------------------------- resolving a kit
local resolved = {}

-- Call after changing the tables above at run time (tests, a console).
function EZ.armorChanged() resolved = {} end

-- The numbers for a kit: its family's, with the kit's overrides on top. nil for a kit
-- that has no armor (another mod's uniform). A powered frame never has bulk.
function EZ.armorStats(kit)
    local s = resolved[kit]
    if s ~= nil then return s or nil end
    local family = EZ.KIT_ARMOR[kit]
    local base = family and EZ.ARMOR_FAMILIES[family]
    if not base then
        resolved[kit] = false
        return nil
    end
    s = { kit = kit, family = family }
    local over = EZ.ARMOR_OVERRIDES[kit] or {}
    for _, k in ipairs(STAT_KEYS) do
        if over[k] ~= nil then s[k] = over[k] else s[k] = base[k] end
    end
    if s.powered then s.bulk = 0 end
    resolved[kit] = s
    return s
end

-- A list of what is wrong with the tables (empty when all is well); used by the tests.
function EZ.validateArmor()
    local bad = {}
    local slowest, slowestFamily
    for family, f in pairs(EZ.ARMOR_FAMILIES) do
        for _, k in ipairs({ "protection", "durability", "speed", "bulk", "radiation", "anomaly" }) do
            if type(f[k]) ~= "number" then bad[#bad + 1] = family .. "." .. k .. " is not a number" end
        end
        if type(f.name) ~= "string" then bad[#bad + 1] = family .. " has no name" end
        if type(f.powered) ~= "boolean" then bad[#bad + 1] = family .. ".powered is not true/false" end
        if type(f.protection) == "number" and (f.protection < 0 or f.protection >= 1) then bad[#bad + 1] = family .. " protection outside 0..1" end
        if type(f.durability) == "number" and f.durability <= 0 then bad[#bad + 1] = family .. " durability must be above 0" end
        if type(f.speed) == "number" and (f.speed <= 0 or f.speed > 1) then bad[#bad + 1] = family .. " speed outside 0..1" end
        if type(f.bulk) == "number" and (f.bulk < 0 or f.bulk >= 1) then bad[#bad + 1] = family .. " bulk outside 0..1" end
        if f.powered and f.bulk ~= 0 then bad[#bad + 1] = family .. " is powered but has bulk" end
        if type(f.speed) == "number" and (not slowest or f.speed < slowest) then slowest, slowestFamily = f.speed, family end
    end
    for kit, family in pairs(EZ.KIT_ARMOR) do
        if not EZ.ARMOR_FAMILIES[family] then bad[#bad + 1] = kit .. " -> unknown family " .. tostring(family) end
        local s = EZ.armorStats(kit)
        if s and s.powered and s.bulk ~= 0 then bad[#bad + 1] = kit .. " is powered but has bulk" end
    end
    if slowestFamily and not EZ.ARMOR_FAMILIES[slowestFamily].powered then
        bad[#bad + 1] = "the slowest armor (" .. slowestFamily .. ") is not an exoskeleton"
    end
    return bad
end

-- ---------------------------------------------------------------- on a soldier
local function setting()
    local qm = rawget(_G, "QM")
    local s = qm and qm.settings and qm.settings["exclusion-zone"]
    local v = s and s.armor
    return v == nil or v == true or v == 1
end

-- Armor only counts in a Zone Skirmish.
local function active()
    return type(player) == "table" and player.ezSkirmish and setting()
end

-- The kit a soldier wears right now. 3FE makes sure he has a team first, so this
-- reads the same whichever side's view is showing.
local function kitOf(unit)
    if not EZ.kitFor then return nil end
    if T and unit.team == nil then T.teamOf(unit) end
    return EZ.kitFor(unit)
end

-- Returns the kit's numbers and the soldier's armor record, making the record the
-- first time. A change of kit (a Military promotion) or of the balance numbers keeps
-- the same FRACTION of condition: a new suit never comes back at full durability,
-- and a broken one stays broken.
local function armorOf(unit)
    if type(unit) ~= "table" or not active() then return nil end
    local kit = kitOf(unit)
    local s = kit and EZ.armorStats(kit)
    if not s then return nil end
    local a = unit.ezArmor
    if type(a) ~= "table" or type(a.dur) ~= "number" or type(a.max) ~= "number" or a.max <= 0 or a.dur ~= a.dur then
        a = { kit = kit, family = s.family, dur = s.durability, max = s.durability }
        unit.ezArmor = a
    elseif a.kit ~= kit or a.max ~= s.durability then
        if a.max ~= s.durability then a.dur = s.durability * math.max(0, math.min(1, a.dur / a.max)) end
        a.kit, a.family, a.max = kit, s.family, s.durability
    end
    return s, a
end

-- The whole picture, for a tooltip or a mod: nil when he wears nothing that counts.
function EZ.getArmor(unit)
    local s, a = armorOf(unit)
    if not s then return nil end
    local broken = a.dur <= 0
    return {
        kit = s.kit, family = s.family, name = s.name,
        protection = s.protection, effectiveProtection = broken and 0 or s.protection,
        durability = a.max, condition = a.dur, broken = broken,
        speed = s.speed, bulk = s.bulk, radiation = s.radiation, anomaly = s.anomaly, powered = s.powered,
    }
end

-- condition, durability (nil, nil without armor)
function EZ.getArmorCondition(unit)
    local s, a = armorOf(unit)
    if not s then return nil, nil end
    return a.dur, a.max
end

-- The share of each hit the armor takes now: 0 when broken or none.
function EZ.getArmorProtection(unit)
    local s, a = armorOf(unit)
    if not s or a.dur <= 0 then return 0 end
    return s.protection
end

-- The share of his combat skill taken off while he wears it (0.20 = 20%). A broken
-- suit is still worn, so it still weighs.
function EZ.getArmorBulk(unit)
    local s = armorOf(unit)
    return s and s.bulk or 0
end

-- Walking speed multiplier (1 without armor).
function EZ.getArmorSpeed(unit)
    local s = armorOf(unit)
    return s and s.speed or 1
end

-- His combat skill less the armor's bulk share, rounded to a whole point and never below
-- 1. His real skill (unit.skill) is never touched, so nothing can pile up and nothing is
-- lost for good.
function EZ.getEffectiveCombat(unit)
    local skill = type(unit) == "table" and unit.skill
    if type(skill) ~= "number" then return skill end
    local s = armorOf(unit)
    if not s or s.bulk <= 0 then return skill end
    return math.max(1, math.floor(skill * (1 - s.bulk) + 0.5))
end

-- Wears the armor out by `amount` (never below 0); returns how much it took.
function EZ.damageArmor(unit, amount)
    if type(amount) ~= "number" or amount ~= amount or amount <= 0 then return 0 end
    local s, a = armorOf(unit)
    if not s then return 0 end
    local taken = math.min(amount, a.dur)
    a.dur = a.dur - taken
    if a.dur < 1e-9 then a.dur = 0 end
    return taken
end

-- The one place a hit meets armor: returns the damage that gets through. The armor
-- takes `protection` of the hit, or what it has left. Called once per hit from the
-- game's own damage lines (qm.toml).
function EZ.armorHit(unit, damage)
    if type(damage) ~= "number" or damage ~= damage or damage <= 0 then return damage end
    if type(unit) == "table" and unit.dead == 1 then return damage end
    local s, a = armorOf(unit)
    if not s or a.dur <= 0 then return damage end
    local absorbed = math.min(damage * s.protection, a.dur)
    a.dur = a.dur - absorbed
    if a.dur < 1e-9 then a.dur = 0 end
    return damage - absorbed
end

-- ---------------------------------------------------------------- tooltip text
local GRAY, WHITE = { 0.75, 0.75, 0.75 }, { 1, 1, 1 }
local AMBER, RED = { 1, 0.78, 0.35 }, { 1, 0.38, 0.32 }

-- Lines for the soldier tooltip: each { label, value, colour }; nil when no armor.
function EZ.armorLines(unit)
    local s, a = armorOf(unit)
    if not s then return nil end
    local broken = a.dur <= 0
    local shown = broken and 0 or math.max(1, math.ceil(a.dur - 1e-9)) -- never 0 until it is broken
    local cond = string.format("%d/%d", shown, a.max)
    local condColour = WHITE
    if broken then cond, condColour = "BROKEN " .. cond, RED
    elseif a.dur / a.max < 0.34 then condColour = AMBER end
    return {
        { "Armor: ", s.name, WHITE },
        { "Condition: ", cond, condColour },
        { "Protection: ", math.floor(100 * (broken and 0 or s.protection) + 0.5) .. "%", broken and RED or WHITE },
        { "Movement: ", math.floor(100 * s.speed + 0.5) .. "%", WHITE },
        { "Bulk: ", (s.bulk > 0 and "-" or "") .. math.floor(100 * s.bulk + 0.5) .. "% CBT", WHITE },
    }
end
EZ.TOOLTIP_COLOURS = { label = GRAY }
