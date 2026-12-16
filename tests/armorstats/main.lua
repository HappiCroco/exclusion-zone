-- Armor gameplay:  lovec tests/armorstats
-- Loads 3FE, the factions, the kits and script_armor.lua, then checks the balance
-- table, damage reduction, durability, bulk, speed, the save round trip, outfit changes
-- and that nothing happens outside a Zone Skirmish. It also reads the armor patches
-- out of the real qm.toml, applies them to the vanilla game source (vanilla-src), checks
-- that the patched files still compile, and runs each payload's text as the game would.
local BASE = (love.filesystem.getSource():gsub("[/\\]+$", "")) .. "/../../"
local FE = BASE .. "../3fe/"
local VANILLA = BASE .. "../../vanilla-src/"

local function readFile(path)
    local f = assert(io.open(path, "rb"), path)
    local text = f:read("*a")
    f:close()
    return text
end

-- ---------------------------------------------------------------- QM patches, applied by hand
local function patternToLua(p)
    local out = {}
    for c in p:gmatch(".") do
        if c == "*" then out[#out + 1] = ".*"
        elseif c == "?" then out[#out + 1] = "."
        elseif c:match("%p") then out[#out + 1] = "%" .. c
        else out[#out + 1] = c end
    end
    return "^" .. table.concat(out) .. "$"
end

-- the armor patches of qm.toml: { id, target, pattern, position, payload, times }
local function armorPatches()
    local list = {}
    for block in readFile(BASE .. "qm.toml"):gmatch("%[%[patches%]%](.-)\n\n") do
        local id = block:match('id = "(ez%-armor[^"]*)"')
        if id then
            list[#list + 1] = {
                id = id,
                target = block:match('target = "(.-)"'),
                pattern = block:match('pattern = "(.-)"\nposition'),
                position = block:match('position = "(.-)"'),
                payload = block:match('payload = "(.-)"\nmatch_indent'),
                times = tonumber(block:match("times = (%d+)")),
            }
        end
    end
    -- the last block has no blank line after it
    local tail = readFile(BASE .. "qm.toml"):match('(%[%[patches%]%]\n%[patches%.pattern%]\nid = "ez%-armor%-speed".*)$')
    if tail then
        list[#list + 1] = {
            id = "ez-armor-speed", target = tail:match('target = "(.-)"'), pattern = tail:match('pattern = "(.-)"\nposition'),
            position = tail:match('position = "(.-)"'), payload = tail:match('payload = "(.-)"\nmatch_indent'),
            times = tonumber(tail:match("times = (%d+)")),
        }
    end
    return list
end

-- applies one patch to a file's text; returns the new text and how many lines matched
local function applyPatch(text, patch)
    local re = patternToLua(patch.pattern)
    local out, hits = {}, 0
    for line in (text .. "\n"):gmatch("(.-)\r?\n") do
        local trimmed = line:match("^%s*(.-)%s*$")
        if trimmed:match(re) then
            hits = hits + 1
            local indent = line:match("^(%s*)")
            if patch.position == "before" then out[#out + 1] = indent .. patch.payload; out[#out + 1] = line
            elseif patch.position == "after" then out[#out + 1] = line; out[#out + 1] = indent .. patch.payload
            else out[#out + 1] = indent .. patch.payload end
        else
            out[#out + 1] = line
        end
    end
    return table.concat(out, "\n"), hits
end

function love.load()
    local ok = true
    local function check(c, m) if not c then ok = false; print("FAIL " .. m) end end
    local function near(a, b, m) check(type(a) == "number" and math.abs(a - b) < 1e-6, m .. ": " .. tostring(a) .. " ~= " .. tostring(b)) end

    -- the game, as stand-ins
    local noop = function() end
    for _, n in ipairs({ "infantryUpdate", "vehicleUpdate", "soldierHit", "soldierHit2", "soldierMissed", "soldierMissed2",
        "death", "gib", "dropLoot", "vehicleHitBySmallArms" }) do _G[n] = noop end
    function randNbr(n) return math.random(n) end
    love.graphics = { push = noop, pop = noop, setColor = noop, setFont = noop, rectangle = noop, print = noop }
    assert(loadfile(FE .. "script_threeFE.lua"))()
    package.preload["msEngine/exclusion-zone"] = assert(loadfile(BASE .. "qm/msEngine.lua"))
    require("msEngine/exclusion-zone")
    player = { gameType = 1, ezSkirmish = true, deployedTroops = {}, deployedVehicles = {} }
    assert(loadfile(BASE .. "script_factions.lua"))()
    assert(loadfile(BASE .. "script_look.lua"))()
    assert(loadfile(BASE .. "script_skirmish.lua"))()
    assert(loadfile(BASE .. "script_armor.lua"))()
    local EZ, T = exclusionZone, threeFE
    QM = nil
    T.setMatch("drifters", "cordon") -- what entering a Zone Skirmish does

    local function soldier(team, kit, extra)
        local u = { team = team, faction = (team == "cordon" or team == "bandits" or team == "choir" or team == "contractors") and "axis" or "allied",
            tag = "grunt", skill = 45, tracer = 0, health = 100, dead = 0, playerControlled = 0, ezKit = kit }
        for k, v in pairs(extra or {}) do u[k] = v end
        return u
    end

    -- 1. every registered kit has a valid armor, and the table is sound
    local problems = EZ.validateArmor()
    check(#problems == 0, "validateArmor: " .. table.concat(problems, "; "))
    local kits = {}
    for name in pairs(soldierKits) do if name:match("^ez") then kits[#kits + 1] = name end end
    table.sort(kits)
    check(#kits == 40, "registered kits: " .. #kits)
    check(EZ.armorStats("ezCS3b").name == "CS-3b" and EZ.armorStats("ezCS3b").family == "cs3a", "CS-3b family")
    check(EZ.armorStats("ezSSP99M").family == "seva" and EZ.armorStats("ezSSP99M").name == "SSP-99M", "scientific suit")
    check(EZ.armorStats("ezEcoSilver").powered and EZ.armorStats("ezEcoAmber").powered, "Ecologist frames")
    for _, kit in ipairs(kits) do
        local s = EZ.armorStats(kit)
        check(s ~= nil, kit .. " has no armor family")
        if s then
            check(type(s.protection) == "number" and s.protection >= 0 and s.protection < 1, kit .. " protection")
            check(s.durability > 0 and s.speed > 0 and s.speed <= 1 and s.bulk >= 0, kit .. " numbers")
            check(s.radiation == 0 and s.anomaly == 0, kit .. " reserved resistances")
        end
    end
    for kit in pairs(EZ.KIT_ARMOR) do check(soldierKits[kit], kit .. " is mapped but not registered") end
    check(EZ.armorStats("stoss") == nil, "another mod's uniform has armor")
    -- the starting balance table
    local expected = {
        banditJacket = { 0.06, 10, 1.00, 0 }, trenchCoat = { 0.10, 18, 1.00, 0 }, wind = { 0.30, 70, 0.98, 0.02 },
        soldier = { 0.34, 82, 0.97, 0.02 }, sunrise = { 0.52, 175, 0.95, 0.05 }, cs3a = { 0.52, 180, 0.95, 0.05 }, cs2 = { 0.58, 220, 0.90, 0.07 },
        seva = { 0.45, 130, 0.90, 0.07 }, nighthunter = { 0.58, 225, 0.92, 0.07 }, guardian = { 0.62, 260, 0.88, 0.10 },
        berill = { 0.70, 375, 0.85, 0.12 }, cs1 = { 0.70, 385, 0.83, 0.12 }, ibaz = { 0.74, 455, 0.78, 0.16 }, skat9 = { 0.78, 565, 0.75, 0.20 },
        exoskeleton = { 0.85, 900, 0.60, 0 },
    }
    for family, e in pairs(expected) do
        local f = EZ.ARMOR_FAMILIES[family]
        check(f and f.protection == e[1] and f.durability == e[2] and f.speed == e[3] and f.bulk == e[4], "balance of " .. family)
    end
    -- variants inherit their family
    check(EZ.armorStats("ezBulat").protection == EZ.armorStats("ezMonolithSkat").protection
        and EZ.armorStats("ezMercSkat").durability == EZ.armorStats("ezCS12p").durability, "variants differ")

    -- 2. powered frames: zero bulk, the slowest in the game
    local slowest = 1
    for _, f in pairs(EZ.ARMOR_FAMILIES) do slowest = math.min(slowest, f.speed) end
    for _, kit in ipairs(kits) do
        local s = EZ.armorStats(kit)
        if s.powered then
            check(s.bulk == 0, kit .. " powered with bulk " .. s.bulk)
            check(s.speed == slowest, kit .. " is not the slowest")
        else
            check(s.speed > slowest, kit .. " is as slow as an exoskeleton")
        end
    end
    EZ.ARMOR_FAMILIES.exoskeleton.bulk = 0.25
    EZ.armorChanged()
    check(EZ.armorStats("ezExo").bulk == 0 and #EZ.validateArmor() > 0, "an exoskeleton kept bulk")
    EZ.ARMOR_FAMILIES.exoskeleton.bulk = 0
    EZ.armorChanged()

    -- 3. damage reduction and durability
    local u = soldier("wardens", "ezDutyBulat")
    local a = EZ.getArmor(u)
    check(a and a.family == "skat9" and a.condition == 565 and a.durability == 565 and not a.broken, "fresh SKAT-9")
    near(EZ.armorHit(u, 100), 22, "78% off a hit of 100")
    near(select(1, EZ.getArmorCondition(u)), 487, "condition after one hit")
    near(EZ.armorHit(u, 40), 8.8, "78% off a hit of 40")
    near(EZ.getArmorCondition(u), 455.8, "condition after two hits")
    check(EZ.armorHit(u, 0) == 0 and EZ.armorHit(u, -5) == -5 and EZ.armorHit(u, nil) == nil, "odd damage passes through")
    near(EZ.getArmorCondition(u), 455.8, "odd damage cost durability")
    local s = soldier("drifters", "ezSunrise")
    near(EZ.armorHit(s, 50), 24, "Sunrise 52%")
    local jacket = soldier("bandits", "ezBandits")
    near(EZ.armorHit(jacket, 100), 94, "jacket 6%")
    -- the armor never creates damage or heals
    for _, kit in ipairs(kits) do
        local t = soldier("drifters", nil, { modularVariant = kit }) -- kitFor answers a variant first
        check(EZ.getArmor(t) and EZ.getArmor(t).kit == kit, kit .. " is not found on a soldier")
        local through = EZ.armorHit(t, 37)
        check(through > 0 and through < 37, kit .. " damage through " .. tostring(through))
        check(EZ.getArmorCondition(t) < EZ.armorStats(kit).durability, kit .. " did not wear")
    end

    -- 4. wearing out and breaking
    local w = soldier("wardens", "ezDutyBulat")
    local hits = 0
    while EZ.getArmorProtection(w) > 0 and hits < 1000 do EZ.armorHit(w, 20); hits = hits + 1 end
    check(hits == math.ceil(565 / 15.6), "hits to break with 20-damage hits: " .. hits) -- 15.6 soaked per hit
    local cond, max = EZ.getArmorCondition(w)
    check(cond == 0 and max == 565, "condition when broken " .. tostring(cond))
    check(EZ.armorHit(w, 80) == 80 and EZ.getArmorProtection(w) == 0, "broken armor still protects")
    check(EZ.getArmorBulk(w) == 0.20 and EZ.getArmorSpeed(w) == 0.75, "broken armor stopped weighing")
    local ba = EZ.getArmor(w)
    check(ba and ba.broken and ba.kit == "ezDutyBulat" and ba.effectiveProtection == 0 and ba.protection == 0.78, "broken armor is no longer equipped")
    check(EZ.kitFor(w) == "ezDutyBulat", "broken armor changed the look")
    local lines = EZ.armorLines(w)
    check(lines[2][2] == "BROKEN 0/565" and lines[3][2] == "0%", "broken tooltip " .. lines[2][2] .. " " .. lines[3][2])
    -- the last points: the armor takes what it has left, the rest goes through
    local last = soldier("wardens", "ezDutyBulat")
    EZ.damageArmor(last, 562)
    near(EZ.getArmorCondition(last), 3, "damageArmor")
    near(EZ.armorHit(last, 100), 97, "armor with 3 left takes 3")
    check(EZ.getArmorCondition(last) == 0, "armor not used up")
    check(EZ.damageArmor(last, 10) == 0 and EZ.damageArmor(last, -4) == 0 and EZ.damageArmor(last, 0) == 0, "damageArmor on broken armor")
    -- one hit is counted once: two different men don't share armor
    local x1, x2 = soldier("wardens", "ezDutyBulat"), soldier("wardens", "ezDutyBulat")
    EZ.armorHit(x1, 100)
    near(EZ.getArmorCondition(x2), 565, "armor shared between soldiers")
    -- dead men don't wear their armor out
    local corpse = soldier("wardens", "ezDutyBulat", { dead = 1 })
    check(EZ.armorHit(corpse, 100) == 100 and not corpse.ezArmor, "armor on a corpse")

    -- the owner's targets: rifle hits (average 42) to kill a 100 HP soldier
    local function hitsToKill(kit, dmg)
        local t, hp, n = soldier("wardens", nil, { modularVariant = kit }), 100, 0 -- kitFor answers a variant first
        while hp > 0 and n < 1000 do hp = hp - EZ.armorHit(t, dmg); n = n + 1 end
        return n, EZ.getArmorProtection(t) > 0
    end
    local function wantHits(kit, lo, hi, name)
        local n, armored = hitsToKill(kit, 42)
        check(n >= lo and n <= hi, name .. " rifle hits to kill: " .. n .. " (wanted " .. lo .. "-" .. hi .. ")")
        check(armored, name .. " broke before its wearer died")
    end
    wantHits("ezDutyExo", 15, 17, "exoskeleton")
    wantHits("ezDutyBulat", 10, 12, "SKAT-9")
    wantHits("ezBerill", 8, 8, "Berill-5M")
    wantHits("ezSunrise", 5, 5, "Sunrise")
    check(hitsToKill("ezBandits", 42) == 3, "jacket rifle hits to kill")

    -- 5. bulk: effective combat, the real skill untouched
    local b = soldier("wardens", "ezDutyBulat", { skill = 45 })
    check(EZ.getEffectiveCombat(b) == 36 and b.skill == 45, "SKAT-9 bulk 20% on skill 45")
    for _ = 1, 1000 do EZ.getEffectiveCombat(b); EZ.armorHit(b, 5) end
    check(b.skill == 45 and EZ.getEffectiveCombat(b) == 36, "bulk piled up or changed the skill")
    local five = soldier("cordon", "ezBerill", { skill = 45 })
    check(EZ.getEffectiveCombat(five) == 40, "bulk 12% on skill 45 (39.6 rounds to 40)")
    local exo = soldier("wardens", "ezDutyExo", { skill = 45 })
    check(EZ.getEffectiveCombat(exo) == 45 and EZ.getArmorBulk(exo) == 0, "exoskeleton bulk")
    -- a share, so a weak soldier loses the same fraction, never to nothing
    local german = soldier("cordon", "ezBulat", { skill = 6 })
    check(EZ.getEffectiveCombat(german) == 5 and german.skill == 6, "SKAT-9 on a skill-6 German: " .. EZ.getEffectiveCombat(german))
    local green = soldier("wardens", "ezDutyBulat", { skill = 1 })
    check(EZ.getEffectiveCombat(green) == 1 and green.skill == 1, "effective combat below 1")
    check(EZ.getEffectiveCombat(soldier("wardens", "ezDutyBulat", { skill = 3 })) == 2, "skill 3 under 20%")
    check(EZ.getEffectiveCombat({ skill = 30 }) == 30 and EZ.getEffectiveCombat({}) == nil, "unarmored skill")
    -- bulk and speed are independent
    check(EZ.getArmorSpeed(b) == 0.75 and EZ.getArmorSpeed(exo) == 0.60 and EZ.getArmorBulk(exo) == 0, "speed/bulk independence")
    -- skill gained while armored is kept
    b.skill = b.skill + 5
    check(EZ.getEffectiveCombat(b) == 40 and b.skill == 50, "gained skill")

    -- 6. outfit changes keep the condition's fraction
    local m = soldier("cordon", nil, { tag = "axis" })
    check(EZ.kitFor(m) == "ezSoldier" and EZ.getArmor(m).family == "soldier", "Military starts in the uniform")
    EZ.armorHit(m, 100)
    near(EZ.getArmorCondition(m), 48, "uniform after a hit of 100")
    m.tag = "jager"
    check(EZ.kitFor(m) == "ezBerill", "promotion changes the kit")
    local cond2, max2 = EZ.getArmorCondition(m)
    check(max2 == 375, "Berill durability " .. tostring(max2))
    near(cond2, 375 * 48 / 82, "same fraction of condition after the promotion")
    m.tag = "axis"
    near(EZ.getArmorCondition(m), 48, "back in the uniform: nothing restored")
    -- a broken suit stays broken through a promotion
    EZ.damageArmor(m, 1000)
    m.tag = "officer"
    check(EZ.kitFor(m) == "ezBulat" and EZ.getArmorCondition(m) == 0 and EZ.getArmorProtection(m) == 0, "promotion repaired armor")
    m.tag = "axis"
    check(EZ.getArmorCondition(m) == 0, "demotion repaired armor")
    -- a bonus never doubles: still the one family's numbers
    check(EZ.getArmorBulk(m) == 0.02 and EZ.getArmorSpeed(m) == 0.97, "stale numbers after outfit changes")
    -- balance numbers changed between versions: the same fraction again
    local sun = soldier("drifters", "ezSunrise")
    EZ.armorHit(sun, 100)
    near(EZ.getArmorCondition(sun), 123, "Sunrise after a hit of 100")
    EZ.ARMOR_FAMILIES.sunrise.durability = 350
    EZ.armorChanged()
    near(EZ.getArmorCondition(sun), 246, "rescaled after a balance change")
    EZ.ARMOR_FAMILIES.sunrise.durability = 175
    EZ.armorChanged()
    -- per-kit override
    EZ.ARMOR_OVERRIDES.ezMonolithExo = { protection = 0.90 }
    EZ.armorChanged()
    check(EZ.armorStats("ezMonolithExo").protection == 0.90 and EZ.armorStats("ezExo").protection == 0.85, "override")
    EZ.ARMOR_OVERRIDES = {}
    EZ.armorChanged()

    -- 7. save and load: the armor comes back as it was
    package.preload["includes/ser"] = assert(loadfile(VANILLA .. "includes/ser.lua"))
    local ser = require("includes/ser")
    local saved = soldier("wardens", "ezDutyBulat")
    EZ.armorHit(saved, 100)
    EZ.armorHit(saved, 33)
    local before = EZ.getArmorCondition(saved)
    local reloaded = loadstring(ser({ deployedTroops = { saved } }))().deployedTroops[1]
    check(reloaded.ezArmor and reloaded.ezArmor.kit == "ezDutyBulat", "armor record not saved")
    near(EZ.getArmorCondition(reloaded), before, "condition after a reload")
    near(EZ.armorHit(reloaded, 100), 22, "reloaded armor protects")
    near(EZ.getArmorCondition(reloaded), before - 78, "reloaded armor wears")
    check(reloaded.skill == 45, "skill after a reload")

    -- 8. 3FE rewrites faction words from the acting unit's view: the armor must not care
    T.addTeam({ id = "dummy", role = "axis" })
    local viewed = soldier("wardens", "ezDutyExo", { team = nil, faction = "allied" })
    player.deployedTroops = { viewed }
    T.setTeam(viewed, "wardens")
    local kitBefore = EZ.getArmor(viewed).kit
    T.setView("cordon")
    check(EZ.getArmor(viewed).kit == kitBefore and EZ.getArmorSpeed(viewed) == 0.60, "armor changed with the view")
    T.setView(T.playerTeam)
    local noTeam = soldier(nil, nil, { team = nil, faction = "axis", tag = "axis" })
    noTeam.team = nil
    player.deployedTroops = { noTeam }
    check(EZ.getArmor(noTeam) and EZ.getArmor(noTeam).kit == "ezSoldier" and noTeam.team == "cordon", "soldier without a team yet")

    -- 9. nothing outside a Zone Skirmish, or with the option off
    local out = soldier("wardens", "ezDutyBulat", { skill = 45 })
    player.ezSkirmish = nil
    check(EZ.getArmor(out) == nil and EZ.getArmorSpeed(out) == 1 and EZ.getArmorBulk(out) == 0, "armor outside a skirmish")
    check(EZ.armorHit(out, 100) == 100 and EZ.getEffectiveCombat(out) == 45 and EZ.armorLines(out) == nil, "effects outside a skirmish")
    check(out.ezArmor == nil, "armor record made outside a skirmish")
    check(EZ.damageArmor(out, 50) == 0, "durability changed outside a skirmish")
    player.ezSkirmish = true
    QM = { settings = { ["exclusion-zone"] = { armor = false } } }
    check(EZ.getArmor(out) == nil and EZ.armorHit(out, 100) == 100, "armor with the option off")
    QM = nil
    check(EZ.getArmor(out) ~= nil, "armor with the option on")

    -- 10. tooltip text
    local tip = EZ.armorLines(soldier("wardens", "ezDutyBulat"))
    local function flat(lines) local t = {} for i, l in ipairs(lines) do t[i] = l[1] .. l[2] end return table.concat(t, "|") end
    check(flat(tip) == "Armor: SKAT-9|Condition: 565/565|Protection: 78%|Movement: 75%|Bulk: -20% CBT", "SKAT-9 tooltip " .. flat(tip))
    local hurt = soldier("wardens", "ezDutyExo")
    EZ.damageArmor(hurt, 32)
    check(flat(EZ.armorLines(hurt)) == "Armor: Exoskeleton|Condition: 868/900|Protection: 85%|Movement: 60%|Bulk: 0% CBT", "exoskeleton tooltip " .. flat(EZ.armorLines(hurt)))
    local almost = soldier("wardens", "ezDutyExo")
    EZ.damageArmor(almost, 899.6)
    check(EZ.armorLines(almost)[2][2] == "1/900", "almost broken reads 1/900, " .. EZ.armorLines(almost)[2][2])

    -- 11. the qm.toml patches: applied to the game's own source, they compile and the
    -- payload text does what the armor module promises
    local patches = armorPatches()
    check(#patches == 8, "armor patches found in qm.toml: " .. #patches)
    local texts = {}
    for _, p in ipairs(patches) do
        check(p.target and p.pattern and p.position and p.payload and p.times, "patch " .. p.id .. " is incomplete")
        if p.target then
            texts[p.target] = texts[p.target] or readFile(VANILLA .. p.target)
            local hits
            local matched
            texts[p.target], matched = applyPatch(texts[p.target], p)
            check(matched == p.times, p.id .. " matches " .. matched .. " lines, expected " .. tostring(p.times))
        end
    end
    for target, text in pairs(texts) do
        local fn, err = loadstring(text, "=" .. target)
        check(fn ~= nil, "patched " .. target .. " does not compile: " .. tostring(err))
    end
    local payload = {}
    for _, p in ipairs(patches) do payload[p.id] = p.payload end

    player.deployedTroops = { soldier("wardens", "ezDutyBulat", { skill = 45 }), soldier("cordon", "ezBerill", { skill = 45 }) }
    local function run(id, source, args)
        local fn, err = loadstring("local damage, exDamage, currentSpeed, tgt, i, idz, dude, defender, attacker = ...\n" .. source .. "\nreturn damage, exDamage, currentSpeed, baseBonus, aSkill, dSkill", id)
        check(fn ~= nil, id .. " payload does not compile: " .. tostring(err))
        if fn then return fn(unpack(args, 1, 9)) end
    end
    -- hits: bullets and vehicle guns
    local d1 = run("hit", payload["ez-armor-hit"], { 100, nil, nil, 1 })
    near(d1, 22, "hit payload")
    -- blast fragments
    local _, e1 = run("frag", payload["ez-armor-frag"], { nil, 80, nil, nil, nil, nil, player.deployedTroops[2] })
    near(e1, 24, "frag payload (Berill 70%)")
    -- melee
    local m1 = run("melee", payload["ez-armor-melee"], { 60, nil, nil, nil, nil, nil, nil, player.deployedTroops[1] })
    near(m1, 13.2, "melee payload")
    -- aim: skill less the bulk share; the +25 anti-armor shot; the tracer bonus
    local _, _, _, bb = run("aim", "local baseBonus\n" .. payload["ez-armor-aim"], { nil, nil, nil, nil, nil, 1 })
    near(bb, 36, "aim payload")
    local _, _, _, bb2 = run("aimAt", "local baseBonus\n" .. payload["ez-armor-aim-at"], { nil, nil, nil, nil, nil, 2 })
    near(bb2, 40 + 25, "anti-armor aim payload")
    -- melee skills
    local _, _, _, _, aS = run("meleeA", "local aSkill\n" .. payload["ez-armor-melee-attack"], { nil, nil, nil, nil, nil, nil, nil, nil, player.deployedTroops[1] })
    near(aS, 36, "melee attack payload")
    local _, _, _, _, _, dS = run("meleeD", "local dSkill\n" .. payload["ez-armor-melee-defend"], { nil, nil, nil, nil, nil, nil, nil, player.deployedTroops[2] })
    near(dS, 40, "melee defence payload")
    -- speed: weapon bulk comes off first, then the armor's multiplier
    local _, _, sp = run("speed", "currentSpeed = 76\n" .. payload["ez-armor-speed"], { nil, nil, nil, nil, 1 })
    near(sp, 57, "speed payload")
    -- and every payload leaves the soldier's numbers alone
    check(player.deployedTroops[1].skill == 45 and player.deployedTroops[2].skill == 45, "payloads changed the skill")
    -- outside a skirmish every payload is a no-op
    player.ezSkirmish = nil
    near(run("hit", payload["ez-armor-hit"], { 100, nil, nil, 1 }), 100, "hit payload outside")
    local _, _, _, bb3 = run("aim", "local baseBonus\n" .. payload["ez-armor-aim"], { nil, nil, nil, nil, nil, 1 })
    near(bb3, 45, "aim payload outside")
    local _, _, sp2 = run("speed", "currentSpeed = 76\n" .. payload["ez-armor-speed"], { nil, nil, nil, nil, 1 })
    near(sp2, 76, "speed payload outside")
    -- the game without the mod's global: the payloads must not break
    player.ezSkirmish = true
    local keep = exclusionZone
    exclusionZone = nil
    near(run("hit", payload["ez-armor-hit"], { 100, nil, nil, 1 }), 100, "hit payload without the mod")
    local _, _, _, bb4 = run("aim", "local baseBonus\n" .. payload["ez-armor-aim"], { nil, nil, nil, nil, nil, 1 })
    near(bb4, 45, "aim payload without the mod")
    exclusionZone = keep

    print(ok and "Exclusion Zone armor: all checks passed" or "Exclusion Zone armor: FAILED")
    love.event.quit(ok and 0 or 1)
end
