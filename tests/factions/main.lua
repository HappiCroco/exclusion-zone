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

    -- 5. Main menu next to another mod, live QM setting and co-op guard.
    package.preload["msEngine/exclusion-zone"] = assert(loadfile(BASE .. "qm/msEngine.lua"))
    require("msEngine/exclusion-zone")
    assert(loadfile(BASE .. "script_look.lua"))()
    assert(loadfile(BASE .. "script_skirmish.lua"))()
    local lastText, mx, my
    local function noop() end
    bigFont = { getWidth = function(_, text) return #text * 10 end }
    nonoFont = { getHeight = function() return 14 end, getWidth = function(_, text) return #text * 6 end }
    love.graphics = { push = noop, pop = noop, setColor = noop, setFont = noop, rectangle = noop,
        print = function(text)
            if type(text) == "table" then -- coloured text: { colour, string, colour, string }
                local plain = {}
                for _, part in ipairs(text) do if type(part) == "string" then plain[#plain + 1] = part end end
                text = table.concat(plain)
            end
            lastText = text
        end }
    love.mouse.getPosition = function() return mx, my end
    Button = { new = function(x, y, w, h, label, status, hover, text)
        return { X = x, Y = y, width = w, height = h, label = label, mouseOverText = text }
    end }
    menuPage, buttons = 1, { { X = 310, Y = 686, width = 130 } }
    QM = { settings = { ["exclusion-zone"] = { skirmishButton = false } } }
    EZ.menuButtons()
    check(#buttons == 1, "hidden button")
    QM.settings["exclusion-zone"].skirmishButton = nil
    EZ.menuButtons()
    local button = buttons[2]
    check(button.X > 440 and button.mouseOverText:find("Classic save"), "menu placement and save warning")
    mx, my = button.X + 2, button.Y + 2
    EZ.drawMenu()
    check(lastText == "Zone Skirmish", "button label")
    local click = _G[button.label .. "Button"]
    local loads, briefings = 0, 0
    function anounceStuff(text)
        check(text:find("Loners") and text:find("Military"), "briefing names")
        briefings = briefings + 1
    end
    function preMNB2Admin()
        EZ.resume() -- qm.toml
        if player.ui_gameStarted == 0 then
            player.deployedTroops = {}
            for i = 1, 4 do add("allied", "rifle", 300, 200 + i * 50).playerControlled = 1 end
            spawnAxisTroops(5000, 200)
        end
        player.gameState, player.ui_gameStarted = 0, 1
    end
    function menu_classicButton()
        loads = loads + 1
        if player.ui_gameStarted == 1 then preMNB2Admin() end
    end
    mnbCoop = { net = { role = "host" } }
    click()
    check(loads == 0, "single player only")
    mnbCoop = nil

    -- 6. Already playing Classic, then a fresh skirmish and a later wave.
    player.ui_gameStarted = 1
    click()
    check(#player.deployedTroops == 4 and not player.ezSkirmish and T.playerTeam == "allied", "Classic resume")
    player.ui_gameStarted = 0
    click()
    local troops = player.deployedTroops
    check(player.ezSkirmish and briefings == 1 and player.mnb2SubGame == 0 and player.mnb2Hardcore == 0, "start")
    check(troops[1].team == "drifters" and troops[5].team == "cordon", "starting teams")
    check(EZ.kitFor(troops[1]) == "ezSunrise" and EZ.kitFor(troops[2]) == "ezSEVA"
        and EZ.kitFor(troops[3]) == "ezExo" and EZ.kitFor(troops[4]) == "ezSunrise", "starting armor")
    for _, faction in ipairs(EZ.FACTIONS) do
        check(soldierKits[EZ.kitFor({ team = faction.id })], "missing kit for " .. faction.name)
    end
    check(EZ.kitFor(troops[5]) == "ezSoldier" and not troops[5].modularVariant, "Military can still be promoted")
    local promoted = {team="cordon", tag="axis"}
    check(EZ.kitFor(promoted) == "ezSoldier", "regular uniform")
    promoted.tag = "jager"
    check(EZ.kitFor(promoted) == "ezBerill", "specialist uniform")
    promoted.tag = "officer"
    check(EZ.kitFor(promoted) == "ezBulat", "officer uniform")
    promoted.ezKit = "ezMilitary"
    check(EZ.kitFor(promoted) == "ezMilitary", "explicit exoskeleton")
    check(EZ.kitFor({team="bandits", tag="ss"}) == "ezBandits", "Military leaked to another faction")
    check(EZ.kitFor({ team = "cordon", modularVariant = "stoss" }) == "stoss", "another mod's uniform")
    spawnAxisTroops(1050, 300)
    infantryUpdate()
    check(troops[#troops].team == "cordon" and not troops[#troops].patrolTimer, "Military wave")
    local counts, first = {}, {}
    for _, d in ipairs(troops) do
        if d.ezCamp then
            counts[d.team] = (counts[d.team] or 0) + 1
            first[d.team] = first[d.team] or d
            check(d.playerControlled == 0 and d.patrolTimer >= 3, "camp orders " .. d.team)
        end
    end
    check(counts.bandits == 3 and counts.wardens == 4 and counts.openSky == 4 and counts.institute == 3, "camp sizes")
    check(first.bandits.x < first.wardens.x and first.wardens.x < first.openSky.x and first.openSky.x < first.institute.x,
        "camp order")
    check(first.wardens.rotation == math.rad(270) and first.openSky.rotation == math.rad(90), "facing")
    check(seen.wardens.openSky and seen.openSky.wardens and not seen.wardens[troops[1].name], "middle fight")
    check(player.mnb2vcDeploy == 4 and player.mnb2Deployed == 4 and player.mnb2DeployedTotal == 4, "deploys")
    function alliedFrontLine2() return 100 end
    function bridgeClearCheck() return 300 end
    check(EZ.frontLine() == 300, "Ecologists moved the front")

    -- 7. Faction labels respect world coordinates and spotting.
    player.screenx, player.screeny = 200, 10
    function convertedId(id) return id == troops[1].id and 1 or -1 end
    mouseOverId, mouseOverId2 = troops[1].id, -99
    EZ.drawFaction()
    check(lastText == "Faction: Loners", "allied card")
    local b = first.bandits
    mouseOverId, mx, my, b.dead = -99, b.x - 200, b.y - 10, 0
    EZ.drawFaction()
    check(lastText == "Faction: Bandits", "spotted enemy")
    lastText, b.flagged = nil, 0
    EZ.drawFaction()
    check(not lastText, "unspotted enemy")

    -- 8. Options switches profiles. Resume through vanilla Classic with cold 3FE caches.
    local saved = player
    player = {}
    menuPage = 8
    EZ.menuButtons()
    check(T.playerTeam == "allied" and saved.ezSkirmish, "leave to options")
    T.present = {}
    player = saved
    menu_classicButton()
    check(T.present.wardens and T.present.openSky and T.playerTeam == "drifters", "resume roster")
    click()
    check(#troops == 20 and briefings == 1, "duplicated skirmish")
    EZ.finish() -- postMNB2Mission
    check(not player.ezSkirmish and T.defaultTeam.axis == "axis" and T.playerTeam == "allied", "end")
    player.ui_gameStarted = 0
    preMNB2Admin()
    infantryUpdate()
    check(player.deployedTroops[1].team == "allied" and player.deployedTroops[5].team == "axis", "next Classic")
    mouseOverId = player.deployedTroops[1].id
    EZ.drawFaction()
    check(not lastText, "label after skirmish")

    for team, expected in pairs({
        institute = {"ezEcologists","ezEcoSEVA","ezSSP99M","ezEcoSilver","ezEcoAmber","ezEcologists"},
        contractors = {"ezMercSunrise", "ezMercBerill", "ezMercenaries", "ezMercSkat", "ezNighthunter", "ezMercSunrise"},
        bandits = {"ezBandits", "ezTrenchCoat", "ezLootedSkat"},
        clearSky = {"ezCS2", "ezCS3a", "ezCS3b", "ezCS1", "ezClearSky", "ezCS12p", "ezCS2"},
        choir = {"ezMonolith", "ezMonolithScientific", "ezMonolithSkat", "ezMonolithExo"},
        openSky = {"ezWind","ezGuardian","ezFreedomSkat","ezFreedomExo","ezFreedom","ezWind"},
        wardens = {"ezDuty","ezDutyBerill","ezDutyBulat","ezDutyExo","ezIBAz"},
    }) do
        local squad = EZ.spawnSquad(team, 900, 250, #expected)
        for i, name in ipairs(expected) do
            check(EZ.kitFor(squad[i]) == name and soldierKits[name], "outfit " .. name)
        end
    end
    check(EZ.kitFor({team="bandits", ezKit="ezCS1"}) == "ezBandits", "foreign uniform")
    check(EZ.kitFor({team="cordon", tag="fj", ezKit="ezMercBerill"}) == "ezBerill", "Military Berill")

    print(ok and "Exclusion Zone factions: all checks passed" or "Exclusion Zone factions: FAILED")
    love.event.quit(ok and 0 or 1)
end
