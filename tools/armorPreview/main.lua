-- The soldier tooltip with armor lines, drawn by the real code:  lovec tools/armorPreview
-- Writes tools/armorPreview/out/tooltips.png: cards for a few soldiers (fresh, worn,
-- almost broken, broken, an exoskeleton, no armor). The game's own font isn't loaded
-- here, so widths differ a little from the game.
local HERE = (love.filesystem.getSource():gsub("[/\\]+$", ""))
local MOD = HERE .. "/../../"

function love.load()
    for _, n in ipairs({ "infantryUpdate", "vehicleUpdate", "soldierHit", "soldierHit2", "soldierMissed", "soldierMissed2",
        "death", "gib", "dropLoot", "vehicleHitBySmallArms" }) do _G[n] = function() end end
    function randNbr(n) return math.random(n) end
    assert(loadfile(MOD .. "../3fe/script_threeFE.lua"))()
    package.preload["msEngine/exclusion-zone"] = assert(loadfile(MOD .. "qm/msEngine.lua"))
    require("msEngine/exclusion-zone")
    player = { gameType = 1, ezSkirmish = true, deployedTroops = {}, deployedVehicles = {}, screenx = 0, screeny = 0 }
    for _, f in ipairs({ "script_factions", "script_look", "script_skirmish", "script_armor" }) do
        assert(loadfile(MOD .. f .. ".lua"))()
    end
    local EZ, T = exclusionZone, threeFE
    T.setMatch("drifters", "cordon")
    nonoFont = love.graphics.newFont(12)

    local function man(team, kit, wear)
        local u = { team = team, faction = (team == "cordon" or team == "bandits" or team == "choir") and "axis" or "allied",
            tag = "axis", skill = 45, health = 100, dead = 0, playerControlled = 0, ezKit = kit }
        if wear then EZ.damageArmor(u, wear) end
        return u
    end
    local cards = {
        { man("choir", "ezMonolithSkat"), 0 },
        { man("wardens", "ezDutyBulat", 200), 0 },
        { man("drifters", "ezExo", 300), 0 },
        { man("openSky", "ezWind", 45), 0 },
        { man("bandits", "ezBandits", 7.5), 0 },
        { man("bandits", "ezLootedSkat", 1000), 0 },
        { man("clearSky", "ezCS2"), 0 },
        { man("contractors", "ezNighthunter", 170), 0 },
    }
    local canvas = love.graphics.newCanvas(1000, 380)
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0.36, 0.38, 0.3, 1)
    for i, c in ipairs(cards) do
        local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
        local mx, my = 20 + col * 245 - 20, 150 + row * 190
        local u = c[1]
        EZ.drawCard(u, EZ.faction(T.teamOf(u)), mx, my)
    end
    love.graphics.setCanvas()
    love.filesystem.setIdentity("exclusionZoneArmorPreview")
    canvas:newImageData():encode("png", "tooltips.png")
    local out = HERE .. "/out/tooltips.png"
    local f = assert(io.open(out, "wb"))
    f:write(canvas:newImageData():encode("png"):getString())
    f:close()
    print("wrote " .. out)
    love.event.quit(0)
end
