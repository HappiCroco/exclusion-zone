-- Modular Soldiers kit definitions. Also loadable with soldierViewer --look.
-- The origin is the head pivot, +y is forward. Body and head turn separately.
local lg, rig = love.graphics, soldierRig
local edge = "171815"
local function line(color, width, ...)
    lg.setColor(rig.hex(color))
    lg.setLineWidth(width)
    lg.line(...)
    lg.setLineWidth(1)
end

local function plate(points, dark, light, thickness)
    rig.meshShape(points, { fill = dark, light = light, edge = edge, edgeW = thickness or 1.4 })
end

local function block(color, x, y, w, h, r)
    lg.setColor(rig.hex(color))
    lg.rectangle("fill", x, y, w, h, r or 1)
end

-- Soft leather hood with a cloth face covering.
local function hood(kit)
    local c = kit.colors
    plate({ -7, 5, 7, 5, 5, 11, 0, 13, -5, 11 }, "25251f", "464334", 1)
    plate({ -10, 6, -10, -4, -6, -10, 0, -12, 7, -9, 10, -2, 9, 9, 4, 7, -1, 6, -9, 10 },
        c.uniformShade, c.uniformLight)
    line(c.uniformShade, 1.35, -1, -10, 0, -3, -1, 6)
    line(c.uniformLight, 1, 0, -9, 1, -3, 0, 5)
    line(c.uniformMid, 1.6, -8, 7, -1, 5, 7, 7)
    line(c.uniformShade, 1, 8, -2, 5, 2)
end

local function oval(color, x, y, rx, ry)
    lg.setColor(rig.hex(color))
    lg.ellipse("fill", x, y, rx, ry)
end

-- Sunrise from overhead. Only the upper rims of the eyepieces, cheek
-- filters and regulator project past the brow. All turn with the head.
local function sunriseHead(kit)
    local p = kit.vest
    plate({ -9, 5, -9, -4, -6, -10, 0, -11, 6, -10, 9, -4, 9, 5, 5, 9, -5, 9 },
        p.hood, p.crown, 1.2)
    line(p.seam, 1.2, -8, 2, -7, -5, -4, -8, 1, -9, 5, -7)
    line(p.fold, 1, -4, -4, 0, -5, 5, -4)
    if p.vents then
        plate({ -7, 2, -5, -4, 0, -6, 5, -4, 7, 2, 6, 8, 0, 11, -6, 8 },
            p.mask, p.brow, 1)
        for y = -3, 1, 2 do line("222223", 1, -2.8, y, 2.8, y) end
        line(p.rim, 1, -5, 2, 0, 1.7, 5, 2)
        for _, s in ipairs({ -1, 1 }) do
            oval(p.lens, s * 4, 5, 3.4, 2.7)
            oval("572b20", s * 4, 5, 2.3, 1.7)
            line("ae7460", 0.8, s * 4, 4, s * 5, 4.6)
            oval(edge, s * 6.3, 9.7, 3.1, 3.8)
            oval("b32d1d", s * 6.3, 9.7, 2.35, 3.1)
            line("ee8060", 1, s * 7.5, 8, s * 6.6, 11)
        end
        plate({ 0, 4, 4, 9, 3, 13, -3, 13, -4, 9 }, "26272a", "868683", 1)
        line("b9b8ae", 1, -2, 11, 0, 12, 2, 11)
        return
    end
    plate({ -7, 1, -4, -1, 4, -1, 7, 1, 7, 8, 3, 10, -3, 10, -7, 8 },
        p.mask, p.brow, 0.9)
    line(p.rim, 1, -5, 2, 0, 1, 5, 2)
    for _, s in ipairs({ -1, 1 }) do
        if not p.goggles then
            oval(p.lens, s * 4, 5, 3.1, 2.45)
            oval("10100f", s * 4, 5.1, 2.05, 1.7)
        end
        oval(edge, s * 6.1, 9.1, 2.9, 3.1)
        oval("776c57", s * 6.1, 9, 2, 2.3)
        line("b6a78c", 1.1, s * 7.1, 8, s * 5.3, 9.6)
    end
    if p.goggles then
        block(p.lens, -7.5, 2.5, 15, 5.5, 2)
        block("302823", -6.5, 3.4, 13, 3.6, 1.5)
        line("a78968", 1, -5, 5, -2, 4.5)
    end
    plate({ -1, 6, 1, 6, 3.6, 10, 2.7, 13, -2.7, 13, -3.6, 10 },
        "1c1d21", "484546", 0.9)
    line("ab9160", 1.25, -1.8, 11, 0, 12, 1.8, 11)
end

-- Live poses look down on the hood. Only a crescent of glass projects
-- beyond the brow, along the head joint's forward (+y) axis.
local function scientificHelmet(k)
    local p = k.vest
    plate({ -8, 4, 8, 4, 8, 9, 4, 12, 0, 13, -5, 12, -8, 9 },
        "151c1b", "53605a", 1.1)
    line("8e9b8d", 1, -6, 8, -4, 10, -1, 11)
    plate({ -9, 4, -9, -6, -5, -12, 4, -12, 9, -7, 9, 4, 6, 7, 0, 9, -6, 7 },
        p.hood, p.crown, 1.2)
    line(p.seam, 1, -8, -3, -6, -8, -2, -10, 4, -9)
    line(p.fold, 1.3, -5, -7, -6, -2, -5, 4)
    line(p.fold, 1.3, 5, -7, 6, -2, 5, 4)
    line(p.rim, 1.2, -7, 4, -4, 6, 0, 7, 4, 6, 7, 4)
end

-- The fallen sprite faces the camera, exposing the full faceplate.
local function scientificFaceplate(p)
    plate({ -9, 5, -9, -7, -5, -12, 5, -12, 9, -7, 9, 5, 4, 13, -4, 13 },
        p.profile, p.profileLight, 1.2)
    line(p.profileSeam, 1, -8, -3, -6, -9, 0, -11, 6, -9)
    rig.meshShape({ -8, 0, -7, -6, -3, -8, 4, -8, 8, -4, 8, 5, 4, 12, 0, 13, -5, 11 },
        { fill = "181d1c", light = "798078", edge = "151612", edgeW = 1, cx = -2, cy = 4, smooth = 2 })
    line("9a9e8e", 1, -5, 1, -5, 4, -4, 6)
end

local function ribbedPad(x, y, w, h, p)
    block(edge, x - 1, y - 1, w + 2, h + 2, 4)
    block(p and p.rib or "432d23", x, y, w, h, 3)
    for dy = 1, h - 1, 2.5 do
        local inset = dy < 2 and 2 or 0.7
        line(p and p.ribLight or "846048", 1.2, x + inset, y + dy, x + w / 2, y + dy - 0.6, x + w - inset, y + dy)
    end
end

-- Short overlapping panels sit between broad shoulder straps. More of the
-- vest shows as the soldier bends over, with the same collar at the neck.
local function sunriseVest(depth)
    return {
        draw = function(kit)
            local p = kit.vest
            local top = -depth
            plate({ -13, -5, -14, top, 14, top, 13, -5, 0, -2 }, p.vest, p.panel, 1.2)
            for y = top + 3, -10, 4 do
                line(p.shadow, 2, -12, y, 0, y + 2, 12, y)
                line(p.trim, 1, -11, y - 1, 0, y + 1, 11, y - 1)
            end
            for _, s in ipairs({ -1, 1 }) do
                lg.push()
                lg.scale(s, 1)
                plate({ 9, -2, 9, -14, 11, -19, 16, -17, 15, -7, 14, 0 },
                    p.strap, p.strapLight, 1)
                line(p.stitch, 1, 10, -10, 11, -16, 15, -15)
                line(p.buckle, 1.2, 10, -9, 15, -8)
                plate({ 16, -14, 20, -14, 22, -10, 20, -6, 16, -8 }, p.pad, p.padLight, 0.8)
                line(p.piping, 1, 17, -11, 20, -10)
                if p.sealed then ribbedPad(16, -15, 7, 11, p) end
                if p.pouches then
                    block(edge, 1, top - 1, 9, 9)
                    block(p.panel, 2, top, 7, 7)
                    block(p.trim, 2, top + 1, 7, 2)
                    block(p.shadow, 5, top + 2, 2, 3)
                end
                lg.pop()
            end
            oval("23261e", 0, -5, 10, 8)
            line(p.collar, 1.5, -9, -8, -6, -12, 0, -13, 6, -12, 9, -8)
            if p.sealed then
                oval("bab29a", 0, -2, 10.6, 11.8)
                local hose = love.math.newBezierCurve(7, -2, 18, -4, 16, -18, 9, -21):render(3)
                line(edge, 4.5, hose)
                line("736c5c", 1.4, hose)
            end
        end
    }
end

local function leatherBack(depth)
    return {
        draw = function(kit)
            local c = kit.colors
            plate({ -19, -5, -19, -15, -14, -depth, 14, -depth, 19, -15, 19, -5, 0, -1 },
                c.uniformShade, c.uniformLight)
            line(edge, 2, -17, -14, 0, -18, 17, -14)
            line("877566", 1, -16, -15, 0, -19, 16, -15)
            line(c.uniformShade, 1.5, 0, -18, 0, -depth + 1)
            for _, s in ipairs({ -1, 1 }) do
                line("302925", 4, s * 14, -15, s * 13, -3)
                line("917f68", 1.3, s * 14, -15, s * 13, -3)
            end
        end
    }
end

-- CS-1 flight helmet. The crown hides most of the one-piece visor from above.
local function flightHelmet()
    plate({ -8, 2, 8, 2, 7, 9, 0, 13, -7, 9 }, "303125", "817955", 1)
    for _, s in ipairs({ -1, 1 }) do
        oval(edge, s * 9, 0, 3.1, 5.6)
        oval("423f36", s * 9, 0, 2.1, 4.5)
        oval(edge, s * 7, 9, 3.8, 3.4)
        oval("71674a", s * 7, 9, 2.9, 2.6)
        oval("302f24", s * 7.6, 9.7, 1.8, 1.7)
    end
    oval(edge, 0, 10.5, 3.5, 3.4)
    oval("625f47", 0, 10.5, 2.5, 2.6)
    oval("22231e", 0, 11, 1.7, 1.5)
    plate({ -9, 1, 9, 1, 9, 7, 5, 8, 0, 6.5, -5, 8, -9, 7 }, "0c0e0d", "272e29", 1)
    line("64706a", 0.9, -7, 5, -3, 5)
    rig.meshShape({ -10, 3, -10, -4, -6, -10, 0, -12, 6, -10, 10, -4, 10, 3, 0, 4 },
        { fill = "22211d", light = "5b564a", edge = edge, edgeW = 1.3, cx = -3, cy = -5, smooth = 2 })
    line("8e8168", 1.6, -9, 2, -4, 3, 4, 3, 9, 2)
    line("c1b293", 0.9, -7, 2, -3, 2.5)
end

local function clearSkyHead(kit)
    if kit.cs == 2 then
        hood(kit)
        block("1d282d", -8, 3, 16, 5)
        line("b6cdd2", 1.4, -6, 4, -2, 5, 4, 5)
        for _, s in ipairs({ -1, 1 }) do block("495752", s * 9 - 2, -4, 4, 9) end
    else
        -- A low knit cap leaves the ears and scarf exposed.
        oval("303637", 0, 4, 8, 8)
        plate({ -9, 3, -9, -6, -4, -10, 5, -10, 9, -5, 9, 3, 0, 6 }, "313735", "717769")
        line("212728", 3, -8, 2, 0, 4, 8, 2)
        line("798172", 1, -8, 1, 0, 3, 8, 1)
        line("6096ad", 2, -5, 8, 0, 9, 5, 8)
    end
end

local function clearSkyBack(depth)
    return {
        draw = function(k)
            local top = -depth
            plate({ -15, -3, -17, top, 17, top, 15, -3, 0, 0 }, "3c4034", "7b805d")
            for _, s in ipairs({ -1, 1 }) do
                line(edge, 5, s * 10, top + 2, s * 13, -4)
                line("92916d", 3, s * 10, top + 2, s * 13, -4)
                if k.cs == 1 then
                    ribbedPad(s * 18 - 4, -16, 8, 12)
                    block("6497ae", s * 18 - 3, -11, 6, 3)
                end
            end
            if k.cs == 3 then
                line("302d26", 4, -14, -3, 13, top + 2)
                line("a89768", 2, -14, -3, 13, top + 2)
            else
                block(edge, -10, top - 1, 20, 11)
                block("696f57", -9, top, 18, 9)
                line("9c9c77", 2, -8, top + 3, 8, top + 3)
                if k.cs == 2 then
                    line(edge, 1.6, -13, top, -14, top - 9)
                    block("252d2d", -16, top, 6, 9)
                end
            end
            for x = -8, 4, 6 do
                block("23291e", x, top + 1, 5, 6)
                block("868962", x + 0.5, top + 2, 4, 3)
            end
        end
    }
end

-- Sunrise colors also supply the cloth and webbing for the sealed suits.
local sunriseSkins = {
    ezMercSunrise = {
        hood = "172332",
        crown = "556f8f",
        seam = "829ab1",
        fold = "263648",
        mask = "343c44",
        brow = "7e858b",
        rim = "99a8ad",
        lens = "778d9f",
        vest = "141d29",
        panel = "354965",
        shadow = "15191e",
        trim = "657994",
        strap = "1a2029",
        strapLight = "475465",
        stitch = "7a8992",
        buckle = "1b2028",
        pad = "141923",
        padLight = "394e65",
        piping = "8291a5",
        collar = "475e70",
        trousers = "283749",
    },
    ezSunrise = {
        hood = "393e31",
        crown = "868b71",
        seam = "a2a68a",
        fold = "424638",
        mask = "635f50",
        brow = "b0a78e",
        rim = "cbc3aa",
        lens = "c2b597",
        vest = "34372e",
        panel = "676958",
        shadow = "2d302a",
        trim = "919078",
        strap = "474b3d",
        strapLight = "868971",
        stitch = "a0a087",
        buckle = "33362d",
        pad = "1e221c",
        padLight = "494b3f",
        piping = "83856f",
        collar = "717761",
        chest = "3d3e34",
        chestLight = "75755f",
        chestEdge = "2b2c25",
        chestTrim = "84846f",
        profile = "31352b",
        profileLight = "747860",
        profileSeam = "878b72",
        profileFold = "282d24",
        rubber = "5b5446",
        rubberLight = "a39980",
        highlight = "b6ab91",
        eye = "554f43",
    },
    ezDuty = {
        hood = "111114",
        crown = "414145",
        seam = "55545a",
        fold = "232224",
        mask = "4b4c4e",
        brow = "cccac0",
        rim = "e2dfd6",
        lens = "17171a",
        vest = "131316",
        panel = "39393e",
        shadow = "141314",
        trim = "505054",
        strap = "17171b",
        strapLight = "48484d",
        stitch = "67676b",
        buckle = "111114",
        pad = "161619",
        padLight = "36363c",
        piping = "535358",
        collar = "515154",
        vents = true,
        splitChest = true,
    },
    ezFreedom = {
        hood = "324127",
        crown = "819445",
        seam = "adbb73",
        fold = "47552b",
        mask = "4a4933",
        brow = "95915c",
        rim = "b5b080",
        lens = "948a62",
        vest = "394026",
        panel = "80864c",
        shadow = "282f1b",
        trim = "a59860",
        strap = "415023",
        strapLight = "9da754",
        stitch = "c4bd77",
        buckle = "33391d",
        pad = "29321d",
        padLight = "7d8239",
        piping = "c1b76e",
        collar = "7b8738",
        trousers = "606b39",
        camo = {
            seed = 23,
            density = 0.044,
            spots = { { "283922", 5, 1.3, 2.6 }, { "968051", 4, 1, 2.3 }, { "b2b273", 2, 1, 1.5 } }
        },
    },
    ezMonolith = {
        hood = "36241d",
        crown = "79533c",
        seam = "966f51",
        fold = "4b3426",
        mask = "42432b",
        brow = "878353",
        rim = "bab995",
        lens = "cec9b7",
        vest = "313521",
        panel = "68703c",
        shadow = "22251a",
        trim = "909459",
        strap = "39431e",
        strapLight = "818743",
        stitch = "a1a066",
        buckle = "2b301b",
        pad = "36221b",
        padLight = "774a35",
        piping = "996c4f",
        collar = "553629",
        goggles = true,
        pouches = true,
        trousers = "aeaeb5",
        camo = {
            seed = 42,
            density = 0.031,
            spots = { { "52505a", 3, 1, 2 }, { "81808b", 5, 1.4, 2.5 }, { "e2e0df", 4, 1, 2.2 } }
        },
    },
}

-- Keep the Monolith geometry. Each variant owns its own palette and camo cache.
local function sealedSuit(base, colors)
    local p = soldierKits.copy(base)
    p.sealed, p.pouches = true, true
    for key, value in pairs(colors) do p[key] = value end
    return p
end

local sealedSkins = {
    ezMonolithScientific = sealedSuit(sunriseSkins.ezMonolith, {
        hood = "382a22",
        crown = "81624c",
        seam = "967961",
        fold = "493327",
        rim = "b09a7d",
        profile = "412e25",
        profileLight = "996c4c",
        profileSeam = "a58466",
        rib = "432d23",
        ribLight = "846048",
        chestBand = "36241d",
        chestRib = "90674e",
    }),
    ezSEVA = sealedSuit(sunriseSkins.ezSunrise, {
        hood = "232a28",
        crown = "737b71",
        seam = "92988e",
        fold = "353c35",
        rim = "acb3a1",
        profile = "2a302d",
        profileLight = "7a847e",
        profileSeam = "969f92",
        rib = "282d2b",
        ribLight = "646b61",
        chestBand = "333933",
        chestRib = "777e70",
    }),
    ezEcologists = sealedSuit(sunriseSkins.ezSunrise, {
        hood = "743619",
        crown = "e48937",
        seam = "ffba68",
        fold = "9a491a",
        rim = "f7bc76",
        profile = "723620",
        profileLight = "d07635",
        profileSeam = "edb67b",
        rib = "673219",
        ribLight = "db7b37",
        chestBand = "763617",
        chestRib = "df883f",
        vest = "593821",
        panel = "be6c2b",
        trim = "f9b969",
        chest = "69391e",
        chestLight = "cb7529",
    }),
    ezClearSky = sealedSuit(sunriseSkins.ezMercSunrise, {
        hood = "24404b",
        crown = "84b5c1",
        seam = "b5d4d4",
        fold = "3a616c",
        rim = "9bcbd4",
        profile = "263e49",
        profileLight = "6a9caa",
        profileSeam = "98bfcb",
        rib = "2b4148",
        ribLight = "79a5b2",
        chestBand = "2c4853",
        chestRib = "74a6b8",
        vest = "293a3c",
        panel = "62808a",
        trim = "a2c0c1",
    }),
}

-- extra (optional): mask colours etc. that differ from the shared exoskeleton's
-- (maskDark, maskLight, canister, rigMask, rigMaskLight, gloves).
local function exoSkin(dark, mid, light, rim, spot, fleck, trim, extra)
    local skin = {
        exo = true,
        shellDark = dark,
        shellLight = light,
        shellRim = rim,
        vest = dark,
        panel = mid,
        shadow = edge,
        trim = trim,
        back = dark,
        backLight = mid,
        pad = dark,
        padLight = light,
        shoulder = dark,
        shoulderLight = light,
        front = dark,
        frontLight = mid,
        frontTrim = trim,
        trousers = mid,
        cloth = dark,
        light = light,
        spot = spot,
        fleck = fleck,
        camo = { seed = 42, density = 0.031, spots = { { spot, 3, 1, 2 }, { mid, 5, 1.4, 2.5 }, { fleck, 4, 1, 2.2 } } }
    }
    for k, v in pairs(extra or {}) do skin[k] = v end
    return skin
end
local exoSkins = {
    ezExo = exoSkin("322d26", "564d3e", "94846a", "bea478", "302c24", "6b614d", "aa8848"),
    ezMilitary = exoSkin("2e3724", "4d5b3c", "849060", "a5ab86", "252c20", "616f45", "858361"),
    ezMercenaries = exoSkin("182332", "304157", "607b96", "91aac3", "182533", "465e77", "7188a2"),
    -- DUTY: black frame, red trim and red filters, like Duty's black Sunrise
    -- (dark, mid, light, rim, camo spot, camo fleck, trim, extras).
    ezDutyExo = exoSkin("1c1c20", "34343a", "5c5c64", "7e7e86", "121214", "2a2a2f", "b8392a", {
        maskDark = "1c1c20", maskLight = "55555c", canister = "b8392a",
        rigMask = "1e1e22", rigMaskLight = "55555c", gloves = "1c1c1f",
    }),
    ezMonolithExo = {
        exo = true,
        shellDark = "494132",
        shellLight = "91836a",
        shellRim = "a89d82",
        vest = "383b2c",
        panel = "727556",
        shadow = "252621",
        trim = "897964",
        back = "303526",
        backLight = "747856",
        pad = "393d30",
        padLight = "85866a",
        shoulder = "343b2d",
        shoulderLight = "76795a",
        front = "323927",
        frontLight = "656952",
        frontTrim = "87755e",
        trousers = "b2b2b6",
        cloth = "84858b",
        light = "e1dfdb",
        spot = "54575c",
        fleck = "c6c7ca",
        camo = sunriseSkins.ezMonolith.camo,
    },
}

-- Shared exoskeleton. Only the front edge of the mask clears the brow.
local maskDark, maskLight, canister = "282d23", "737955", "777957"
local function exoHelmet(k)
    local p = k.vest
    plate({ -8, 0, 8, 0, 7, 9, 0, 14, -7, 9 }, p.maskDark or maskDark, p.maskLight or maskLight)
    for _, s in ipairs({ -1, 1 }) do
        oval("77796d", s * 4.5, 6, 3, 2.1)
        oval("111415", s * 4.5, 6, 2.3, 1.6)
        oval(edge, s * 6.4, 10, 3.5, 3.6)
        oval(p.canister or canister, s * 6.4, 10, 2.7, 2.9)
        oval("303129", s * 6.4, 11.2, 2.3, 1.6)
        line("a6a282", 1, s * 8, 9, s * 6, 8)
    end
    line("979e83", 1.1, 0, 5, -1, 9)
    oval("131615", 0, 11, 3, 2.7)
    oval("777d77", 0, 11, 1.7, 1.5)
    oval("111414", 0, 11, 0.9, 0.8)
    rig.meshShape({ -10, 3, -10, -4, -7, -10, 0, -12, 7, -10, 10, -4, 10, 3, 0, 4 },
        { fill = p.shellDark, light = p.shellLight, edge = edge, edgeW = 1.3, cx = -2, cy = -4 })
    line(p.shellRim, 1, -9, 2, -1, 3, 9, 2)
    for _, s in ipairs({ -1, 1 }) do
        block("222422", s * 9.4 - 1.8, -4, 3.6, 9)
        block("919388", s * 9.4 - 1.3, 0, 2.6, 3.5)
        line("262220", 2.1, s * 4, -10, s * 4.5, -7, s * 4.5, -3)
        line("88837a", 0.9, s * 4, -10, s * 4.5, -7, s * 4.5, -5)
    end
end

-- The same side sockets anchor the hoses in upright and low poses.
local function battery(y, low, p)
    -- The top cap faces the neck. Bending exposes the louvres and lower cable.
    lg.push()
    lg.translate(0, y)
    if low then lg.scale(1, 1.38) end
    plate({ -13, -6, -9, -9, 9, -9, 13, -6, 12, 4, 6, 8, -6, 8, -12, 4 },
        p.shellDark, p.shellLight, 1.5)
    block("151619", -7, -6, 14, 11)
    for i = -4, 2, 3 do
        line("585b5d", 2.2, -5, i, 5, i)
        line("91908b", 0.8, -5, i - 1, 4, i - 1)
    end
    for _, s in ipairs({ -1, 1 }) do
        lg.push()
        lg.scale(s, 1)
        block("18181a", 7, -8, 7, 10)
        block(p.shellLight, 8, -7, 5, 8)
        line(p.shellRim, 1, 9, -6, 12, -6)
        line(p.shellDark, 0.8, 9, -2, 11, -2)
        line("121317", 3, 6, 6, 13, 1)
        line(p.shellRim, 1, 6, 5, 13, 0)
        block("252629", 12, -2, 4, 5)
        block("8a8a84", 13, -2, 1.3, 5)
        lg.pop()
    end
    if low then
        line(edge, 3.8, 0, -6, 0, -10, 6, -10, 8, -7)
        line("646566", 1.3, 0, -6, 0, -10, 6, -10, 8, -7)
    end
    lg.pop()
end

local function exoBack(depth)
    return {
        draw = function(k)
            local p = k.vest
            plate({ -18, -4, -16, -depth, 16, -depth, 18, -4, 0, 1 }, p.back, p.backLight)
            for y = -depth + 4, -12, 4 do
                line("262a23", 3, -13, y, 0, y + 1, 13, y)
                line(p.trim, 1.6, -13, y, 0, y + 1, 13, y)
            end
            local low = depth > 25
            local socketY = low and -depth + 7 or -22
            for _, s in ipairs({ -1, 1 }) do
                lg.push()
                lg.scale(s, 1)
                plate({ 11, -2, 11, -18, 18, -18, 21, -8, 18, -2 }, p.pad, p.padLight)
                line("252729", 4, 8, -14, 20, -18, 25, -13)
                line("90969a", 1.6, 8, -14, 20, -18, 25, -13)
                local tube = love.math.newBezierCurve(13, socketY, 25, socketY, 31, -15, 25, -6):render(4)
                line(edge, 5, tube)
                line("737575", 2.7, tube)
                for i = 3, #tube - 2, 4 do
                    local angle = math.atan2(tube[i + 3] - tube[i - 1], tube[i + 2] - tube[i - 2])
                    local dx, dy = -1.6 * math.sin(angle), 1.6 * math.cos(angle)
                    line("303234", 1, tube[i] - dx, tube[i + 1] - dy, tube[i] + dx, tube[i + 1] + dy)
                end
                oval(edge, 24, -6, 3.5, 3.5)
                oval("979995", 24, -6, 1.8, 1.8)
                lg.pop()
            end
            battery(socketY, low, p)
        end
    }
end

-- One piece per limb segment. Local +y runs from one rig joint to the next.
-- The opposite limb is mirrored by Modular Soldiers.
local segments = {
    upperArmLeft = { 12, 7, 6 },
    forearmLeft = { 19, 6, 4 },
    thighLeft = { 24, 9, 7 },
    shinLeft = { 22, 7, 5 },
}
local function exoLimb(spec, p)
    local length, a, b = unpack(spec)
    local canvas = lg.newCanvas(32, length + 20)
    lg.push("all")
    lg.setCanvas({ canvas, stencil = true })
    lg.origin()
    lg.clear(0, 0, 0, 0)
    lg.translate(16, 10)
    plate({ -a, -5, a, -5, b, length + 4, -b, length + 4 }, p.cloth, p.light, 1.3)
    for i = 1, length do
        local x, y = (i * 7 % (2 * b - 3)) - b + 1, i * 11 % length
        block(i % 3 == 0 and p.spot or p.fleck, x, y, 2.8, 2)
    end
    line(edge, 4, -a, 0, -a - 2, length / 2, -b, length)
    line("929799", 1.7, -a, 0, -a - 2, length / 2, -b, length)
    block("212325", -b - 2, length - 5, 2 * b + 3, 4)
    block("787d80", -b - 1, length - 4, 2 * b + 1, 1)
    oval(edge, -a, 0, 3, 3)
    oval("7a8082", -a, 0, 1.7, 1.7)
    lg.pop()
    local image = lg.newImage(canvas:newImageData())
    canvas:release()
    return { image = image, ax = 16, ay = 10, bx = 16, by = 10 + length }
end

-- Military kit. The pack, segmented vest and broad pauldrons distinguish
-- the three silhouettes even when the face is hidden by a raised arm.
local berillSkins = {
    ezBerill = {
        helmet = "384328",
        crown = "88935a",
        seam = "9da674",
        band = "81845a",
        strap = "969967",
        pad = "343c26",
        shoulder = "808557",
        trim = "797f50",
        clasp = "bebd8b",
        chest = "69684b",
        piping = "968a67",
        webbing = "949764",
        pouch = "656a43",
        flap = "898d59",
        edging = "989963",
        rim = "909461",
        mask = "30362b",
        rubber = "777860",
        shade = "353c27",
        padLight = "858958",
        back = "575941",
        rearStrap = "8b815e",
        trousers = "4a5834",
        beltPouch = "5c623d",
        belt = "323321",
        camo = { "283223", "786142", "96a05b" },
    },
    ezMercBerill = {
        helmet = "172334",
        crown = "4d6685",
        seam = "8a9cb3",
        band = "50637a",
        strap = "66788e",
        pad = "182534",
        shoulder = "495e79",
        trim = "49596f",
        clasp = "a7b4bf",
        chest = "384658",
        piping = "647991",
        webbing = "687b92",
        pouch = "253447",
        flap = "495e77",
        edging = "65768b",
        rim = "718399",
        mask = "202a31",
        rubber = "576470",
        shade = "19222d",
        padLight = "4e617b",
        back = "38485c",
        rearStrap = "5a687d",
        trousers = "28374a",
        beltPouch = "384b5e",
        belt = "171f29",
        camo = { "18222f", "374960", "506780" },
    },
    -- DUTY: black with grey webbing and a red helmet band, like Duty's black Sunrise.
    ezDutyBerill = {
        helmet = "1a1a1d",
        crown = "4a4a50",
        seam = "6a6a70",
        band = "b8392a",
        strap = "3a3a3f",
        pad = "18181b",
        shoulder = "3c3c42",
        trim = "35353a",
        clasp = "a8a8ac",
        chest = "26262a",
        piping = "5a5a60",
        webbing = "3e3e44",
        pouch = "2a2a2e",
        flap = "45454b",
        edging = "5c5c62",
        rim = "55555b",
        mask = "141416",
        rubber = "4a4a4e",
        shade = "121214",
        padLight = "46464c",
        back = "222226",
        rearStrap = "4c4c52",
        trousers = "1e1e21",
        beltPouch = "2c2c30",
        belt = "141416",
        camo = { "101012", "2e2e33", "45454b" },
        canister = "b8392a",
        canisterSide = "b8392a",
        gloves = "1c1c1f",
    },
}

-- SKAT-9 Bulat palettes: every colour the Bulat's head, back, profile and
-- shoulder guards draw with. A new entry + a register() line = a new Bulat.
local bulatSkins = {
    ezBulat = {
        -- head: mask, visor, lens, valve, helmet and its band, ear guards
        maskDark = "363d29",
        maskLight = "8b9562",
        visor = "171c16",
        lens = "927150",
        valveDark = "485033",
        valveLight = "a1aa70",
        valveRim = "303722",
        valveCore = "96a26b",
        helmet = "404e2b",
        crown = "96ac61",
        helmetShade = "5e733e",
        helmetShine = "b4bd83",
        band = "272c1c",
        bandLight = "a0aa76",
        vents = "3b442d",
        earDark = "252b24",
        earLight = "798954",
        -- layered shoulder guards
        shoulder = "282828",
        shoulderLight = "666361",
        shoulderSeam = "181919",
        shoulderEdge = "605e59",
        -- back: plate, straps, segmented plates, spine
        back = "616c5c",
        rearStrap = "7d8675",
        plateDark = "252624",
        plate = "777970",
        plateLight = "a4a59a",
        strap = "383935",
        strapLight = "a3a299",
        spine = "42443b",
        -- profile: chest, piping, side straps and rivets, chest plates, knee pads
        chest = "667060",
        piping = "838e7e",
        sideStrap = "282927",
        rivet = "b5b4a9",
        rivetCore = "343633",
        chestBack = "292b26",
        chestPlate = "65685e",
        chestPlateLight = "a1a395",
        chestPlateShine = "a9aa9c",
        chestPlateSeam = "5e6258",
        kneePad = "52534d",
        kneePadLight = "a5a699",
        kneeShine = "d4d3c4",
        -- cloth under the armour
        trousers = "565240",
        gloves = "393e37",
        beltPouch = "565e3e",
        camo = { "312f28", "725342", "98a84d" },
    },
    -- DUTY: black heavy suit, red chest plates and red filter, like Duty's black Sunrise.
    ezDutyBulat = {
        maskDark = "1e1e22",
        maskLight = "55555c",
        visor = "0e0e10",
        lens = "c04a32",
        valveDark = "26262a",
        valveLight = "5c5c62",
        valveRim = "141416",
        valveCore = "b8392a",
        helmet = "121214",
        crown = "303035",
        helmetShade = "1c1c20",
        helmetShine = "45454b",
        band = "121214",
        bandLight = "b8392a",
        vents = "26262a",
        earDark = "141416",
        earLight = "4a4a50",
        shoulder = "202024",
        shoulderLight = "56565c",
        shoulderSeam = "101012",
        shoulderEdge = "6a6a70",
        back = "34343a",
        rearStrap = "56565c",
        plateDark = "141416",
        plate = "4a4a50",
        plateLight = "7c7c84",
        strap = "222226",
        strapLight = "66666c",
        spine = "2a2a2e",
        chest = "8e2a20",
        piping = "c4473a",
        sideStrap = "18181a",
        rivet = "a8a8ae",
        rivetCore = "222224",
        chestBack = "18181b",
        chestPlate = "8e2a20",
        chestPlateLight = "c4473a",
        chestPlateShine = "d96a5a",
        chestPlateSeam = "4a1612",
        kneePad = "2e2e33",
        kneePadLight = "5e5e66",
        kneeShine = "9a9aa2",
        trousers = "1e1e21",
        gloves = "18181a",
        beltPouch = "2a2a2e",
        camo = { "101012", "2a2a2f", "3e3e44" },
        -- head in profile (fallen pose)
        profileMask = "1e1e22", profileMaskLight = "55555c", profileHelmet = "121214", profileCrown = "303035",
        profileShine = "45454b", profileBand = "121214", profileVents = "2a2a2f",
        profileVisor = "141416", profileLens = "c04a32", profileLensShine = "e07a62",
        profileHose = "55555c", profileValveRim = "141416", profileValveLight = "5c5c62", profileValveCore = "b8392a",
    },
}

local function armyHead(k)
    if k.army == "regular" then
        oval("302c24", 0, 4, 8, 7)
        oval("a68564", 0, 6, 6, 5)
        plate({ -9, 3, 9, 3, 7, 11, 0, 13, -7, 11 }, "333823", "828259", 1)
        plate({ -9, 5, -9, -7, -4, -10, 6, -10, 9, -6, 9, 5, 0, 7 }, "454a2d", "909161")
        line("353b24", 1.5, -8, 2, -3, 0, -4, -7)
        line("656f45", 2, 2, -8, 4, -2, 8, 0)
        line("bab084", 1, -7, 5, 0, 6, 7, 5)
        return
    end
    if k.army == "berill" then
        local p = k.berill
        oval("202322", 0, 4, 8, 8)
        block("101517", -8, 3, 16, 5, 2)
        -- Berill: smoked goggles, single cheek canister and offset lamp.
        for _, s in ipairs({ -1, 1 }) do
            oval("453e2d", s * 4.3, 5, 3.4, 2.1)
            line("958567", 1, s * 6, 4.5, s * 3, 5)
        end
        oval(edge, 7, 9, 4.6, 3.7)
        oval(p.canister or "545943", 7, 9, 3.6, 2.8)
        oval("262822", 8, 10, 2.5, 1.9)
        plate({ 0, 5, 4, 10, 3, 13, -3, 13, -4, 10 }, "32372e", "868973", 1)
        oval("181a17", 0, 11, 2.2, 1.8)
        plate({ -10, 3, -10, -5, -6, -10, 2, -12, 9, -7, 10, 3, 0, 4 }, p.helmet, p.crown)
        line(p.seam, 1.2, -2, -10, 0, -6, 1, -2)
        line("313725", 3.4, -9, 1, 0, 2, 9, 1)
        line(p.band, 1.9, -9, 1, 0, 2, 9, 1)
        oval(edge, 5, -2, 2.9, 2.9)
        oval("48443a", 5, -2, 1.9, 1.9)
        oval("d8c9a2", 4.5, -1.5, 0.9, 0.85)
        return
    end
    -- Bulat: just the leading edge of the amber lens clears the brow.
    local b = k.bulat
    plate({ -9, 1, 9, 1, 8, 9, 3, 13, -3, 13, -8, 9 }, b.maskDark, b.maskLight)
    block(b.visor, -8, 2, 16, 5, 2)
    line(b.lens, 1.8, -6, 5, -2, 5.5, 2, 5, 6, 5)
    plate({ 0, 5, 5, 10, 3, 13, -3, 13, -5, 10 }, b.valveDark, b.valveLight, 1)
    oval(b.valveRim, 0, 10.8, 3, 2.5)
    oval(b.valveCore, 0, 10.8, 2.1, 1.6)
    plate({ -10, 3, -10, -5, -6, -11, 3, -12, 9, -8, 10, 3, 0, 4 }, b.helmet, b.crown)
    line(b.helmetShade, 2.5, -6, -6, -2, -8, 0, -5, 5, -4)
    line(b.helmetShine, 1.2, -8, -4, -5, -8, -2, -9)
    line(b.band, 2.6, -9, 1, 0, 2, 9, 1)
    line(b.bandLight, 1.2, -9, 1, 0, 2, 9, 1)
    for x = -6, 6, 3 do block(b.vents, x, 0, 1.2, 2) end
    for _, s in ipairs({ -1, 1 }) do
        block(b.earDark, 9 * s - 1.8, -3, 3.6, 10)
        line(b.earLight, 1.6, 9 * s, -2, 9 * s, 4)
    end
end

-- Layered shoulder guards shared by the live and fallen poses.
local function bulatShoulder(b)
    plate({ -7, -4, -5, -8, 2, -7, 7, -2, 7, 6, -5, 7 }, b.shoulder, b.shoulderLight)
    for y = -4, 4, 4 do
        line(b.shoulderSeam, 2, -5, y, 0, y - 1, 6, y + 1)
        line(b.shoulderEdge, 1, -5, y - 1, 0, y - 2, 6, y)
    end
end

local function armyBack(depth)
    return {
        draw = function(k)
            local p = k.berill
            local heavy = k.army == "bulat"
            local b = k.bulat
            local y = -depth
            plate({ -15, -3, -16, y, 16, y, 15, -3, 0, -1 }, "242a22", heavy and b.back or (p and p.back or "575941"))
            for _, s in ipairs({ -1, 1 }) do
                line(edge, 5, s * 11, y + 2, s * 13, -3)
                line(heavy and b.rearStrap or (p and p.rearStrap or "8b815e"), 2.6, s * 11, y + 2, s * 13, -3)
            end
            if k.army == "regular" then
                block(edge, -15, y - 4, 30, 15, 4)
                block("676645", -13.6, y - 2.6, 27.2, 12, 3)
                block("969064", -12, y - 2, 24, 5, 2)
                line("343622", 1.6, -11, y + 3, 0, y + 4, 11, y + 3)
                for _, x in ipairs({ -9, 6 }) do
                    block("373927", x, y - 3, 3, 13)
                    block("beb497", x, y + 2, 3, 2)
                end
            elseif heavy then
                for i = y + 3, -10, 6 do
                    line(b.plateDark, 6, -12, i, 0, i + 1, 12, i)
                    line(b.plate, 4, -12, i, 0, i + 1, 12, i)
                    line(b.plateLight, 1, -11, i - 1, 0, i, 11, i - 1)
                end
                for _, s in ipairs({ -1, 1 }) do
                    lg.push()
                    lg.scale(s, 1)
                    line(b.strap, 4, 10, y, 13, -4)
                    line(b.strapLight, 1.4, 10, y, 13, -4)
                    lg.translate(19, -11)
                    lg.rotate(0.25)
                    bulatShoulder(b)
                    lg.pop()
                end
                line(b.spine, 3, 0, y, 0, -10)
            else
                for i = y + 3, -10, 5 do line(p.trim, 2, -9, i, 0, i + 1, 9, i) end
                for _, s in ipairs({ -1, 1 }) do
                    lg.push()
                    lg.scale(s, 1)
                    plate({ 13, -16, 19, -17, 23, -11, 22, -6, 15, -5 }, p.pad, p.shoulder, 1)
                    line(edge, 6, 10, y + 2, 13, -4)
                    line(p.strap, 4, 10, y + 2, 13, -4)
                    block("292e21", 9, -13, 6, 5)
                    block(p.clasp, 10, -12, 4, 2)
                    lg.pop()
                end
            end
        end
    }
end

local suits = {
    ["Soldier Uniform"] = { head = armyHead, rx = 9, ry = 10, army = "regular" },
    ["Berill-5M"] = { head = armyHead, rx = 9, ry = 10, army = "berill" },
    ["SKAT-9 Bulat"] = { head = armyHead, rx = 10, ry = 11, army = "bulat" },
    ["Bandit jacket"] = { head = hood, rx = 9, ry = 10 },
    ["Leather trench coat"] = { head = hood, rx = 9, ry = 10 },
    ["CS-1"] = { head = flightHelmet, rx = 9, ry = 11, cs = 1 },
    ["CS-2"] = { head = clearSkyHead, rx = 9, ry = 10, cs = 2 },
    ["CS-3a"] = { head = clearSkyHead, rx = 8, ry = 10, cs = 3 },
    Sunrise = { head = sunriseHead, rx = 8, ry = 11 },
    SEVA = { head = scientificHelmet, rx = 8, ry = 11, sealed = true },
    Exoskeleton = { head = exoHelmet, rx = 9, ry = 11, exo = true },
}
suits["Scientific Monolith"] = suits.SEVA
suits["Monolith Exoskeleton"] = suits.Exoskeleton

-- The rig's one front-view part uses the standard falling limbs and belt.
-- Paint the hood, mask and chest over them in the 94 x 116 template.
local function drawSunriseMask(p)
    -- Follow the rig's right-facing profile. The hood covers the far lens.
    plate({ 32, 19, 31, 10, 36, 3, 45, 1, 52, 4, 55, 10, 50, 23, 46, 32, 33, 29 },
        p.profile or p.hood, p.profileLight or p.crown, 1.2)
    line(p.profileSeam or p.seam, 1.3, 33, 14, 34, 9, 39, 5, 46, 4)
    line(p.profileFold or p.fold, 1.5, 32, 22, 38, 25, 41, 29)
    plate({ 43, 13, 47, 7, 52, 7, 56, 12, 56, 20, 52, 27, 45, 24 },
        p.rubber or p.mask, p.rubberLight or p.brow, 0.9)
    line(p.highlight or p.rim, 1, 46, 12, 49, 10, 54, 10)
    oval(p.eye or p.lens, 51, 15.5, p.goggles and 5 or 3.8, 4.1)
    oval("191c1b", 51.5, 15.5, 2.6, 3)
    oval("929582", 52, 14, 1, 0.65)
    plate({ 54, 19, 58, 19, 61, 25, 59, 30, 53, 29, 50, 25 }, "202122", "494648", 1)
    line(p.vents and "acaba6" or "997f53", 1.4, 58, 23, 59, 26, 58, 28)
    oval(edge, 47, 24, 4.6, 4.8)
    if p.vents then
        line("202124", 1, 49, 9, 53, 8)
        line("202124", 1, 49, 11, 54, 10)
        oval("512a20", 52, 15.5, 2, 2.5)
        oval("b32d1d", 47, 24, 3.7, 4)
        oval("62201a", 46, 24, 2.2, 3)
        line("f08065", 1, 47, 21, 49, 22, 50, 25)
    else
        oval("766d5a", 47, 24, 3.6, 3.8)
        line("b7aa90", 1.2, 44, 23, 46, 21, 49, 22)
        line("463f35", 1.4, 44, 25, 48, 26, 50, 25)
    end
end

-- Follow the bent legs and outstretched arms of the rig's 94 x 116 body.
-- The braces hug the cloth. Their pins sit inside the joint guards.
local function fallenExo(p)
    for _, rail in ipairs({
        { 31, 34, 21, 40, 13, 46 }, { 61, 34, 70, 37, 78, 39 },
        { 33, 65, 33, 86, 34, 100 }, { 60, 65, 67, 84, 55, 100 },
    }) do
        line("222526", 3.5, rail)
        line("929590", 1.2, rail)
    end
    for _, j in ipairs({ { 36, 97, 0.06 }, { 55, 96, 0.55 } }) do
        lg.push()
        lg.translate(j[1], j[2])
        lg.rotate(j[3])
        plate({ -5, -8, 5, -8, 4, 6, -4, 6 }, "242727", "515454", 1)
        block("161819", -5, 1, 10, 3)
        block("878883", -3, 1, 3, 2)
        lg.pop()
    end
    for _, j in ipairs({ { 21, 41, 0.8, 4 }, { 70, 38, 1.8, 4 }, { 36, 86, 0, 6 }, { 64, 85, 0.35, 6 } }) do
        lg.push()
        lg.translate(j[1], j[2])
        lg.rotate(j[3])
        local r = j[4]
        plate({ -r, -r + 1, 0, -r - 1, r, -r + 1, r - 1, r, 1, r + 1, 1 - r, r }, "313434", "747672", 1)
        line("93968e", 1, 1 - r, 2 - r, 0, 1 - r, r - 1, 2 - r)
        line("282a29", 1, 1 - r, 1, r - 1, 1)
        lg.pop()
    end
    for _, s in ipairs({ -1, 1 }) do
        lg.push()
        lg.translate(46, 30)
        lg.scale(s, 1)
        local y = s == 1 and 6 or 10
        local hose = love.math.newBezierCurve(10, -3, 19, -6, 23, 0, 24, y):render(3)
        line(edge, 3.6, hose)
        line("696d6d", 1.6, hose)
        plate({ 9, -2, 16, -1, 18, 6, 12, 12, 9, 9 }, p.shoulder, p.shoulderLight, 1)
        line("292c25", 1.3, 11, 3, 16, 4)
        lg.pop()
    end
    plate({ 32, 32, 45, 34, 59, 31, 61, 47, 48, 50, 33, 48 }, p.front, p.frontLight, 1)
    for y = 36, 46, 5 do
        line("23261e", 3, 34, y, 47, y - 1, 59, y)
        line(p.frontTrim, 1.7, 34, y, 47, y - 1, 59, y)
    end
    -- A short neck seal keeps the mask separate from the top chest strap.
    oval("15181a", 45, 29, 12, 4)
    plate({ 33, 11, 51, 9, 54, 14, 55, 18, 60, 23, 50, 29, 40, 28, 34, 22 }, p.maskDark or maskDark, p.maskLight or maskLight, 1)
    line("232521", 4, 33, 16, 42, 15)
    block("858373", 37, 13, 4, 5)
    block("34352f", 38, 14, 1.5, 3)
    plate({ 30, 14, 32, 7, 37, 3, 44, 1, 51, 4, 55, 10, 42, 12 }, p.shellDark, p.shellLight, 1.3)
    line(p.shellRim, 1, 32, 13, 43, 11, 54, 10)
    line("23231f", 1.7, 36, 5, 39, 2, 44, 3, 46, 6)
    -- The far filter is hidden in profile. Let the near one sit behind
    -- the eyepiece so the tapered bridge reads clearly at half scale.
    oval(edge, 43, 23.5, 5.5, 5.1)
    oval(p.canister or canister, 43, 23.5, 4.5, 4.1)
    oval("35382b", 44.8, 24, 2.5, 3.4)
    line("afaa88", 1, 39.5, 22, 42, 20, 44, 20)
    oval("292b24", 49, 15.6, 4.7, 4.5)
    oval("94927d", 49, 15.6, 3.9, 3.7)
    oval("151919", 49.4, 15.7, 3.1, 3)
    oval("909686", 50, 14.5, 1.1, 0.65)
    line("a4a17b", 1.2, 53, 17, 56, 21)
    oval("202223", 55.5, 24, 4.8, 4.4)
    oval("85867a", 57.5, 24, 2.6, 3.4)
    oval("191b1b", 58, 24, 1.7, 2.4)
end

local function drawMask(p)
    if p.exo then
        fallenExo(p)
    elseif p.sealed then
        ribbedPad(26, 31, 8, 10, p)
        ribbedPad(60, 31, 8, 10, p)
        for x = 34, 58, 3 do line(p.chestRib, 1.3, x, 34, x, 39) end
        oval("c0b9a4", 46, 29, 12, 4)
        line(edge, 4, 37, 14, 30, 16, 27, 24, 30, 31)
        line("716c61", 1, 37, 13, 29, 16, 26, 24)
        lg.push()
        lg.translate(45, 15)
        lg.rotate(-0.22)
        lg.scale(1.2, 1.15)
        scientificFaceplate(p)
        lg.pop()
    else
        drawSunriseMask(p)
    end
end

local function fieldProfile(k)
    local c = k.colors
    if k.cs then
        plate({ 31, 29, 44, 31, 59, 28, 62, 51, 34, 54 }, "373e33", "7d835f")
        for x = 35, 53, 9 do
            block(edge, x, 40, 8, 12)
            block("737854", x + 1, 41, 6, 10)
            block("a09e73", x + 1, 42, 6, 3)
        end
        if k.cs == 3 then
            line("b6a97a", 2, 35, 42, 56, 30)
            plate({ 32, 16, 32, 7, 37, 2, 49, 2, 55, 11, 49, 13 }, "313735", "747961")
            line("202625", 3, 33, 15, 52, 10)
            plate({ 36, 18, 54, 17, 55, 26, 45, 31, 36, 26 }, "345067", "7fb1c9", 1)
            line("161a1a", 2.6, 43, 15, 53, 13)
            line("b09375", 1, 47, 15, 51, 14)
            line("354656", 1, 41, 23, 52, 22)
            return
        elseif k.cs == 1 then
            for _, x in ipairs({ 25, 60 }) do
                ribbedPad(x, 30, 8, 10)
                block("6798ae", x, 34, 8, 3)
            end
            -- Three-quarter view of the same helmet and respirator.
            plate({ 32, 13, 49, 8, 56, 17, 58, 25, 49, 32, 36, 26 }, "292b22", "766e50", 1)
            plate({ 30, 17, 31, 8, 36, 3, 44, 1, 52, 4, 56, 11, 47, 13, 37, 19 }, "201f1c", "585449", 1.2)
            oval(edge, 35, 17, 4, 6)
            oval("454337", 35, 17, 2.8, 4.7)
            plate({ 38, 12, 53, 9, 57, 11, 57, 18, 53, 19, 50, 18, 46, 21, 39, 20 },
                "0b0d0c", "292f28", 1)
            line("a69a7c", 1.6, 37, 12, 44, 10, 53, 9, 56, 10)
            line("626c61", 1, 40, 14, 44, 13, 48, 13)
            for _, x in ipairs({ 41, 57 }) do
                oval(edge, x, 24, 4.8, 4.8)
                oval("766c50", x, 24, 4, 4)
                oval("323226", x + 0.6, 24.3, 2.9, 3)
                oval("514c39", x + 0.6, 24.3, 1.7, 1.8)
            end
            plate({ 47, 25, 50, 18, 53, 19, 56, 27, 52, 31, 48, 30 }, "343628", "908565", 0.9)
            oval("1c1d18", 52, 26.5, 3.3, 3.7)
            for _, x in ipairs({ 51, 53 }) do line("66644c", 0.8, x, 25, x, 28) end
            return
        end
        line(edge, 1.6, 28, 31, 26, 18)
        block("232929", 25, 30, 7, 10)
    else
        -- The coat hangs open over a faded shirt.
        plate({ 32, 30, 58, 29, 61, 53, 33, 54 }, c.uniformShade, c.uniform, 1)
        if k.dead.cloak then
            plate({ 38, 29, 54, 29, 50, 54, 41, 54 }, "383928", "74715a", 1)
            line("756f5e", 1.5, 34, 32, 40, 40, 40, 51)
            line("756f5e", 1.5, 58, 32, 52, 40, 52, 51)
        else
            line("b0a28a", 1.3, 46, 30, 46, 53)
            line("211e1b", 2, 33, 38, 45, 39, 58, 37)
        end
    end
    plate({ 31, 27, 31, 10, 36, 2, 47, 1, 55, 8, 56, 16, 50, 30, 40, 32 },
        c.uniformShade, c.uniformLight, 1.3)
    line(c.uniformLight, 1.4, 33, 17, 36, 7, 42, 4)
    plate({ 42, 13, 54, 10, 57, 19, 53, 28, 43, 26 }, "191c1b", "41473c", 1)
    line("101313", 4, 44, 16, 55, 14)
    line(k.cs and "aad6de" or "a1947b", 1.2, 47, 15, 53, 14)
    line("626552", 1, 45, 21, 54, 20)
end

local function vestBody(kit)
    local p = kit.vest
    plate({ 31, 31, 41, 27, 57, 27, 62, 34, 59, 53, 35, 54 }, p.chest or p.vest, p.chestLight or p.panel, 1)
    if p.splitChest then
        -- Four oxblood inserts either side of the zip, visible from the front.
        lg.push()
        lg.translate(47, 33)
        line("68686a", 1, 0, -2, 0, 19)
        for _, side in ipairs({ -1, 1 }) do
            lg.push()
            lg.scale(side, 1)
            plate({ 1, 1, 9, 0, 11, 4, 1, 9 }, "572320", "a94d41", 0.8)
            plate({ 1, 10, 11, 5, 12, 12, 1, 14 }, "56211e", "984137", 0.8)
            lg.pop()
        end
        lg.pop()
    else
        for y = 38, 50, 5 do
            line(p.chestEdge or p.shadow, 3.4, 35, y, 48, y - 3, 59, y)
            line(p.chestTrim or p.trim, 1.6, 35, y - 1, 48, y - 4, 59, y - 1)
        end
    end
    if p.pouches then
        block(p.chestBand or p.hood, 33, 34, 28, 6)
        for x = 35, 53, 9 do
            block(edge, x, 40, 9, 13)
            block(p.panel, x + 1, 41, 7, 11)
            block(p.trim, x + 1, 42, 7, 3)
            block(p.shadow, x + 4, 43, 2, 4)
        end
    end
    drawMask(p)
end

local function armyProfile(k)
    local p = k.berill
    local heavy = k.army == "bulat"
    local b = k.bulat
    plate({ 32, 30, 44, 33, 59, 28, 62, 51, 34, 54 }, "292e26", heavy and b.chest or (p and p.chest or "69684b"))
    for i = 35, 49, 5 do
        line("1b201c", 3.5, 35, i, 47, i - 1, 59, i)
        line(heavy and b.piping or (p and p.piping or "968a67"), 1.6, 35, i, 47, i - 1, 59, i)
    end
    if k.army == "regular" then
        line("2c3224", 4, 36, 30, 40, 54)
        line("2c3224", 4, 56, 30, 54, 54)
        plate({ 35, 10, 51, 10, 52, 16, 55, 19, 52, 20, 51, 26, 43, 27, 36, 22 },
            "845f43", "d3a87d", 1)
        line("593f2e", 2, 36, 14, 39, 20, 41, 18)
        line("644630", 1, 47, 22, 52, 22)
        plate({ 31, 11, 33, 3, 48, 2, 54, 8, 61, 10, 50, 12, 33, 14 }, "343823", "8d905e", 1)
        line("aba476", 1, 33, 10, 52, 8)
        line("211d17", 1.5, 47, 15, 51, 14)
        return
    end
    if heavy then
        for _, s in ipairs({ -1, 1 }) do
            lg.push()
            lg.translate(46 + s * 17, 34)
            lg.scale(s, 0.85)
            bulatShoulder(b)
            lg.pop()
            line(b.sideStrap, 4, 46 + s * 10, 30, 46 + s * 12, 52)
            oval(b.rivet, 46 + s * 10, 39, 2, 2)
            oval(b.rivetCore, 46 + s * 10, 39, 1, 1)
        end
        for y = 34, 48, 7 do
            block(b.chestBack, 36, y, 21, 7)
            plate({ 37, y, 56, y, 55, y + 5, 37, y + 5 }, b.chestPlate, b.chestPlateLight, 0.5)
            line(b.chestPlateShine, 1, 38, y + 1, 54, y + 1)
            line(b.chestPlateSeam, 1, 46, y, 46, y + 4)
        end
        for _, j in ipairs({ { 36, 86, 0 }, { 64, 85, 0.32 } }) do
            lg.push()
            lg.translate(j[1], j[2])
            lg.rotate(j[3])
            plate({ -6, -6, 6, -6, 6, 4, 0, 6, -6, 4 }, b.kneePad, b.kneePadLight, 1)
            line(b.kneeShine, 1, -4, -4, -4, 1)
            lg.pop()
        end
    else
        for _, x in ipairs({ 28, 62 }) do
            plate({ x - 4, 31, x + 2, 28, x + 6, 35, x + 3, 39, x - 4, 37 }, p.shade, p.padLight, 1)
        end
        for _, s in ipairs({ -1, 1 }) do
            line(edge, 6, 46 + s * 13, 29, 46 + s * 9, 46)
            line(p.webbing, 3.7, 46 + s * 13, 29, 46 + s * 9, 46)
            block("343624", 44 + s * 11, 35, 5, 4)
        end
        for x = 31, 55, 8 do
            block(edge, x, 43, 9, 12)
            block(p.pouch, x + 1, 44, 7, 10)
            block(p.flap, x + 1, 44, 6, 4)
            line("383b28", 1, x + 1, 48, x + 7, 48)
            line(p.edging, 1, x + 2, 49, x + 2, 52)
        end
        for _, joint in ipairs({ { 36, 86, 0 }, { 64, 85, 0.35 } }) do
            lg.push()
            lg.translate(joint[1], joint[2])
            lg.rotate(joint[3])
            plate({ -6, -4, 0, -6, 6, -4, 5, 4, 0, 6, -5, 4 }, "232420", "58584b", 1)
            line("777260", 1, -4, -3, 0, -4, 4, -3)
            lg.pop()
        end
        plate({ 33, 11, 52, 9, 57, 22, 49, 30, 35, 26 }, p.mask, p.rubber, 1)
        -- In profile the bridge hides all but a sliver of the far lens.
        line("25261f", 3, 34, 16, 43, 15)
        oval("362f22", 54, 14.5, 1.35, 2.5)
        plate({ 41, 13, 51, 11, 52, 15, 48, 20, 42, 19 }, "25251d", "796844", 1.1)
        line("b6a477", 1, 43, 14, 49, 13)
        line("929577", 1.5, 52, 13, 53, 17, 55, 19)
        -- The helmet rim overlaps the upper edge of the goggles.
        plate({ 31, 14, 32, 6, 39, 2, 49, 2, 56, 11, 44, 13, 36, 17 }, p.helmet, p.crown, 1)
        line(p.rim, 2, 32, 12, 53, 9)
        oval(edge, 50, 7, 3.1, 3.1)
        oval("c9c6a3", 50, 7, 1.6, 1.6)
        oval(edge, 44, 25, 5.5, 5)
        oval(p.canisterSide or "525942", 44, 25, 4.4, 4)
        oval("252720", 45, 25, 3, 3.2)
        oval("21221f", 55, 23, 4.6, 4.7)
        oval("787d6c", 56, 23, 3, 3.2)
        oval("1e1c19", 56, 23, 2, 2)
        return
    end
    -- the Bulat's head in profile (the fallen pose); defaults = the Military's
    plate({ 33, 11, 52, 10, 57, 23, 51, 30, 38, 27 }, b.profileMask or "38422d", b.profileMaskLight or "919e62", 1)
    plate({ 31, 16, 32, 7, 40, 1, 51, 3, 56, 11, 44, 13, 38, 20 }, b.profileHelmet or "404e2b", b.profileCrown or "96ac61", 1)
    line(b.profileShine or "b8c489", 1.2, 34, 10, 38, 6, 43, 4)
    line(b.profileBand or "343e27", 3, 36, 12, 53, 8)
    for x = 37, 52, 3 do line(b.profileVents or "939d65", 1.4, x, 19 - x * 0.21, x, 21 - x * 0.21) end
    plate({ 39, 14, 54, 10, 56, 16, 51, 16, 48, 19, 41, 20 }, b.profileVisor or "332921", b.profileLens or "b7845e", 1.3)
    line(b.profileLensShine or "cfa37b", 1, 43, 15, 47, 14)
    line(b.profileHose or "a4af79", 1.5, 50, 18, 54, 21)
    oval(b.profileValveRim or "343c24", 51, 24, 4.6, 4.4)
    oval(b.profileValveLight or "a3ae78", 51, 24, 3.5, 3.4)
    oval(b.profileValveCore or "677447", 51, 24, 2.3, 2.3)
end

local function fallenPiece(kit)
    local ok, canvas = pcall(lg.newCanvas, 94, 116, { msaa = 4 })
    if not ok then canvas = lg.newCanvas(94, 116) end
    lg.push("all")
    lg.setCanvas({ canvas, stencil = true })
    lg.origin()
    lg.clear(0, 0, 0, 0)
    lg.translate(47, 58)
    soldierDead.draw(kit, soldierPoses.dead)
    lg.translate(-47, -58)
    if kit.army then
        armyProfile(kit)
    elseif kit.cs or kit.leather then
        fieldProfile(kit)
    else
        vestBody(kit)
    end
    lg.pop()
    local image = lg.newImage(canvas:newImageData())
    canvas:release()
    return { image = image, ax = 47, ay = 58 }
end


-- Name, pose family, cloth, highlight, fold, faction tape and armor.
local function register(name, family, cloth, light, shade, tape, armor)
    local suit = suits[armor]
    local kit = soldierKits.copy(soldierKits[family])
    kit.name, kit.gearFlip, kit.proneEdges = name, false, nil
    local c = kit.colors
    c.uniform, c.uniformMid, c.uniformLight, c.uniformShade = cloth, cloth, light, shade
    c.outline, c.armOutline, c.torsoOutline, c.helmetOutline = edge, edge, edge, edge
    c.helmet, c.helmetDark = cloth, shade
    c.armband, c.armbandShade = tape, edge
    c.skin, c.skinShade = "685746", "30291f" -- gloves
    c.trousers, c.boot, c.bootLight, c.gaiter = shade, "292722", "514e45", "49483c"
    c.gear, c.gearShade, c.strap, c.belt, c.pouch = "5a5140", "37322b", "66533d", "302a22", "544e3c"
    c.mask, c.maskLight, c.lensRim, c.lens, c.lensLight = "262826", "474c47", "777a68", "395455", "abc8bd"
    c.filter, c.filterLight = "413e35", "736e60"
    kit.arm.bandSide, kit.arm.bandHalfWidth, kit.arm.cuffSeam = "right", 3.2, true
    kit.shading = { rimDark = 0.5, coreLight = 1, light = light, steps = 6 }
    kit.parts.helmet = { rx = suit.rx, ry = suit.ry, draw = suit.head }
    kit.dead = {
        steelHelmet = true,
        gasMask = true,
        boots = "tall",
        straps = c.strap,
        belt = "pouches",
        bandSide = "right",
        edge = edge,
        dy = 2
    }
    if suit.army then
        kit.army = suit.army
        kit.arm.bandSide, kit.dead.bandSide = nil, nil
        kit.dead.steelHelmet, kit.dead.gasMask = false, false
        c.helmet, c.pouch, c.belt = light, "494d37", "302f24"
        local regular = kit.army == "regular"
        if regular then c.skin, c.skinShade = "bb916b", "805b42" end
        if kit.army == "berill" then
            local p = assert(berillSkins[name], name)
            kit.berill = p
            c.trousers, c.pouch, c.belt = p.trousers, p.beltPouch, p.belt
            if p.gloves then c.skin = p.gloves end
            kit.camo = {
                seed = 17,
                density = 0.048,
                spots = {
                    { p.camo[1], 5, 1.5, 2.6 }, { p.camo[2], 4, 1.3, 2.4 }, { p.camo[3], 3, 1, 1.8 } }
            }
        elseif regular then
            kit.camo = {
                seed = 38,
                density = 0.045,
                spots = { { "283325", 5, 1.5, 2.6 }, { "7c633e", 4, 1, 2.4 }, { "b2aa79", 3, 1, 2 } }
            }
        else
            local b = assert(bulatSkins[name], name)
            kit.bulat = b
            c.trousers, c.skin, c.pouch = b.trousers, b.gloves, b.beltPouch
            kit.camo = {
                seed = 76,
                density = 0.049,
                spots = { { b.camo[1], 4, 1.4, 2.7 }, { b.camo[2], 3, 1.5, 2.6 }, { b.camo[3], 5, 1.4, 2.6 } }
            }
        end
        kit.parts.haversack.hidden = true
        kit.parts.armyBack, kit.parts.armyLow = armyBack(regular and 26 or 22), armyBack(34)
        kit.body, kit.proneBody = { { "armyBack", 0, 0 } }, { { "armyLow", 0, 0 } }
        kit.crouchBody, kit.crouchGear = kit.proneBody, {}
    elseif armor == "Bandit jacket" or armor == "Leather trench coat" then
        kit.leather = true
        local long = armor == "Leather trench coat"
        kit.arm.bandSide, kit.dead.bandSide = nil, nil
        c.trousers = long and "373936" or "445160"
        c.cloak, c.cloakLight, c.cloakShade, c.cloakHem = "202122", "48484a", "111315", "777369"
        kit.dead.cloak, kit.dead.coat = long, long
        kit.dead.steelHelmet, kit.dead.gasMask = false, false
        kit.parts.haversack.hidden = true
        if long then
            local coat = soldierKits.infiltrator
            for part, shape in pairs(coat.parts) do
                if part:match("^cloak") then kit.parts[part] = soldierKits.copy(shape) end
            end
            kit.body, kit.proneBody = soldierKits.copy(coat.body), soldierKits.copy(coat.proneBody)
        else
            kit.parts.jacket, kit.parts.jacketLow = leatherBack(22), leatherBack(34)
            kit.body, kit.proneBody = { { "jacket", 0, 0 } }, { { "jacketLow", 0, 0 } }
        end
        kit.crouchBody, kit.crouchGear = kit.proneBody, {}
    elseif suit.cs then
        kit.cs = suit.cs
        kit.camo = { seed = 53, density = 0.043, spots = { { "c4d7d9", 4, 1.4, 2.8 }, { "364d63", 3, 1.2, 2.6 }, { "7db2c8", 4, 1.6, 3 } } }
        kit.leg.camo = false
        c.trousers, c.gaiter, c.pouch, c.belt = "353d43", "343533", "71734e", "484932"
        kit.dead.steelHelmet, kit.dead.gasMask = false, false
        kit.dead.camoCoat = true
        kit.dead.straps = "74795a"
        kit.parts.csBack, kit.parts.csLow = clearSkyBack(27 - suit.cs * 2), clearSkyBack(34)
        kit.body, kit.proneBody = { { "csBack", 0, 0 } }, { { "csLow", 0, 0 } }
        kit.crouchBody, kit.crouchGear = kit.proneBody, {}
    elseif suit.exo then
        kit.dead.steelHelmet = false
        kit.vest = assert(exoSkins[name], name)
        kit.camo = soldierKits.copy(kit.vest.camo)
        c.mask, c.maskLight = kit.vest.rigMask or "39412f", kit.vest.rigMaskLight or "81856a"
        c.skin, c.skinShade, c.trousers = kit.vest.gloves or "36392c", "191b18", kit.vest.trousers
        c.pouch, c.belt = "353739", "272729"
        kit.arm.bandSide, kit.dead.bandSide = nil, nil
        kit.parts.haversack.hidden = true
        kit.parts.exoBack, kit.parts.exoLow, kit.parts.exoFlat = exoBack(23), exoBack(36), exoBack(32)
        kit.body, kit.crouchBody, kit.proneBody = { { "exoBack", 0, 0 } }, { { "exoLow", 0, 0 } }, { { "exoFlat", 0, 0 } }
        kit.crouchGear = {}
    else
        local skin = sunriseSkins[name]
        if suit.sealed then
            skin = assert(sealedSkins[name], name)
            c.skin, c.skinShade = "646555", "36372f"
            if name == "ezMonolithScientific" then kit.arm.bandSide, kit.dead.bandSide = nil, nil end
        end
        kit.vest, kit.camo = skin, skin.camo
        c.trousers = skin.trousers or c.trousers
        c.mask, c.maskLight, c.lensRim, c.lens = "655f50", "aca18b", "aa9c83", "161713"
        c.filter, c.filterLight = "28272a", "a88c5a"
        c.belt, c.pouch, c.boot, c.gaiter = "573825", "4c4938", "1b1919", "35352e"
        kit.arm.bandHalfWidth = 2
        if skin.splitChest then
            c.skin, c.skinShade = "343438", "151518"
            c.pouch, c.gaiter, c.belt = "27272a", "202023", "37291f"
            kit.arm.bandSide, kit.dead.bandSide = nil, nil
        end
        kit.parts.haversack.hidden = true
        kit.parts.ezVest, kit.parts.ezVestLow, kit.parts.ezVestFlat =
            sunriseVest(20), sunriseVest(35), sunriseVest(32)
        kit.body = { { "ezVest", 0, 0 } }
        kit.crouchBody, kit.crouchGear = { { "ezVestLow", 0, 0 } }, {}
        kit.proneBody = { { "ezVestFlat", 0, 0 } }
        kit.dead.steelHelmet = false
    end
    if kit.vest or kit.leather or kit.cs or kit.army then
        -- Delay GPU work until the rig requests a custom piece.
        kit.images = setmetatable({}, {
            __index = function(images, part)
                if part == "dead" then
                    images[part] = fallenPiece(kit)
                elseif suit.exo and segments[part] then
                    images[part] = exoLimb(segments[part], kit.vest)
                else
                    return nil
                end
                return images[part]
            end
        })
    end
    soldierKits[name] = kit
    soldierPoses.addKit(name, family, true)
    modularSoldiers.addVariant(name, family, armor)
end

register("ezSunrise", "allied", "555448", "86836b", "35352d", "cbab4c", "Sunrise")
register("ezSEVA", "allied", "494d49", "83887e", "262c2a", "f0be38", "SEVA")
register("ezExo", "allied", "504b42", "958b79", "282622", "f0be38", "Exoskeleton")
register("ezDuty", "allied", "28282b", "505052", "19191b", "df3e2c", "Sunrise")
register("ezDutyBerill", "allied", "28282b", "505052", "19191b", "df3e2c", "Berill-5M")
register("ezDutyBulat", "allied", "28282b", "505052", "19191b", "df3e2c", "SKAT-9 Bulat")
register("ezDutyExo", "allied", "28282b", "505052", "19191b", "df3e2c", "Exoskeleton")
register("ezFreedom", "allied", "527340", "9caa69", "2a4027", "a3cd53", "Sunrise")
register("ezBandits", "axis", "453b35", "776658", "211e1c", "ae9383", "Bandit jacket")
register("ezTrenchCoat", "axis", "29292a", "505153", "151517", "ae9383", "Leather trench coat")
register("ezMilitary", "axis", "545c47", "919779", "303629", "99aa83", "Exoskeleton")
register("ezSoldier", "axis", "666e43", "969565", "45492f", nil, "Soldier Uniform")
register("ezBerill", "axis", "576536", "879353", "333d22", nil, "Berill-5M")
register("ezBulat", "axis", "495a42", "87927b", "303b2d", nil, "SKAT-9 Bulat")
register("ezEcologists", "allied", "bc6126", "efab58", "69351e", "e6ece0", "SEVA")
register("ezMercenaries", "axis", "414e62", "88929e", "2a2f3c", "779fd1", "Exoskeleton")
register("ezMercSunrise", "axis", "324661", "667f9b", "202c3c", "779fd1", "Sunrise")
register("ezMercBerill", "axis", "26374c", "546b83", "151e2a", nil, "Berill-5M")
register("ezMonolith", "axis", "adaeb5", "e0dede", "66646b", "e5e6df", "Sunrise")
register("ezMonolithScientific", "axis", "b5b2a4", "e4dfcd", "746e60", "cbc0a0", "Scientific Monolith")
register("ezMonolithExo", "axis", "a6a7aa", "dfdeda", "515357", "c5c5c7", "Monolith Exoskeleton")
register("ezClearSky", "allied", "52737c", "8bb4b7", "284249", "65c3db", "SEVA")
register("ezCS1", "allied", "476579", "87aabc", "263645", "90c5df", "CS-1")
register("ezCS2", "allied", "50788c", "9ebcca", "284249", "8dcfe4", "CS-2")
register("ezCS3a", "allied", "6895a9", "aecdda", "39556a", "a4d9ee", "CS-3a")
