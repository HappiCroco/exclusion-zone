-- =========================================================
-- EXCLUSION ZONE: the factions and who fights whom.
-- S.T.A.L.K.E.R. display names. Keep the original ids for saves and 3FE.
-- Each faction becomes a 3FE team
-- (../3fe/DESIGN.md): `role` is the game's behaviour set it uses by default
-- ("allied" = the defender's, "axis" = the attacker's German AI), `look` is the
-- base soldier used for spawning, independent of the armor drawn over it
-- (see script_spawn.lua, LOOKS).
-- =========================================================
exclusionZone = exclusionZone or {}
local EZ = exclusionZone

EZ.FACTIONS = {
    { id = "drifters",    name = "Loners",      role = "allied", look = "frenchie",
      text = "Lone scavengers who live off the Zone. Wary of everyone, loyal to whoever pays." },
    { id = "wardens",     name = "Duty",        role = "allied", look = "grunt",
      text = "A sworn order that wants the Zone sealed for good. Disciplined, heavily armed." },
    { id = "openSky",     name = "Freedom",     role = "axis",   look = "gi",
      text = "They want the Zone open to all and fight Duty to keep it that way." },
    { id = "cordon",      name = "Military",    role = "axis",   look = "german",
      text = "State troops holding the perimeter. Shoot first, ask nobody." },
    { id = "bandits",     name = "Bandits",     role = "axis",   look = "volks",
      text = "Raiders and deserters who rob whoever is weaker." },
    { id = "institute",   name = "Ecologists",  role = "allied", look = "grunt",
      text = "Scientists and their hired guards. Neutral, but they defend their labs." },
    { id = "contractors", name = "Mercenaries", role = "axis",   look = "jager",
      text = "Mercenaries on secret contracts. Nobody knows who hires them." },
    { id = "choir",       name = "Monolith",    role = "axis",   look = "vg",
      text = "Fanatics who guard the heart of the Zone against all intruders." },
    { id = "clearSky",    name = "Clear Sky",   role = "allied", look = "gi",
      text = "Field researchers who work out of the swamps and study the Zone." },
}

-- Relations that differ from each faction's default ("hostile" unless set in DEFAULTS).
-- friend / neutral / hostile, both ways. Neutral = left alone until made hostile.
EZ.DEFAULTS = { drifters = "neutral", institute = "neutral", clearSky = "neutral" }
EZ.RELATIONS = {
    { "drifters", "wardens", "neutral" },
    { "drifters", "openSky", "neutral" },
    { "drifters", "institute", "friend" },
    { "drifters", "bandits", "hostile" },
    { "drifters", "cordon", "hostile" },
    { "drifters", "choir", "hostile" },
    { "wardens", "openSky", "hostile" },
    { "wardens", "institute", "friend" },
    { "openSky", "institute", "neutral" },
    { "institute", "bandits", "hostile" },
    { "institute", "choir", "hostile" },
    { "institute", "cordon", "neutral" },
    { "contractors", "cordon", "neutral" },
    { "clearSky", "institute", "friend" },
    { "clearSky", "wardens", "neutral" },
    { "clearSky", "openSky", "neutral" },
}

function EZ.faction(id)
    for _, f in ipairs(EZ.FACTIONS) do
        if f.id == id then return f end
    end
    return nil
end

-- Registers every faction and relation with 3FE. Called at load; teams with no
-- units on the field cost nothing (3FE only counts teams that are present).
function EZ.register()
    local T = rawget(_G, "threeFE")
    if type(T) ~= "table" then
        print("[exclusion-zone] 3FE (mod 3fe) is not loaded: the factions are off")
        return false
    end
    for _, f in ipairs(EZ.FACTIONS) do
        T.addTeam({ id = f.id, name = f.name, role = f.role, default = EZ.DEFAULTS[f.id] or "hostile" })
    end
    for _, r in ipairs(EZ.RELATIONS) do
        T.setRelation(r[1], r[2], r[3])
    end
    return true
end

EZ.register()
