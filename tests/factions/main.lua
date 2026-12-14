-- Exclusion Zone factions on 3FE:  lovec tests/factions
-- Loads 3FE from the sibling repository (../3fe), then our factions and spawn
-- helper, with small stand-ins for the game's spawn functions and its infantry
-- loop (with the line 3FE's qm.toml adds), and checks who would fight whom using
-- a check written like the game's own "faction == 'axis'" tests.
local BASE = (love.filesystem.getSource():gsub("[/\\]+$", "")) .. "/../../"
local FE = BASE .. "../3fe/"

function love.load()
    local ok = true
    local function check(c, m) if not c then ok = false; print("FAIL " .. m) end end

    -- the game functions 3FE wraps, as stubs
    local seen = {}
    local function literalTargets(d)
        local out = {}
        for _, o in ipairs(player.deployedTroops) do
            if o ~= d and ((d.faction == "axis" and o.faction == "allied")
                or (d.faction == "allied" and o.faction == "axis")) then
                out[o.ezFaction or o.name] = true
            end
        end
        return out
    end
    function infantryUpdate()
        for i = 1, #player.deployedTroops, 1 do
            if threeFE then threeFE.turn(player.deployedTroops[i]) end -- 3FE's qm.toml line
            local d = player.deployedTroops[i]
            seen[d.ezFaction or d.name] = literalTargets(d)
        end
    end
    function vehicleUpdate() end
    for _, n in ipairs({ "soldierHit", "soldierHit2", "soldierMissed", "soldierMissed2", "death", "gib", "dropLoot", "vehicleHitBySmallArms" }) do
        _G[n] = function() end
    end
    assert(loadfile(FE .. "script_threeFE.lua"))()
    assert(loadfile(FE .. "script_victims.lua"))()

    -- the game's spawn functions, as stand-ins (Frenchies become your men in Classic, like the game's)
    function randNbr(n) return math.random(n) end
    local nextId = 0
    local function add(word, tag, x, y)
        nextId = nextId + 1
        local d = { id = nextId, name = tag .. nextId, faction = word, tag = tag, x = x, y = y, health = 100, playerControlled = 0 }
        player.deployedTroops[#player.deployedTroops + 1] = d
        return d
    end
    function createFrenchy(x, y)
        local d = add("allied", "french", x, y)
        d.playerControlled = 1
        player.mnb2vcDeploy = player.mnb2vcDeploy + 1
        player.mnb2Deployed = player.mnb2Deployed + 1
        player.mnb2DeployedTotal = player.mnb2DeployedTotal + 1
    end
    function createGrunt(x, y) add("allied", "grunt", x, y) end
    function createGI(x, y) add("allied", "allied", x, y) end
    function spawnAxisTroops(x, y) add("axis", "axis", x, y) end
    function volksify(d) d.tag = "volks" end
    function jagerify(d) d.tag = "jager" end
    function grenify(d) d.tag = "vg" end

    player = { gameType = 1, deployedTroops = {}, deployedVehicles = {}, mnb2vcDeploy = 4, mnb2Deployed = 4, mnb2DeployedTotal = 4 }
    assert(loadfile(BASE .. "script_factions.lua"))()
    assert(loadfile(BASE .. "script_spawn.lua"))()
    local EZ, T = exclusionZone, threeFE

    -- 1. every faction is a 3FE team with its role, and every look can be made
    for _, f in ipairs(EZ.FACTIONS) do
        check(T.teams[f.id] and T.teams[f.id].role == f.role, "team " .. f.id)
        check(EZ.LOOKS[f.look] ~= nil, "look " .. f.look .. " of " .. f.id)
    end

    -- 2. relations, both ways
    for _, r in ipairs(EZ.RELATIONS) do
        check(T.relation(r[1], r[2]) == r[3] and T.relation(r[2], r[1]) == r[3], "relation " .. r[1] .. "/" .. r[2])
    end
    check(T.relation("cordon", "bandits") == "hostile", "default hostile")
    check(T.friendly("drifters", "wardens"), "neutral counts as friendly")

    -- 3. every faction spawns: right team and look, nobody's squad, no deploy counted
    for _, f in ipairs(EZ.FACTIONS) do
        local men = EZ.spawnSquad(f.id, 1000, 200, 2)
        check(#men == 2, f.id .. ": " .. #men .. " men")
        for _, d in ipairs(men) do
            check(d.team == f.id and d.playerControlled == 0, f.id .. ": team " .. tostring(d.team) .. ", pc " .. tostring(d.playerControlled))
        end
    end
    check(player.mnb2vcDeploy == 4 and player.mnb2Deployed == 4 and player.mnb2DeployedTotal == 4, "spawns counted as deploys")

    -- 4. a four-way meeting: who each one would shoot
    player.deployedTroops = {}
    for _, id in ipairs({ "drifters", "wardens", "openSky", "bandits" }) do EZ.spawnSquad(id, 800, 200, 1) end
    infantryUpdate()
    local function targets(id)
        local list = {}
        for n in pairs(seen[id]) do list[#list + 1] = n end
        table.sort(list)
        return table.concat(list, ",")
    end
    check(targets("drifters") == "bandits", "drifters shoot " .. targets("drifters"))
    check(targets("wardens") == "bandits,openSky", "wardens shoot " .. targets("wardens"))
    check(targets("openSky") == "bandits,wardens", "open sky shoots " .. targets("openSky"))
    check(targets("bandits") == "drifters,openSky,wardens", "bandits shoot " .. targets("bandits"))

    print(ok and "Exclusion Zone factions: all checks passed" or "Exclusion Zone factions: FAILED")
    love.event.quit(ok and 0 or 1)
end
