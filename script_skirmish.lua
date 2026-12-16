local EZ, T = exclusionZone, rawget(_G, "threeFE")
if not T then return end

local uniforms = {
    drifters = "ezSunrise", wardens = "ezDuty", openSky = "ezFreedom",
    bandits = "ezBandits", institute = "ezEcologists", cordon = "ezSoldier",
    contractors = "ezMercenaries", choir = "ezMonolith", clearSky = "ezCS2",
}

local alternatives = {
    institute = {ezEcoSEVA=true, ezSSP99M=true, ezEcoSilver=true, ezEcoAmber=true},
    contractors = {ezMercSunrise=true, ezMercBerill=true, ezMercSkat=true, ezNighthunter=true},
    cordon = {ezSoldier=true, ezBerill=true, ezBulat=true, ezMilitary=true},
    drifters = {ezSunrise=true, ezSEVA=true, ezExo=true},
    wardens = {ezDutyBerill=true, ezDutyBulat=true, ezDutyExo=true, ezIBAz=true},
    choir = {ezMonolithScientific=true, ezMonolithExo=true, ezMonolithSkat=true},
    bandits = {ezTrenchCoat=true, ezLootedSkat=true},
    openSky = {ezFreedomSkat=true, ezWind=true, ezGuardian=true, ezFreedomExo=true},
    clearSky = {ezCS1=true, ezCS3a=true, ezCS3b=true, ezClearSky=true, ezCS12p=true},
}

-- Resolve on draw so Classic's later promotions also change the uniform.
local militaryKits = {
    fj="ezBerill", jager="ezBerill", luft="ezBerill", feld="ezBerill",
    ss="ezBulat", officer="ezBulat",
}

function EZ.kitFor(unit)
    if unit.modularVariant then return unit.modularVariant end
    local team = unit.team or T.defaultTeam[unit.faction]
    if alternatives[team] and alternatives[team][unit.ezKit] then return unit.ezKit end
    if team == "cordon" and militaryKits[unit.tag] then return militaryKits[unit.tag] end
    return uniforms[team]
end

-- The engine protects units with modularVariant from Classic promotions.
-- Pass the kit only to the renderer, leaving the actual unit eligible.
local vanillaVariantFrame = modularSoldiers.variantFrame
local drawable = {}
function modularSoldiers.variantFrame(unit, ...)
    if unit and not unit.modularVariant and player and player.ezSkirmish then
        local kit = EZ.kitFor(unit)
        if kit then
            -- drawFiles asks for the same image up to seven times per frame.
            drawable.modularVariant, drawable.state = kit, unit.state
            return vanillaVariantFrame(drawable, ...)
        end
    end
    return vanillaVariantFrame(unit, ...)
end

local camps = {
    -- team, x, first y, size, facing (the Classic field ends at 12600)
    { "bandits",     850, 285, 3,  90 },
    { "wardens",    6000, 265, 4, 270 },
    { "openSky",    6510, 265, 4,  90 },
    { "institute",  9100, 365, 3, 270 },
}

-- Both patrol AIs check this timer before moving. They can still aim and fire.
T.onTurn(function(unit)
    if unit.ezCamp and player.ezSkirmish and unit.health > 10 then
        unit.patrolTimer = math.max(3, unit.patrolTimer or 0)
    end
end)

local function setUpCamps()
    for _, camp in ipairs(camps) do
        local team, x, y, size, facing = unpack(camp)
        for _, unit in ipairs(EZ.spawnSquad(team, x, y, size)) do
            unit.ezCamp = true
            unit.rotation = math.rad(facing)
            if team == "bandits" then unit.flagged = 10 end
        end
    end
end

-- Only the marker and unit fields go into the Classic save. 3FE's roster
-- lives in memory, so a reload must mark the surviving teams present again.
local active
local function enter()
    active = true
    T.setMatch("drifters", "cordon")
    for _, list in ipairs({ player.deployedTroops, player.deployedVehicles }) do
        for _, unit in ipairs(list) do
            if unit.team and T.teams[unit.team] then T.setTeam(unit, unit.team) end
        end
    end
    T.world()
end

function EZ.finish()
    if not active then return end
    player.ezSkirmish = nil
    if EZ.emissionReset then EZ.emissionReset() end
    active = false
    T.setMatch("allied", "axis")
end

function EZ.resume()
    if player.ezSkirmish and player.ui_gameStarted == 1 then
        enter()
    end
end

-- In the world view Classic would put the first wave beyond the Ecologists.
-- Use its player-only checks, giving spotted soldiers priority as usual.
function EZ.frontLine()
    local spotted = alliedFrontLine2()
    if spotted > 100 then return spotted end
    return bridgeClearCheck()
end

local function start()
    menu_classicButton()
    -- Classic resumes any live battle itself, including saved skirmishes.
    if player.ui_gameStarted ~= 0 then return end
    player.mnb2SubGame, player.mnb2Hardcore = 0, 0
    preMNB2Admin()
    if player.gameState ~= 0 then error("Classic did not start") end
    player.ezSkirmish = true
    if EZ.emissionReset then EZ.emissionReset() end
    enter()
    local squad = { "ezSunrise", "ezSEVA", "ezExo", "ezSunrise" }
    local i = 1
    for _, unit in ipairs(player.deployedTroops) do
        if unit.team == "drifters" and unit.playerControlled == 1 then
            unit.ezKit = squad[i]
            i = i + 1
        end
    end
    setUpCamps()
    anounceStuff("Loners, hold against the Military. Bandits ahead!")
end

function zoneSkirmishButton()
    local net = mnbCoop and mnbCoop.net
    if net and (net.role == "host" or net.role == "client") then
        if mnbCoop.notice then mnbCoop.notice("Leave co-op to play Zone Skirmish.") end
        return
    end
    local ok, err = pcall(start)
    if not ok then
        EZ.finish()
        print("[exclusion-zone] Could not start Zone Skirmish: " .. tostring(err))
    end
end

local label = "Zone Skirmish"
local button
local function showButton()
    local qm = rawget(_G, "QM")
    local settings = qm and qm.settings and qm.settings["exclusion-zone"]
    local value = settings and settings.skirmishButton
    return value == nil or value == true or value == 1
end

function EZ.menuButtons()
    -- Pause > Options saves Classic and swaps in the campaign profile.
    if active and not player.ezSkirmish then EZ.finish() end
    button = nil
    if menuPage ~= 1 or not showButton() then return end
    local x = 50
    for _, b in ipairs(buttons) do
        if b.Y >= 680 and b.Y <= 690 then x = math.max(x, b.X + b.width + 25) end
    end
    local width = (bigFont or love.graphics.getFont()):getWidth(label) + 10
    button = Button.new(x, 686, width, 30, "zoneSkirmish", "active", true,
        "Uses this profile's Classic save. Resumes any active battle.")
    buttons[#buttons + 1] = button
end

local function outlined(text, x, y, r, g, b)
    local lg = love.graphics
    lg.setColor(0, 0, 0, 1)
    lg.print(text, x - 1, y)
    lg.print(text, x + 1, y)
    lg.print(text, x, y - 1)
    lg.print(text, x, y + 1)
    lg.setColor(r, g, b, 1)
    lg.print(text, x, y)
end

function EZ.drawMenu()
    if menuPage ~= 1 or not button then return end
    local lg = love.graphics
    local x, y = love.mouse.getPosition()
    local hover = x > button.X and x < button.X + button.width and y > button.Y and y < button.Y + button.height
    lg.push("all")
    lg.setFont(bigFont or lg.getFont())
    if hover then outlined(label, button.X, button.Y - 1, 0.4, 0.09, 0.09)
    else outlined(label, button.X, button.Y - 1, 0.83, 0.83, 0.83) end
    lg.pop()
end

-- Only allies have a vanilla card. Give spotted enemies a label without
-- creating troop buttons for them or revealing anyone in the fog.
local function hovered(x, y)
    if mouseOverId ~= -99 then return player.deployedTroops[convertedId(mouseOverId)] end
    if mouseOverId2 ~= -99 or activeButton == 1 then return end
    for _, unit in ipairs(player.deployedTroops) do
        if unit.faction == "axis" and unit.dead == 0 and unit.flagged > 0
            and math.abs(unit.x - x) <= 12 and math.abs(unit.y - y) <= 12 then
            return unit
        end
    end
end

-- One tooltip line: the label in grey, the value in its colour, both outlined.
local LABEL = { 0.75, 0.75, 0.75 }
local function outlinedParts(label, value, colour, x, y)
    local lg = love.graphics
    local plain = label .. value
    lg.setColor(0, 0, 0, 1)
    lg.print(plain, x - 1, y)
    lg.print(plain, x + 1, y)
    lg.print(plain, x, y - 1)
    lg.print(plain, x, y + 1)
    lg.setColor(1, 1, 1, 1)
    lg.print({ LABEL, label, colour, value }, x, y)
end

-- The card: Faction, then the armor lines when script_armor.lua is loaded. Its box
-- grows upwards from where the old one-line label sat, and drops below the soldier
-- when there is no room above. x, y are the mouse's screen position.
function EZ.drawCard(unit, faction, x, y)
    local lines = { { "Faction: ", faction.name, { 0.95, 0.88, 0.65 } } }
    for _, l in ipairs(EZ.armorLines and EZ.armorLines(unit) or {}) do lines[#lines + 1] = l end
    local lg = love.graphics
    local lineH = nonoFont:getHeight() + 2
    local h = #lines * lineH + 4
    local w = 125
    for _, l in ipairs(lines) do w = math.max(w, nonoFont:getWidth(l[1] .. l[2]) + 12) end
    -- Clear of Nono Lens on the right and gear below.
    x = x + 20
    if x + w > 1250 then x = x - w - 40 end
    if y > 590 then y = y - 100 end
    if y < h then
        x, y = x + (x > 1030 and -w or w), y + 80 -- no room above: beside and below him
    else
        y = y - h
    end
    x, y = x + player.screenx, y + player.screeny
    lg.push("all")
    lg.setFont(nonoFont)
    lg.setColor(0.12, 0.12, 0.12, 0.75)
    lg.rectangle("fill", x, y, w, h)
    for i, l in ipairs(lines) do outlinedParts(l[1], l[2], l[3], x + 5, y + 2 + (i - 1) * lineH) end
    lg.pop()
end

function EZ.drawFaction()
    if not active then return end
    local x, y = love.mouse.getPosition()
    local unit = hovered(x + player.screenx, y + player.screeny)
    local faction = unit and EZ.faction(T.teamOf(unit))
    if not faction then return end
    EZ.drawCard(unit, faction, x, y)
end
