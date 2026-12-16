-- Zone guns:  lovec tests/guns
-- Loads the game's own weaponCreator (from vanilla-src), 3FE, the factions and
-- script_guns.lua, then checks the new guns (numbers, base, pictures, card text),
-- the kind each game gun counts as, and the trade at a soldier's first turn.
local BASE = (love.filesystem.getSource():gsub("[/\\]+$", "")) .. "/../../"
local VANILLA = BASE .. "../../vanilla-src/"

local function gameFunction(file, name)
    local f = assert(io.open(VANILLA .. file, "rb"))
    local text = f:read("*a")
    f:close()
    local s = assert(text:find("\nfunction " .. name .. "%("), name .. " not found")
    local e = assert(text:find("\nend[\r\n]", s + 1))
    assert(loadstring(text:sub(s + 1, e + 3), "=" .. name))()
end

function love.load()
    local ok = true
    local function check(c, m) if not c then ok = false; print("FAIL " .. m) end end

    gameFunction("includes/urb_engine.lua", "weaponCreator")
    function randNbr(n) return math.random(n) end
    -- the game's pictures, as stand-ins (loaded after the mods in the real game)
    top_stg44, side_stg44, top_mp40, side_mp40 = "TOPSTG", "SIDESTG", "TOPMP40", "SIDEMP40"
    for _, base in ipairs({ "stg44", "mp40", "mg42", "mg34", "mg15", "m1919", "bar", "bren", "scopedK98", "m1Carbine",
        "stenMKVI", "ppsh41", "sten", "m3", "tommy", "shotgun", "fg42", "svt40", "g98", "1917" }) do
        _G["top_" .. base], _G["side_" .. base] = "TOP_" .. base, "SIDE_" .. base
    end
    for _, n in ipairs({ "infantryUpdate", "vehicleUpdate", "soldierHit", "soldierHit2", "soldierMissed",
        "soldierMissed2", "death", "gib", "dropLoot", "vehicleHitBySmallArms" }) do _G[n] = function() end end
    assert(loadfile(BASE .. "../3fe/script_threeFE.lua"))()
    player = { deployedTroops = {}, deployedVehicles = {} }
    assert(loadfile(BASE .. "script_factions.lua"))()
    assert(loadfile(BASE .. "script_guns.lua"))()
    local EZ, T = exclusionZone, threeFE

    -- 1. every new gun: its own numbers on its base gun, its pictures and card text
    for tag, gun in pairs(EZ.GUNS) do
        local w = {}
        weaponCreator(w, tag)
        check(w.tag == tag, tag .. ": tag " .. tostring(w.tag))
        for k, v in pairs(gun.stats) do check(w[k] == v, tag .. "." .. k .. " = " .. tostring(w[k])) end
        local base = {}
        weaponCreator(base, gun.base)
        check(w.sound == base.sound and w.sound ~= nil, tag .. ": sound of " .. gun.base)
        check(w.ammo == w.maxAmmo and w.jammed == 0, tag .. ": a fresh gun")
        local pic = gun.picture or gun.base
        check(rawget(_G, "top_" .. tag) == rawget(_G, "top_" .. pic) and rawget(_G, "side_" .. tag) == rawget(_G, "side_" .. pic)
            and rawget(_G, "top_" .. tag) ~= nil, tag .. ": pictures")
        check(type(rawget(_G, "weaponText_" .. tag)) == "string", tag .. ": card text")
    end
    -- the game's own guns are untouched
    local m1 = {}
    weaponCreator(m1, "m1")
    check(m1.tag == "m1" and m1.ammo == 8 and m1.damage == 100, "the M1 changed")
    local count = 0
    for _ in pairs(EZ.GUNS) do count = count + 1 end
    check(count >= 80, "only " .. count .. " guns")
    check(EZ.GUNS.gauss == nil, "the Gauss rifle is Astra's")

    -- shotguns carry the shotgun flag (qm.toml gives it the game's shotgun rules); it goes with the gun
    local sg = {}
    weaponCreator(sg, "saiga12")
    check(sg.ezShotgun == true and sg.damage == 200, "Saiga-12 shotgun flag/damage")
    weaponCreator(sg, "mp40")
    check(sg.ezShotgun == nil, "shotgun flag left on a picked-up MP40")
    weaponCreator(sg, "toz34")
    weaponCreator(sg, "ak74")
    check(sg.ezShotgun == nil, "shotgun flag left on an AK-74")

    -- 2. every faction has a list, every listed gun exists, every gun is carried by someone
    local carried = {}
    for _, f in ipairs(EZ.FACTIONS) do
        local arms = EZ.ARMS[f.id]
        check(arms ~= nil, "no guns for " .. f.id)
        for kind, list in pairs(arms or {}) do
            for _, tag in ipairs(list) do
                check(EZ.GUNS[tag] ~= nil, f.id .. "." .. kind .. ": unknown gun " .. tag)
                carried[tag] = true
            end
        end
    end
    for tag in pairs(EZ.GUNS) do check(carried[tag], tag .. " is carried by nobody") end

    -- 3. what kind of gun each game gun counts as
    local function kindOf(tag) local w = {}; weaponCreator(w, tag); return EZ.gunKind(w) end
    check(kindOf("k98") == "rifle" or kindOf("g98") == "rifle", "bolt rifle")
    check(kindOf("mp40") == "smg", "MP40 kind " .. tostring(kindOf("mp40")))
    check(kindOf("mg42") == "lmg", "MG42 kind " .. tostring(kindOf("mg42")))
    check(kindOf("scopedK98") == "sniper", "scoped K98 kind " .. tostring(kindOf("scopedK98")))
    check(kindOf("shotgun") == "shotgun", "game shotgun kind " .. tostring(kindOf("shotgun")))
    check(kindOf("slamShotgun") == nil and kindOf("pz39") == nil and kindOf("irstg44") == nil, "special guns traded")
    check(kindOf("ak74") == nil, "a Zone gun traded again")

    -- 4. the trade at a soldier's first turn, in a skirmish only, never your men's guns
    local function soldier(team, gun, yours)
        local d = { team = team, health = 100, playerControlled = yours and 1 or 0, weapon = {} }
        weaponCreator(d.weapon, gun)
        return d
    end
    local turn = T.turnHooks[#T.turnHooks]
    local outside = soldier("cordon", "mp40")
    turn(outside)
    check(outside.weapon.tag == "mp40", "traded outside a skirmish")
    player.ezSkirmish = true
    local function from(team, kind, tag)
        for _, t in ipairs(EZ.ARMS[team][kind]) do if t == tag then return true end end
        return false
    end
    for _ = 1, 20 do -- the picks are random: try many
        local mil, mg, sniper, yours, duty, bandit = soldier("cordon", "g98"), soldier("cordon", "mg42"),
            soldier("cordon", "scopedG43"), soldier("drifters", "m1", true), soldier("wardens", "mp40"),
            soldier("bandits", "shotgun")
        for _, d in ipairs({ mil, mg, sniper, yours, duty, bandit }) do turn(d) end
        check(from("cordon", "rifle", mil.weapon.tag), "Military rifleman got " .. mil.weapon.tag)
        check(from("cordon", "lmg", mg.weapon.tag) and mg.weapon.ammo == mg.weapon.maxAmmo, "Military gunner got " .. mg.weapon.tag)
        check(from("cordon", "sniper", sniper.weapon.tag), "Military sniper got " .. sniper.weapon.tag)
        check(yours.weapon.tag == "m1", "your man's gun was traded: " .. yours.weapon.tag)
        check(from("wardens", "smg", duty.weapon.tag), "Duty SMG got " .. duty.weapon.tag)
        check(from("bandits", "shotgun", bandit.weapon.tag) and bandit.weapon.ezShotgun, "bandit shotgun got " .. bandit.weapon.tag)
    end
    local mil = soldier("cordon", "g98")
    turn(mil)
    -- once only: a gun he picks up later stays his
    weaponCreator(mil.weapon, "mp40")
    turn(mil)
    check(mil.weapon.tag == "mp40", "traded twice")

    print(ok and "Zone guns: all checks passed" or "Zone guns: FAILED")
    love.event.quit(ok and 0 or 1)
end
