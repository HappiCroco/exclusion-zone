-- =========================================================
-- EXCLUSION ZONE: the Zone arsenal (the Anomaly weapon list, minus the Gauss
-- rifle, which comes separately) and who carries what.
-- A gun is whatever its tag says (the game's weaponCreator): numbers, sound,
-- pictures in hand (top_/side_<tag>) and the card text (weaponText_<tag>).
-- Each Zone gun starts from a game gun (its sound, magazine and pictures, until
-- it gets its own) and takes its kind's numbers plus its own differences.
-- Shotguns get the game's shotgun rules (close-range accuracy and double
-- damage up close), which the game ties to the tag "shotgun": qm.toml extends
-- those two lines to any gun with weapon.ezShotgun.
-- In Zone Skirmish every soldier who is not yours trades his WWII gun for one
-- from his faction's list, once, at his first turn: rifles for rifles, SMGs
-- for SMGs, machine guns for machine guns, scoped guns for scoped guns,
-- shotguns for shotguns. Your own men keep the game's guns and gun menu.
-- Launchers (RPG-7, RG-6, M79, GP-25) are not guns in this game: its anti-tank
-- men use their own weapons, so they're not in the list.
-- =========================================================
local EZ = exclusionZone
local T = rawget(_G, "threeFE")

-- Each kind's numbers, base gun and card word. A gun only lists what differs.
EZ.KINDS = {
    pistol  = { base = "m1Carbine", word = "pistol",
        stats = { action = "semi", ammo = 8, range = 160, damage = 50, recoil = 6, bulk = 3, rof = 10, rofTime = 99, jam = 4, class = "" } },
    smg     = { base = "mp40", word = "submachine gun",
        stats = { action = "auto", ammo = 30, range = 240, damage = 60, recoil = 7, bulk = 6.5, rof = 10, rofTime = 0.08, jam = 5, class = "smg" } },
    shotgun = { base = "shotgun", word = "shotgun",
        stats = { action = "semi", ammo = 6, range = 300, damage = 200, recoil = 20, bulk = 7, rof = 10, rofTime = 99, jam = 3, class = "", ezShotgun = true } },
    rifle   = { base = "stg44", word = "assault rifle",
        stats = { action = "auto", ammo = 30, range = 400, damage = 85, recoil = 6, bulk = 9, rof = 10, rofTime = 0.09, jam = 5, class = "" } },
    dmr     = { base = "scopedG43", picture = "scopedK98", word = "marksman rifle",
        stats = { action = "semi", ammo = 10, range = 600, damage = 120, recoil = 12, bulk = 12, rof = 10, rofTime = 99, jam = 4, class = "" } },
    sniper  = { base = "scopedK98", word = "sniper rifle",
        stats = { action = "bolt", ammo = 5, range = 700, damage = 150, recoil = 15, bulk = 13, rof = 10, rofTime = 99, jam = 2, class = "" } },
    lmg     = { base = "mg34", word = "machine gun",
        stats = { action = "auto", ammo = 100, range = 450, damage = 100, recoil = 8, bulk = 22, rof = 20, rofTime = 0.08, jam = 6, class = "lmg" } },
}

-- { tag, name, calibre, kind, differences (stats; base/picture/word may also be set here) }
local ARSENAL = {
    -- pistols
    { "pm",        "PM",                "9x18 mm",   "pistol", { ammo = 8, damage = 45, range = 150 } },
    { "pb",        "PB",                "9x18 mm",   "pistol", { base = "stenMKVI", picture = "m1Carbine", word = "silenced pistol", ammo = 8, damage = 42, range = 140 } },
    { "fort12",    "Fort-12",           "9x18 mm",   "pistol", { ammo = 12, damage = 45 } },
    { "aps",       "APS",               "9x18 mm",   "pistol", { word = "machine pistol", action = "auto", ammo = 20, damage = 45, rofTime = 0.07 } },
    { "gsh18",     "GSh-18",            "9x19 mm",   "pistol", { ammo = 18, damage = 55 } },
    { "hpsa",      "Browning Hi-Power", "9x19 mm",   "pistol", { ammo = 13, damage = 55 } },
    { "beretta",   "Beretta 92",        "9x19 mm",   "pistol", { ammo = 15, damage = 52 } },
    { "colt1911",  "Colt M1911",        ".45 ACP",   "pistol", { ammo = 7, damage = 65 } },
    { "walther",   "Walther P99",       "9x19 mm",   "pistol", { ammo = 16, damage = 52 } },
    { "sig220",    "SIG P220",          ".45 ACP",   "pistol", { ammo = 7, damage = 65 } },
    { "usp",       "HK USP",            ".45 ACP",   "pistol", { ammo = 12, damage = 62 } },
    { "glock",     "Glock 17",          "9x19 mm",   "pistol", { ammo = 17, damage = 52 } },
    { "deagle",    "Desert Eagle",      ".50 AE",    "pistol", { ammo = 7, damage = 95, recoil = 14, range = 180 } },
    { "sr1m",      "SR-1M Gyurza",      "9x21 mm",   "pistol", { ammo = 18, damage = 60 } },
    { "fiveseven", "FN Five-seveN",     "5.7x28 mm", "pistol", { ammo = 20, damage = 50, range = 180 } },
    { "mp412",     "MP-412 REX",        ".357",      "pistol", { word = "revolver", ammo = 6, damage = 75, recoil = 10 } },
    -- submachine guns
    { "bizon",     "PP-19 Bizon",       "9x18 mm",   "smg", { base = "ppsh41", ammo = 64, damage = 50, rofTime = 0.085 } },
    { "kiparis",   "OTs-02 Kiparis",    "9x18 mm",   "smg", { base = "sten", ammo = 30, damage = 45, rofTime = 0.06 } },
    { "mp5",       "MP5",               "9x19 mm",   "smg", { ammo = 30, range = 230, damage = 65, recoil = 5, bulk = 6, rofTime = 0.075, jam = 4 } },
    { "mp5sd",     "MP5SD",             "9x19 mm",   "smg", { base = "stenMKVI", word = "silenced submachine gun", damage = 60, recoil = 4 } },
    { "mp7",       "MP7",               "4.6x30 mm", "smg", { base = "m3", ammo = 40, damage = 55, range = 260, rofTime = 0.065 } },
    { "ump45",     "UMP-45",            ".45 ACP",   "smg", { ammo = 25, damage = 70, rofTime = 0.09 } },
    { "p90",       "FN P90",            "5.7x28 mm", "smg", { base = "tommy", ammo = 50, damage = 55, rofTime = 0.067 } },
    { "vityaz",    "PP-19-01 Vityaz",   "9x19 mm",   "smg", { ammo = 30, damage = 65 } },
    { "pp2000",    "PP-2000",           "9x19 mm",   "smg", { base = "m3", ammo = 44, damage = 55, rofTime = 0.07 } },
    { "uzi",       "Mini Uzi",          "9x19 mm",   "smg", { base = "m3", ammo = 32, damage = 55, rofTime = 0.06, range = 200 } },
    { "vector",    "KRISS Vector",      ".45 ACP",   "smg", { base = "tommy", ammo = 25, damage = 70, rofTime = 0.05, recoil = 5 } },
    -- shotguns
    { "toz34",       "TOZ-34",                 "12 gauge", "shotgun", { word = "double-barrel shotgun", ammo = 2, damage = 230, range = 280, jam = 1 } },
    { "toz34short",  "TOZ-34 sawn-off",        "12 gauge", "shotgun", { word = "sawn-off shotgun", ammo = 2, damage = 220, range = 200, bulk = 4, jam = 1 } },
    { "toz66",       "TOZ-66 sawn-off",        "12 gauge", "shotgun", { word = "sawn-off shotgun", ammo = 2, damage = 215, range = 200, bulk = 4, jam = 1 } },
    { "remington870","Remington 870",          "12 gauge", "shotgun", { word = "pump shotgun", ammo = 6 } },
    { "winchester1300","Winchester 1300",      "12 gauge", "shotgun", { word = "pump shotgun", ammo = 8 } },
    { "mossberg590", "Mossberg 590",           "12 gauge", "shotgun", { word = "pump shotgun", ammo = 8 } },
    { "spas12",      "SPAS-12",                "12 gauge", "shotgun", { ammo = 8, recoil = 18 } },
    { "saiga12",     "Saiga-12",               "12 gauge", "shotgun", { word = "semi-automatic shotgun", ammo = 8, recoil = 16 } },
    { "protecta",    "Protecta",               "12 gauge", "shotgun", { word = "revolving shotgun", ammo = 12, bulk = 9 } },
    { "usas12",      "USAS-12",                "12 gauge", "shotgun", { word = "automatic shotgun", action = "auto", ammo = 10, rofTime = 0.2, bulk = 10 } },
    { "benelli",     "Benelli M4",             "12 gauge", "shotgun", { word = "semi-automatic shotgun", ammo = 7, recoil = 16 } },
    { "ks23",        "KS-23",                  "23 mm",    "shotgun", { word = "heavy shotgun", ammo = 4, damage = 280, recoil = 28, bulk = 9 } },
    { "toz106",      "TOZ-106",                "20 gauge", "shotgun", { word = "bolt-action shotgun", action = "bolt", ammo = 4, damage = 170, bulk = 5 } },
    -- assault rifles (Soviet/Russian on the StG 44, Western on the FG 42)
    { "ak74",   "AK-74",            "5.45x39 mm", "rifle", { jam = 4 } },
    { "aks74",  "AKS-74",           "5.45x39 mm", "rifle", { jam = 4, bulk = 8.5 } },
    { "ak74m",  "AK-74M",           "5.45x39 mm", "rifle", { jam = 4, recoil = 5 } },
    { "aks74u", "AKS-74U",          "5.45x39 mm", "smg",   { base = "stg44", word = "carbine", ammo = 30, range = 250, damage = 75, recoil = 8, bulk = 7, rofTime = 0.08 } },
    { "ak101",  "AK-101",           "5.56x45 mm", "rifle", { jam = 4, damage = 82 } },
    { "ak105",  "AK-105",           "5.45x39 mm", "rifle", { jam = 4, range = 360, bulk = 8 } },
    { "ak12",   "AK-12",            "5.45x39 mm", "rifle", { jam = 4, recoil = 4, range = 420 } },
    { "akm",    "AKM",              "7.62x39 mm", "rifle", { range = 380, damage = 95, recoil = 9, bulk = 10, rofTime = 0.1, jam = 3 } },
    { "akms",   "AKMS",             "7.62x39 mm", "rifle", { range = 370, damage = 95, recoil = 9, bulk = 9.5, rofTime = 0.1, jam = 3 } },
    { "an94",   "AN-94",            "5.45x39 mm", "rifle", { recoil = 3, range = 430, jam = 6 } },
    { "groza",  "OTs-14 Groza",     "9x39 mm",    "rifle", { word = "bullpup rifle", ammo = 20, damage = 95, range = 300, recoil = 8 } },
    { "val",    "AS Val",           "9x39 mm",    "rifle", { base = "stenMKVI", picture = "fg42", word = "silenced rifle", ammo = 20, damage = 90, range = 330, class = "" } },
    { "9a91",   "9A-91",            "9x39 mm",    "rifle", { word = "carbine", ammo = 20, damage = 90, range = 300, recoil = 9 } },
    { "sr3m",   "SR-3M Vikhr",      "9x39 mm",    "rifle", { word = "carbine", ammo = 30, damage = 90, range = 300, rofTime = 0.07, recoil = 9 } },
    { "sig550", "SIG SG 550",       "5.56x45 mm", "rifle", { base = "fg42", damage = 82, recoil = 4, range = 430 } },
    { "l85",    "L85A2",            "5.56x45 mm", "rifle", { base = "fg42", word = "bullpup rifle", damage = 80, recoil = 4, range = 420, jam = 8 } },
    { "lr300",  "LR-300",           "5.56x45 mm", "rifle", { base = "fg42", damage = 80, recoil = 5, range = 400 } },
    { "m4",     "M4 carbine",       "5.56x45 mm", "rifle", { base = "fg42", word = "carbine", range = 380, damage = 80, recoil = 5, bulk = 7, rofTime = 0.075, jam = 6 } },
    { "m16",    "M16A2",            "5.56x45 mm", "rifle", { base = "fg42", range = 440, damage = 82, recoil = 4, rofTime = 0.08, jam = 6 } },
    { "hk416",  "HK416",            "5.56x45 mm", "rifle", { base = "fg42", damage = 82, recoil = 4, range = 420, jam = 3 } },
    { "g36",    "G36",              "5.56x45 mm", "rifle", { base = "fg42", range = 430, damage = 80, recoil = 4, rofTime = 0.08 } },
    { "f2000",  "FN F2000",         "5.56x45 mm", "rifle", { base = "fg42", word = "bullpup rifle", damage = 80, recoil = 4, range = 420, rofTime = 0.07 } },
    { "famas",  "FAMAS",            "5.56x45 mm", "rifle", { base = "fg42", word = "bullpup rifle", ammo = 25, damage = 78, rofTime = 0.06, recoil = 6 } },
    { "tar21",  "IWI Tavor",        "5.56x45 mm", "rifle", { base = "fg42", word = "bullpup rifle", damage = 80, recoil = 4, bulk = 8 } },
    { "aug",    "Steyr AUG",        "5.56x45 mm", "rifle", { base = "fg42", word = "bullpup rifle", damage = 80, recoil = 4, range = 430 } },
    { "galil",  "Galil",            "5.56x45 mm", "rifle", { base = "fg42", damage = 82, recoil = 5, jam = 3 } },
    { "scarl",  "FN SCAR-L",        "5.56x45 mm", "rifle", { base = "fg42", damage = 82, recoil = 4, range = 420 } },
    { "scarh",  "FN SCAR-H",        "7.62x51 mm", "rifle", { base = "fg42", word = "battle rifle", ammo = 20, damage = 110, range = 480, recoil = 9, bulk = 10, rofTime = 0.1 } },
    { "fal",    "FN FAL",           "7.62x51 mm", "rifle", { base = "fg42", word = "battle rifle", ammo = 20, damage = 110, range = 480, recoil = 10, bulk = 11, rofTime = 0.1 } },
    -- older rifles
    { "sks",    "SKS",              "7.62x39 mm", "rifle", { base = "svt40", word = "semi-automatic carbine", action = "semi", ammo = 10, damage = 100, range = 450, rofTime = 99, jam = 3 } },
    { "mosin",  "Mosin-Nagant",     "7.62x54 mm", "rifle", { base = "g98", word = "bolt-action rifle", action = "bolt", ammo = 5, damage = 115, range = 500, recoil = 14, rofTime = 99, jam = 2 } },
    { "enfield","Lee-Enfield",      ".303",       "rifle", { base = "1917", word = "bolt-action rifle", action = "bolt", ammo = 10, damage = 110, range = 500, recoil = 13, rofTime = 99, jam = 2 } },
    -- marksman and sniper rifles
    { "svd",    "SVD",              "7.62x54 mm", "dmr", {} },
    { "svds",   "SVDS",             "7.62x54 mm", "dmr", { bulk = 11 } },
    { "svu",    "SVU",              "7.62x54 mm", "dmr", { word = "bullpup marksman rifle", range = 560, bulk = 10 } },
    { "vsk94",  "VSK-94",           "9x39 mm",    "dmr", { ammo = 20, damage = 100, range = 450, recoil = 8 } },
    { "vss",    "VSS Vintorez",     "9x39 mm",    "dmr", { base = "stenMKVI", picture = "scopedK98", word = "silenced sniper rifle", ammo = 10, damage = 105, range = 450, recoil = 7, class = "" } },
    { "mk14",   "Mk 14 EBR",        "7.62x51 mm", "dmr", { ammo = 20, damage = 115, range = 580 } },
    { "sv98",   "SV-98",            "7.62x54 mm", "sniper", { ammo = 10, damage = 145 } },
    { "remington700","Remington 700","7.62x51 mm", "sniper", { ammo = 5, damage = 140 } },
    { "l96",    "L96A1",            "7.62x51 mm", "sniper", { ammo = 10, damage = 145, range = 720 } },
    { "m98b",   "Barrett M98B",     ".338 Lapua", "sniper", { ammo = 10, damage = 170, range = 780, recoil = 18, bulk = 15 } },
    -- machine guns
    { "pkm",    "PKM",              "7.62x54 mm", "lmg", {} },
    { "pkp",    "PKP Pecheneg",     "7.62x54 mm", "lmg", { damage = 105, jam = 4 } },
    { "rpk",    "RPK",              "7.62x39 mm", "lmg", { base = "bar", word = "light machine gun", ammo = 75, damage = 95, range = 420, bulk = 14, rof = 10, rofTime = 0.1 } },
    { "rpk74",  "RPK-74",           "5.45x39 mm", "lmg", { base = "bar", word = "light machine gun", ammo = 45, damage = 85, range = 430, bulk = 13, rof = 10, rofTime = 0.09 } },
    { "m249",   "M249",             "5.56x45 mm", "lmg", { base = "mg15", picture = "bren", word = "light machine gun", ammo = 200, damage = 85, bulk = 18, rofTime = 0.07 } },
    { "m60",    "M60",              "7.62x51 mm", "lmg", { base = "m1919", ammo = 100, damage = 105, rofTime = 0.1 } },
}

-- Builds EZ.GUNS[tag] = { name, kind, base, picture, text, stats } from the list above.
EZ.GUNS = {}
for _, row in ipairs(ARSENAL) do
    local tag, name, calibre, kindId, diff = row[1], row[2], row[3], row[4], row[5]
    local kind = assert(EZ.KINDS[kindId], tag)
    local stats = {}
    for k, v in pairs(kind.stats) do stats[k] = v end
    local gun = { name = name, kind = kindId, base = kind.base, picture = kind.picture, word = kind.word }
    for k, v in pairs(diff) do
        if k == "base" or k == "picture" or k == "word" then gun[k] = v else stats[k] = v end
    end
    -- a gun on another base keeps its base's pictures unless it names its own
    if diff.base and not diff.picture then gun.picture = nil end
    stats.maxAmmo = stats.ammo
    gun.stats = stats
    gun.text = string.format("%s, %s %s.", name, calibre, gun.word)
    EZ.GUNS[tag] = gun
end

-- faction -> kind of gun -> the tags it carries (one picked at random; repeats weigh more)
EZ.ARMS = {
    drifters = {
        rifle = { "akm", "aks74", "ak74", "sks", "mosin", "toz34", "remington870" },
        smg = { "aks74u", "bizon", "kiparis", "pm", "fort12", "mp412" },
        lmg = { "rpk", "pkm" },
        sniper = { "svd", "mosin", "remington700" },
        shotgun = { "toz34", "toz34short", "remington870", "saiga12", "toz106" },
    },
    wardens = {
        rifle = { "ak74m", "ak105", "ak12", "groza", "an94", "akm", "val" },
        smg = { "vityaz", "pp2000", "bizon", "aps", "gsh18" },
        lmg = { "pkp", "rpk74", "pkm" },
        sniper = { "svd", "svu", "vss" },
        shotgun = { "spas12", "saiga12", "ks23" },
    },
    openSky = {
        rifle = { "lr300", "sig550", "fal", "galil", "l85", "tar21", "aug", "m16", "ak101" },
        smg = { "mp5", "ump45", "uzi", "beretta", "glock" },
        lmg = { "m249", "rpk" },
        sniper = { "vss", "mk14", "svd" },
        shotgun = { "spas12", "winchester1300", "protecta" },
    },
    cordon = {
        rifle = { "ak74", "aks74", "ak74m", "ak12", "an94", "9a91" },
        smg = { "aks74u", "kiparis", "pp2000", "sr1m" },
        lmg = { "pkp", "rpk74", "pkm" },
        sniper = { "svd", "svds", "sv98" },
        shotgun = { "ks23", "saiga12" },
    },
    bandits = {
        rifle = { "akm", "akms", "aks74", "sks", "toz34", "mosin", "enfield" },
        smg = { "aks74u", "bizon", "pm", "pb", "colt1911", "toz34short", "uzi", "deagle" },
        lmg = { "rpk", "pkm" },
        sniper = { "mosin", "svd" },
        shotgun = { "toz34short", "toz66", "remington870", "mossberg590" },
    },
    institute = {
        rifle = { "sig550", "aks74u", "9a91" },
        smg = { "mp5", "mp7", "p90", "pm" },
        lmg = { "rpk74" },
        sniper = { "svu" },
        shotgun = { "spas12" },
    },
    contractors = {
        rifle = { "m4", "hk416", "f2000", "scarl", "scarh", "famas", "g36" },
        smg = { "mp7", "p90", "ump45", "vector", "mp5sd", "usp", "sig220", "fiveseven" },
        lmg = { "m249", "m60" },
        sniper = { "m98b", "l96", "mk14", "remington700" },
        shotgun = { "benelli", "usas12" },
    },
    choir = {
        rifle = { "ak74m", "g36", "tar21", "groza", "sr3m", "fal", "val" },
        smg = { "vector", "p90", "vityaz", "sr1m" },
        lmg = { "pkp", "m60", "pkm" },
        sniper = { "svd", "svu", "vss", "m98b", "sv98", "vsk94" },
        shotgun = { "saiga12", "usas12" },
    },
    clearSky = {
        rifle = { "ak74", "sig550", "l85", "famas" },
        smg = { "mp5", "vityaz", "kiparis", "hpsa", "walther" },
        lmg = { "rpk74" },
        sniper = { "svd", "svds" },
        shotgun = { "remington870", "winchester1300" },
    },
}

-- Guns whose special behaviour the game ties to their tag: never traded.
local KEEP = { boysRifle = true, pz39 = true, slamShotgun = true, stenMKVI = true, irstg44 = true }

for tag, gun in pairs(EZ.GUNS) do
    _G["weaponText_" .. tag] = gun.text
end

local vanillaWeaponCreator = weaponCreator
function weaponCreator(weapon, tag, ...)
    local gun = type(weapon) == "table" and EZ.GUNS[tag]
    if not gun then
        local a, b = vanillaWeaponCreator(weapon, tag, ...)
        if type(weapon) == "table" then weapon.ezShotgun = nil end -- a picked-up game gun is no Zone shotgun
        return a, b
    end
    local a, b = vanillaWeaponCreator(weapon, gun.base, ...)
    weapon.tag = tag
    weapon.ezShotgun = nil
    for k, v in pairs(gun.stats) do weapon[k] = v end
    weapon.jammed = 0
    -- pictures in hand and on the ground: the base gun's until it has its own
    -- (made here, not at load: the game loads its pictures after the mods run)
    -- its own drawn picture (script_gunPictures.lua) when there is one
    for _, p in ipairs({ "top_", "side_" }) do
        if rawget(_G, p .. tag) == nil then
            local own = EZ.gunPicture and EZ.gunPicture(tag, p == "top_" and "top" or "side")
            rawset(_G, p .. tag, own or rawget(_G, p .. (gun.picture or gun.base)))
        end
    end
    return a, b
end

-- What kind of gun this is, for the trade; nil = keep it.
function EZ.gunKind(weapon)
    local tag = type(weapon) == "table" and weapon.tag
    if type(tag) ~= "string" or KEEP[tag] or EZ.GUNS[tag] then return nil end
    if tag == "shotgun" then return "shotgun" end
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
