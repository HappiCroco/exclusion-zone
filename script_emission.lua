-- =========================================================
-- EXCLUSION ZONE: emissions (Zone Skirmish only).
-- Every few waves the Zone blows: a siren, a 60 s countdown on screen, the
-- sky turning red, then a blast that kills everyone still in the open, of
-- every faction. Men inside a building or a bunker (the game's own
-- insideBuilding / insideBunker, the same shelter that stops air bursts) live.
-- Germans and camps don't look for cover: a wave caught in the open is wiped.
-- State lives in the Classic save (player.ez*), so a resumed match keeps its clock.
-- =========================================================
local EZ = exclusionZone

EZ.EMISSION = {
    firstWave = { 6, 10 },  -- the first emission comes after a wave in this range
    every = { 8, 15 },      -- then again this many waves later
    warning = 60,           -- seconds from the siren to the blast
    rumble = 12,            -- the last seconds shake the screen
    flash = 3,              -- seconds the blast's flash takes to fade
}

local function on()
    local qm = rawget(_G, "QM")
    local s = qm and qm.settings and qm.settings["exclusion-zone"]
    local v = s and s.emissions
    return v == nil or v == true or v == 1
end

local function roll(range) return range[1] + randNbr(range[2] - range[1] + 1) - 1 end

local function inBattle()
    return type(player) == "table" and player.ezSkirmish and player.gameType == 1 and player.gameState == 0
end

local function play(name, pitch, volume)
    local src = rawget(_G, name)
    if not src or not src.clone then return end
    local s = src:clone()
    if pitch then s:setPitch(pitch) end
    if volume then s:setVolume(volume) end
    s:play()
end

-- A new skirmish starts its own clock; a finished one leaves nothing in the Classic save.
function EZ.emissionReset()
    if type(player) ~= "table" then return end
    player.ezNextEmission, player.ezEmissionClock, player.ezEmissionSiren, player.ezEmissionFlash = nil, nil, nil, nil
end

function EZ.sheltered(unit)
    return insideBuilding(unit) == true or insideBunker(unit) == true
end

-- The blast: everyone alive and in the open dies (the game's infantry update
-- then runs its death). Returns how many died, and how many of them were yours.
function EZ.emissionBlast()
    local dead, yours = 0, 0
    for _, d in ipairs(player.deployedTroops) do
        if d.dead ~= 1 and (d.health or 0) > 0 and not EZ.sheltered(d) then
            d.health = 0
            dead = dead + 1
            if d.playerControlled == 1 then yours = yours + 1 end
        end
    end
    play("v1ExplosionSound", 0.55, 1)
    play("v1ExplosionSound", 0.4, 1)
    screenShake = 25
    player.ezEmissionFlash = EZ.EMISSION.flash
    return dead, yours
end

local function siren()
    play("genericAlarm", 0.85, 1)
end

local function startWarning()
    player.ezEmissionClock = EZ.EMISSION.warning
    player.ezEmissionSiren = 3 -- sirens left: now, at 30 s and at 10 s
    siren()
    player.ezEmissionSiren = 2
    anounceStuff("EMISSION! Get your men inside a building or a bunker. Anyone in the open dies in " .. EZ.EMISSION.warning .. " s.")
end

-- Once a frame in battle (love.update below).
function EZ.emissionUpdate(dt)
    if not inBattle() or not on() then return end
    if player.ezEmissionFlash and player.ezEmissionFlash > 0 then
        player.ezEmissionFlash = math.max(0, player.ezEmissionFlash - dt)
    end
    local wave = player.currentWave or 0
    if not player.ezNextEmission then
        player.ezNextEmission = wave + roll(EZ.EMISSION.firstWave)
    end
    local clock = player.ezEmissionClock
    if not clock then
        if wave >= player.ezNextEmission then startWarning() end
        return
    end
    clock = clock - dt
    if player.ezEmissionSiren == 2 and clock <= 30 then siren(); player.ezEmissionSiren = 1 end
    if player.ezEmissionSiren == 1 and clock <= 10 then siren(); player.ezEmissionSiren = 0 end
    if clock <= EZ.EMISSION.rumble then
        screenShake = math.max(screenShake or 0, 2 + 6 * (1 - clock / EZ.EMISSION.rumble))
    end
    if clock > 0 then
        player.ezEmissionClock = clock
        return
    end
    player.ezEmissionClock = nil
    player.ezNextEmission = wave + roll(EZ.EMISSION.every)
    local dead, yours = EZ.emissionBlast()
    if dead == 0 then
        anounceStuff("The emission passed. Nobody was caught in the open.")
    else
        anounceStuff(string.format("The emission passed. %d caught in the open died%s.", dead,
            yours > 0 and string.format(", %d of them yours", yours) or ""))
    end
end

local vanillaUpdate = love.update
function love.update(dt, ...)
    local results = { vanillaUpdate(dt, ...) }
    if (rawget(_G, "pause") or 0) == 0 and dt and dt < 0.7 then EZ.emissionUpdate(dt) end
    return unpack(results)
end

-- ---------------------------------------------------------------- on screen
local function outlined(text, x, y, w, r, g, b, a)
    local lg = love.graphics
    lg.setColor(0, 0, 0, a)
    for _, o in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }) do
        lg.printf(text, x + o[1], y + o[2], w, "center")
    end
    lg.setColor(r, g, b, a)
    lg.printf(text, x, y, w, "center")
end

function EZ.emissionDraw()
    if not inBattle() or not on() then return end
    local clock, flash = player.ezEmissionClock, player.ezEmissionFlash or 0
    if not clock and flash <= 0 then return end
    local lg = love.graphics
    local w, h = lg.getDimensions()
    lg.push("all")
    lg.origin()
    if clock then
        -- the sky reddens as the blast nears
        local t = 1 - clock / EZ.EMISSION.warning
        lg.setColor(0.55, 0.05, 0.02, 0.05 + 0.3 * t * t)
        lg.rectangle("fill", 0, 0, w, h)
        lg.setFont(bigFont or lg.getFont())
        local pulse = 0.75 + 0.25 * math.sin(love.timer.getTime() * 6)
        outlined(string.format("EMISSION IN %d s: GET INSIDE", math.ceil(clock)), 0, 70, w, 1, 0.35 * pulse, 0.2, 1)
    end
    if flash > 0 then
        lg.setColor(1, 0.85, 0.8, math.min(1, flash / EZ.EMISSION.flash))
        lg.rectangle("fill", 0, 0, w, h)
    end
    lg.pop()
end

local vanillaDraw = love.draw
function love.draw(...)
    local results = { vanillaDraw(...) }
    EZ.emissionDraw()
    return unpack(results)
end
