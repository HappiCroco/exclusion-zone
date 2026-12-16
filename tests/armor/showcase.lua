-- lovec tests/armor showcase. Compose the existing frames on a single sheet.
local lg = love.graphics
local function font(file, size)
    local f = io.open("C:/Windows/Fonts/" .. file, "rb")
    if not f then return lg.newFont(size) end
    local bytes = f:read("*a")
    f:close()
    return lg.newFont(love.filesystem.newFileData(bytes, file), size)
end

local rows = {
    {"ezSunrise","ezSEVA","ezExo","ezBandits","ezTrenchCoat"},
    {"ezEcologists","ezEcoSEVA","ezSSP99M","ezEcoSilver","ezEcoAmber"},
    {"ezWind","ezFreedom","ezGuardian","ezFreedomSkat","ezFreedomExo"},
    {"ezDuty","ezDutyBerill","ezDutyBulat","ezIBAz","ezDutyExo"},
    {"ezCS3a","ezCS3b","ezCS2","ezCS1","ezClearSky"},
    {"ezSoldier","ezBerill","ezBulat","ezMilitary","ezCS12p"},
    {"ezMonolith","ezMonolithScientific","ezMonolithSkat","ezMonolithExo","ezLootedSkat"},
    {"ezMercSunrise","ezMercBerill","ezNighthunter","ezMercSkat","ezMercenaries"},
}
local names = {
    ezSunrise="Sunrise", ezSEVA="SEVA", ezExo="Exoskeleton", ezEcologists="Orange SEVA",
    ezEcoSEVA="Combat SEVA", ezSSP99M="SSP-99M Scientific", ezEcoSilver="Silver Exoskeleton", ezEcoAmber="Amber Exoskeleton",
    ezBandits="Bandit Jacket", ezTrenchCoat="Leather Trench Coat", ezDuty="Sunrise", ezFreedom="Sunrise",
    ezCS3a="CS-3a", ezCS3b="CS-3b", ezCS2="CS-2", ezCS1="CS-1", ezClearSky="SEVA",
    ezSoldier="Soldier Uniform", ezBerill="Berill-5M", ezBulat="SKAT-9 Bulat", ezMilitary="Exoskeleton",
    ezMonolith="Monolith Suit", ezMonolithScientific="Scientific Monolith", ezMonolithExo="Exoskeleton",
    ezMercSunrise="Sunrise", ezMercBerill="Berill-5M", ezMercenaries="Exoskeleton",
    ezDutyBerill="Berill-5M", ezDutyBulat="SKAT-9 Bulat", ezDutyExo="Exoskeleton",
    ezMonolithSkat="SKAT-9", ezMercSkat="SKAT-9", ezLootedSkat="Looted SKAT-9",
    ezFreedomSkat="Liberated SKAT-9", ezCS12p="CS-12p SKAT-9", ezIBAz="IBAz", ezNighthunter="STS-N Nighthunter",
    ezWind="Wind of Freedom", ezGuardian="Guardian of Freedom", ezFreedomExo="Exoskeleton",
}
local accents = {
    drifters="ffca53", bandits="cc9976", wardens="f9654f", openSky="acd66e", clearSky="88d8ed",
    cordon="bdc88e", choir="d8d8d1", institute="ff9746", contractors="8faee9",
}
local function color(hex)
    lg.setColor(soldierRig.hex(hex))
end
local function box(hex,x,y,w,h)
    color(hex)
    lg.rectangle("fill",x,y,w,h)
end
local function caption(face,hex,text,x,y)
    lg.setFont(face)
    color(hex)
    lg.print(text,x,y)
end

return function(kits, teams)
    local units = {}
    for i,id in ipairs(kits) do
        local unit = {team=teams[i],ezKit=id,tag=soldierPoses.FAMILY[id]}
        assert(exclusionZone.kitFor(unit)==id, id)
        units[id] = unit
    end
    local title, heading = font("impact.ttf",108),font("ARIALNB.TTF",36)
    local mono,small = font("consolab.ttf",23),font("consola.ttf",20)
    local footer = 240 + #rows * 354
    local sheet = lg.newCanvas(2076,footer+90)
    lg.push("all")
    lg.setCanvas(sheet)
    lg.clear(0.079,0.09,0.083,1)
    local gold,white = "f6bf49","f1eee1"
    -- Trefoil and title
    for i=0,2 do
        local a = math.rad(i*120)
        color(gold)
        lg.arc("fill","pie",116,112,57,a,a+math.pi/3)
    end
    color("141715")
    lg.circle("fill",116,112,20)
    color(gold)
    lg.circle("fill",116,112,13)
    caption(title,white,"EXCLUSION",213,40)
    caption(title,gold,"ZONE",213+title:getWidth("EXCLUSION")+18,40)
    caption(mono,gold,"MUD AND BLOOD   /   MOD",1656,75)
    caption(mono,white,#kits .. " KITS   /   09 FACTIONS",1656,115)
    box(gold,56,199,1964,4)
    local total = 0
    for r,row in ipairs(rows) do
        for col,id in ipairs(row) do
            local u = assert(units[id],id)
            units[id] = nil
            total = total+1
            local pitch = 1980 / #row
            local width = pitch - 16
            local x,y = 56+(col-1)*pitch, 230+(r-1)*354
            local tint = accents[u.team]
            box("262b27",x,y,width,338)
            box("42483e",x,y,width,248)
            for dx=30,width-20,32 do
                for dy=12,240,32 do box("575d51",x+dx,y+dy,2,2) end
            end
            caption(small,"92998a",string.format("%02d",total),x+12,y+7)
            for _,state in ipairs({"dead","idle"}) do
                u.state = state
                local img = assert(modularSoldiers.frame(u))
                local w,h = img:getDimensions()
                local front = state=="dead"
                local scale = front and 1.8 or 2.6
                local cx,cy = x+math.floor(width*(front and 0.27 or 0.738)),y+(front and 124 or 127)
                img:setFilter("nearest","nearest")
                lg.setColor(1,1,1,1)
                lg.draw(img,cx,cy,0,scale,scale,w/2,h/2)
            end
            box(tint,x,y+248,5,90)
            caption(mono,tint,exclusionZone.faction(u.team).name:upper(),x+20,y+257)
            caption(heading,white,names[id],x+19,y+284)
        end
    end
    assert(total==#kits and not next(units))
    box("586055",56,footer,1964,2)
    caption(mono,white,"ARMOR COLLECTION",56,footer+26)
    caption(small,"b5bbae","MODULAR SOLDIERS   /   HAPPICROCO",2020-small:getWidth("MODULAR SOLDIERS   /   HAPPICROCO"),footer+29)
    lg.pop()
    return sheet
end
