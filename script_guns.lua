-- =========================================================
-- EXCLUSION ZONE: Zone guns (real-world weapons) and who carries what.
-- A gun is whatever its tag says (the game's weaponCreator): numbers, sound,
-- pictures in hand (top_/side_<tag>) and the card text (weaponText_<tag>).
-- Each Zone gun starts from a game gun of the same kind (its sound, magazine
-- and pictures, until it gets its own) and then takes its own numbers.
-- In Zone Skirmish every soldier who is not yours trades his WWII gun for one
-- from his faction's list, once, at his first turn: rifles for rifles, SMGs
-- for SMGs, machine guns for machine guns, scoped guns for scoped guns. Your
-- own men keep the game's guns and the game's gun menu.
-- =========================================================
local EZ = exclusionZone
local T = rawget(_G, "threeFE")

-- tag -> { base = game gun it starts from, picture = game gun whose pictures it shows
-- (default: base), text = card line, stats = its own numbers }
EZ.GUNS = {
    ak74 = { base = "stg44", text = "AK-74, the 5.45 mm assault rifle. Reliable, accurate, light recoil.",
        stats = { action = "auto", ammo = 30, maxAmmo = 30, range = 400, damage = 85, recoil = 6, bulk = 9,
            rof = 10, rofTime = 0.09, jam = 4, class = "" } },
    akm = { base = "stg44", text = "AKM, the 7.62 mm assault rifle. Hits harder than the AK-74, kicks harder too.",
        stats = { action = "auto", ammo = 30, maxAmmo = 30, range = 380, damage = 95, recoil = 9, bulk = 10,
            rof = 10, rofTime = 0.1, jam = 3, class = "" } },
    aks74u = { base = "stg44", text = "AKS-74U, the short AK. Fast and handy, poor at range.",
        stats = { action = "auto", ammo = 30, maxAmmo = 30, range = 250, damage = 75, recoil = 8, bulk = 7,
            rof = 10, rofTime = 0.08, jam = 5, class = "smg" } },
    g36 = { base = "stg44", text = "G36, a modern 5.56 mm rifle with an optical sight. Accurate, little recoil.",
        stats = { action = "auto", ammo = 30, maxAmmo = 30, range = 430, damage = 80, recoil = 4, bulk = 9,
            rof = 10, rofTime = 0.08, jam = 5, class = "" } },
    m4 = { base = "stg44", text = "M4 carbine, the 5.56 mm carbine. Light and quick to aim.",
        stats = { action = "auto", ammo = 30, maxAmmo = 30, range = 380, damage = 80, recoil = 5, bulk = 7,
            rof = 10, rofTime = 0.075, jam = 6, class = "" } },
    mp5 = { base = "mp40", text = "MP5, the 9 mm submachine gun. Controllable and fast, short range.",
        stats = { action = "auto", ammo = 30, maxAmmo = 30, range = 230, damage = 65, recoil = 5, bulk = 6,
            rof = 10, rofTime = 0.075, jam = 4, class = "smg" } },
    pkm = { base = "mg42", text = "PKM, the 7.62 mm machine gun. 100-round belt.",
        stats = { action = "auto", ammo = 100, maxAmmo = 100, range = 450, damage = 100, recoil = 8, bulk = 22,
            rof = 20, rofTime = 0.08, jam = 6, class = "lmg" } },
    -- (the game has no picture for the scoped G43: the SVD shows the scoped Kar98k's)
    svd = { base = "scopedG43", picture = "scopedK98", text = "SVD, the 7.62 mm marksman rifle. Semi-automatic, long reach.",
        stats = { action = "semi", ammo = 10, maxAmmo = 10, range = 600, damage = 120, recoil = 12, bulk = 12,
            rof = 10, rofTime = 99, jam = 4, class = "" } },
}

-- faction -> kind of gun -> the tags it carries (one picked at random)
EZ.ARMS = {
    drifters    = { rifle = { "akm", "aks74u" }, smg = { "aks74u" }, lmg = { "pkm" }, sniper = { "svd" } },
    wardens     = { rifle = { "ak74", "akm" }, smg = { "aks74u" }, lmg = { "pkm" }, sniper = { "svd" } },
    openSky     = { rifle = { "g36", "m4" }, smg = { "mp5" }, lmg = { "pkm" }, sniper = { "svd" } },
    cordon      = { rifle = { "ak74" }, smg = { "aks74u" }, lmg = { "pkm" }, sniper = { "svd" } },
    bandits     = { rifle = { "aks74u", "akm" }, smg = { "aks74u", "mp5" }, lmg = { "pkm" }, sniper = { "svd" } },
    institute   = { rifle = { "aks74u" }, smg = { "mp5" }, lmg = { "pkm" }, sniper = { "svd" } },
    contractors = { rifle = { "m4", "g36" }, smg = { "mp5" }, lmg = { "pkm" }, sniper = { "svd" } },
    choir       = { rifle = { "ak74", "g36" }, smg = { "aks74u" }, lmg = { "pkm" }, sniper = { "svd" } },
    clearSky    = { rifle = { "ak74" }, smg = { "mp5" }, lmg = { "pkm" }, sniper = { "svd" } },
}

-- Guns whose special behaviour the game ties to their tag: never traded.
local KEEP = { boysRifle = true, pz39 = true, shotgun = true, slamShotgun = true, stenMKVI = true, irstg44 = true }

for tag, gun in pairs(EZ.GUNS) do
    _G["weaponText_" .. tag] = gun.text
end

local vanillaWeaponCreator = weaponCreator
function weaponCreator(weapon, tag, ...)
    local gun = type(weapon) == "table" and EZ.GUNS[tag]
    if not gun then return vanillaWeaponCreator(weapon, tag, ...) end
    local a, b = vanillaWeaponCreator(weapon, gun.base, ...)
    weapon.tag = tag
    for k, v in pairs(gun.stats) do weapon[k] = v end
    weapon.jammed = 0
    -- pictures in hand and on the ground: the base gun's until it has its own
    -- (made here, not at load: the game loads its pictures after the mods run)
    for _, p in ipairs({ "top_", "side_" }) do
        if rawget(_G, p .. tag) == nil then rawset(_G, p .. tag, rawget(_G, p .. (gun.picture or gun.base))) end
    end
    return a, b
end

-- What kind of gun this is, for the trade; nil = keep it.
function EZ.gunKind(weapon)
    local tag = type(weapon) == "table" and weapon.tag
    if type(tag) ~= "string" or KEEP[tag] or EZ.GUNS[tag] then return nil end
    if tag:find("^scoped") then return "sniper" end
    if weapon.class == "lmg" then return "lmg" end
    if weapon.class == "smg" then return "smg" end
    return "rifle"
end

-- Gives a soldier his faction's gun of the same kind. Returns the new tag or nil.
function EZ.arm(unit)
    if type(unit) ~= "table" or unit.ezArmed then return nil end
    unit.ezArmed = true
    local arms = EZ.ARMS[unit.team or ""]
    local kind = arms and EZ.gunKind(unit.weapon)
    local list = kind and arms[kind]
    if not list or #list == 0 then return nil end
    local tag = list[randNbr(#list)]
    weaponCreator(unit.weapon, tag)
    return tag
end

if T then
    T.onTurn(function(unit)
        if player.ezSkirmish and not unit.ezArmed and unit.playerControlled ~= 1 and (unit.health or 0) > 10 then
            EZ.arm(unit)
        end
    end)
end
