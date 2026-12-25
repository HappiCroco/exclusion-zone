-- lovec tests/armor [home] [preview|sunrise|duty|scientific|exo|cs1|cs3b|clearsky|berill|skat9|skins|wardrobe|military|dutysuits|heavy|night|freedom|eco|showcase].
local base = love.filesystem.getSource() .. "/../../"
local function loadMod(name, file)
    package.preload[name] = assert(loadfile(base .. file))
end

local function run(home, preview)
    if home then
        local f = assert(io.open(base .. "../modular-soldiers/script_engine.lua", "rb"))
        local list = f:read("*a"):match("local MODULES = (%b{})")
        f:close()
        for name in list:gmatch('"(%w+)"') do
            loadMod("includes/mods/modularSoldiers/" .. name, "../modular-soldiers/script_" .. name .. ".lua")
        end
        loadMod("msEngine/modularSoldiers", "../modular-soldiers/script_engine.lua")
    end
    loadMod("msEngine/exclusion-zone", "qm/msEngine.lua")
    local engine = require("msEngine/exclusion-zone")
    assert(engine.from == (home and "modularSoldiers" or "exclusion-zone"))
    assert(loadfile(base .. "../3fe/script_threeFE.lua"))()
    assert(loadfile(base .. "script_factions.lua"))()
    assert(loadfile(base .. "script_look.lua"))()
    assert(loadfile(base .. "script_skirmish.lua"))()
    player = { ezSkirmish = true }
    local kits = { "ezSunrise", "ezSEVA", "ezExo", "ezDuty", "ezFreedom", "ezBandits",
        "ezEcologists", "ezSoldier", "ezMonolith", "ezMercenaries", "ezCS2", "ezMonolithScientific", "ezMonolithExo",
        "ezTrenchCoat", "ezCS1", "ezCS3a", "ezClearSky", "ezBerill", "ezBulat", "ezMilitary",
        "ezMercSunrise", "ezMercBerill", "ezDutyBerill", "ezDutyBulat", "ezDutyExo",
        "ezMonolithSkat", "ezMercSkat", "ezLootedSkat", "ezFreedomSkat", "ezCS12p", "ezIBAz", "ezNighthunter",
        "ezWind","ezGuardian","ezFreedomExo","ezEcoSEVA","ezSSP99M","ezEcoSilver","ezEcoAmber","ezCS3b" }
    local states = { "idle", "aim", "reload3", "pinCover", "proneAim", "pinned", "dead" }
    local labels = { "Sunrise", "SEVA", "Exoskeleton", "Duty", "Freedom", "Bandits", "Ecologists",
        "Military", "Monolith", "Mercenaries", "Clear Sky" }
    local teams = { "drifters", "drifters", "drifters", "wardens", "openSky", "bandits", "institute",
        "cordon", "choir", "contractors", "clearSky", "choir", "choir", "bandits","clearSky","clearSky","clearSky",
        "cordon","cordon","cordon","contractors","contractors","wardens","wardens","wardens",
        "choir","contractors","bandits","openSky","clearSky","wardens","contractors",
        "openSky","openSky","openSky","institute","institute","institute","institute","clearSky" }
    local lg = love.graphics
    -- Shared models must use the same drawing code and distinct palettes.
    for _, group in ipairs({
        {"ezMonolithScientific","ezSEVA","ezEcologists","ezClearSky","ezEcoSEVA","ezSSP99M"},
        {"ezMonolithExo","ezExo","ezMilitary","ezMercenaries","ezFreedomExo","ezEcoSilver","ezEcoAmber"},
        {"ezBerill","ezMercBerill","ezGuardian"}, {"ezSunrise","ezMercSunrise"}, {"ezMonolith","ezNighthunter"},
    }) do
        local original = soldierKits[group[1]]
        for i=2,#group do
            local variant = soldierKits[group[i]]
            assert(variant.parts.helmet.draw == original.parts.helmet.draw, group[i])
            assert(variant.colors.uniform ~= original.colors.uniform, group[i])
            assert((variant.vest or variant.berill) ~= (original.vest or original.berill), group[i])
        end
    end
    assert(soldierKits.ezIBAz.ibaz and not soldierKits.ezIBAz.bulat)
    assert(soldierKits.ezDutyBulat.bulat.redTabs and not soldierKits.ezBulat.bulat.skat)
    for _,id in ipairs({"ezMonolithSkat","ezMercSkat","ezLootedSkat","ezFreedomSkat","ezCS12p","ezDutyBulat"}) do
        local k = soldierKits[id]
        assert(k.bulat.skat and k.parts.helmet.draw == soldierKits.ezBulat.parts.helmet.draw, id)
    end
    if preview == "showcase" then
        local poster = require("showcase")(kits, teams)
        print("PNG " .. love.data.encode("string", "base64", poster:newImageData():encode("png")))
        return
    end
    local focus = ({duty="ezDuty", sunrise="ezSunrise", scientific="ezMonolithScientific", exo="ezMonolithExo",
        cs1="ezCS1", cs3b="ezCS3b", berill="ezBerill", skat9="ezBulat", night="ezNighthunter"})[preview]
    local closeup = focus ~= nil
    local sheet = closeup and lg.newCanvas(1080, 1020) or preview == "preview" and lg.newCanvas(1120, 1190)
    local skins = {ezSunrise=1, ezDuty=2, ezFreedom=3, ezMonolith=4}
    local columns = {idle=1, aim=2, pinCover=3, proneAim=4, dead=5}
    local lineup = preview == "skins" or preview == "wardrobe" or preview == "military" or preview == "dutysuits"
    local names = {"LONERS", "DUTY", "FREEDOM", "MONOLITH"}
    if preview == "dutyvests" then
        lineup = true
        skins = {ezIBAz=1,ezDutyBulat=2}
        names = {"DUTY    /    IBAz","DUTY    /    SKAT-9 BULAT"}
    elseif preview == "clearsky" then
        lineup = true
        skins = {ezCS3a=1,ezCS3b=2,ezCS2=3,ezCS1=4,ezClearSky=5,ezCS12p=6}
        names = {"CLEAR SKY    /    CS-3a","CLEAR SKY    /    CS-3b","CLEAR SKY    /    CS-2",
            "CLEAR SKY    /    CS-1","CLEAR SKY    /    SEVA","CLEAR SKY    /    CS-12p"}
    elseif preview == "eco" then
        lineup = true
        skins = {ezEcologists=1,ezEcoSEVA=2,ezSSP99M=3,ezEcoSilver=4,ezEcoAmber=5}
        names = {"ECOLOGISTS    /    ORANGE SEVA","ECOLOGISTS    /    COMBAT SEVA",
            "ECOLOGISTS    /    SSP-99M SCIENTIFIC","ECOLOGISTS    /    SILVER EXOSKELETON",
            "ECOLOGISTS    /    AMBER EXOSKELETON"}
    elseif preview == "freedom" then
        lineup = true
        skins = {ezWind=1,ezFreedom=2,ezGuardian=3,ezFreedomSkat=4,ezFreedomExo=5}
        names = {"FREEDOM    /    WIND OF FREEDOM","FREEDOM    /    SUNRISE","FREEDOM    /    GUARDIAN OF FREEDOM",
            "FREEDOM    /    LIBERATED SKAT-9","FREEDOM    /    EXOSKELETON"}
    elseif preview == "heavy" then
        lineup = true
        skins = {ezMonolithSkat=1,ezMercSkat=2,ezLootedSkat=3,ezFreedomSkat=4,ezCS12p=5,ezIBAz=6,ezNighthunter=7}
        names = {"MONOLITH    /    SKAT-9","MERCENARIES    /    SKAT-9","BANDITS    /    LOOTED SKAT-9",
            "FREEDOM    /    LIBERATED SKAT-9","CLEAR SKY    /    CS-12p SKAT-9","DUTY    /    IBAz",
            "MERCENARIES    /    STS-N NIGHTHUNTER"}
    elseif preview == "military" then
        skins = {ezSoldier=1, ezBerill=2, ezBulat=3, ezMilitary=4}
        names = {"MILITARY    /    SOLDIER UNIFORM","MILITARY    /    BERILL-5M",
            "MILITARY    /    SKAT-9 BULAT","MILITARY    /    EXOSKELETON    (OPTIONAL)"}
    elseif preview == "dutysuits" then
        skins = {ezDuty=1, ezDutyBerill=2, ezDutyBulat=3, ezIBAz=4, ezDutyExo=5}
        names = {"DUTY    /    SUNRISE","DUTY    /    BERILL-5M",
            "DUTY    /    SKAT-9 BULAT","DUTY    /    IBAz","DUTY    /    EXOSKELETON"}
    elseif preview == "skins" then
        skins.ezMercSunrise = 5
        names[5] = "MERCENARIES"
    elseif preview == "wardrobe" then
        skins = {ezBandits=1, ezTrenchCoat=2, ezCS3a=3, ezCS2=4, ezCS1=5, ezMonolithExo=6}
        names = {"BANDITS    /    JACKET","BANDITS    /    LEATHER TRENCH COAT","CLEAR SKY    /    CS-3a",
            "CLEAR SKY    /    CS-2","CLEAR SKY    /    CS-1","MONOLITH    /    EXOSKELETON"}
    end
    if lineup then
        sheet = lg.newCanvas(1100, 290 * #names)
        lg.setCanvas(sheet)
        lg.clear(0.28, 0.29, 0.24, 1)
        for i, name in ipairs(names) do
            local top = (i-1)*290
            lg.setColor(0.13,0.15,0.12,1)
            lg.rectangle("fill",0,top,1100,34)
            lg.setColor(1,0.87,0.55,1)
            lg.print(name,18,top+7,0,1.2)
            lg.print(preview == "skins" and "SUNRISE   /   GAME SCALE BELOW" or "GAME SCALE BELOW", 820,top+9)
        end
        lg.setCanvas()
    elseif closeup then
        lg.setCanvas(sheet)
        lg.clear(0.27, 0.29, 0.24, 1)
        lg.setColor(0.12, 0.14, 0.11, 1)
        lg.rectangle("fill", 0, 0, 1080, 60)
        lg.setColor(1, 0.87, 0.55, 1)
        local title = preview == "exo" and "MONOLITH    /    EXOSKELETON"
            or preview == "night" and "MERCENARIES    /    STS-N NIGHTHUNTER"
            or preview == "berill" and "MILITARY    /    BERILL-5M"
            or preview == "skat9" and "MILITARY    /    SKAT-9 BULAT"
            or preview == "cs1" and "CLEAR SKY    /    CS-1"
            or preview == "cs3b" and "CLEAR SKY    /    CS-3b"
            or preview == "scientific" and "MONOLITH    /    SCIENTIFIC"
            or (preview == "duty" and "DUTY" or "LONERS") .. "    /    SUNRISE"
        lg.print(title, 24, 17, 0, 1.5)
        lg.print("MODULAR SOLDIERS     /     Detail and game scale", 630, 20, 0, 1.2)
        lg.setCanvas()
    elseif sheet then
        lg.setCanvas(sheet)
        lg.clear(0.35, 0.36, 0.29, 1)
        lg.setColor(0.18, 0.19, 0.16, 1)
        for i = 0, 3 do lg.rectangle("fill", 0, i * 300, 1120, 32) end
        lg.setColor(1, 0.88, 0.52, 1)
        for i = 1, 3 do lg.print("LONERS   /   " .. labels[i]:upper(), 15, 300 * (i - 1) + 8) end
        lg.print("FACTIONS   /   STANDARD KIT", 15, 908)
        lg.setCanvas()
    end
    local count = 0
    for row, kit in ipairs(kits) do
        local unit = { team = teams[row], name = "Jones", tag = soldierPoses.FAMILY[kit] }
        if row <= 3 or row > #labels then unit.ezKit = kit end
        assert(exclusionZone.kitFor(unit) == kit)
        local poses, included = {}, {}
        for _, state in ipairs(states) do
            poses[#poses + 1], included[state] = state, true
        end
        for _, state in ipairs(soldierPoses.ORDER) do
            if not included[state] and soldierPoses.get(state, kit) then
                poses[#poses + 1] = state
            end
        end
        for col, state in ipairs(poses) do
            unit.state = state
            assert(soldierPoses.get(state, kit), kit .. "/" .. state)
            local image = assert(modularSoldiers.frame(unit), kit .. "/" .. state)
            assert(image == modularSoldiers.frame(unit), "frame cache")
            if state == "dead" then assert(modularSoldiers.decoFrame({ modularVariant = kit }) == image) end
            count = count + 1
            if lineup then
                if skins[kit] and columns[state] then
                    local x, y = (columns[state]-0.5)*220, (skins[kit]-1)*290+133
                    local w,h = image:getDimensions()
                    local scale = h > 105 and 1.45 or state == "pinCover" and 2.25 or 2.7
                    lg.setCanvas(sheet)
                    lg.setColor(1,1,1,1)
                    image:setFilter("nearest","nearest")
                    lg.draw(image,x,y,0,scale,scale,w/2,h/2)
                    image:setFilter("linear","linear")
                    lg.draw(image,x,y+121,0,0.5,0.5,w/2,h/2)
                    lg.setCanvas()
                end
            elseif closeup and kit == focus and col <= 7 and col ~= 6 then
                local i = col == 7 and 5 or col - 1
                local x, y = (i % 3) * 360 + 180, math.floor(i / 3) * 460 + 275
                local caption = ({ "Idle", "Aim", "Reload", "Cover", "Prone", "Fallen" })[i + 1]
                local w, h = image:getDimensions()
                local scale = h > 105 and 3 or 4
                lg.setCanvas(sheet)
                lg.setColor(1, 1, 1, 1)
                lg.printf(caption, x - 150, y - 198, 200, "center", 0, 1.5)
                image:setFilter("nearest", "nearest")
                lg.draw(image, x, y + 14, 0, scale, scale, w / 2, h / 2)
                image:setFilter("linear", "linear")
                lg.draw(image, x, y + 233, 0, 0.5, 0.5, w / 2, h / 2)
                lg.setCanvas()
            elseif sheet and not closeup and row <= #labels and ((row <= 3 and col <= #states) or col == 1) then
                lg.setCanvas(sheet)
                local x = row <= 3 and (col - 0.5) * 160 or (row - 3.5) * 140
                local y = (row <= 3 and row - 1 or 3) * 300 + 141
                lg.setColor(1, 1, 1, 1)
                lg.printf(row <= 3 and state or labels[row], x - 75, y - 101, 150, "center")
                image:setFilter("nearest", "nearest")
                local w, h = image:getDimensions()
                local scale = h > 105 and 1.3 or 2
                lg.draw(image, x, y + 4, 0, scale, scale, w / 2, h / 2)
                image:setFilter("linear", "linear")
                lg.draw(image, x, y + 120, 0, 0.5, 0.5, w / 2, h / 2)
                lg.setCanvas()
            end
        end
        assert(unit.name == "Jones" and unit.tag == soldierPoses.FAMILY[kit] and not unit.modularVariant)
        player.ezSkirmish = nil
        assert(not modularSoldiers.frame(unit), "ordinary Classic changed")
        player.ezSkirmish = true
    end
    if sheet then print("PNG " .. love.data.encode("string", "base64", sheet:newImageData():encode("png"))) end
    print(count .. " armor frames passed")
end

function love.load(args)
    local ok, err = xpcall(function()
        run(args[1] == "home", args[1] == "home" and args[2] or args[1])
    end, debug.traceback)
    if not ok then print(err) end
    love.event.quit(ok and 0 or 1)
end
