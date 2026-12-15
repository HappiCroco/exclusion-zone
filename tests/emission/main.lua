-- Emissions:  lovec tests/emission
-- Loads script_emission.lua with stand-ins for the game (love.update, the shelter
-- checks, the sounds) and runs a skirmish clock: schedule, siren, pause, countdown,
-- the blast (who dies, who is spared), the next schedule, the option and the reset.
local BASE = (love.filesystem.getSource():gsub("[/\\]+$", "")) .. "/../../"

function love.load()
    local ok = true
    local function check(c, m) if not c then ok = false; print("FAIL " .. m) end end

    -- the game, as stand-ins
    local frames = 0
    local function gameUpdate() frames = frames + 1 end
    local realUpdate = love.update
    love.update = gameUpdate
    love.draw = function() end
    function randNbr(n) return math.random(n) end
    local said = {}
    function anounceStuff(text) said[#said + 1] = text end
    function insideBuilding(d) return d.inHouse == true end
    function insideBunker(d) return d.inBunker == true end
    local played = {}
    local function sound(name)
        return { clone = function()
            return { setPitch = function() end, setVolume = function() end,
                play = function() played[name] = (played[name] or 0) + 1 end }
        end }
    end
    genericAlarm, v1ExplosionSound = sound("siren"), sound("blast")
    pause, screenShake = 0, 0

    exclusionZone = {}
    assert(loadfile(BASE .. "script_emission.lua"))()
    local EZ = exclusionZone
    local function tick(seconds, step)
        step = step or 0.1
        for _ = 1, math.floor(seconds / step + 0.5) do love.update(step) end
    end

    local function man(t) t.health = t.health or 100; t.dead = t.dead or 0; t.playerControlled = t.playerControlled or 0; return t end
    player = { gameType = 1, gameState = 0, currentWave = 0, deployedTroops = {} }

    -- 1. not a skirmish: nothing at all
    tick(1)
    check(frames == 10, "the game's update must still run: " .. frames)
    check(player.ezNextEmission == nil, "scheduled outside a skirmish")

    -- 2. a skirmish schedules the first emission within its range
    player.ezSkirmish = true
    tick(0.1)
    local first = player.ezNextEmission
    check(first and first >= EZ.EMISSION.firstWave[1] and first <= EZ.EMISSION.firstWave[2], "first emission at wave " .. tostring(first))
    tick(5)
    check(player.ezEmissionClock == nil, "warning before its wave")

    -- 3. its wave comes: siren, briefing, 60 s clock
    player.currentWave = first
    tick(0.1)
    check(player.ezEmissionClock and player.ezEmissionClock > 59, "clock " .. tostring(player.ezEmissionClock))
    check(played.siren == 1, "first siren " .. tostring(played.siren))
    check(said[#said]:find("EMISSION") ~= nil, "no warning line")

    -- 4. paused: the clock stops
    local before = player.ezEmissionClock
    pause = 1
    tick(5)
    check(player.ezEmissionClock == before, "clock ran while paused")
    pause = 0

    -- 5. sirens at 30 s and 10 s, rumble at the end
    tick(31)
    check(played.siren == 2, "siren at 30 s: " .. tostring(played.siren))
    tick(20)
    check(played.siren == 3, "siren at 10 s: " .. tostring(played.siren))
    check(screenShake > 0, "no rumble")

    -- 6. the blast
    player.deployedTroops = {
        man({ name = "yoursOut", playerControlled = 1 }),
        man({ name = "yoursIn", playerControlled = 1, inHouse = true }),
        man({ name = "germanOut" }),
        man({ name = "banditBunker", inBunker = true }),
        man({ name = "downedOut", health = 5 }),
        man({ name = "corpse", health = 0, dead = 1 }),
    }
    tick(10)
    check(player.ezEmissionClock == nil, "clock left after the blast")
    local h = {}
    for _, d in ipairs(player.deployedTroops) do h[d.name] = d.health end
    check(h.yoursOut == 0 and h.germanOut == 0 and h.downedOut == 0, "the open: " .. h.yoursOut .. "/" .. h.germanOut .. "/" .. h.downedOut)
    check(h.yoursIn == 100 and h.banditBunker == 100, "the sheltered were hurt")
    check(played.blast == 2, "blast sound " .. tostring(played.blast))
    check(said[#said]:find("3 caught in the open died, 1 of them yours", 1, true) ~= nil, "after line: " .. said[#said])
    local nextOne = player.ezNextEmission - player.currentWave
    check(nextOne >= EZ.EMISSION.every[1] and nextOne <= EZ.EMISSION.every[2], "next emission in " .. nextOne .. " waves")
    check(player.ezEmissionFlash and player.ezEmissionFlash > 0, "no flash")
    tick(EZ.EMISSION.flash + 0.5)
    check(player.ezEmissionFlash == 0, "flash never faded")

    -- 7. option off: no warning even on its wave
    QM = { settings = { ["exclusion-zone"] = { emissions = false } } }
    player.currentWave = player.ezNextEmission
    tick(1)
    check(player.ezEmissionClock == nil, "warning with the option off")
    QM = nil

    -- 8. reset: a new skirmish starts clean
    EZ.emissionReset()
    check(player.ezNextEmission == nil and player.ezEmissionClock == nil and player.ezEmissionFlash == nil, "reset left state")

    love.update = realUpdate
    print(ok and "Emissions: all checks passed" or "Emissions: FAILED")
    love.event.quit(ok and 0 or 1)
end
