-- =========================================================
-- EXCLUSION ZONE: putting a faction's men on the field.
-- EZ.spawnSquad(factionId, x, y, n) makes n soldiers with the faction's
-- base soldier type (the game's own soldiers), puts them in the faction's 3FE
-- team and makes sure they are nobody's squad: some of the game's spawn
-- functions make a man one of yours in Classic and count him as a deploy,
-- which is undone here.
-- =========================================================
local EZ = exclusionZone

-- look -> function(x, y) that adds one soldier at the end of player.deployedTroops
local function german(x, y) spawnAxisTroops(x, y) end
local function last() return player.deployedTroops[#player.deployedTroops] end
EZ.LOOKS = {
    frenchie = function(x, y) createFrenchy(x, y) end,
    grunt    = function(x, y) createGrunt(x, y) end,
    gi       = function(x, y) createGI(x, y) end,
    german   = german,
    volks    = function(x, y) german(x, y); volksify(last()) end,
    jager    = function(x, y) german(x, y); jagerify(last()) end,
    vg       = function(x, y) german(x, y); grenify(last()) end,
}

local COUNTERS = { "mnb2vcDeploy", "mnb2Deployed", "mnb2DeployedTotal" }
local outfits = {
    institute = { "ezEcologists", "ezEcoSEVA", "ezSSP99M", "ezEcoSilver", "ezEcoAmber" },
    contractors = { "ezMercSunrise", "ezMercBerill", "ezMercenaries", "ezMercSkat", "ezNighthunter" },
    bandits = { "ezBandits", "ezTrenchCoat", "ezLootedSkat" },
    clearSky = { "ezCS2", "ezCS3a", "ezCS3b", "ezCS1", "ezClearSky", "ezCS12p" },
    wardens = { "ezDuty", "ezDutyBerill", "ezDutyBulat", "ezDutyExo", "ezIBAz" },
    openSky = { "ezWind", "ezGuardian", "ezFreedomSkat", "ezFreedomExo", "ezFreedom" },
    choir = { "ezMonolith", "ezMonolithScientific", "ezMonolithSkat", "ezMonolithExo" },
}

-- Returns the list of soldiers made (fewer than n if the game refused some).
function EZ.spawnSquad(factionId, x, y, n)
    local f = assert(EZ.faction(factionId), "exclusion-zone: unknown faction " .. tostring(factionId))
    local make = assert(EZ.LOOKS[f.look], "exclusion-zone: unknown look " .. tostring(f.look))
    local saved = {}
    for _, k in ipairs(COUNTERS) do saved[k] = player[k] end
    local men = {}
    for i = 1, n or 4 do
        local before = #player.deployedTroops
        make(x + randNbr(60) - 30, y + (i - 1) * 45)
        local d = player.deployedTroops[#player.deployedTroops]
        if #player.deployedTroops > before and d then
            d.playerControlled = 0
            d.announced = 1
            d.ezFaction = f.id
            local rotation = outfits[f.id]
            if rotation then d.ezKit = rotation[#men % #rotation + 1] end
            if threeFE and threeFE.teams[f.id] then threeFE.setTeam(d, f.id) end
            men[#men + 1] = d
        end
    end
    for _, k in ipairs(COUNTERS) do player[k] = saved[k] end
    return men
end
