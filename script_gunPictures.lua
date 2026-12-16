-- =========================================================
-- EXCLUSION ZONE: pictures for the Zone guns, drawn in code.
-- The game draws a gun from its tag: top_<tag> in hand (seen from above),
-- side_<tag> when pinned or reloading, on the hover card and on the ground.
-- Both are 100x100 like the game's, in its style (black outline, shaded metal
-- and wood) and in the same place: side view muzzle left, butt at x ~92, bore at
-- y ~48; top view butt at y ~38, muzzle down, centred on x ~44 (measured on the
-- game's own pictures).
-- Each gun is described by its parts (EZ.GUN_LOOKS): stock, receiver,
-- magazine, handguard, barrel and extras (scope, silencer, bipod...). Family
-- helpers (ak, ar, smg, pistol, pump...) fill in the usual parts.
-- Made on first use (the game needs graphics up), cached per tag.
-- Preview: lovec tools/gunPreview (writes tools/gunPreview/out/guns.png).
-- =========================================================
local EZ = exclusionZone

-- colour sets: dark, mid, light (muted, like worn gunmetal, wood and polymer)
local COL = {
    steel = { "1c1d20", "4a4d52", "9ea2a8" }, -- (the dark sets have a brighter lit edge, so neighbouring dark
    blued = { "121315", "383b40", "7a7f86" }, -- parts still read apart, and stay neutral: no tinted toy greys)
    black = { "121214", "303034", "686870" },
    poly  = { "151517", "36363b", "6e6e76" },
    gunmetal = { "0f1112", "3a3e42", "8c9298" }, -- dull blued steel for barrels and receivers
    mahogany = { "1c0a07", "49211a", "7c4a3c" }, -- dark red wood (the KS-23, the PM and PB grips)
    cork  = { "2a1a10", "6e4e34", "a07c56" }, -- the APS's textured brown grip
    satin = { "26282c", "6c7078", "b4b8c0" }, -- the Desert Eagle's brushed finish, not mirror chrome
    wood  = { "2e1510", "5e2c1e", "935236" }, -- dark reddish laminated wood (measured on the references)
    oak   = { "4f3216", "8a5a2a", "c8944f" },
    teal  = { "0e2a25", "1f5c4b", "3f8f72" }, -- the SV-98's green stock
    sand  = { "5a5240", "b3a784", "e0d7bb" }, -- pale desert polymer (the M249)
    walnut = { "1c0e09", "3a1f14", "6b4026" }, -- dark old walnut (the TOZ shotguns, the KS-23)
    plum  = { "26151a", "472a2e", "77505a" },
    tan   = { "544a37", "857659", "b8a780" },
    od    = { "2c3222", "4b543c", "7c8766" },
    chrome = { "505257", "9fa1a7", "e6e8ec" },
    glass = { "0b0f12", "1f2c33", "5a7c8a" },
    brass = { "5e451a", "a8823a", "e2c574" },
    oblack = { "0f120e", "252a21", "4e5744" }, -- olive-black (SIG)
    smoke = { "0c0d0e", "1e2426", "4a5a5e" },  -- smoked translucent magazines
}
local OUTLINE = "0d0d0e"

local function hex(h)
    return tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255
end

-- ---------------------------------------------------------------- the parts
-- Side view: shapes from the butt (x = BUTT) towards the muzzle (smaller x).
local BUTT, TOPY = 92, 45.5 -- butt end; receiver top (the bore runs at ~47.5)

-- Shape lists hold solid parts ("rect", "poly": outlined and shaded) and details
-- drawn on top without outline ("d" flat rectangle, "l" line).
local function shapeList()
    local S = {}
    local api = {}
    function api.rect(x, y, w, h, c) if w > 0 and h > 0 then S[#S + 1] = { "rect", x, y, w, h, c } end end
    function api.poly(pts, c) S[#S + 1] = { "poly", pts, c } end
    function api.d(x, y, w, h, hx, a) if w > 0 and h > 0 then S[#S + 1] = { "d", x, y, w, h, hx, a or 1 } end end
    function api.l(pts, w, hx, a) S[#S + 1] = { "l", pts, w, hx, a or 1 } end
    function api.hole(pts) S[#S + 1] = { "hole", pts } end -- cut through (a skeleton stock)
    return S, api
end

-- Curve helpers: a quadratic curve's points (start excluded) appended to out,
-- and a rectangle with bevelled corners.
local function curve(out, ax, ay, cx, cy, bx, by, n)
    n = n or 6
    for i = 1, n do
        local t = i / n
        local u = 1 - t
        out[#out + 1] = u * u * ax + 2 * u * t * cx + t * t * bx
        out[#out + 1] = u * u * ay + 2 * u * t * cy + t * t * by
    end
    return out
end
local function bevel(x, y, w, h, r)
    r = math.min(r or 0.8, w / 2, h / 2)
    return { x + r, y, x + w - r, y, x + w, y + r, x + w, y + h - r, x + w - r, y + h, x + r, y + h, x, y + h - r, x, y + r }
end

-- Guns whose body is one moulded shape, not receiver + stock + grip: drawn as
-- their own outline (measured on reference pictures, muzzle to the left).
local CUSTOM = {}
local measured -- (defined below, with the other drawing helpers)
-- P90 (41), measured column by column on its reference: one moulded body, the finger hole and the
-- thumbhole, the belly under the finger hole with its notch, the front hook, the tall rail bridge
-- over the magazine strip, the flat rear slab with its butt plate.
CUSTOM.p90 = function(A, s)
    local M = measured(A, 41, 8.0)
    local DARK = "0b0b0c"
    -- the body
    M.P({ 5.0, 4.9, 40.3, 4.9, 40.6, 5.4, 40.6, 13.8, 40.2, 14.3, 31, 14.2, 30, 14.0, 28, 14.4, 26, 15.1, 25, 15.7, 24, 16.1, 22, 16.1,
        20.5, 15.7, 19, 15.4, 18, 14.9, 17, 14.2, 16, 13.3, 15, 13.0, 14.6, 13.3, 14.2, 15.1, 14.2, 15.8, 13, 16.1, 11, 15.8, 10, 15.4,
        9.0, 14.4, 8.7, 11.6, 7.5, 11.4, 5.7, 11.4, 5.6, 12.8, 5.2, 13.0, 4.4, 12.8, 4.2, 10.0, 4.6, 9.2, 4.8, 5.4 }, s.furn or "poly")
    M.H({ 10.2, 10.6, 11.2, 9.6, 13.2, 9.4, 14.4, 10.4, 14.5, 11.9, 13.5, 12.8, 11.8, 12.8, 10.6, 12.4 }) -- the finger hole
    M.H({ 19.6, 10.4, 20.8, 9.4, 23.2, 9.4, 24.8, 10.4, 24.8, 11.8, 23.6, 13.2, 21.8, 13.2, 20.2, 12.4 }) -- the thumbhole
    M.L({ 12.9, 9.9, 12.5, 11.5 }, 0.45, "5c5c64", 1) -- the trigger
    -- panels and seams on the slab and the belly
    M.D(29.6, 40.2, 9.4, 12.6, "2c2c34", 0.55)
    M.L({ 17.5, 9.6, 40, 9.6 }, 0.35, "000000", 0.5)
    M.L({ 25.5, 12.5, 40, 12.5 }, 0.35, "000000", 0.4)
    M.R(39.6, 40.6, 5.4, 13.8, "black", 0.4) -- butt plate
    M.D(39.7, 40.1, 6, 13.4, "5c5c64", 0.4)
    -- the magazine strip along the top of the body: translucent, the rounds showing
    M.R(6.0, 25.6, 5.0, 7.5, s.magCol or "brass", 0.4)
    -- (the rounds and the highlight stop short of the two legs of the bridge: the strip runs BEHIND them)
    for u = 8.6, 24.6, 1.3 do
        if u < 15.6 or u > 19.8 then M.D(u, u + 0.7, 5.6, 7.0, "4a3a18", 0.75) end
    end
    M.D(8.6, 15.4, 5.1, 5.5, "f0d68a", 0.55); M.D(20, 25.2, 5.1, 5.5, "f0d68a", 0.55)
    M.R(18, 25.6, 4.9, 5.7, "black", 0.2) -- its cover at the back
    -- the rail bridge: front post, the long rail with its teeth, the ring sight and its strut
    -- (both legs come down over the magazine strip: the front block to the body's front, the rear strut slanting to the receiver)
    M.P({ 5.0, 7.6, 5.0, 2.1, 5.6, 0.6, 6.0, 0.2, 8.0, 0.9, 9.0, 1.6, 13.0, 0.9, 14.0, 0.7, 15.0, 0.2, 16.0, 0.7, 17.0, 2.4, 19.6, 7.6, 18.0, 7.6,
        15.2, 2.8, 14.0, 3.5, 12.0, 3.7, 10.0, 4.0, 8.4, 4.4, 8.0, 7.6 }, "black")
    for u = 8.6, 13.4, 0.8 do M.D(u, u + 0.4, 0.7, 1.3, DARK, 0.9) end
    M.D(6.0, 8.0, 0.5, 1.0, "d0d0d4", 0.7)
    -- the ring of the rear sight: a round donut on top of everything, open in the middle
    local ring, eye = {}, {}
    for i = 0, 13 do
        local a = i / 14 * math.pi * 2
        ring[#ring + 1], ring[#ring + 2] = 15.2 + math.cos(a) * 2.0, 2.0 + math.sin(a) * 2.0
        eye[#eye + 1], eye[#eye + 2] = 15.2 + math.cos(a) * 1.05, 2.0 + math.sin(a) * 1.05
    end
    M.P(ring, "black")
    M.H(eye)
    -- the barrel with its flash hider
    M.R(3.6, 5.4, 7.0, 8.9, "steel", 0.2)
    M.R(0, 3.8, 6.9, 9.0, "black", 0.6)
    M.L({ 1.2, 7.0, 1.2, 8.9 }, 0.3, "5c5c64", 0.7); M.L({ 2.4, 7.0, 2.4, 8.9 }, 0.3, "5c5c64", 0.7)
    M.bore(0, 8.0)
end
CUSTOM.pp2000 = function(A, s)
    local poly, d, l = A.poly, A.d, A.l
    -- receiver box with a sloped rear and a rail
    poly({ 60, 45.4, 76.4, 45.4, 80.6, 47.6, 80.6, 50.6, 60, 50.6 }, "black")
    A.rect(61.4, 44.4, 14, 1, "black")
    for xx = 62.4, 74.4, 1.6 do l({ xx, 44.4, xx, 45.3 }, 0.3, "3a3a3e", 0.7) end
    -- the lower: a big angular front guard (with its hole) running back into the grip
    local lo = { 60.2, 50.4, 79, 50.4, 79.4, 51.6 }
    curve(lo, 79.4, 51.6, 78.6, 54, 79.8, 58.6, 3) -- grip back
    lo[#lo + 1], lo[#lo + 2] = 75.2, 58.8
    lo[#lo + 1], lo[#lo + 2] = 74.2, 53.4
    lo[#lo + 1], lo[#lo + 2] = 70.6, 53.4
    lo[#lo + 1], lo[#lo + 2] = 60.4, 56.0
    lo[#lo + 1], lo[#lo + 2] = 58.8, 56.0
    poly(lo, "black")
    A.hole({ 62.6, 51.8, 70.4, 51.6, 63.6, 54.8 })
    l({ 71.4, 50.8, 71.0, 52.6 }, 0.45, "3a3a3e", 1) -- trigger
    -- magazine out of the grip's bottom
    poly(bevel(75.6, 58.6, 3.6, 5.4, 0.5), "black")
    d(75.8, 63.2, 3.2, 0.7, "0b0b0c", 0.6)
    A.rect(54.4, 46.8, 5.8, 1.6, "steel") -- barrel
    A.rect(52.6, 46.4, 1.8, 2.4, "black") -- muzzle
    d(52.4, 47.0, 0.5, 1.2, "000000", 0.9)
    A.rect(61, 43.2, 1.2, 1.4, "black"); A.rect(76.2, 43.2, 1.4, 1.4, "black") -- sights
end
CUSTOM.vector = function(A, s)
    local poly, d, l = A.poly, A.d, A.l
    -- skeleton folding stock
    poly(bevel(78, 46.4, 12.4, 1.4, 0.6), "black")
    poly({ 80, 48, 81.6, 48, 91, 53.2, 91, 54.8 }, "black")
    poly(bevel(89.6, 45.8, 2.4, 9.6, 0.8), "black")
    -- upper receiver with rail and flip-up sights
    poly(bevel(56, 44.6, 23, 4.6, 0.6), "black")
    A.rect(57, 43.8, 21, 0.8, "black")
    for xx = 58, 77, 1.6 do l({ xx, 43.8, xx, 44.6 }, 0.3, "3a3a3e", 0.7) end
    A.rect(57.4, 41.8, 1.2, 2.2, "black"); A.rect(76.4, 41.8, 1.4, 2.2, "black")
    d(66, 45.6, 5, 1, "0b0b0c", 0.85) -- ejection port
    -- the lower: slants back from under the barrel down to the mag well, then the grip
    local lo = { 56.6, 49.0, 79, 49.0, 79, 51.6, 73.6, 52.2, 69.8, 52.2, 66.8, 57.4, 61.6, 57.4, 56.6, 50.6 }
    poly(lo, "black")
    l({ 58.6, 50.2, 63.6, 56.4 }, 0.4, "4a4a52", 0.6) -- the slanted panel edge
    -- long magazine down from the well
    poly({ 61.8, 57.2, 66.4, 57.2, 66.6, 67.4, 62.0, 67.4 }, "black")
    d(62.2, 66.4, 4.2, 0.8, "0b0b0c", 0.6)
    -- grip, set back and raked
    local g = { 73.2, 51.8, 76.2, 51.8 }
    curve(g, 76.2, 51.8, 77, 55, 78.8, 59.4, 4)
    curve(g, 78.8, 59.4, 78.2, 60.6, 76.6, 60.4, 3)
    g[#g + 1], g[#g + 2] = 75.4, 60.2
    curve(g, 75.4, 60.2, 74.4, 56, 73.2, 51.8, 4)
    g[#g - 1], g[#g] = nil, nil
    poly(g, "black")
    local tg = { 73.2, 52.6 }
    curve(tg, 73.2, 52.6, 69.6, 53, 70.2, 55.2, 4)
    curve(tg, 70.2, 55.2, 71.4, 56, 73.8, 55.4, 3)
    l(tg, 0.55, OUTLINE, 1)
    A.rect(50.6, 46.2, 5.6, 1.6, "steel") -- barrel
    A.poly({ 47.6, 45.8, 50.8, 46.0, 50.8, 48.0, 47.6, 48.2 }, "steel") -- flash hider
    d(47.4, 46.4, 0.5, 1.2, "000000", 0.9)
end

-- Drawing in measured units: each gun's reference is measured (scratch tool
-- profile.py) into units along the gun (u, from the muzzle) and down from its top
-- (v), with the gun `len` long and the bore at `bore`. M places parts there.
measured = function(A, len, bore, butt, sc)
    sc = sc or 1 -- pistols are measured in finer units and drawn bigger
    local x0, y0 = (butt or BUTT) - len * sc, 47.5 - bore * sc
    local M = {}
    local function X(u) return x0 + u * sc end
    local function Y(v) return y0 + v * sc end
    M.X, M.Y = X, Y
    -- a polygon from u, v pairs
    function M.P(pts, c)
        local out = {}
        for i = 1, #pts, 2 do out[#out + 1] = X(pts[i]); out[#out + 1] = Y(pts[i + 1]) end
        A.poly(out, c)
    end
    function M.R(u0, u1, v0, v1, c, r) A.poly(bevel(X(u0), Y(v0), (u1 - u0) * sc, (v1 - v0) * sc, r or 0.3), c) end
    function M.H(pts) -- a hole
        local out = {}
        for i = 1, #pts, 2 do out[#out + 1] = X(pts[i]); out[#out + 1] = Y(pts[i + 1]) end
        A.hole(out)
    end
    function M.D(u0, u1, v0, v1, hx, a) A.d(X(u0), Y(v0), (u1 - u0) * sc, (v1 - v0) * sc, hx, a) end
    function M.L(pts, w, hx, a)
        local out = {}
        for i = 1, #pts, 2 do out[#out + 1] = X(pts[i]); out[#out + 1] = Y(pts[i + 1]) end
        A.l(out, w, hx, a)
    end
    -- a magazine from its top (front and back edge at topV) to its bottom; curved
    -- ones bend forward towards the bottom; ribs follow
    function M.mag(tf, tb, tv, bf, bb, bv, c, ribs)
        local k = tf - bf
        local p = { X(tb), Y(tv), X(tf), Y(tv) }
        curve(p, X(tf), Y(tv), X(tf - k * 0.15), Y(tv + (bv - tv) * 0.6), X(bf), Y(bv), 8)
        curve(p, X(bf), Y(bv), X((bf + bb) / 2), Y(bv + 0.6), X(bb), Y(bv - 0.2), 3)
        curve(p, X(bb), Y(bv - 0.2), X(tb - (tb - bb) * 0.1), Y(tv + (bv - tv) * 0.55), X(tb), Y(tv), 8)
        p[#p - 1], p[#p] = nil, nil
        A.poly(p, c)
        for i = 1, (ribs or 3) do
            local t = i / ((ribs or 3) + 1)
            local f = tf + (bf - tf) * t * t
            local b = tb + (bb - tb) * t * t
            M.L({ f + 0.3, tv + (bv - tv) * t, b - 0.3, tv + (bv - tv) * t }, 0.3, "000000", 0.4)
        end
    end
    -- a raked pistol grip: top front/back at tv, bottom front/back at bv
    function M.grip(tf, tb, tv, bf, bb, bv, c)
        local p = { X(tf), Y(tv), X(tb), Y(tv) }
        curve(p, X(tb), Y(tv), X(tb + (bb - tb) * 0.35), Y(tv + (bv - tv) * 0.45), X(bb), Y(bv - 0.6), 5)
        curve(p, X(bb), Y(bv - 0.6), X(bb - 0.3), Y(bv + 0.4), X((bf + bb) / 2), Y(bv + 0.2), 3)
        p[#p + 1], p[#p + 2] = X(bf), Y(bv)
        curve(p, X(bf), Y(bv), X(tf + (bf - tf) * 0.4), Y(tv + (bv - tv) * 0.5), X(tf), Y(tv), 5)
        p[#p - 1], p[#p] = nil, nil
        A.poly(p, c)
    end
    -- a trigger guard loop under the receiver (v0 its top, v1 its bottom) and the trigger
    function M.guard(u0, u1, v0, v1)
        local p = { X(u1), Y(v0) }
        curve(p, X(u1), Y(v0), X(u1 + 0.1), Y(v1), X((u0 + u1) / 2), Y(v1), 3)
        curve(p, X((u0 + u1) / 2), Y(v1), X(u0 - 0.2), Y(v1), X(u0), Y(v0), 3)
        A.l(p, 0.55, OUTLINE, 1)
        M.L({ u0 + (u1 - u0) * 0.4, v0, u0 + (u1 - u0) * 0.3, v0 + (v1 - v0) * 0.6, u0 + (u1 - u0) * 0.42, v1 - 0.3 }, 0.45, "3a3a3e", 1)
    end
    -- the bore at the muzzle
    function M.bore(u, v) A.d(X(u) - 0.2, Y(v - 0.5), 0.5, 1, "000000", 0.9) end
    return M
end

-- Kalashnikovs, measured: m holds the parts in units (see the AK-74 entry).
local function measuredAK(A, m)
    local M = measured(A, m.len, m.bore)
    local DARK = "0b0b0c"
    local furn, gripCol, recv = m.furn or "wood", m.gripCol or m.furn or "wood", m.recvCol or "blued"
    local s = m.stock
    -- stock
    if s.parts then -- a stock given as polygons (club stocks, under-folders, skeletons)
        for _, part in ipairs(s.parts) do
            if part.hole then M.H(part.hole) else M.P(part.pts, part.col or furn) end
        end
    elseif s.kind == "fold" then -- side-folding skeleton, unfolded
        M.P({ s.u0, s.top0, s.u1 - 1, s.top1, s.u1 - 1, s.top1 + 1.1, s.u0, s.top0 + 1.2 }, "steel")
        M.P({ s.u0, s.bot0 - 1.1, s.u1 - 1, s.bot1 - 1.1, s.u1 - 1, s.bot1, s.u0, s.bot0 }, "steel")
        M.R(s.u1 - 1.6, s.u1, s.top1 - 0.2, s.bot1 + 0.2, "steel", 0.5)
    else
        local p = { s.u0, s.top0 }
        if s.dip then p[#p + 1], p[#p + 2] = s.dip[1], s.dip[2] end
        for _, v in ipairs({ s.u1 - 0.7, s.top1, s.u1, s.top1 + 0.6, s.u1, s.bot1, s.u1 - 0.7, s.bot1 + 0.4, s.u0, s.bot0 }) do p[#p + 1] = v end
        M.P(p, s.col or furn)
        M.D(s.u1 - 0.8, s.u1, s.top1 + 0.5, s.bot1, DARK, 0.7) -- butt plate
    end
    -- barrel, cleaning rod, muzzle device, front sight, gas block and tube
    M.R(m.brake[2], m.hg[1], m.bore - (m.barrelHalf or 0.55), m.bore + (m.barrelHalf or 0.55), "steel", 0.2)
    if m.rod then M.L({ m.rod[1], m.rod[2], m.hg[1], m.rod[2] }, 0.3, "4a4c52", 1) end
    M.R(m.brake[1], m.brake[2], m.brake[3], m.brake[4], m.brakeCol or "black", 0.4)
    for i = 1, m.brakeSlots or 2 do
        local u = m.brake[1] + (m.brake[2] - m.brake[1]) * i / ((m.brakeSlots or 2) + 1)
        M.L({ u, m.brake[3] + 0.3, u, m.brake[4] - 0.3 }, 0.35, DARK, 0.8)
    end
    local f = m.fsight -- {u0, u1, top, baseBottom}
    M.P({ f[1], m.bore + 0.6, f[1] + 0.2, m.bore - 1.2, f[1] + 0.5, f[3], f[1] + 0.9, f[3], f[1] + 1.0, m.bore - 1.4,
        f[2] - 1.0, m.bore - 1.4, f[2] - 0.9, f[3], f[2] - 0.5, f[3], f[2] - 0.2, m.bore - 1.2, f[2], m.bore + 0.6 }, "blued")
    M.R(f[1] - 0.3, f[2] + 0.3, m.bore - 0.9, f[4], "blued", 0.3)
    if m.gas then
        local g = m.gas -- {u0, u1, top, bottom}
        M.P({ g[1], g[4], g[1], g[3] + 1.0, g[1] + 0.8, g[3], g[2], g[3], g[2], g[4] }, "blued")
        M.R(g[2], m.hg[1] + 1, g[3] + 0.2, m.bore - 0.6, "blued", 0.3) -- gas tube
    end
    -- under the barrel: a folded bipod, a bracket, a helical magazine
    if m.under then
        local b = m.under -- {u0, u1, v0, v1, colour}
        M.R(b[1], b[2], b[3], b[4], b[5] or "black", 0.4)
    end
    -- handguards: lower, then upper over the gas tube (or one railed handguard)
    local h = m.hg -- {u0, u1, upperTop, split, lowerBottomFront, lowerBottomBack}
    if m.railed then
        M.R(h[1], h[2], h[3], h[6], furn, 0.5)
        for u = h[1] + 0.8, h[2] - 0.8, 1.1 do M.D(u, u + 0.5, h[3] + 0.1, h[3] + 0.8, DARK, 0.6) end
        for u = h[1] + 1.2, h[2] - 1.6, 2.2 do M.D(u, u + 1.2, h[4] + 0.6, h[4] + 1.4, DARK, 0.5) end
    else
        M.P({ h[1], h[4], h[2], h[4], h[2], h[6], h[1] + 0.6, h[5], h[1], h[5] - 0.6 }, furn)
        M.L({ h[1] + 1.5, h[4] + 1.6, h[2] - 1.0, h[4] + 1.7 }, 0.3, "000000", 0.35)
        M.P({ h[1] + (m.upperBack or 0.8), h[3] + 0.3, h[1] + (m.upperBack or 0.8) + 0.6, h[3], h[2], h[3], h[2], h[4], h[1] + (m.upperBack or 0.8), h[4] }, furn)
    end
    if m.helix then -- Bizon: the helical magazine under the handguard
        local x = m.helix -- {u0, u1, v0, v1}
        M.R(x[1], x[2], x[3], x[4], "black", 1.2)
        for u = x[1] + 0.8, x[2] - 0.6, 0.9 do M.L({ u, x[3] + 0.3, u + 0.5, x[4] - 0.3 }, 0.3, "4a4a52", 0.55) end
    end
    -- magazine, then the receiver over its top
    local g = m.mag -- {topFront, topBack, topV, botFront, botBack, botV, colour}
    if g then M.mag(g[1], g[2], g[3], g[4], g[5], g[6], g[7] or "plum", 4) end
    local r = m.recv -- {u0, u1, top, bottom, rearSightTop}
    M.P({ r[1], r[5] + 0.4, r[1] + 0.4, r[5], r[1] + 3, r[5], r[1] + 3.4, r[3], r[2] - 1.2, r[3], r[2], r[3] + 1.1, r[2], r[4], r[1], r[4] }, recv)
    M.L({ r[1] + 3.6, r[3] + 0.5, r[2] - 1.4, r[3] + 0.5 }, 0.3, "000000", 0.4) -- dust cover edge
    M.D(r[1] + (r[2] - r[1]) * 0.42, r[1] + (r[2] - r[1]) * 0.66, r[3] + 1.4, r[3] + 2.5, DARK, 0.85) -- ejection port
    M.L({ r[2] - 2.2, r[3] + 1.6, r[1] + (r[2] - r[1]) * 0.45, r[3] + 2.6 }, 0.45, "1a1a1d", 0.9) -- selector lever
    M.guard(m.tg[1], m.tg[2], r[4], m.tg[3])
    local gp = m.grip -- {topFront, topBack, topV, botFront, botBack, botV}
    M.grip(gp[1], gp[2], gp[3], gp[4], gp[5], gp[6], gripCol)
    if m.dot then M.R(r[1] + 6, r[1] + 10, r[3] - 1.8, r[3], "black", 0.4) end
    if m.bipod then
        local b = m.bipod
        M.P({ b, m.bore + 0.4, b + 0.6, m.bore + 0.4, b - 2.8, m.bore + 9, b - 3.4, m.bore + 9 }, "black")
        M.P({ b + 1.2, m.bore + 0.4, b + 1.8, m.bore + 0.4, b + 4.4, m.bore + 9, b + 3.8, m.bore + 9 }, "black")
    end
    M.bore(0, m.bore)
end

-- AK-74 (66 units, measured): wood stock and handguards, plum magazine, black grip.
local AK74 = {
    len = 66, bore = 3.7, furn = "wood", gripCol = "black",
    stock = { u0 = 49.5, u1 = 66, top0 = 3.0, top1 = 3.2, bot0 = 6.3, bot1 = 9.7 },
    brake = { 0, 6, 2.7, 4.7 }, brakeSlots = 3, rod = { 9, 4.8 },
    fsight = { 7, 8.8, 0.1, 5.1 }, gas = { 13.4, 15.8, 1.1, 5.0 },
    hg = { 21, 30, 0.8, 2.6, 5.1, 5.9 },
    mag = { 35.6, 40.2, 6.0, 31.0, 35.4, 17.4, "plum" },
    recv = { 30, 49.6, 1.1, 6.0, 0.3 }, tg = { 41.4, 45, 8.3 },
    grip = { 44.4, 47.8, 6.0, 47.0, 50.6, 13.4 },
}
CUSTOM.ak74 = function(A) measuredAK(A, AK74) end
-- AK-74M: the same rifle in black polymer, side-folding solid stock
CUSTOM.ak74m = function(A)
    local m = {}
    for k, v in pairs(AK74) do m[k] = v end
    m.furn, m.gripCol, m.recvCol = "black", "black", "black"
    m.mag = { 35.6, 40.2, 6.0, 31.0, 35.4, 17.4, "plum" }
    m.stock = { u0 = 49.5, u1 = 66, top0 = 3.0, top1 = 3.0, bot0 = 6.3, bot1 = 9.9, col = "black" }
    measuredAK(A, m)
end
-- AKM (62 units, measured): slant compensator, steel ribbed magazine with a strong
-- curve, wood grip, and the AKM stock's dip behind the receiver.
CUSTOM.akm = function(A)
    measuredAK(A, {
        len = 62, bore = 4.05, furn = "wood", gripCol = "wood",
        stock = { u0 = 44.6, u1 = 62, top0 = 2.3, top1 = 3.3, bot0 = 6.6, bot1 = 10.4, dip = { 50, 4.3 } },
        brake = { 0, 3.2, 3.2, 4.8 }, brakeSlots = 1, rod = { 6, 4.95 },
        fsight = { 3.6, 5.6, 0.7, 5.1 }, gas = { 10.2, 12.2, 1.5, 5.1 },
        hg = { 17.6, 25.6, 1.0, 3.0, 5.3, 5.8 },
        mag = { 31.4, 36.4, 6.4, 26.8, 31.4, 17.6, "blued" },
        recv = { 25.6, 44.6, 1.5, 6.4, 0.6 }, tg = { 36.4, 40.2, 6.8 + 0.4 },
        grip = { 40.6, 44.2, 6.4, 43.0, 46.2, 14.0 },
    })
end
-- AKS-74U (51 units, measured): big expansion-chamber muzzle, short handguard,
-- hinged rear sight, side-folding skeleton stock.
CUSTOM.aks74u = function(A)
    measuredAK(A, {
        len = 51, bore = 4.6, furn = "wood", gripCol = "black", brakeCol = "blued",
        stock = { kind = "fold", u0 = 34.4, u1 = 51, top0 = 4.4, top1 = 5.7, bot0 = 7.6, bot1 = 12.2 },
        brake = { 0, 6.4, 3.6, 5.7 }, brakeSlots = 2,
        fsight = { 6.6, 8.6, 1.9, 5.5 },
        hg = { 8.6, 16.6, 1.8, 3.6, 6.5, 7.0 }, upperBack = 0.2,
        mag = { 21.0, 26.0, 7.0, 17.8, 22.0, 17.8, "plum" },
        recv = { 16.6, 34.6, 1.7, 7.0, 0.8 }, tg = { 26.6, 29.4, 8.0 },
        grip = { 29.4, 32.8, 7.0, 32.0, 35.2, 14.2 },
    })
end

-- Batch 2 Kalashnikovs (measured on their references; same layout as AK74).
local function with(base, changes)
    local m = {}
    for k, v in pairs(base) do m[k] = v end
    for k, v in pairs(changes) do m[k] = v end
    return m
end
-- AKS-74: the AK-74 with the triangular side-folding stock
CUSTOM.aks74 = function(A)
    measuredAK(A, with(AK74, { stock = { kind = "fold", u0 = 49.6, u1 = 66, top0 = 3.0, top1 = 3.4, bot0 = 6.4, bot1 = 9.9 } }))
end
-- AK-101 (66): 5.56 export rifle, black polymer, a straighter magazine
CUSTOM.ak101 = function(A)
    measuredAK(A, {
        len = 66, bore = 3.7, furn = "black", gripCol = "black", recvCol = "black",
        stock = { u0 = 48, u1 = 66, top0 = 3.5, top1 = 4.1, bot0 = 6.8, bot1 = 10.8, col = "black" },
        brake = { 0, 4.6, 2.7, 4.9 }, brakeSlots = 2, rod = { 8, 4.75 },
        fsight = { 5.4, 7.2, 0.3, 5.1 }, gas = { 13.4, 15.6, 1.4, 5.0 },
        hg = { 19.6, 30, 0.8, 2.6, 5.4, 5.7 },
        mag = { 34.8, 40.2, 6.2, 31.4, 36.0, 17.6, "black" },
        recv = { 30, 48, 1.1, 6.2, 0.5 }, tg = { 41.2, 44.4, 7.8 },
        grip = { 44.6, 47.8, 6.2, 46.0, 49.2, 13.3 },
    })
end
-- AK-105 (57): the short AK-74M
CUSTOM.ak105 = function(A)
    measuredAK(A, {
        len = 57, bore = 3.6, furn = "black", gripCol = "black", recvCol = "black",
        stock = { u0 = 40, u1 = 57, top0 = 3.5, top1 = 4.0, bot0 = 6.3, bot1 = 10.5, col = "black" },
        brake = { 0, 4.2, 2.8, 4.7 }, brakeSlots = 2,
        fsight = { 5.2, 7.0, 0.0, 4.9 }, gas = { 7.0, 8.4, 1.4, 4.7 },
        hg = { 11.6, 22, 0.9, 2.6, 5.2, 5.6 },
        mag = { 26.4, 31.6, 6.0, 22.6, 27.0, 17.6, "plum" },
        recv = { 22, 40, 1.2, 6.0, 0.5 }, tg = { 32.8, 36.2, 7.7 },
        grip = { 35.8, 39.0, 6.0, 38.0, 41.0, 13.0 },
    })
end
-- AK-12 (66): rail handguard, red dot, skeleton telescoping stock
CUSTOM.ak12 = function(A)
    measuredAK(A, {
        len = 66, bore = 4.4, furn = "black", gripCol = "black", recvCol = "black", railed = true, dot = true,
        stock = { parts = {
            { pts = { 49.8, 4.2, 64.2, 4.2, 64.8, 4.7, 64.8, 13.4, 64.0, 13.9, 62.2, 13.6, 58.0, 11.2, 54.0, 8.6, 52.0, 7.4, 49.8, 7.2 }, col = "black" },
            { hole = { 54.6, 8.3, 61.8, 8.9, 62.6, 11.6, 58.6, 10.4 } },
        } },
        brake = { 0, 6.2, 3.6, 5.3 }, brakeSlots = 3,
        fsight = { 11.2, 12.8, 0.0, 5.3 }, gas = { 12.6, 14.4, 1.9, 5.2 },
        hg = { 19.6, 32, 1.1, 2.6, 6.4, 6.7 },
        mag = { 35.0, 40.2, 6.7, 31.6, 36.0, 19.6, "black" },
        recv = { 32, 50, 1.1, 6.7, 0.6 }, tg = { 41.6, 44.6, 10.0 },
        grip = { 44.6, 48.0, 6.7, 47.6, 51.0, 15.4 },
    })
end
-- AKMS: the AKM with the under-folding stock unfolded (two struts and a butt plate)
CUSTOM.akms = function(A)
    measuredAK(A, {
        len = 62, bore = 4.05, furn = "wood", gripCol = "wood",
        stock = { parts = {
            { pts = { 44.6, 4.6, 60.8, 5.1, 60.8, 6.2, 44.6, 5.8 }, col = "steel" },
            { pts = { 44.6, 5.9, 60.8, 6.5, 60.8, 7.1, 44.6, 6.6 }, col = "steel" },
            { pts = { 60.4, 4.4, 62, 4.6, 62, 8.6, 60.4, 8.4 }, col = "steel" },
        } },
        brake = { 0, 3.2, 3.2, 4.8 }, brakeSlots = 1, rod = { 6, 4.95 },
        fsight = { 3.6, 5.6, 0.7, 5.1 }, gas = { 10.2, 12.2, 1.5, 5.1 },
        hg = { 17.6, 25.6, 1.0, 3.0, 5.3, 5.8 },
        mag = { 31.4, 36.4, 6.4, 26.8, 31.4, 17.6, "blued" },
        recv = { 25.6, 44.6, 1.5, 6.4, 0.6 }, tg = { 36.4, 40.2, 7.2 },
        grip = { 40.6, 44.2, 6.4, 43.0, 46.2, 14.0 },
    })
end
-- AN-94 (66): long handguard, the bracket under the barrel, black
CUSTOM.an94 = function(A)
    measuredAK(A, {
        len = 66, bore = 4.0, furn = "black", gripCol = "black", recvCol = "black",
        stock = { u0 = 48, u1 = 66, top0 = 3.7, top1 = 4.2, bot0 = 7.4, bot1 = 11.4, col = "black" },
        brake = { 0, 6.6, 2.4, 4.5 }, brakeSlots = 2,
        fsight = { 7.2, 9.0, 0.3, 4.7 },
        under = { 9.6, 18.4, 5.2, 6.7, "black" },
        hg = { 19.4, 34, 1.6, 3.2, 6.9, 7.6 },
        mag = { 37.0, 42.4, 6.6, 33.6, 38.0, 18.5, "black" },
        recv = { 34, 48, 1.6, 6.6, 0.8 }, tg = { 42.2, 45.4, 9.2 },
        grip = { 45.4, 48.4, 6.6, 48.0, 51.0, 13.6 },
    })
end
-- RPK (73) and RPK-74 (74): long heavy barrels, bipods folded under them, long
-- curved magazines, the club-shaped stock
CUSTOM.rpk = function(A)
    measuredAK(A, {
        len = 73, bore = 3.9, furn = "wood", gripCol = "wood", barrelHalf = 0.65,
        stock = { parts = { { pts = { 56, 2.6, 58, 3.6, 62, 4.2, 72.4, 5.4, 73, 6.0, 73, 11.8, 72, 12.6, 70, 12.9, 66, 12.3,
            64, 11.4, 62.6, 7.8, 58, 6.9, 56, 7.0 } } } },
        brake = { 0, 2.0, 3.4, 4.6 }, brakeSlots = 1, rod = { 4, 5.25 },
        fsight = { 1.4, 3.2, 0.3, 5.1 }, gas = { 21.4, 23.6, 2.1, 5.4 },
        under = { 3.8, 21, 6.0, 7.2, "black" }, -- folded bipod
        hg = { 27.6, 36, 0.9, 3.0, 6.0, 6.0 },
        mag = { 43.4, 49.0, 6.3, 35.4, 40.6, 20.0, "blued" },
        recv = { 36, 56, 1.2, 6.3, 0.6 }, tg = { 49.6, 53.4, 8.4 },
        grip = { 53.0, 56.0, 6.6, 55.4, 58.4, 13.5 },
    })
end
CUSTOM.rpk74 = function(A)
    measuredAK(A, {
        len = 74, bore = 3.9, furn = "wood", gripCol = "wood", barrelHalf = 0.6,
        stock = { parts = { { pts = { 58, 3.6, 64, 4.2, 73.4, 5.1, 74, 5.6, 74, 12.6, 73, 13.0, 68, 12.4, 66, 12.1,
            64.6, 8.2, 60, 6.9, 58, 6.6 } } } },
        brake = { 0, 2.6, 3.3, 4.5 }, brakeSlots = 1, rod = { 6, 5.25 },
        fsight = { 3.2, 5.0, 1.5, 5.1 }, gas = { 23.4, 25.6, 1.8, 5.4 },
        under = { 5.8, 23, 6.0, 6.9, "black" }, -- folded bipod
        hg = { 28, 38, 0.9, 3.0, 6.0, 6.0 },
        mag = { 44.6, 49.4, 6.3, 37.6, 42.0, 21.2, "plum" },
        recv = { 38, 58, 1.2, 6.3, 0.9 }, tg = { 50.2, 53.4, 7.9 },
        grip = { 54.4, 57.6, 6.6, 56.4, 59.0, 13.6 },
    })
end
-- Saiga-12 (70): heavy barrel, the big curved 12-gauge magazine, folding stock
CUSTOM.saiga12 = function(A)
    measuredAK(A, {
        len = 70, bore = 4.2, furn = "black", gripCol = "black", recvCol = "black", barrelHalf = 0.8,
        stock = { kind = "fold", u0 = 50.4, u1 = 70, top0 = 3.9, top1 = 3.9, bot0 = 8.1, bot1 = 11.2 },
        brake = { 0, 1.6, 3.1, 5.2 }, brakeSlots = 0,
        fsight = { 14.0, 15.6, 0.6, 5.4 }, gas = { 14.2, 16.2, 1.0, 5.6 },
        hg = { 16, 30, 0.6, 3.0, 6.2, 6.4 },
        mag = { 32.6, 39.0, 6.6, 23.4, 29.0, 25.6, "black" },
        recv = { 30, 50.4, 1.0, 6.7, 0.6 }, tg = { 41.8, 45.2, 9.5 },
        grip = { 45.6, 48.6, 6.6, 48.0, 51.4, 14.8 },
    })
end
-- Vityaz (49): 9 mm, straight double-stack magazine, folding stock
CUSTOM.vityaz = function(A)
    measuredAK(A, {
        len = 49, bore = 3.5, furn = "black", gripCol = "black", recvCol = "black",
        stock = { kind = "fold", u0 = 33.2, u1 = 49, top0 = 3.4, top1 = 3.9, bot0 = 7.4, bot1 = 10.3 },
        brake = { 0, 3.0, 2.7, 4.4 }, brakeSlots = 1,
        fsight = { 2.6, 4.4, 0.0, 4.4 },
        hg = { 5.6, 15, 0.5, 2.6, 5.4, 5.9 }, upperBack = 0.3,
        mag = { 17.2, 21.6, 6.4, 15.6, 19.0, 18.6, "black" },
        recv = { 15, 33.2, 0.6, 6.4, 0.2 }, tg = { 23.6, 27.2, 8.6 },
        grip = { 27.8, 31.0, 6.6, 30.0, 33.4, 13.4 },
    })
end
-- PP-19 Bizon (46): the helical magazine under the handguard, folding stock
CUSTOM.bizon = function(A)
    measuredAK(A, {
        len = 46, bore = 3.6, furn = "black", gripCol = "black", recvCol = "blued",
        stock = { kind = "fold", u0 = 30, u1 = 46, top0 = 3.5, top1 = 3.9, bot0 = 7.1, bot1 = 10.2 },
        brake = { 0, 1.6, 2.8, 4.4 }, brakeSlots = 0,
        fsight = { 2.4, 4.2, 0.0, 4.4 },
        helix = { 4.4, 21.6, 4.6, 8.6 },
        hg = { 5.6, 15, 0.8, 2.6, 4.4, 4.4 }, upperBack = 0.2,
        recv = { 15, 30, 1.2, 6.0, 0.2 }, tg = { 22.2, 24.8, 8.2 },
        grip = { 25.0, 28.0, 6.0, 28.0, 31.0, 13.0 },
    })
end

-- 9x39 family (measured): 9A-91 (42), SR-3M Vikhr (43), AS Val (62), VSS (62),
-- VSK-94 (65). Compact bodies, straight box magazines; the Val, VSS and VSK-94
-- with integral silencers; skeleton stocks.
-- 9A-91 (42), measured on a 10x gridded reference: the thick ribbed barrel housing with its
-- front nut and bare muzzle, the receiver with ejection port and charging slot, the straight
-- ribbed box magazine, the open trigger guard, the ribbed pistol grip, and the folding stock
-- (a tapering bar from a hinge ring, a butt plate and one leg).
CUSTOM["9a91"] = function(A)
    local M = measured(A, 42, 2.5)
    local DARK = "0b0b0c"
    -- the stock: bar with a taper, the butt plate, the leg, the hinge ring
    M.P({ 24.8, 1.2, 26, 1.2, 40.2, 4.7, 42, 4.7, 42, 5.8, 40.2, 6.0, 38, 5.6, 24.8, 2.6 }, "black")
    M.R(41.4, 42.2, 5.4, 11.6, "black", 0.2)
    M.R(24.2, 25.9, 0.4, 3.6, "black", 0.4)
    M.D(24.7, 25.4, 0.7, 1.4, "6a6a70", 0.8)
    -- barrel stub, the nut, the big ribbed housing
    M.R(0, 2, 1.9, 3.1, "steel", 0.3)
    M.R(1.8, 2.8, 0.9, 3.7, "black", 0.5)
    M.R(3, 10, 0.1, 4.1, "gunmetal", 1.4)
    for u = 3.8, 9.4, 0.7 do M.L({ u, 0.7, u, 3.6 }, 0.25, "3a3a3e", 0.55) end
    -- the magazine, straight and ribbed, with its centre rib
    M.R(12.6, 16.8, 4.2, 13.1, "black", 0.3)
    M.L({ 14.4, 4.6, 14.4, 12.8 }, 0.35, "3a3a3e", 0.8)
    M.L({ 12.9, 4.6, 12.9, 12.8 }, 0.3, "000000", 0.4)
    for v = 5.6, 12.4, 1.8 do M.L({ 12.9, v, 16.5, v }, 0.25, "3a3a3e", 0.45) end
    -- the receiver: top rail, the dark charging slot and the ejection port, the selector
    M.P({ 9.8, 0.4, 10.8, 0.0, 22, 0.0, 23, 0.4, 24.4, 0.8, 24.6, 4.7, 9.8, 4.7 }, "black")
    M.R(11, 22, -0.3, 0.5, "black", 0.1)
    M.L({ 10.4, 1.1, 24.2, 1.1 }, 0.3, "3a3a3e", 0.6)
    M.D(18.2, 21.8, 2.1, 2.7, DARK, 0.9)
    M.D(14.6, 20.4, 1.5, 2.0, DARK, 0.55)
    M.D(10.8, 12.2, 2.8, 3.4, "6a6a70", 0.6)
    M.R(22.4, 23.6, -0.7, 0.2, "black", 0.2) -- rear sight
    M.R(3.4, 4.4, -0.7, 0.2, "black", 0.2)
    -- the trigger guard and the ribbed grip with its heel
    M.guard(17.4, 22.0, 4.7, 6.8)
    M.grip(20.6, 23.6, 3.9, 22.4, 25.8, 11.1, "black")
    for v = 5.2, 10.4, 1.3 do M.L({ 21.2 + (v - 5) * 0.55, v, 24.0 + (v - 5) * 0.55, v }, 0.25, "3a3a3e", 0.5) end
    M.bore(0, 2.5)
end
CUSTOM.sr3m = function(A)
    local M = measured(A, 43, 3.3)
    local DARK = "0b0b0c"
    M.P({ 27, 3.4, 41.4, 4.2, 42.2, 4.4, 42.2, 10.9, 41.0, 10.9, 41.0, 5.3, 27, 4.7 }, "black") -- stock top bar + butt
    M.P({ 27, 5.4, 28.2, 5.4, 41.2, 9.8, 41.2, 10.9, 40, 10.9, 27, 6.6 }, "black") -- lower bar
    M.R(0, 1.8, 2.7, 4.0, "black", 0.3)
    M.mag(13.0, 17.4, 5.8, 10.2, 14.4, 16.4, "black", 4)
    M.P({ 1.6, 2.6, 2.6, 1.1, 12, 0.6, 12.8, 1.1, 27, 1.1, 27.4, 2.0, 27.4, 5.6, 12.4, 5.6, 4, 4.9, 1.6, 4.2 }, "black") -- body
    M.L({ 3, 2.8, 11.6, 3.0 }, 0.3, "000000", 0.35)
    M.D(15.6, 19.6, 1.8, 2.8, DARK, 0.85)
    M.R(11.4, 12.6, 0.2, 1.2, "black", 0.2) -- rear sight
    M.guard(18.6, 21.6, 5.6, 6.6)
    M.grip(21.6, 24.6, 5.6, 23.6, 26.0, 11.0, "black")
    M.bore(0, 3.3)
end
-- silencer, receiver, magazine, guard, grip; then each its stock
local function silenced9x39(M, sil, recv, mag, tg, grip, furn)
    local DARK = "0b0b0c"
    M.R(0, sil[1], sil[2], sil[3], "black", 1.0) -- integral silencer
    M.R(-0.2, 0.6, sil[2] + 0.2, sil[3] - 0.2, "black", 0.3)
    M.L({ 1.2, sil[2] + 0.5, sil[1] - 1, sil[2] + 0.5 }, 0.3, "5a5a62", 0.45)
    M.mag(mag[1], mag[2], mag[3], mag[4], mag[5], mag[6], "black", 3)
    M.P({ recv[1], recv[3] + 0.6, recv[1] + 0.6, recv[3], recv[2] - 0.8, recv[3], recv[2], recv[3] + 1.0, recv[2], recv[4], recv[1], recv[4] }, "blued")
    M.D(recv[1] + (recv[2] - recv[1]) * 0.45, recv[1] + (recv[2] - recv[1]) * 0.65, recv[3] + 1.1, recv[3] + 2.0, DARK, 0.85)
    M.guard(tg[1], tg[2], recv[4], tg[3])
    if grip then M.grip(grip[1], grip[2], grip[3], grip[4], grip[5], grip[6], furn) end
end
CUSTOM.val = function(A)
    local M = measured(A, 62, 2.6)
    M.P({ 43.6, 2.6, 61.0, 3.6, 61.8, 3.8, 61.8, 10.6, 60.4, 10.6, 60.4, 4.7, 43.6, 4.2 }, "steel") -- stock top bar + butt
    M.P({ 43.6, 4.8, 45, 4.8, 60.6, 9.6, 60.6, 10.6, 59.4, 10.6, 43.6, 5.9 }, "steel") -- lower bar
    M.R(17.6, 19.6, 0.3, 1.3, "black", 0.2) -- front sight
    silenced9x39(M, { 22.4, 1.3, 3.9 }, { 22, 44, 0.3, 5.4 }, { 29.0, 34.6, 5.4, 27.4, 31.6, 14.3 }, { 35.6, 38.4, 6.7 },
        { 38.6, 42.0, 5.0, 40.0, 43.6, 11.7 }, "black")
    M.bore(0, 2.6)
end
CUSTOM.vss = function(A)
    local M = measured(A, 62, 2.6)
    -- skeleton wood stock with two openings; its front post is the grip
    M.P({ 39.4, 5.2, 42.4, 2.2, 44, 2.4, 61.4, 3.3, 62, 3.8, 62, 11.4, 61.2, 11.6, 42.6, 11.4, 39.6, 11.4 }, "wood")
    M.H({ 43.6, 5.4, 49.4, 5.4, 49.4, 9.6, 43.8, 9.6 })
    M.H({ 50.8, 5.4, 57.8, 5.4, 57.6, 9.6, 50.8, 9.6 })
    M.D(61.2, 62, 3.6, 11.2, "0b0b0c", 0.7)
    silenced9x39(M, { 16.4, 1.3, 3.8 }, { 16, 42, 0.3, 5.3 }, { 28.0, 33.0, 5.3, 28.2, 32.6, 10.9 }, { 34.4, 38.0, 7.4 }, nil, "wood")
    M.R(17.6, 19.2, -0.4, 0.4, "black", 0.2); M.R(30.6, 32.2, -0.4, 0.4, "black", 0.2) -- iron sights
    M.bore(0, 2.6)
end
CUSTOM.vsk94 = function(A)
    local M = measured(A, 65, 2.4)
    -- black skeleton stock with two openings, the front post is the grip
    M.P({ 41.0, 4.6, 43.6, 2.6, 45, 3.4, 64.4, 3.4, 65, 3.9, 65, 11.5, 64.2, 11.6, 44.6, 11.5, 41.6, 11.5 }, "black")
    M.H({ 45.4, 5.2, 51.4, 5.2, 51.4, 10.0, 45.6, 10.0 })
    M.H({ 52.6, 5.2, 61.4, 5.2, 61.2, 10.0, 52.6, 10.0 })
    silenced9x39(M, { 22.4, 1.0, 3.9 }, { 22.2, 44, 0.5, 4.5 }, { 33.6, 37.0, 4.5, 33.6, 36.8, 13.1 }, { 38.0, 40.6, 6.6 }, nil, "black")
    M.R(24, 34, -0.2, 0.5, "black", 0.1) -- rail
    M.bore(0, 2.4)
end

-- SVD (85 units, measured): long thin barrel, wood handguard with its slots, long
-- receiver, straight box magazine, skeleton stock whose front post is the grip.
CUSTOM.svd = function(A)
    local M = measured(A, 85, 3.2)
    local DARK = "0b0b0c"
    -- skeleton stock: comb bar, butt, lower bar, the grip post; two openings
    M.P({ 66, 1.6, 84.4, 3.3, 85, 3.8, 85, 11.0, 84.2, 11.4, 72, 10.4, 69, 11.4, 66.8, 11.6, 65.6, 7.6, 64, 6.0 }, "wood")
    M.H({ 69.8, 4.8, 77.2, 4.8, 77.4, 8.2, 70.4, 8.4 })
    M.H({ 81.2, 4.8, 83.2, 4.9, 83.0, 7.6, 81.4, 7.8 })
    M.D(84.2, 85, 3.8, 11, DARK, 0.7)
    M.R(2, 28, 2.65, 3.75, "steel", 0.2) -- barrel
    M.R(0, 2.6, 2.4, 4.0, "black", 0.4) -- flash hider
    M.L({ 0.9, 2.6, 0.9, 3.8 }, 0.3, DARK, 0.8); M.L({ 1.7, 2.6, 1.7, 3.8 }, 0.3, DARK, 0.8)
    M.P({ 7.4, 3.6, 7.6, 1.6, 8.0, 0.1, 8.6, 0.1, 8.9, 1.6, 9.2, 3.6 }, "blued") -- front sight
    M.R(7.2, 9.4, 2.3, 4.4, "blued", 0.3)
    M.P({ 21.6, 3.8, 22.4, 1.4, 26.4, 1.2, 26.4, 3.8 }, "blued") -- gas block
    M.R(26, 44, 0.9, 4.6, "wood", 0.6) -- handguard
    for _, u in ipairs({ 29.4, 33.4, 37.4 }) do M.H({ u, 2.0, u + 2.4, 2.0, u + 2.4, 2.4, u, 2.4 }) end -- its slots
    M.L({ 26.6, 2.8, 43.4, 2.8 }, 0.3, "000000", 0.3)
    -- magazine, receiver, scope mount
    M.P({ 50, 5.6, 55.2, 5.6, 54.8, 11.6, 50.4, 11.6 }, "blued")
    M.L({ 50.6, 7.6, 54.8, 7.6 }, 0.3, "000000", 0.4); M.L({ 50.6, 9.6, 54.8, 9.6 }, 0.3, "000000", 0.4)
    M.P({ 44, 1.0, 44.6, 0.6, 46.6, 0.6, 47.4, 1.5, 65, 1.5, 66.2, 2.6, 66.2, 6.1, 44, 6.1 }, "blued")
    M.D(52, 58, 2.6, 3.6, DARK, 0.85)
    M.L({ 63.6, 3.2, 54, 4.4 }, 0.45, "1a1a1d", 0.9) -- safety lever
    M.guard(55.6, 59.2, 6.1, 7.6)
    -- PSO-1 scope: tube, bells, the side mount
    M.R(49, 63, -2.6, -0.8, "black", 0.5)
    M.P({ 46.6, -3.4, 49.2, -2.8, 49.2, -0.6, 46.6, -0.2 }, "black")
    M.P({ 62.8, -2.8, 65.2, -3.2, 65.2, -0.2, 62.8, -0.6 }, "black")
    M.R(53, 58, -0.8, 1.5, "black", 0.3)
    M.D(46.4, 47, -3.0, -0.6, "6fa7bf", 0.9)
    M.bore(0, 3.2)
end

-- Remington 870 (46 units, the reference's short-barrelled bird's-head version):
-- barrel over the magazine tube, ribbed pump, receiver, the bird's-head grip.
CUSTOM.remington870 = function(A)
    local M = measured(A, 46, 2.1)
    local DARK = "0b0b0c"
    local g = { 35.6, 1.6, 37.6, 2.2, 40.6, 3.6, 43.4, 4.3 }
    local p = {}
    for i = 1, #g, 2 do p[#p + 1] = M.X(g[i]); p[#p + 1] = M.Y(g[i + 1]) end
    curve(p, M.X(43.4), M.Y(4.3), M.X(46.4), M.Y(5.2), M.X(45.4), M.Y(8.4), 5)
    curve(p, M.X(45.4), M.Y(8.4), M.X(43.6), M.Y(9.0), M.X(42.4), M.Y(7.4), 3)
    curve(p, M.X(42.4), M.Y(7.4), M.X(40.4), M.Y(6.2), M.X(36.6), M.Y(6.4), 4)
    p[#p + 1], p[#p + 2] = M.X(35.6), M.Y(5.4)
    A.poly(p, "black") -- bird's-head grip
    M.R(0, 24.4, 1.35, 2.95, "blued", 0.3) -- barrel
    M.R(3, 24.4, 3.0, 4.9, "blued", 0.4) -- magazine tube
    M.R(2.6, 3.4, 2.9, 5.0, "blued", 0.2) -- tube cap
    M.R(3.6, 16.4, 3.1, 6.0, "black", 0.8) -- pump
    for u = 4.8, 15.6, 1.2 do M.L({ u, 3.5, u, 5.6 }, 0.3, DARK, 0.5) end
    M.P({ 24.2, 1.3, 25, 0.7, 30.4, 0.7, 31.6, 0.5, 35.8, 1.4, 36.2, 5.4, 24.2, 5.3 }, "black") -- receiver
    M.D(27, 31, 2.0, 3.0, DARK, 0.85)
    M.guard(32.6, 35.4, 5.5, 7.4)
    M.D(30.8, 31.6, -0.2, 0.6, "c8c8c8", 0.8) -- bead
    M.bore(0, 2.1)
end

-- TOZ-34 (80 units, measured): over-and-under barrels with a rib, wood forend,
-- the action, a slim pistol-grip wrist and a long stock.
CUSTOM.toz34 = function(A)
    local M = measured(A, 80, 2.1)
    local DARK = "0b0b0c"
    M.P({ 56, 2.0, 61, 3.6, 66, 3.0, 79.4, 3.9, 80, 4.6, 80, 13.2, 79.2, 13.8, 64, 9.8, 61.4, 9.6, 60, 6.6, 57.6, 5.9 }, "wood")
    M.D(79.2, 80, 4.2, 13.4, DARK, 0.7)
    M.R(0, 52, 0.3, 2.2, "blued", 0.3) -- upper barrel
    M.R(0, 52, 2.3, 4.3, "blued", 0.3) -- lower barrel
    M.L({ 0.4, 2.25, 51.6, 2.25 }, 0.35, DARK, 0.8)
    M.R(0.2, 52, 0.0, 0.35, "steel", 0.1) -- rib
    M.P({ 30, 4.2, 30.8, 3.8, 51.6, 3.8, 51.6, 5.6, 46, 5.7, 31, 5.0 }, "wood") -- forend
    M.P({ 51.4, 0.6, 52.4, 0.3, 56.4, 0.7, 58.2, 2.0, 58.4, 5.8, 51.4, 5.8 }, "steel") -- action
    M.L({ 52.6, 1.4, 56.2, 1.6 }, 0.3, DARK, 0.5)
    M.guard(53.4, 57.2, 5.8, 7.2)
    M.D(0, 0.5, 0.6, 1.8, "000000", 0.9); M.D(0, 0.5, 2.6, 3.9, "000000", 0.9)
end

-- AR-15 family, measured: M4 (59 units). Flash hider, A-frame front sight, quad
-- rail handguard, flat-top upper with the rear sight, STANAG magazine in a flared
-- well, raked grip, buffer tube and the stepped collapsible stock.
CUSTOM.m4 = function(A)
    local M = measured(A, 59, 4.7)
    local DARK = "0b0b0c"
    -- stock: slab with the cheek line and the stepped underside, the gap at the back
    M.P({ 47.4, 3.6, 58.4, 3.4, 59, 4.0, 59, 13.0, 58.2, 13.2, 56.6, 11.6, 55.4, 10.6, 52.4, 9.6, 49.4, 8.4, 47.4, 7.0 }, "black")
    M.H({ 55.6, 7.2, 57.6, 7.4, 57.4, 9.8, 56.0, 9.0 })
    M.L({ 48, 5.6, 58, 5.4 }, 0.3, "000000", 0.4)
    M.R(40.4, 47.6, 3.9, 6.0, "black", 0.5) -- buffer tube
    M.R(3, 12.4, 4.3, 5.5, "steel", 0.2) -- barrel
    M.R(0, 3.2, 4.0, 5.8, "black", 0.4) -- flash hider
    M.L({ 1.0, 4.2, 1.0, 5.6 }, 0.3, "5a5a62", 0.7); M.L({ 2.0, 4.2, 2.0, 5.6 }, 0.3, "5a5a62", 0.7)
    M.P({ 11.6, 6.0, 11.9, 3.4, 12.2, 1.0, 12.3, 0.2, 13.0, 0.2, 13.1, 1.0, 14.4, 3.4, 14.6, 6.0 }, "black") -- A-frame
    M.H({ 12.5, 3.3, 12.8, 1.8, 13.3, 3.3 })
    -- quad rail handguard: top rail, body, bottom rail with the slots between
    M.R(14.8, 26.6, 3.9, 6.0, "black", 0.5)
    M.R(14.8, 26.6, 2.6, 3.6, "black", 0.2)
    M.R(14.8, 26.6, 6.3, 7.0, "black", 0.2)
    for u = 15.6, 25.8, 1.1 do
        M.D(u, u + 0.5, 2.7, 3.5, DARK, 0.6)
        M.D(u, u + 0.5, 6.35, 6.9, DARK, 0.6)
    end
    for u = 16.4, 25, 2.2 do M.D(u, u + 1.2, 4.6, 5.3, DARK, 0.5) end
    -- magazine (STANAG: broad, nearly straight), the lower receiver's flared well over it
    M.mag(27.4, 31.6, 9.6, 27.0, 31.0, 18.6, "black", 4)
    M.P({ 26.6, 6.2, 38.6, 6.2, 38.6, 8.6, 35.8, 9.4, 32.4, 9.4, 32.0, 11.6, 26.8, 11.6 }, "poly")
    M.guard(32.4, 36.4, 9.2, 10.8)
    M.grip(36.6, 39.6, 8.8, 40.8, 43.8, 15.6, "poly")
    -- flat-top upper: ejection port, forward assist, charging handle, rear sight
    M.R(26.6, 40.4, 2.7, 6.4, "black", 0.5)
    M.D(30.4, 35.4, 3.9, 5.0, DARK, 0.9)
    M.R(37.2, 38.8, 4.2, 5.6, "black", 0.5)
    M.R(27.2, 40, 2.3, 2.8, "black", 0.1) -- top rail
    M.P({ 36.4, 2.4, 37, 1.2, 39.6, 1.2, 40.2, 2.4 }, "black") -- rear sight
    M.R(39.8, 41.2, 2.2, 3.0, "black", 0.2) -- charging handle
    M.bore(0, 4.7)
end

-- ---------------------------------------------------------------- batch 3: Western rifles
-- AR-15 family (HK416, LR-300), measured: m holds the parts in units like the M4's.
local function measuredAR(A, m)
    local M = measured(A, m.len, m.bore)
    local DARK = "0b0b0c"
    local c = m.col or "black"
    if m.stockPts then M.P(m.stockPts, m.stockCol or c) end
    if m.stockHole then M.H(m.stockHole) end
    M.R(m.buffer[1], m.buffer[2], m.buffer[3], m.buffer[4], "black", 0.5)
    M.R(m.fh[2], m.hg[1], m.bore - 0.6, m.bore + 0.6, "steel", 0.2) -- barrel
    M.R(m.fh[1], m.fh[2], m.bore - 0.9, m.bore + 0.9, "black", 0.4) -- flash hider
    M.L({ m.fh[1] + 0.8, m.bore - 0.7, m.fh[1] + 0.8, m.bore + 0.7 }, 0.3, "5a5a62", 0.7)
    if m.aframe then
        local a = m.aframe -- {u, top}
        M.P({ a[1] - 0.6, m.bore + 1.2, a[1] - 0.3, m.bore - 1.4, a[1], a[2] + 0.8, a[1] + 0.1, a[2], a[1] + 0.8, a[2], a[1] + 0.9, a[2] + 0.8, a[1] + 2.2, m.bore - 1.4, a[1] + 2.4, m.bore + 1.2 }, "black")
        M.H({ a[1] + 0.2, m.bore - 1.4, a[1] + 0.5, m.bore - 2.9, a[1] + 1.0, m.bore - 1.4 })
    end
    -- rail handguard
    local h = m.hg -- {u0, u1, top, bottom}
    M.R(h[1], h[2], h[3], h[4], c, 0.5)
    for u = h[1] + 0.7, h[2] - 0.7, 1.1 do M.D(u, u + 0.5, h[3] + 0.1, h[3] + 0.8, DARK, 0.6) end
    for u = h[1] + 1.2, h[2] - 1.6, 2.2 do M.D(u, u + 1.2, (h[3] + h[4]) / 2 - 0.4, (h[3] + h[4]) / 2 + 0.3, DARK, 0.5) end
    local g = m.mag
    M.mag(g[1], g[2], g[3], g[4], g[5], g[6], m.magCol or "black", 4)
    local r = m.recv -- {u0, u1, top, upperBottom, lowerBottom}
    M.P({ r[1], r[4], r[2], r[4], r[2], r[5] - 0.6, r[2] - 2.6, r[5], g[2] + 0.6, r[5], g[2] + 0.4, g[3] + 1.6, r[1] + 0.2, g[3] + 1.6 }, "poly") -- lower + flared well
    M.guard(m.tg[1], m.tg[2], r[5], m.tg[3])
    local gp = m.grip
    M.grip(gp[1], gp[2], gp[3], gp[4], gp[5], gp[6], "poly")
    M.R(r[1], r[2], r[3], r[4], c, 0.5) -- upper
    M.D(r[1] + (r[2] - r[1]) * 0.3, r[1] + (r[2] - r[1]) * 0.6, r[3] + 1.2, r[3] + 2.2, DARK, 0.9)
    M.R(r[2] - 3.6, r[2] - 2.2, r[3] + 1.6, r[3] + 2.9, c, 0.5) -- forward assist
    M.R(r[1] + 0.4, r[2] - 0.4, r[3] - 0.4, r[3] + 0.1, "black", 0.1) -- top rail
    if m.rear then M.P({ m.rear[1], r[3], m.rear[1] + 0.5, m.rear[2], m.rear[1] + 2.4, m.rear[2], m.rear[1] + 2.8, r[3] }, "black") end
    if m.dot then M.R(m.dot[1], m.dot[2], m.dot[3], r[3] - 0.3, "black", 0.5); M.D(m.dot[1] - 0.1, m.dot[1] + 0.4, m.dot[3] + 0.5, r[3] - 0.8, "6fa7bf", 0.8) end
    M.bore(0, m.bore)
end

CUSTOM.hk416 = function(A)
    measuredAR(A, {
        len = 63, bore = 5.35,
        stockPts = { 45.6, 4.2, 59.8, 3.9, 60.6, 3.7, 63, 4.0, 63, 8.6, 62.2, 12.8, 59.8, 12.8, 58.0, 12.3, 56, 10.5, 52, 8.9, 48, 7.1, 45.6, 7.1 },
        stockHole = { 57.0, 7.4, 59.0, 7.6, 59.0, 9.8, 57.4, 9.4 },
        buffer = { 41.6, 46, 4.2, 6.5 }, fh = { 0, 2.4 }, aframe = { 10, 2.4 },
        hg = { 12, 28, 2.5, 7.3 },
        mag = { 28.0, 33.0, 9.0, 27.4, 32.0, 18.8 },
        recv = { 28, 42, 2.6, 7.0, 8.9 }, tg = { 33.6, 36.4, 11.2 },
        grip = { 36.6, 39.6, 8.9, 40.0, 43.0, 16.5 }, rear = { 35.4, 0.5 },
    })
end
-- LR-300 (61), measured on a 8x gridded reference: the long quad-rail handguard with its slots
-- and teeth, the A-frame front sight and bayonet lug, the carry handle with its window, the
-- solid telescoping stock with its slot, the sling loop and butt plate.
CUSTOM.lr300 = function(A)
    local M = measured(A, 61, 5.05)
    local DARK = "0b0b0c"
    -- stock, buffer tube
    M.P({ 43.6, 4.3, 60.4, 3.9, 61, 4.4, 61, 11.7, 60.2, 12.0, 56, 10.4, 50, 9.4, 47, 7.6, 43.6, 6.6 }, "black")
    M.R(41.6, 49.4, 4.4, 6.6, "black", 0.4)
    for u = 51, 58, 1.6 do M.L({ u, 4.6, u, 8.4 }, 0.3, "3a3a3e", 0.45) end
    M.D(56.8, 59.4, 8.0, 8.5, "9a9aa0", 0.8) -- the slot in the stock
    M.R(60.0, 61, 3.9, 11.8, "black", 0.4) -- butt plate
    M.L({ 58.4, 10.6, 59.6, 12.4 }, 0.5, "2a2a2e", 1) -- the sling loop
    -- barrel, flash hider with its ring, the bayonet lug under the sight
    M.R(0, 14.8, 4.2, 5.9, "blued", 0.2)
    M.R(0, 2.6, 4.0, 6.1, "black", 0.4)
    M.L({ 0.9, 4.2, 0.9, 5.9 }, 0.3, "5a5a62", 0.7)
    M.R(2.5, 3.3, 3.9, 6.2, "black", 0.3)
    M.R(11.4, 13.6, 5.8, 6.7, "black", 0.3)
    -- the quad rail: top and bottom teeth, side slots
    M.R(14.8, 27.6, 3.4, 7.3, "gunmetal", 0.3)
    for u = 15.4, 27, 0.9 do M.D(u, u + 0.45, 2.9, 3.5, DARK, 0.9); M.D(u, u + 0.45, 7.2, 7.8, DARK, 0.9) end
    for u = 15.8, 26, 2.2 do M.D(u, u + 1.2, 4.0, 4.5, "8a8a90", 0.65); M.D(u, u + 1.2, 5.6, 6.1, "2a2a2e", 0.9) end
    -- the A-frame front sight
    M.P({ 11.5, 4.2, 11.8, 0.8, 12.7, 0.8, 14.8, 4.2 }, "black")
    M.H({ 12.5, 2.2, 12.7, 3.9, 13.9, 3.9 })
    -- the lower receiver, the magazine well, magazine, guard, grip
    M.mag(28.4, 33.6, 9.4, 28.0, 32.8, 19.6, "black", 4)
    M.P({ 28, 7.2, 42.2, 7.2, 42.2, 9.2, 38.4, 9.6, 34.6, 9.6, 34, 10.6, 28.2, 10.6 }, "poly")
    M.guard(34.2, 37.8, 9.6, 11.8)
    M.grip(38.4, 41.6, 9.4, 42.0, 44.8, 15.8, "poly")
    for v = 11, 15, 1.2 do M.L({ 39.8 + (v - 11) * 0.45, v, 41.6 + (v - 11) * 0.45, v }, 0.3, "3a3a3e", 0.5) end
    -- the upper receiver with ejection port, forward assist and the carry handle with its window
    M.R(28, 42.2, 3.2, 7.4, "black", 0.4)
    M.D(33.4, 38.8, 4.8, 5.9, DARK, 0.9)
    M.R(38.8, 40.8, 4.2, 5.6, "black", 0.4)
    M.L({ 29, 6.6, 41.6, 6.6 }, 0.3, "000000", 0.45)
    M.P({ 29.6, 3.4, 29.6, 1.0, 30.6, 0.2, 40.4, 0.0, 41.4, 0.6, 42, 2.2, 42.2, 3.6 }, "black")
    M.H({ 31.4, 1.2, 37.8, 1.1, 37.8, 2.4, 31.4, 2.4 })
    M.D(39.6, 40.8, 0.6, 1.3, "6a6a70", 0.7) -- the rear sight
    M.bore(0, 5.05)
end
-- SCAR-L (62), measured on a 8x gridded reference: the full-length top rail with its teeth, the
-- black quad rail with its vent dots, the tan strip and the V-shaped angled grip under it, the
-- tall folding front sight, the black upper over a tan lower, the hinge block, the folding stock
-- with its slot and ribs. SCAR-H: the same rifle longer, with the straight 7.62 magazine.
local function scar(A, L, barrelEnd, magBottom)
    local M = measured(A, L, 6.55)
    local DARK = "0b0b0c"
    local s = L - 62 -- what the H adds in front of the receiver
    local function U(u) return u >= 27 and u + s or u end
    -- the stock, the hinge block, the rear of the upper receiver
    M.P({ U(47), 6.2, U(54), 5.9, U(62), 5.8, U(62.6), 6.2, U(62.6), 14.6, U(61.2), 15.2, U(58.6), 12.8, U(57), 10.4, U(50), 10.2, U(47), 10.4 }, "tan")
    for u = 57.8, 60.4, 0.9 do M.L({ U(u), 11.4 + (u - 57.8) * 1.1, U(u - 1.2), 10.4 + (u - 57.8) * 1.0 }, 0.3, "6a5a3c", 0.5) end
    M.D(U(57.4), U(60.4), 5.8, 6.3, "d8cfa8", 0.8)
    M.R(U(60.8), U(62.6), 4.8, 14.8, "black", 0.5)
    M.R(U(46.4), U(48.4), 4.6, 10.3, "tan", 0.3)
    M.P({ U(48.4), 4.2, U(52), 3.9, U(54.2), 4.4, U(55), 5.2, U(55), 7.6, U(48.4), 7.6 }, "black")
    M.D(U(54), U(54.8), 4.6, 5.2, "6a6a70", 0.8); M.D(U(54), U(54.8), 6.0, 6.6, "6a6a70", 0.8)
    -- barrel, flash hider (a bright slot), collar
    M.R(2.4, 12, 5.9, 7.3, "blued", 0.2)
    M.R(0, 2.6, 5.8, 7.4, "black", 0.4)
    M.D(0.2, 2.2, 6.4, 6.8, "d0d0d4", 0.6)
    M.R(6.8, 7.7, 5.7, 7.9, "black", 0.2)
    -- the black quad rail, its vent dots, the lower rail section, the tan strip and the V grip
    M.R(12, U(27.6), 3.8, 8.2, "black", 0.3)
    for u = 13, 21, 1.2 do M.D(u, u + 0.6, 5.7, 6.2, "8a8a90", 0.65) end
    for u = 13, 20, 1.2 do M.D(u, u + 0.5, 6.8, 7.2, "2a2a2e", 0.9) end
    for u = 12.4, 15, 0.8 do M.D(u, u + 0.4, 8.2, 8.8, DARK, 0.9) end
    M.R(15, barrelEnd + 15.6, 8.1, 8.9, "tan", 0.2)
    M.R(15, 15.8, 8.7, 10.0, "tan", 0.2)
    M.P({ 19.6, 8.7, 20.8, 8.7, 22.6, 11.0, 21.9, 11.7 }, "tan")
    M.P({ 22.1, 11.5, 22.7, 10.9, 25.2, 8.7, 24.2, 8.7 }, "tan")
    -- the folding front sight tower on its base
    M.R(8.6, 12.2, 3.6, 5.8, "black", 0.4)
    M.R(10.2, 11.5, 0.0, 4.0, "black", 0.2)
    -- the tan lower receiver, magazine well, magazine, guard, grip
    M.P({ U(27.4), 8.2, U(47), 8.2, U(47), 10.4, U(38), 10.4, U(37.2), 10.9, U(31.4), 10.9, U(31.4), 13.0, U(27.8), 13.0 }, "tan")
    M.mag(U(27.6), U(32.9), 10.8, U(26.8), U(32.0), magBottom, "tan", 4)
    M.guard(U(33.4), U(37.6), 10.4, 13.2)
    M.grip(U(38.4), U(41.6), 10.3, U(41.0), U(44.6), 18.2, "od")
    -- the black upper receiver: the ejection port, the top rail running the whole length, the rear sight
    M.R(U(27.4), U(48.4), 3.8, 8.3, "black", 0.4)
    M.D(U(33), U(44), 5.4, 7.0, "000000", 0.5)
    M.L({ U(28), 6.4, U(46), 6.4 }, 0.3, "000000", 0.4)
    M.R(12, U(48), 3.4, 3.9, "black", 0.1)
    for u = 12.4, U(47.6), 0.9 do M.D(u, u + 0.5, 3.0, 3.5, DARK, 0.9) end
    M.R(U(38.4), U(41.2), 1.6, 3.2, "black", 0.3)
    M.R(U(39.4), U(40.6), 0.1, 1.8, "black", 0.2)
    M.bore(0, 6.55)
end
CUSTOM.scarl = function(A) scar(A, 62, 10, 19.2) end
CUSTOM.scarh = function(A) scar(A, 70, 15, 17.4) end

-- SG 550 (70, measured): olive-black, long handguard, curved smoked magazine,
-- the skeleton folding stock with its thick top bar.
CUSTOM.sig550 = function(A)
    local M = measured(A, 70, 4.55)
    local DARK = "0b0b0c"
    M.P({ 52, 2.4, 54, 3.0, 68.6, 4.0, 69.6, 4.2, 69.6, 12.8, 68.4, 12.8, 68.4, 5.9, 56, 5.9, 56, 7.4, 52, 7.4 }, "oblack")
    M.P({ 57.6, 6.6, 59, 6.6, 68.6, 11.2, 68.6, 12.4, 57.6, 8.0 }, "oblack")
    M.R(3.6, 13, 3.9, 5.2, "steel", 0.2)
    M.R(0, 4, 3.7, 5.4, "black", 0.4)
    M.L({ 1.2, 3.9, 1.2, 5.2 }, 0.3, "5a5a62", 0.7); M.L({ 2.6, 3.9, 2.6, 5.2 }, 0.3, "5a5a62", 0.7)
    M.P({ 11.4, 6.7, 11.7, 2.0, 12.0, 0.7, 12.8, 0.7, 13.0, 2.0, 13.4, 6.7 }, "black") -- front sight
    M.P({ 13.4, 2.0, 14.2, 1.7, 38, 1.7, 38, 6.7, 14.4, 6.0, 13.4, 5.6 }, "oblack") -- handguard
    for u = 15, 36, 2.6 do M.D(u, u + 1.4, 3.6, 4.4, DARK, 0.45) end
    M.mag(40, 45, 7.0, 37.4, 41.6, 16.9, "smoke", 4)
    M.P({ 37.6, 1.5, 48, 1.0, 50, 0.7, 52.2, 2.2, 52.2, 7.1, 48.6, 7.4, 46, 7.4, 45.6, 8.4, 39.6, 8.4, 37.6, 7.0 }, "oblack") -- receiver
    M.D(42, 46.4, 2.6, 3.6, DARK, 0.85)
    M.guard(46.0, 48.6, 7.4, 9.6)
    M.grip(48.6, 51.6, 7.0, 51.4, 54.6, 13.2, "oblack")
    M.bore(0, 4.55)
end

-- G36 (70, measured): carry handle with the optic at its back, thin barrel, the
-- translucent magazine, skeleton folding stock with a tall butt.
CUSTOM.g36 = function(A)
    local M = measured(A, 70, 9.8)
    local DARK = "0b0b0c"
    M.P({ 50, 6.5, 52.4, 7.4, 52.4, 8.2, 68, 8.2, 69, 8.0, 70, 8.4, 70, 19.0, 68.4, 19.0, 68.0, 18.7, 68.0, 9.6, 54, 9.6, 54, 12.5, 50, 12.5 }, "black") -- stock top bar + butt
    M.P({ 54, 11.6, 54, 12.5, 67.8, 14.7, 67.8, 13.0 }, "black") -- lower bar
    M.R(2, 10, 9.2, 10.4, "steel", 0.2)
    M.R(0, 2.4, 8.9, 10.6, "black", 0.4)
    M.P({ 10, 7.6, 10.6, 7.1, 26, 7.1, 26, 11.8, 10.6, 11.9, 10, 11.4 }, "black") -- handguard
    for u = 11.6, 24.6, 1.6 do M.D(u, u + 0.6, 8.2, 10.6, DARK, 0.45) end
    M.mag(35.4, 40.6, 13.0, 34.0, 38.6, 23.6, "smoke", 5)
    M.P({ 25.6, 7.1, 50, 7.1, 50, 12.5, 47.8, 13.0, 43, 13.0, 42.6, 15.4, 35, 15.4, 25.6, 11.8 }, "black") -- receiver
    M.D(36, 42, 8.3, 9.4, DARK, 0.85)
    M.guard(42.6, 45.4, 13.0, 16.0)
    M.grip(45.0, 48.4, 13.4, 48.0, 51.0, 20.6, "black")
    -- carry handle with the optic: rising front, long bar, the optic block behind
    M.P({ 24, 6.9, 26.6, 4.4, 28.6, 2.6, 42, 2.6, 42, 3.2, 29, 3.2, 27, 5.2, 26.2, 7.1 }, "black")
    M.P({ 41.6, 0.4, 44, 0.0, 46.2, 0.6, 46.6, 7.1, 41.6, 7.1 }, "black")
    M.D(46.2, 46.8, 1.0, 3.2, "6fa7bf", 0.8)
    M.bore(0, 9.8)
end

-- FAL (76, measured): wood stock and handguard, black receiver, straight box magazine.
CUSTOM.fal = function(A)
    local M = measured(A, 76, 4.0)
    local DARK = "0b0b0c"
    M.P({ 53.6, 1.6, 56, 3.0, 62, 4.3, 74.6, 4.0, 76, 4.2, 76, 13.0, 74.8, 13.4, 62, 9.0, 56, 7.0, 53.6, 7.4 }, "wood")
    M.D(75.2, 76, 4.2, 12.8, DARK, 0.7)
    M.R(2, 13, 3.3, 4.7, "steel", 0.2)
    M.R(0, 2.2, 3.2, 4.8, "black", 0.4)
    M.L({ 0.8, 3.4, 0.8, 4.6 }, 0.3, "5a5a62", 0.7)
    M.P({ 11.4, 5.0, 11.7, 1.6, 12.0, 0.7, 12.8, 0.7, 13.0, 1.6, 13.4, 5.0 }, "black")
    M.P({ 13.4, 1.8, 14.2, 1.3, 34, 1.3, 34, 5.7, 14.6, 5.7, 13.6, 5.2 }, "black")
    M.D(16, 32, 2.9, 3.4, DARK, 0.45) -- the vent line
    M.mag(35.6, 41.4, 8.0, 35.8, 41.0, 16.3, "blued", 4)
    M.P({ 34, 1.6, 34.6, 1.3, 52, 1.3, 54, 1.8, 54, 7.4, 47, 8.6, 41.8, 8.6, 41.6, 9.0, 34, 8.6 }, "blued") -- receiver
    M.D(39, 44, 2.4, 3.4, DARK, 0.85)
    M.R(52.4, 54.4, 0.4, 1.6, "black", 0.3) -- rear sight
    M.guard(43.4, 46.8, 8.4, 9.7)
    M.grip(47.0, 50.0, 8.6, 50.4, 54.0, 14.4, "black")
    M.bore(0, 4.0)
end

-- Mk 14 EBR (62, measured): grey chassis with rails, thin barrel and gas cylinder,
-- short magazine, buffer tube with the cheek riser and butt.
CUSTOM.mk14 = function(A)
    local M = measured(A, 62, 1.9)
    local DARK = "0b0b0c"
    M.R(46, 60, 3.6, 4.5, "black", 0.3) -- buffer tube
    M.P({ 51.6, 1.2, 60, 1.2, 60, 2.6, 51.6, 2.4 }, "black") -- cheek riser
    M.R(59.4, 60.8, 1.2, 9.5, "black", 0.4) -- butt
    M.R(1.8, 18, 1.4, 2.4, "steel", 0.2)
    M.R(10, 18, 2.9, 3.8, "steel", 0.3) -- gas cylinder
    M.R(0, 2.2, 1.2, 2.6, "black", 0.4)
    M.P({ 10.6, 4.0, 11.0, 1.2, 12.6, 1.2, 13.0, 4.0 }, "black") -- front sight / gas lock
    M.R(18, 34, 0.7, 5.0, "steel", 0.5) -- chassis handguard
    for u = 18.8, 33.4, 1.1 do M.D(u, u + 0.5, 0.75, 1.3, DARK, 0.6) end
    for u = 19.6, 32, 2.4 do M.D(u, u + 1.4, 2.6, 3.4, DARK, 0.45) end
    M.mag(34.0, 38.6, 5.5, 33.6, 37.6, 13.2, "black", 3)
    M.P({ 33.6, 0.4, 46, 0.4, 46.4, 2.4, 46.4, 5.5, 33.6, 5.5 }, "steel") -- receiver/chassis
    M.R(34, 46, 0.1, 0.6, "black", 0.1)
    M.D(38.6, 43, 1.6, 2.6, DARK, 0.85)
    M.guard(40.2, 44.0, 5.5, 6.4)
    M.grip(45.4, 48.0, 5.5, 47.4, 50.0, 11.2, "black")
    M.R(42.6, 44.2, -0.4, 0.4, "black", 0.2) -- rear sight on the rail
    M.bore(0, 1.9)
end

-- Galil (69, no reference here): the Kalashnikov layout with a wood handguard, a
-- curved magazine and the side-folding skeleton stock.
CUSTOM.galil = function(A)
    measuredAK(A, {
        len = 69, bore = 3.9, furn = "wood", gripCol = "black", recvCol = "blued",
        stock = { kind = "fold", u0 = 51, u1 = 69, top0 = 3.4, top1 = 3.8, bot0 = 7.0, bot1 = 10.6 },
        brake = { 0, 3.6, 2.9, 4.9 }, brakeSlots = 2,
        fsight = { 6.0, 7.8, 0.4, 5.0 }, gas = { 13.6, 15.6, 1.4, 5.0 },
        hg = { 19.6, 31, 1.0, 2.8, 5.6, 6.0 },
        mag = { 36.4, 41.6, 6.2, 32.4, 37.0, 18.0, "blued" },
        recv = { 31, 51, 1.2, 6.2, 0.4 }, tg = { 42.6, 46, 8.2 },
        grip = { 46.0, 49.2, 6.2, 48.6, 51.8, 13.4 },
    })
end

-- ---------------------------------------------------------------- bullpups (measured)
-- AUG (55): olive body with the full-hand trigger guard, the scope on its handle,
-- folding foregrip, smoked magazine behind the grip.
CUSTOM.aug = function(A)
    local M = measured(A, 55, 6.3)
    local DARK = "0b0b0c"
    -- the body: straight top, the long stock, its rounded underside down to the butt
    local p = { M.X(16), M.Y(5.4), M.X(19), M.Y(4.6), M.X(22), M.Y(4.8), M.X(53.8), M.Y(4.8), M.X(55), M.Y(5.6), M.X(55), M.Y(11.4) }
    curve(p, M.X(55), M.Y(11.4), M.X(54.4), M.Y(15.6), M.X(51.4), M.Y(16.0), 4)
    p[#p + 1], p[#p + 2] = M.X(49.6), M.Y(15.8)
    curve(p, M.X(49.6), M.Y(15.8), M.X(46.6), M.Y(12.4), M.X(43.6), M.Y(11.4), 4)
    for _, v in ipairs({ 42.8, 10.4, 37.4, 10.4, 36, 9.2, 25.4, 9.0, 24.2, 10.2, 22, 8.6, 19, 8.2, 16, 7.6 }) do
        p[#p + 1] = (#p % 2 == 0) and M.X(v) or M.Y(v)
    end
    A.poly(p, "od")
    -- the full-hand trigger guard: a band from the body's front down and back to the grip
    local loop = { M.X(24.0), M.Y(9.4) }
    curve(loop, M.X(24.0), M.Y(9.4), M.X(24.4), M.Y(15.0), M.X(31.0), M.Y(16.2), 6)
    loop[#loop + 1], loop[#loop + 2] = M.X(33.2), M.Y(16.0)
    loop[#loop + 1], loop[#loop + 2] = M.X(32.8), M.Y(14.8)
    curve(loop, M.X(32.8), M.Y(14.8), M.X(25.8), M.Y(14.0), M.X(25.4), M.Y(9.2), 6)
    A.poly(loop, "od")
    M.grip(31.8, 34.8, 9.0, 32.4, 35.4, 15.8, "od")
    M.L({ 30.6, 9.2, 30.2, 10.6, 30.6, 11.4 }, 0.45, "3a3a3e", 1) -- trigger
    M.mag(37.6, 42.6, 10.4, 37.8, 42.0, 18.6, "smoke", 5)
    -- barrel with its gas block, the folding foregrip
    M.R(1.8, 16.4, 5.7, 6.9, "black", 0.2)
    M.R(0, 2.2, 5.4, 7.2, "black", 0.4)
    M.R(12.6, 14.8, 5.3, 7.4, "black", 0.4)
    M.P({ 17.0, 7.2, 19.0, 7.2, 19.2, 15.4, 18.6, 15.9, 17.4, 15.9, 17.0, 15.4 }, "black")
    -- the scope: a thin tube on the handle's two posts
    M.P({ 21.8, 4.9, 22.4, 3.0, 23.4, 3.0, 23.6, 4.9 }, "od")
    M.P({ 31.8, 4.9, 32.2, 3.0, 33.2, 3.0, 33.8, 4.9 }, "od")
    M.R(22.4, 34.6, 1.1, 2.4, "od", 0.5)
    M.P({ 20.8, 0.5, 22.8, 0.9, 22.8, 2.6, 20.8, 3.0 }, "od") -- objective
    M.P({ 34.2, 0.9, 36.2, 0.5, 36.2, 3.0, 34.2, 2.6 }, "od") -- eyepiece
    M.D(20.6, 21.1, 0.8, 2.7, "6fa7bf", 0.8)
    M.L({ 37, 7.2, 53, 7.2 }, 0.3, "000000", 0.3) -- body seam
    M.bore(0, 6.3)
end
-- FAMAS (53): the long carry handle over the body, short magazine behind the grip.
CUSTOM.famas = function(A)
    local M = measured(A, 53, 6.0)
    local DARK = "0b0b0c"
    M.P({ 12, 4.6, 13, 4.4, 36, 3.9, 46, 3.9, 50, 3.3, 53, 3.4, 53, 11.6, 50, 11.6, 42, 9.4, 36, 9.7, 33.6, 8.8, 26, 9.6, 24, 8.8, 12.6, 8.8 }, "black") -- body
    M.mag(37.0, 41.0, 9.4, 37.4, 41.0, 15.0, "black", 3)
    M.grip(28.6, 31.6, 8.8, 30.4, 33.6, 14.4, "black")
    M.guard(24.2, 28.4, 8.8, 10.9)
    M.R(1.8, 12.4, 5.3, 6.6, "steel", 0.2)
    M.R(0, 2.2, 5.2, 6.9, "black", 0.4)
    -- the carry handle: front post, bar, rear post with the sight
    M.P({ 11.8, 8.8, 12.2, 0.8, 13.4, 0.6, 32, 0.3, 33.8, 0.0, 34.4, 0.6, 34.4, 8.0, 32.6, 8.0, 32.6, 1.9, 13.6, 1.9, 13.6, 8.8 }, "black")
    M.D(18, 22, 5.6, 6.6, DARK, 0.85)
    M.bore(0, 6.0)
end
-- F2000 (48): the smooth sloped front, the integral grip with its opening, the
-- optic on top, magazine behind the grip.
CUSTOM.f2000 = function(A)
    local M = measured(A, 48, 7.4)
    -- the body (measured every unit): a near-vertical rounded front face, the optic
    -- housing's slope up to the flat top, the long flat stock, the grip and the bar
    -- under the thumbhole
    M.P({ 6.6, 6.2, 7.2, 5.4, 8.0, 4.6, 9.0, 3.8, 11.0, 3.6, 12.0, 3.1, 13.0, 2.2, 14.0, 1.2, 15.0, 0.2, 16.0, 0.0,
        28.0, 0.0, 29.0, 0.3, 30.0, 2.9, 31.0, 3.8, 33.0, 4.1, 35.0, 4.8, 36.0, 5.3, 46.4, 5.0, 47.4, 5.0, 48.0, 5.6,
        48.0, 16.4, 47.4, 16.8, 45.0, 16.8, 42.0, 16.3, 38.0, 15.8, 36.6, 14.6, 31.0, 14.8, 30.4, 16.4, 28.0, 16.8,
        26.0, 16.3, 25.0, 15.4, 24.0, 14.2, 22.6, 13.2, 18.0, 13.4, 12.0, 13.0, 11.0, 12.5, 9.0, 11.8, 8.0, 10.1,
        7.0, 8.4 }, "steel")
    -- the optic housing on top, darker
    M.P({ 12.2, 3.4, 15.0, 0.2, 16.0, 0.0, 28.0, 0.0, 29.0, 0.3, 30.0, 2.9, 30.4, 3.6 }, "poly")
    M.D(15.6, 16.1, 0.4, 2.0, "6fa7bf", 0.7)
    -- the two openings: the trigger guard and the thumbhole behind the grip
    M.H({ 17.6, 9.9, 20.8, 9.8, 21.4, 10.8, 20.8, 11.8, 17.8, 12.0 })
    M.H({ 26.2, 10.6, 27.0, 9.6, 30.2, 9.6, 30.4, 13.2, 27.6, 13.4, 26.2, 11.6 })
    M.L({ 20.0, 9.9, 19.6, 10.8, 20.0, 11.4 }, 0.45, "3a3a3e", 1) -- trigger
    M.mag(30.8, 35.6, 14.8, 30.8, 35.2, 21.6, "black", 4)
    M.R(1.0, 7.2, 6.8, 8.1, "black", 0.3) -- barrel
    M.R(0, 1.6, 6.6, 8.3, "black", 0.4) -- flash hider
    M.L({ 9.6, 8.0, 46, 8.0 }, 0.3, "000000", 0.3) -- seam
    M.L({ 36.6, 10.0, 46.6, 10.4 }, 0.3, "000000", 0.25)
    M.D(47.2, 48, 5.4, 16.6, "0b0b0c", 0.6) -- butt plate
    M.bore(0, 7.4)
end
-- L85A2 (55): the SUSAT sight on its mount, the long body, magazine behind the grip.
CUSTOM.l85 = function(A)
    local M = measured(A, 55, 6.9)
    local DARK = "0b0b0c"
    M.P({ 12, 5.8, 13.4, 5.7, 16, 4.4, 26, 4.4, 26.6, 4.2, 53.6, 4.6, 55, 5.0, 55, 12.8, 53.6, 12.8, 44, 10.6,
        42.6, 10.6, 30, 10.0, 26, 9.8, 26, 9.4, 14, 9.5, 12, 9.2 }, "black") -- body
    M.mag(38.4, 43.0, 10.6, 37.6, 42.0, 20.0, "black", 4)
    M.grip(28.6, 31.6, 10.0, 31.6, 34.6, 17.6, "black")
    M.guard(25.8, 28.6, 10.0, 12.1)
    M.R(1.8, 12.4, 6.3, 7.5, "steel", 0.2)
    M.R(0, 2.2, 6.2, 7.7, "black", 0.4)
    M.R(15.6, 16.6, 0.2, 4.4, "black", 0.2) -- front sight post
    -- SUSAT on its mount
    M.P({ 31.6, 4.4, 32.4, 3.1, 40, 3.1, 40.6, 4.4 }, "black")
    M.R(32, 40.4, 0.6, 2.6, "black", 0.6)
    M.P({ 39.6, 0.0, 41.2, 0.2, 41.2, 2.8, 39.6, 2.8 }, "black")
    M.D(31.8, 32.3, 0.9, 2.3, "6fa7bf", 0.8)
    M.D(44, 50, 6.2, 7.2, DARK, 0.85)
    M.bore(0, 6.9)
end
-- OTs-14 Groza (43): front grip block, the carry handle with its sight, curved
-- magazine behind the grip, short butt.
CUSTOM.groza = function(A)
    local M = measured(A, 43, 6.2)
    M.P({ 12, 5.3, 14, 3.3, 24, 3.1, 25, 3.3, 41.4, 3.3, 43, 3.6, 43, 11.0, 41.6, 11.2, 40, 9.5, 32, 8.2, 26, 7.9, 24, 7.7, 22, 7.7, 12, 7.0 }, "black") -- body
    M.mag(27.0, 32.4, 8.0, 25.6, 30.6, 16.6, "black", 4)
    M.grip(18.6, 21.6, 8.6, 21.0, 24.0, 14.6, "black")
    M.guard(15.6, 18.8, 8.6, 11.0)
    M.R(3.8, 12.2, 5.3, 11.0, "black", 0.8) -- front grip block
    M.R(4, 12, 3.3, 3.8, "black", 0.2) -- rod above it
    M.R(0, 4.2, 5.5, 6.8, "steel", 0.3) -- barrel
    -- carry handle and sight
    M.P({ 13.6, 3.3, 14, 0.0, 15.6, 0.0, 15.8, 1.6, 23.6, 1.4, 24.2, 0.2, 24.6, 0.2, 24.6, 3.3, 23.4, 3.3, 23.4, 1.6, 15.8, 1.8, 15.8, 3.3 }, "black")
    M.bore(0, 6.2)
end
-- SVU (63): the long-compensator bullpup Dragunov, bipod folded under the handguard.
CUSTOM.svu = function(A)
    local M = measured(A, 63, 5.1)
    local DARK = "0b0b0c"
    M.P({ 22, 3.2, 23, 3.0, 61, 3.0, 63, 3.8, 63, 13.7, 61.6, 13.6, 60, 12.3, 60, 7.8, 52, 7.8, 51, 14.2, 45.4, 14.2,
        45.2, 7.4, 42, 7.2, 41.6, 13.3, 38.6, 13.3, 37.4, 7.2, 22, 7.0 }, "black") -- body with grip and mag well
    M.mag(45.2, 51.0, 7.4, 45.4, 51.0, 14.2, "black", 3)
    M.guard(38.2, 41.4, 7.2, 9.4)
    M.R(10, 22, 4.4, 5.7, "steel", 0.2)
    M.R(0, 10.4, 3.6, 6.6, "black", 0.8) -- compensator
    for u = 2, 9, 1.6 do M.L({ u, 3.9, u, 6.3 }, 0.35, DARK, 0.7) end
    M.R(11.4, 12.6, 0.0, 4.4, "black", 0.2) -- front sight
    M.P({ 14, 5.9, 22, 5.9, 22, 8.6, 14, 8.2 }, "black") -- folded bipod
    M.P({ 24, 8.6, 25, 8.6, 31, 13.0, 30, 13.2 }, "black")
    M.D(48, 56, 4.2, 5.2, DARK, 0.85)
    M.R(24, 58, 2.4, 3.0, "black", 0.1) -- top rail
    M.R(40.6, 42.2, 1.2, 2.4, "black", 0.2) -- rear sight
    M.bore(0, 5.1)
end
-- Tavor TAR-21 (50, no reference here): the TAR-21's sloped body with the
-- full-hand trigger guard, optic rail and the magazine behind the grip.
CUSTOM.tar21 = function(A)
    local M = measured(A, 50, 6.0)
    local p = { M.X(10), M.Y(5.4), M.X(12), M.Y(3.6), M.X(48.6), M.Y(3.6), M.X(50), M.Y(4.4), M.X(50), M.Y(12.4), M.X(48), M.Y(12.6),
        M.X(40), M.Y(10.4), M.X(33), M.Y(10.4), M.X(32.6), M.Y(14.6) }
    curve(p, M.X(32.6), M.Y(14.6), M.X(26), M.Y(15.6), M.X(20), M.Y(10.6), 5)
    p[#p + 1], p[#p + 2] = M.X(10), M.Y(9.2)
    A.poly(p, "od")
    M.H({ 22.6, 9.6, 29.6, 10.0, 30.6, 13.4, 27.6, 13.6 })
    M.R(29.4, 32.4, 8.6, 14.6, "od", 0.6)
    M.mag(34.4, 39.4, 10.4, 34.0, 38.8, 18.4, "black", 4)
    M.R(1.8, 10.4, 5.3, 6.7, "steel", 0.2)
    M.R(0, 2.2, 5.1, 6.9, "black", 0.4)
    M.R(13, 46, 2.8, 3.6, "black", 0.1) -- rail
    M.R(22, 28, 0.6, 2.8, "black", 0.5) -- red dot
    M.D(21.9, 22.4, 1.0, 2.4, "6fa7bf", 0.8)
    M.bore(0, 6.0)
end

-- M16A2: measured column by column on the reference (70 units long, the bore at
-- 4.7 in its own units). X/Y map the measured units onto the picture.
CUSTOM.m16 = function(A, s)
    local poly, d, l, hole = A.poly, A.d, A.l, A.hole
    local function X(u) return 22 + u end
    local function Y(v) return 42.8 + v end
    local DARK = "0b0b0c"
    -- fixed A2 stock: straight top, the underside dropping to a tall butt
    poly({ X(50.4), Y(3.7), X(69.2), Y(4.0), X(70), Y(4.7), X(70), Y(11.9), X(69.2), Y(12.4), X(52.6), Y(7.6), X(50.4), Y(7.5) }, "black")
    d(X(68.9), Y(4.2), 0.9, 8, DARK, 0.7) -- butt plate
    d(X(63), Y(7.2), 3, 0.6, DARK, 0.35) -- trap door seam
    -- barrel and the birdcage flash hider
    A.rect(X(2.8), Y(4.1), 13, 1.2, "steel")
    poly(bevel(X(0), Y(3.8), 3, 1.8, 0.4), "black")
    l({ X(1), Y(4.0), X(1), Y(5.4) }, 0.3, "5a5a62", 0.7); l({ X(2), Y(4.0), X(2), Y(5.4) }, 0.3, "5a5a62", 0.7)
    -- the A-frame front sight: wide at the barrel, a post on top, a window in the frame
    poly({ X(11.2), Y(6.4), X(11.6), Y(4.0), X(12.3), Y(1.3), X(12.4), Y(0.5), X(13.2), Y(0.5), X(13.3), Y(1.3), X(15.0), Y(4.0), X(15.0), Y(6.4) }, "black")
    hole({ X(12.5), Y(3.9), X(12.85), Y(2.2), X(13.4), Y(3.9) })
    A.rect(X(12.2), Y(6.2), 1.6, 0.9, "black") -- bayonet lug
    -- long round handguard with its end cap and the delta ring
    poly({ X(15.6), Y(3.5), X(16.4), Y(3.1), X(36.0), Y(3.1), X(36.6), Y(3.4), X(36.6), Y(6.3), X(36.0), Y(6.6), X(16.4), Y(6.6), X(15.6), Y(6.2) }, "poly")
    for _, v in ipairs({ 3.9, 4.7, 5.5 }) do l({ X(17), Y(v), X(35.4), Y(v) }, 0.3, "000000", 0.35) end -- ribs
    poly(bevel(X(36.4), Y(2.6), 1.4, 4.4, 0.4), "black")
    -- magazine (slightly forward at the bottom), then the lower receiver's flared well over it
    poly({ X(39.2), Y(9.2), X(43.4), Y(9.2), X(42.2), Y(18.0), X(41.6), Y(18.6), X(38.2), Y(18.6), X(37.8), Y(18.1) }, "black")
    for _, v in ipairs({ 11.5, 13.8, 16.1 }) do l({ X(38.6 + (18.6 - v) * 0.1), Y(v), X(42.6 - (v - 9.2) * 0.12), Y(v) }, 0.3, "000000", 0.4) end
    d(X(38.2), Y(17.6), 3.6, 0.8, DARK, 0.5)
    poly({ X(38.6), Y(6.4), X(50.6), Y(6.4), X(50.6), Y(8.0), X(47.2), Y(8.8), X(43.9), Y(8.8), X(43.6), Y(10.0), X(38.9), Y(10.0) }, "poly")
    -- pistol grip, raked back, with a finger swell
    local g = { X(46.6), Y(8.4), X(49.6), Y(8.4) }
    curve(g, X(49.6), Y(8.4), X(50.6), Y(11.4), X(52.8), Y(14.2), 4)
    curve(g, X(52.8), Y(14.2), X(52.6), Y(15.2), X(51.4), Y(15.2), 3)
    g[#g + 1], g[#g + 2] = X(50.0), Y(15.0)
    curve(g, X(50.0), Y(15.0), X(48.6), Y(12.4), X(48.2), Y(11.6), 3)
    curve(g, X(48.2), Y(11.6), X(47.0), Y(10.6), X(46.6), Y(8.4), 3)
    g[#g - 1], g[#g] = nil, nil
    poly(g, "poly")
    local tg = { X(43.9), Y(8.8) }
    curve(tg, X(43.9), Y(8.8), X(44.0), Y(10.6), X(46.0), Y(10.5), 3)
    tg[#tg + 1], tg[#tg + 2] = X(47.4), Y(10.3)
    tg[#tg + 1], tg[#tg + 2] = X(47.6), Y(8.8)
    l(tg, 0.55, OUTLINE, 1) -- trigger guard
    l({ X(45.4), Y(8.8), X(45.0), Y(9.8), X(45.4), Y(10.2) }, 0.45, "3a3a3e", 1) -- trigger
    -- upper receiver: ejection port, forward assist, charging handle
    poly(bevel(X(37.4), Y(3.1), 13.4, 3.6, 0.5), "black")
    d(X(42.0), Y(4.3), 4.2, 1.1, DARK, 0.9)
    poly(bevel(X(47.6), Y(4.6), 1.6, 1.4, 0.5), "black")
    poly(bevel(X(50.2), Y(2.8), 1.4, 0.8, 0.3), "black")
    -- carry handle with its hole, the rear sight drum and aperture at the back
    poly({ X(38.0), Y(3.3), X(38.3), Y(1.5), X(39.1), Y(0.8), X(46.8), Y(0.5), X(48.8), Y(0.4), X(49.6), Y(1.1), X(49.6), Y(3.3) }, "black")
    hole({ X(40.0), Y(3.1), X(40.4), Y(1.8), X(46.2), Y(1.6), X(46.6), Y(3.1) })
    poly(bevel(X(47.0), Y(-0.4), 2.2, 1.8, 0.5), "black")
    d(X(47.6), Y(0.0), 0.6, 0.6, "8a8a90", 0.7)
end

-- ---------------------------------------------------------------- pistols (measured)
-- Pistols and the revolver, measured on the references: u runs back from the muzzle, v
-- down from the slide's top, drawn 1.6 times bigger and ending at x 77 like the game's own
-- pistol picture (side_pistol: 27 wide, 18 tall).
-- su: slide front/back; sb: its bottom; fu/fd: the frame's front and depth under it;
-- tg: trigger guard front, back, bottom; grip: top front/back/v, bottom front/back/v.
-- Second pass (owner, 2026-12-15): every pistol has its own slide, frame and grip outline, read off a
-- unit grid laid over its reference; the trigger guard is a real open loop (the picture shows through
-- it); the two-tone frames, wood grips, suppressor, lights and hammers tell them apart.
--   slide/frame/grip: polygons in units; guard: {front u, back u, top v, bottom v};
--   ser: u of each slide serration; port: {u0, u1}; fs, rs: u of the front and rear sights;
--   hammer: polygon; rail: {u0, u1} ticks under the dust cover; stub: {v0, v1} bare barrel end.
-- Smooths a polygon (u, v pairs): every corner is cut short on both edges and bridged by a curve.
local function rounded(pts, r)
    local n = math.floor(#pts / 2)
    local out = {}
    for i = 1, n do
        local pi, ci, ni = (i - 2) % n, i - 1, i % n
        local px, py, cx, cy, nx, ny = pts[2 * pi + 1], pts[2 * pi + 2], pts[2 * ci + 1], pts[2 * ci + 2], pts[2 * ni + 1], pts[2 * ni + 2]
        local d1, d2 = math.sqrt((px - cx) ^ 2 + (py - cy) ^ 2), math.sqrt((nx - cx) ^ 2 + (ny - cy) ^ 2)
        if d1 > 0 and d2 > 0 then
            local k1, k2 = math.min(r, d1 * 0.42) / d1, math.min(r, d2 * 0.42) / d2
            local ax, ay, bx, by = cx + (px - cx) * k1, cy + (py - cy) * k1, cx + (nx - cx) * k2, cy + (ny - cy) * k2
            out[#out + 1], out[#out + 2] = ax, ay
            curve(out, ax, ay, cx, cy, bx, by, 3)
        end
    end
    return out
end
local function guardRing(M, g, col)
    -- a guard is straight: the front edge upright, the bottom flat, only the corners eased
    local t, r = math.min(g[5] or 0.45, 0.45), math.min(0.45, (g[2] - g[1]) / 5)
    local u0, u1, v0, v1 = g[1], g[2], g[3], g[4]
    M.P({ u0, v0, u1, v0, u1, v1 - r, u1 - r, v1, u0 + r, v1, u0, v1 - r }, col)
    local q = r * 0.5
    M.H({ u0 + t, v0 + 0.1, u1 - t, v0 + 0.1, u1 - t, v1 - t - q, u1 - t - q, v1 - t, u0 + t + q, v1 - t, u0 + t, v1 - t - q })
    M.L({ g[2] - (g[2] - g[1]) * 0.4, v0 + 0.1, g[2] - (g[2] - g[1]) * 0.47, v0 + (v1 - v0) * 0.5 }, 0.3, "5c5c64", 1) -- the trigger
end
local function pistolM(A, m)
    -- sized by the real gun: a Colt (216 mm) is about 40 px long, the others in proportion (the references
    -- are all scaled to their inventory boxes, so their sizes can't be used)
    local sc = m.mm and (m.mm * 0.185 / m.len) or 2.6
    local M = measured(A, m.len, m.bore or 1.7, 77, sc)
    local DARK = "0b0b0c"
    local frame = m.frameCol or "black"
    local slide = m.slideCol or frame
    if m.pre then m.pre(M) end
    M.P(rounded(m.grip, 0.35), m.gripCol or frame)
    if m.gripDetail then m.gripDetail(M) end
    -- the magazine's base plate: a dark band along the grip's bottom edge
    local gv, gu0, gu1 = 0, 99, -99
    for i = 2, #m.grip, 2 do gv = math.max(gv, m.grip[i]) end
    for i = 2, #m.grip, 2 do
        if m.grip[i] >= gv - 0.3 then gu0, gu1 = math.min(gu0, m.grip[i - 1]), math.max(gu1, m.grip[i - 1]) end
    end
    if gu1 > gu0 + 1 then M.D(gu0 + 0.15, gu1 - 0.15, gv - 0.75, gv - 0.1, DARK, 0.6) end
    M.P(rounded(m.frame, 0.3), frame)
    if m.rail then for u = m.rail[1], m.rail[2], 0.9 do M.D(u, u + 0.45, 4.0, 4.6, DARK, 0.8) end end
    if m.light then
        local b = m.light
        M.R(b[1], b[2], b[3], b[4], "black", 0.6)
        M.D(b[1] - 0.1, b[1] + 0.5, b[3] + 0.5, b[4] - 0.5, "c9c2a4", 0.85)
        M.D(b[1] + 2, b[2] - 1, b[3] + 0.5, b[3] + 0.9, "6e6e7c", 0.6)
    end
    guardRing(M, m.guard, frame)
    if m.stub then M.R(0, m.slide[1] + 0.8, m.stub[1], m.stub[2], "steel", 0.2) end
    M.P(rounded(m.slide, 0.22), slide)
    local su0, su1 = 99, -99
    for i = 1, #m.slide, 2 do su0, su1 = math.min(su0, m.slide[i]), math.max(su1, m.slide[i]) end
    M.L({ su0 + 1.2, (m.slideBottom or 3.0) - 0.15, su1 - 1.2, (m.slideBottom or 3.0) - 0.15 }, 0.3, DARK, 0.4) -- the slide's lower edge
    for _, u in ipairs(m.ser or {}) do M.L({ u, 0.5, u + (m.serLean or 0), (m.slideBottom or 3.0) - 0.3 }, 0.3, DARK, 0.7) end
    if m.port then M.D(m.port[1], m.port[2], 0.8, 1.15, DARK, 0.5) end -- a thin slot, not a face
    if m.fs then M.R(m.fs, m.fs + 0.6, -0.3, 0.2, slide, 0.1) end
    if m.rs then M.R(m.rs, m.rs + 0.9, -0.3, 0.2, slide, 0.1) end
    if m.hammer then M.P(m.hammer, slide) end
    if m.post then m.post(M) end
    M.bore(0, m.stub and (m.stub[1] + m.stub[2]) / 2 or ((m.slideBottom or 3.0) + 0.2) / 2)
end

-- Outlines re-measured column by column (every half unit) on the references: the front strap, back
-- strap, guard and slide numbers below are read off those columns.
local PISTOLS = {
    pm = { len = 14, bore = 1.2, frameCol = "blued", gripCol = "mahogany", stub = { 0.6, 1.6 },
        slide = { 1.3, 0.4, 1.6, 0.0, 2.5, 0.15, 12.0, 0.2, 12.7, 0.8, 13.2, 1.4, 13.7, 1.6, 14.0, 1.7, 14.0, 2.3, 13.5, 3.0, 6.6, 3.0, 4.4, 2.7, 2.0, 2.3, 1.3, 1.9 },
        frame = { 4.4, 2.5, 9.4, 2.5, 9.4, 3.4, 4.4, 3.0 }, guard = { 5.0, 9.1, 2.8, 5.4, 0.5 },
        grip = { 9.0, 3.0, 12.6, 3.2, 12.5, 4.7, 13.0, 6.3, 13.5, 8.1, 13.6, 8.9, 13.2, 9.5, 12.4, 9.7, 10.0, 9.7, 9.6, 9.0, 9.1, 6.0 },
        gripDetail = function(M) M.D(10.2, 11.8, 4.0, 5.0, "3a1812", 0.7); M.D(10.6, 12.2, 7.2, 8.6, "3a1812", 0.5) end,
        ser = { 9.8, 10.6, 11.4 }, port = { 4.8, 8.0 }, fs = 1.9, rs = 11.6, slideBottom = 2.8 },
    pb = { len = 22, bore = 1.5, frameCol = "blued", gripCol = "mahogany",
        pre = function(M)
            M.R(0, 10.6, 0.4, 2.6, "gunmetal", 0.9) -- grey, so it parts from the wood grip
            M.L({ 0.6, 1.1, 10.0, 1.1 }, 0.3, "9aa2ae", 0.4); M.L({ 0.6, 2.0, 10.0, 2.0 }, 0.3, "000000", 0.35)
            M.R(9.8, 10.8, 0.1, 3.0, "steel", 0.2)
        end,
        slide = { 10.0, 0.3, 10.5, 0.0, 11.0, 0.4, 19.5, 0.2, 20.2, 0.6, 20.8, 1.0, 21.3, 1.8, 22.0, 2.0, 22.0, 2.5, 21.4, 3.0, 15.5, 3.3, 11.0, 3.2, 10.0, 3.0 },
        frame = { 11.0, 3.0, 17.6, 3.0, 17.6, 4.0, 15.5, 3.9, 13.5, 3.6, 11.0, 3.4 }, guard = { 15.4, 17.6, 3.7, 5.5, 0.45 },
        grip = { 17.4, 3.2, 20.6, 3.4, 20.5, 4.6, 21.0, 6.2, 21.5, 7.8, 21.7, 9.0, 21.3, 9.4, 20.5, 9.4, 18.2, 9.4, 17.9, 9.0, 17.6, 7.5, 17.3, 5.7 },
        ser = { 17.8, 18.6, 19.4 }, port = { 12.6, 16.0 }, rs = 19.2, slideBottom = 3.2 },
    fort12 = { len = 14, frameCol = "poly", slideCol = "blued",
        slide = { 0.5, 0.3, 1.0, 0.4, 7.0, 0.3, 11.5, 0.2, 11.9, 0.6, 12.0, 1.8, 13.0, 1.6, 13.6, 1.8, 13.6, 2.9, 12.6, 3.2, 11.8, 3.3, 4.0, 3.4, 0.5, 3.4 },
        frame = { 4.0, 3.2, 9.0, 3.2, 9.0, 3.8, 4.0, 4.0 }, guard = { 4.0, 8.8, 3.4, 5.6, 0.5 },
        grip = { 8.4, 3.4, 12.0, 3.4, 12.5, 5.0, 13.0, 6.4, 13.6, 7.4, 14.0, 8.5, 14.0, 9.7, 13.4, 10.0, 10.0, 10.0, 9.5, 7.8, 9.0, 6.6, 8.6, 5.6 },
        gripDetail = function(M) for v = 5.2, 9.6, 1.1 do M.L({ 10.6, v, 13.6, v }, 0.3, "000000", 0.35) end end,
        ser = { 9.2, 10.0, 10.8 }, port = { 4.0, 8.0 }, fs = 0.9, rs = 10.2, slideBottom = 3.4 },
    gsh18 = { len = 14, frameCol = "poly", slideCol = "steel",
        slide = { 0.5, 0.3, 1.0, 0.4, 7.0, 0.3, 11.5, 0.2, 11.9, 0.6, 12.0, 1.8, 13.0, 1.6, 13.6, 1.8, 13.6, 2.9, 12.6, 3.2, 11.8, 3.3, 4.0, 3.4, 0.5, 3.4 },
        frame = { 4.0, 3.2, 9.0, 3.2, 9.0, 3.8, 4.0, 4.0 }, guard = { 4.0, 8.8, 3.4, 5.6, 0.5 },
        grip = { 8.4, 3.4, 12.0, 3.4, 12.5, 5.0, 13.0, 6.4, 13.6, 7.4, 14.0, 8.5, 14.0, 9.7, 13.4, 10.0, 10.0, 10.0, 9.5, 7.8, 9.0, 6.6, 8.6, 5.6 },
        gripDetail = function(M) for v = 5.2, 9.6, 1.1 do M.L({ 10.6, v, 13.6, v }, 0.3, "000000", 0.35) end end,
        ser = { 8.6, 9.4, 10.2 }, port = { 3.4, 7.4 }, fs = 0.9, rs = 10.2, slideBottom = 3.4 },
    aps = { len = 14.4, bore = 1.6, frameCol = "blued", gripCol = "cork",
        pre = function(M) M.R(0, 0.8, 0.5, 2.1, "steel", 0.3) end,
        slide = { 0.5, 0.5, 1.0, 0.2, 1.5, 0.4, 12.0, 0.0, 13.0, 0.2, 13.6, 0.6, 14.1, 0.8, 14.1, 3.0, 13.5, 3.1, 7.0, 3.0, 4.0, 2.6, 1.5, 2.2, 0.5, 2.1 },
        frame = { 6.4, 2.8, 10.2, 2.8, 10.2, 3.7, 6.4, 3.7 }, guard = { 6.5, 9.9, 3.3, 5.5, 0.45 },
        grip = { 10.0, 3.4, 13.5, 3.4, 13.5, 5.3, 14.0, 7.5, 14.1, 9.2, 13.6, 9.6, 11.2, 9.7, 10.8, 9.0, 10.4, 7.6, 10.0, 5.9 },
        gripDetail = function(M) M.D(10.6, 13.2, 3.8, 5.2, "7a4a32", 0.5) end,
        ser = { 10.6, 11.4, 12.2 }, port = { 4.4, 8.2 }, fs = 1.8, rs = 11.6, slideBottom = 3.2,
        hammer = { 12.6, 0.0, 13.6, 0.0, 14.1, 0.6, 14.2, 1.4, 13.2, 1.6 } },
    hpsa = { len = 14, frameCol = "poly", slideCol = "black",
        slide = { 0.0, 0.3, 0.5, 0.0, 11.5, 0.0, 12.0, 0.2, 12.6, 0.7, 13.0, 1.7, 13.6, 1.4, 14.0, 1.7, 14.0, 2.1, 13.0, 3.1, 12.5, 3.5, 5.5, 3.5, 1.5, 3.1, 0.0, 2.7 },
        frame = { 0.2, 2.9, 5.6, 3.0, 5.6, 3.5, 0.2, 3.3 }, guard = { 5.5, 9.2, 3.3, 5.3, 0.5 },
        grip = { 9.0, 3.4, 12.5, 3.5, 12.5, 5.1, 13.2, 6.0, 13.3, 9.2, 12.8, 9.7, 10.0, 9.7, 9.8, 8.4, 9.4, 7.0, 9.0, 5.6 },
        gripDetail = function(M) for v = 5.2, 9.2, 1.0 do M.L({ 10.2, v, 13.0, v }, 0.25, "000000", 0.4) end end,
        ser = { 0.8, 1.6, 2.4, 10.8, 11.6, 12.4 }, serLean = 0.4, port = { 4.4, 8.4 }, fs = 0.5, rs = 11.4, slideBottom = 3.2 },
    beretta = { len = 16, frameCol = "black", slideCol = "black", stub = { 0.6, 1.6 },
        slide = { 1.0, 0.5, 1.5, 0.2, 2.0, 0.6, 8.0, 0.6, 9.0, 0.4, 12.0, 0.4, 12.5, 0.2, 13.5, 0.6, 14.0, 1.4, 14.5, 1.7, 15.5, 1.6, 15.7, 2.4, 15.0, 3.2,
            14.0, 3.8, 10.0, 3.6, 6.5, 3.3, 2.0, 3.2, 1.0, 3.0 },
        frame = { 6.4, 3.0, 10.6, 3.0, 10.6, 3.8, 6.4, 4.2 }, guard = { 6.5, 10.4, 3.3, 5.8, 0.6 },
        grip = { 10.4, 3.6, 14.0, 3.8, 14.0, 4.8, 14.5, 6.4, 15.0, 8.6, 15.2, 9.5, 14.8, 10.0, 11.5, 10.0, 11.1, 7.4, 10.5, 5.6 },
        gripDetail = function(M) for v = 5.4, 9.6, 1.1 do M.L({ 12.0, v, 14.8, v }, 0.25, "000000", 0.4) end end,
        ser = { 12.4, 13.2, 14.0 }, port = { 4.6, 10.6 }, fs = 1.8, rs = 13.0, slideBottom = 3.4,
        post = function(M) M.D(2.0, 7.4, 0.25, 0.9, "8a8a96", 0.55) end },
    colt1911 = { len = 17, frameCol = "blued", gripCol = "walnut",
        pre = function(M) M.R(0.3, 1.7, 0.8, 1.8, "steel", 0.2) end,
        slide = { 1.5, 0.7, 2.0, 0.2, 2.5, 0.4, 12.0, 0.3, 14.0, 0.2, 14.8, 0.4, 15.0, 1.6, 14.9, 3.0, 8.0, 3.4, 2.0, 3.0, 1.5, 2.8 },
        frame = { 8.0, 3.0, 12.0, 3.0, 12.0, 5.6, 10.6, 5.3, 8.4, 4.0 }, guard = { 8.2, 10.6, 3.4, 5.2, 0.5 },
        grip = { 11.4, 3.6, 15.5, 3.6, 15.5, 5.4, 16.0, 6.8, 16.6, 7.6, 17.0, 8.8, 16.9, 9.4, 16.2, 9.6, 13.2, 9.8, 12.6, 8.2, 12.0, 6.6, 11.5, 5.4 },
        gripDetail = function(M) M.D(12.8, 15.4, 4.0, 4.6, "3a1a10", 0.5) end,
        ser = { 12.4, 13.2, 14.0 }, port = { 6.0, 10.0 }, fs = 2.0, rs = 13.8, slideBottom = 3.2,
        hammer = { 15.0, 1.6, 15.5, 2.2, 16.5, 2.2, 17.0, 2.6, 17.0, 3.2, 16.0, 3.5, 15.2, 3.4 },
        post = function(M) M.P({ 14.9, 3.0, 16.4, 3.4, 16.0, 5.0, 15.5, 5.4, 14.9, 4.4 }, "blued") end },
    -- the P99: a black slide with a slanted rear and a raised rear sight, over the olive frame whose
    -- guard has an upright front, a flat bottom and a straight run into the front strap; the grip's front strap
    -- steps in under the guard (the finger rest) and the back strap swells at the heel
    walther = { len = 13.2, frameCol = "od", slideCol = "black",
        slide = { 0.0, 0.5, 0.5, 0.2, 1.0, 0.2, 12.0, 0.2, 12.5, 0.0, 13.0, 0.8, 13.2, 1.6, 13.0, 3.0, 12.0, 3.2, 11.5, 3.7, 4.0, 3.5, 3.0, 3.5, 1.0, 3.3, 0.0, 2.8 },
        frame = { 0.4, 3.2, 4.2, 3.4, 4.2, 4.0, 0.4, 3.7, 4.0, 3.3, 9.0, 3.3, 9.0, 4.2, 4.0, 4.0 }, guard = { 4.1, 8.2, 3.5, 5.5, 0.45 },
        grip = { 8.0, 3.6, 11.5, 3.6, 11.5, 4.3, 12.0, 5.1, 12.5, 6.3, 13.0, 7.1, 13.1, 8.9, 12.7, 9.9, 9.6, 9.9, 9.4, 8.9, 9.0, 7.7, 8.5, 6.5, 8.0, 5.3 },
        gripDetail = function(M)
            for v = 5.6, 9.2, 1.2 do M.L({ 10.2, v, 12.8, v }, 0.25, "000000", 0.35) end
            M.L({ 9.7, 6.8, 9.7, 9.2 }, 0.3, "000000", 0.4) -- the groove down the front strap
        end,
        ser = { 10.4, 11.2, 12.0 }, port = { 4.4, 8.4 }, fs = 0.6, rs = 11.6, slideBottom = 3.3 },
    sig220 = { len = 15, frameCol = "black", slideCol = "blued",
        slide = { 0.2, 0.6, 0.5, 0.0, 1.0, 0.2, 2.5, 0.4, 8.5, 0.2, 12.0, 0.0, 13.0, 0.3, 13.5, 1.4, 14.0, 1.2, 14.6, 1.5, 14.5, 2.2, 14.0, 3.6,
            13.0, 3.9, 8.0, 3.8, 5.5, 3.6, 2.0, 3.4, 0.0, 3.2 },
        frame = { 5.0, 3.4, 10.0, 3.4, 10.0, 4.2, 5.0, 4.0 }, guard = { 5.5, 9.4, 3.6, 5.8, 0.5 },
        grip = { 9.4, 3.8, 13.0, 3.9, 13.5, 4.8, 14.0, 6.0, 14.5, 6.8, 14.9, 8.0, 15.0, 9.6, 14.4, 10.0, 11.2, 10.0, 10.8, 8.8, 10.4, 7.8, 10.0, 6.6, 9.5, 5.6 },
        gripDetail = function(M) for v = 5.2, 9.4, 1.0 do M.L({ 11.4, v, 14.6, v }, 0.25, "000000", 0.4) end end,
        ser = { 11.4, 12.2, 13.0 }, serLean = 0.3, port = { 4.4, 8.6 }, fs = 0.8, rs = 12.4, slideBottom = 3.6 },
    usp = { len = 16, frameCol = "black", slideCol = "steel", stub = { 0.8, 2.0 },
        slide = { 0.8, 0.8, 1.0, 0.4, 1.5, 0.0, 2.0, 0.4, 14.5, 0.0, 15.2, 0.2, 15.7, 0.6, 15.8, 2.0, 15.5, 3.6, 14.5, 3.8, 7.0, 3.6, 1.5, 3.6, 1.0, 3.2 },
        frame = { 1.0, 3.4, 11.0, 3.4, 11.0, 4.0, 1.0, 4.0 }, guard = { 7.0, 10.8, 3.6, 5.7, 0.55 },
        grip = { 10.8, 3.8, 15.0, 3.8, 15.0, 5.5, 15.5, 7.3, 16.0, 9.1, 16.0, 9.9, 12.2, 9.9, 11.8, 8.4, 11.5, 7.3, 11.0, 5.7 },
        gripDetail = function(M) for v = 5.2, 9.4, 1.0 do M.L({ 12.2, v, 15.6, v }, 0.25, "000000", 0.4) end end,
        light = { 0.0, 6.2, 3.7, 5.9 },
        ser = { 12.8, 13.6, 14.4 }, serLean = -0.5, port = { 5.0, 9.4 }, fs = 1.8, rs = 14.0, slideBottom = 3.6 },
    glock = { len = 15, frameCol = "poly", slideCol = "black",
        slide = { 0.4, 0.5, 0.5, 0.2, 13.0, 0.2, 13.6, 0.4, 13.8, 1.2, 13.7, 2.4, 12.8, 3.0, 5.0, 3.0, 2.0, 3.0, 0.5, 2.8 },
        frame = { 4.6, 2.8, 9.2, 2.8, 9.2, 3.6, 4.6, 3.4 }, guard = { 5.0, 9.0, 3.0, 5.2, 0.5 },
        grip = { 8.8, 3.0, 12.5, 3.2, 12.5, 3.9, 13.0, 4.7, 13.5, 5.9, 14.0, 6.5, 14.5, 7.7, 14.7, 9.1, 14.2, 9.6, 11.2, 9.9, 10.8, 9.0, 10.5, 8.7, 10.0, 7.7, 9.5, 6.7, 9.0, 5.1 },
        gripDetail = function(M) for v = 5.4, 9.4, 1.2 do M.L({ 11.2, v, 14.4, v }, 0.25, "000000", 0.35) end end,
        ser = { 11.6, 12.4, 13.2 }, port = { 4.6, 8.4 }, fs = 0.9, rs = 12.8, slideBottom = 3.0 },
    deagle = { len = 18, bore = 1.9, frameCol = "satin", gripCol = "black",
        pre = function(M) M.R(0, 1.0, 0.4, 2.5, "steel", 0.2) end,
        slide = { 0.5, 0.1, 1.0, 0.3, 1.5, 0.6, 8.0, 0.4, 12.0, 0.4, 15.0, 0.2, 16.0, 0.9, 16.9, 1.8, 17.7, 2.4, 18.0, 3.0, 17.4, 3.5, 16.4, 3.8,
            12.0, 3.8, 9.0, 4.0, 1.5, 3.5, 0.5, 3.3, 0.0, 2.5, 0.0, 0.4 },
        frame = { 8.5, 3.5, 12.4, 3.6, 12.4, 5.9, 9.0, 4.5 }, guard = { 9.0, 12.0, 3.9, 5.9, 0.5 },
        grip = { 11.8, 4.0, 15.6, 4.0, 16.0, 6.5, 16.5, 7.8, 16.6, 10.0, 15.8, 10.2, 12.8, 10.2, 12.5, 10.2, 12.0, 7.0, 11.6, 6.0 },
        gripDetail = function(M) for v = 5.2, 9.8, 1.0 do M.L({ 13.0, v, 16.2, v }, 0.25, "5c5c64", 0.5) end end,
        ser = { 14.0, 14.8, 15.6 }, port = { 6.0, 11.2 },
        post = function(M)
            for u = 2, 11, 0.9 do M.D(u, u + 0.45, 0.7, 1.3, "3a3c42", 0.8) end -- the rail's slots, inside the top
            M.D(1.2, 12, 1.7, 2.0, "505257", 0.7)
        end, slideBottom = 3.6 },
    sr1m = { len = 14, frameCol = "poly", slideCol = "blued", stub = { 0.6, 1.6 },
        slide = { 1.0, 0.5, 1.5, 0.1, 2.5, 0.2, 12.0, 0.2, 12.6, 0.5, 13.0, 1.0, 13.8, 1.8, 14.0, 2.2, 13.4, 2.6, 12.6, 3.6, 9.0, 3.4, 5.0, 3.2, 2.5, 2.4, 1.0, 2.0 },
        frame = { 4.8, 3.0, 9.6, 3.0, 9.6, 3.8, 4.8, 3.6 }, guard = { 5.2, 9.2, 3.2, 5.2, 0.5 },
        grip = { 9.0, 3.2, 12.5, 3.6, 12.5, 4.0, 13.0, 5.0, 13.5, 7.2, 13.7, 9.0, 13.2, 9.6, 10.2, 9.8, 9.9, 8.2, 9.5, 6.4, 9.0, 5.2 },
        gripDetail = function(M) for v = 4.8, 9.2, 1.1 do M.L({ 10.2, v, 13.3, v }, 0.25, "000000", 0.35) end end,
        ser = { 10.4, 11.2, 12.0 }, port = { 4.8, 8.8 }, fs = 1.8, rs = 11.4, slideBottom = 3.0 },
    fiveseven = { len = 16, frameCol = "black", slideCol = "blued", stub = { 1.2, 2.0 },
        slide = { 2.0, 0.9, 2.5, 0.2, 3.0, 0.6, 13.5, 0.8, 14.0, 0.4, 14.5, 0.2, 15.0, 0.8, 15.6, 1.0, 15.8, 2.2, 15.6, 3.6, 14.5, 4.0, 10.0, 3.8, 6.0, 3.8, 3.0, 3.6, 2.0, 2.8 },
        frame = { 3.0, 3.6, 11.4, 3.6, 11.4, 5.0, 7.2, 4.4 }, guard = { 7.2, 10.8, 3.8, 5.7, 0.5 },
        grip = { 10.8, 4.0, 14.5, 4.0, 14.5, 4.7, 15.0, 6.3, 15.5, 7.9, 15.7, 9.9, 15.0, 10.2, 12.4, 10.2, 12.0, 9.9, 11.7, 8.4, 11.5, 7.3, 11.0, 5.9 },
        gripDetail = function(M) for v = 5.2, 9.6, 1.0 do M.L({ 12.4, v, 15.4, v }, 0.25, "000000", 0.4) end end,
        light = { 0.5, 6.0, 3.4, 5.6 },
        post = function(M) M.R(3.0, 5.6, 5.4, 6.3, "black", 0.4) end,
        ser = { 13.0, 13.8, 14.6 }, port = { 6.0, 10.8 }, fs = 2.6, rs = 14.2, slideBottom = 3.8 },
}
local PISTOL_MM = { pm = 161, pb = 310, fort12 = 175, gsh18 = 187, aps = 225, hpsa = 196, beretta = 217, colt1911 = 216, walther = 180,
    sig220 = 198, usp = 194, glock = 186, deagle = 260, sr1m = 190, fiveseven = 208 } -- real lengths in mm
for tag, m in pairs(PISTOLS) do m.mm = PISTOL_MM[tag]; CUSTOM[tag] = function(A) pistolM(A, m) end end

-- MP-412 Rex: the revolver, its heavy barrel with the underlug, the cylinder, a rubber grip.
CUSTOM.mp412 = function(A)
    local M = measured(A, 16, 1.5, 77, 2.6)
    local DARK = "0b0b0c"
    -- the rubber grip: the long slanted back strap, the heel, the front strap that meets the frame (measured)
    M.P({ 12.0, 4.0, 13.5, 2.4, 14.0, 4.5, 14.5, 5.1, 15.0, 5.9, 15.5, 6.5, 16.0, 7.7, 16.0, 9.3, 15.5, 9.7, 15.0, 9.9, 14.0, 10.1, 13.0, 10.1,
        12.7, 8.2, 12.3, 7.4, 11.6, 6.4 }, "poly")
    for v = 5.6, 9.6, 1.1 do M.L({ 12.8 + (v - 5) * 0.35, v, 14.6 + (v - 5) * 0.35, v }, 0.25, "000000", 0.4) end
    M.P({ 10.4, 0.2, 11.0, 0.0, 11.5, 1.0, 12.0, 1.8, 12.5, 2.2, 13.5, 2.4, 13.0, 4.8, 12.0, 6.2, 10.6, 6.1, 9.2, 5.7 }, "blued") -- the frame behind the cylinder
    -- the heavy barrel with its rib and the long underlug (with the ejector rod ahead of the cylinder)
    M.R(0.4, 7.2, 0.2, 2.8, "gunmetal", 0.3)
    M.D(0.8, 7, 0.25, 0.75, "b4c0d0", 0.55)
    M.R(2.0, 7.6, 2.5, 3.8, "gunmetal", 0.3)
    M.D(0, 0.7, 0.6, 2.4, "000000", 0.9)
    M.R(1.2, 2.2, -0.5, 0.3, "steel", 0.1) -- front sight
    -- the cylinder with its flutes, the crane under it
    M.R(6.4, 11.8, 0.3, 6.3, "blued", 1.2)
    for _, u in ipairs({ 7.5, 9.0, 10.5 }) do M.R(u, u + 0.7, 0.8, 5.8, "black", 0.3) end
    M.R(6.2, 7.6, 4.0, 6.2, "steel", 0.3)
    M.P({ 11.6, 0.0, 12.8, 0.2, 13.0, 1.4, 12.2, 1.8 }, "steel") -- hammer
    M.D(11.0, 12.0, 2.4, 3.0, DARK, 0.6)
    guardRing(M, { 7.8, 12.2, 5.6, 8.2, 0.7 }, "blued")
    M.bore(0, 1.5)
end

-- ---------------------------------------------------------------- submachine guns (measured)
-- MP5 (50): black polymer stock slab, handguard and receiver in one body, curved magazine.
CUSTOM.mp5 = function(A)
    local M = measured(A, 50, 4.65)
    M.P({ 3.2, 2.6, 4.4, 2.2, 9, 1.8, 13, 2.0, 17.4, 2.0, 18.2, 1.2, 27, 1.2, 28, 0.7, 32, 0.7, 33, 2.0, 34.4, 2.6, 35.4, 3.4, 37, 4.0,
        38.4, 4.2, 49.2, 4.2, 50, 4.8, 50, 12.3, 48.4, 12.3, 41, 9.8, 36, 8.0, 33, 7.7, 14, 7.7, 13, 6.4, 5, 5.9, 3.4, 5.4, 3.2, 4.2 }, "black")
    M.grip(24.0, 28.5, 7.7, 28.0, 32.4, 16.0, "black")
    M.guard(20.6, 27.6, 7.7, 11.8)
    M.mag(15.2, 20.2, 7.5, 13.6, 17.2, 19.6, "black", 5)
    M.R(0, 3.6, 3.9, 5.4, "steel", 0.4) -- muzzle
    M.P({ 2.4, 2.6, 2.8, 0.2, 3.7, 0.2, 4.1, 2.6 }, "black") -- front sight hood
    for u = 18.8, 26.4, 1.4 do M.D(u, u + 0.7, 1.2, 1.9, "0b0b0c", 0.6) end -- rail
    M.L({ 4.4, 4.6, 17, 4.6 }, 0.3, "000000", 0.35)
    M.D(18.6, 25, 4.2, 5.4, "0b0b0c", 0.5) -- ejection port
    M.D(39, 40, 7.6, 8.4, "000000", 0.5); M.D(44, 45, 8.6, 9.4, "000000", 0.5)
    M.bore(0, 4.65)
end
-- MP5SD (56): the long integral silencer, the telescoping stock collapsed to a bar and a plate.
CUSTOM.mp5sd = function(A)
    local M = measured(A, 56, 5.1)
    local DARK = "0b0b0c"
    M.R(43.4, 54.6, 4.9, 6.1, "black", 0.3) -- stock bar
    M.P({ 54.0, 3.6, 55.4, 3.3, 56, 11.0, 56, 11.8, 54.8, 11.8, 54.0, 8.0 }, "black") -- butt plate
    M.P({ 21.4, 2.5, 22, 2.3, 25.6, 2.3, 26.4, 1.3, 35, 1.3, 36, 0.8, 38, 0.8, 39, 1.8, 40, 2.0, 42.4, 2.0, 43.6, 2.2, 43.6, 7.9, 21.4, 7.4 }, "black") -- receiver
    M.grip(32.8, 37.0, 7.6, 36.8, 41.2, 16.8, "black")
    M.guard(28.6, 35.6, 7.6, 13.0)
    M.mag(23.2, 29.0, 7.6, 21.8, 25.0, 21.2, "black", 5)
    M.R(0, 8.2, 3.6, 6.6, "black", 0.8) -- silencer tube
    M.R(8.4, 21.8, 2.6, 7.4, "black", 0.6) -- the barrel jacket
    for u = 10, 21, 1.3 do M.L({ u, 3.0, u, 7.0 }, 0.3, DARK, 0.55) end
    M.R(7.6, 9.4, 2.4, 7.8, "black", 0.5) -- clamp
    M.P({ 11.0, 2.7, 11.4, 0.0, 12.5, 0.0, 12.8, 2.7 }, "black") -- front sight
    for u = 27, 34, 1.4 do M.D(u, u + 0.7, 1.3, 2.0, DARK, 0.6) end
    M.D(24.5, 32, 3.4, 4.6, DARK, 0.5)
    M.bore(0, 5.1)
end
-- UMP45 (50): the skeleton stock with its opening, tall rear sight, railed handguard.
CUSTOM.ump45 = function(A)
    local M = measured(A, 50, 5.0)
    M.P({ 32, 1.9, 34, 2.4, 36, 3.4, 41, 3.2, 46, 2.6, 50, 2.6, 50, 10.3, 48.4, 10.3, 44, 9.3, 40, 7.9, 36, 6.9, 32, 6.6 }, "black")
    M.H({ 37.0, 4.6, 43.0, 4.2, 45.6, 5.2, 45.6, 6.4, 41.0, 7.5, 37.2, 6.3 })
    M.P({ 5.0, 2.2, 6.0, 0.4, 6.6, 0.0, 7.2, 1.3, 8.2, 1.9, 17, 1.9, 17.6, 1.3, 26.6, 1.3, 27.4, 1.1, 28.2, 0.0, 29.6, 0.3, 30.6, 0.8,
        31.8, 1.6, 32.2, 1.9, 32.2, 7.0, 5.4, 7.0, 5.0, 6.4 }, "black")
    M.grip(21.8, 26.0, 7.0, 26.6, 31.0, 15.3, "black")
    M.guard(18.6, 26.4, 7.0, 10.8)
    M.mag(15.4, 19.0, 7.0, 12.6, 16.2, 23.2, "black", 5)
    M.R(0, 5.4, 4.2, 5.8, "steel", 0.3) -- flash hider
    for u = 8.6, 15.8, 1.2 do M.D(u, u + 0.6, 1.9, 2.6, "0b0b0c", 0.6) end -- rail slots
    M.D(19, 24.6, 2.6, 4.2, "0b0b0c", 0.55)
    M.bore(0, 5.0)
end
-- MP7 (42): the compact body, folded front grip, the grip that is the magazine, a thin stock bar.
CUSTOM.mp7 = function(A)
    local M = measured(A, 42, 5.95)
    M.R(26.4, 40.6, 4.4, 5.5, "black", 0.3) -- stock bar
    M.P({ 40.0, 4.2, 41.2, 4.1, 42, 4.4, 42, 11.7, 40.6, 11.7, 40.2, 9.3 }, "black") -- butt plate
    M.P({ 3.2, 5.0, 4.2, 4.1, 5.2, 3.2, 6.4, 2.6, 7.2, 1.2, 8, 1.8, 9, 2.0, 10, 2.6, 22, 2.6, 22.6, 1.4, 23.2, 0.0, 24, 2.0, 25, 2.6,
        26.4, 3.2, 26.6, 8.2, 12, 8.2, 11.4, 7.3, 4, 7.3, 3.2, 6.6 }, "black")
    M.P({ 5.4, 8.0, 7.4, 8.0, 7.7, 14.0, 6.6, 14.4, 5.6, 14.0 }, "black") -- folded front grip
    M.grip(14.6, 21.0, 8.2, 14.8, 18.8, 19.8, "black") -- the grip, its magazine in it
    M.D(14.8, 18.8, 18.8, 19.8, "0b0b0c", 0.5)
    M.R(0, 4.0, 5.2, 6.7, "steel", 0.3) -- barrel
    for u = 10.5, 21, 1.4 do M.D(u, u + 0.7, 2.0, 2.6, "0b0b0c", 0.6) end -- rail
    M.L({ 21.5, 8.2, 20.6, 10.6 }, 0.45, "3a3a3e", 1) -- trigger
    M.D(12, 20, 3.4, 5.0, "0b0b0c", 0.45)
    M.bore(0, 5.95)
end
-- Mini Uzi (31): the boxy receiver, the grip carrying the magazine, the folded wire stock.
CUSTOM.uzi = function(A)
    local M = measured(A, 31, 4.85)
    M.P({ 3.4, 3.6, 4, 3.2, 6, 3.2, 6.6, 2.4, 7.0, 2.0, 7.4, 0.6, 8.2, 0.6, 8.6, 2.0, 13.6, 2.0, 14.0, 0.3, 15.4, 0.3, 15.8, 1.8, 24, 1.8,
        25.4, 1.8, 25.8, 0.0, 29.6, 0.0, 30.2, 0.8, 31, 1.4, 31, 7.4, 8, 7.4, 6.4, 6.4, 3.4, 5.8 }, "steel")
    M.grip(18.0, 22.6, 7.4, 18.6, 22.2, 21.9, "black")
    M.D(18.8, 22.0, 20.6, 21.9, "0b0b0c", 0.55)
    M.guard(10.4, 17.8, 7.4, 10.6)
    M.R(12.0, 13.2, 7.6, 16.4, "steel", 0.3) -- folded stock
    M.R(0, 3.8, 4.1, 5.6, "steel", 0.3) -- barrel
    M.R(3.6, 6.6, 3.2, 6.4, "black", 0.5) -- barrel nut
    M.D(9, 13, 3.0, 5.0, "0b0b0c", 0.45)
    M.D(26.4, 28.4, 0.6, 1.6, "0b0b0c", 0.8) -- the round rear sight
    M.bore(0, 4.85)
end
-- Kiparis (48): the thin receiver, a box magazine, the orange grip, the wire stock slanting back.
CUSTOM.kiparis = function(A)
    local M = measured(A, 48, 3.15)
    M.P({ 25.4, 3.8, 26.4, 3.8, 45.4, 8.2, 45.4, 9.4, 25.4, 5.0 }, "steel") -- stock strut
    M.P({ 44.4, 5.8, 45.6, 5.8, 48, 11.0, 47.6, 11.4, 44.4, 11.2 }, "steel") -- stock loop
    M.P({ 4, 3.2, 4.4, 0.6, 5.2, 0.0, 6, 1.2, 7, 1.2, 20.6, 1.2, 21.8, 0.2, 23, 0.2, 23.6, 1.2, 25.4, 1.4, 25.4, 6.0, 13, 6.0, 6.4, 5.2, 4, 4.4 }, "blued")
    M.R(13.0, 15.8, 5.6, 18.2, "blued", 0.4) -- the box magazine
    for v = 7.6, 17, 1.6 do M.L({ 13.4, v, 15.4, v }, 0.3, "000000", 0.4) end
    M.grip(20.8, 24.6, 5.8, 21.6, 25.4, 14.2, "oak")
    M.guard(15.8, 21.0, 6.0, 9.2)
    M.R(0, 4.0, 2.5, 3.8, "steel", 0.3) -- barrel
    M.R(3.4, 6.2, 1.0, 4.2, "black", 0.5) -- the muzzle cap
    M.D(8, 20, 2.4, 3.6, "0b0b0c", 0.4)
    M.bore(0, 3.15)
end

-- ---------------------------------------------------------------- shotguns (measured)
-- Every shotgun here is built from parts that run into each other (the barrel into the receiver,
-- the stock into the receiver, the grip into its underside), over a dark backing where two tubes
-- sit side by side, so nothing floats and no gap shows between parts that touch in the gun.
-- TOZ-34 sawn-off (46): two barrels over each other, the wooden forend, a bent stock with a fat heel.
CUSTOM.toz34short = function(A)
    local M = measured(A, 46, 2.9)
    M.P({ 30, 0.9, 34, 0.9, 36, 1.6, 38, 2.5, 40, 3.4, 42, 4.4, 44, 4.0, 45.6, 4.8, 46, 9.4, 44.4, 10.9, 42.2, 10.6, 40.2, 7.8, 38, 6.6,
        36, 6.8, 30, 6.6 }, "walnut")
    M.L({ 36.4, 2.6, 44.6, 5.2 }, 0.3, "000000", 0.25); M.L({ 38, 5.4, 44, 8.8 }, 0.3, "000000", 0.2) -- grain
    M.R(0, 33, 0.3, 4.8, "black", 0.2) -- the dark backing between the barrels
    M.R(0, 33, 0.3, 2.65, "gunmetal", 0.2)
    M.R(0, 33, 2.55, 4.8, "gunmetal", 0.2)
    M.D(0.4, 33, 0.35, 0.85, "b4c0d0", 0.55) -- the rib on top catches the light
    for _, u in ipairs({ 0.2, 6.2, 12.2 }) do M.R(u, u + 0.9, 0.3, 4.8, "steel", 0.1) end -- barrel bands
    M.D(0, 0.8, 0.9, 2.2, "000000", 0.9); M.D(0, 0.8, 3.1, 4.4, "000000", 0.9)
    M.P({ 8.6, 4.0, 30.6, 4.0, 31.2, 5.6, 29.6, 6.3, 22, 6.3, 14, 6.0, 8.6, 5.6 }, "walnut") -- the forend
    M.L({ 10, 5.1, 28, 5.1 }, 0.3, "000000", 0.25)
    M.R(26, 36.6, 0.4, 6.4, "steel", 0.6) -- the receiver
    M.L({ 28, 2.0, 34, 2.0, 34.6, 4.6, 28.4, 4.6, 28, 2.0 }, 0.3, "2a2a2e", 0.55) -- its engraving
    M.guard(32.4, 37.4, 6.2, 8.4)
    M.bore(0, 2.9)
end
-- TOZ-66 sawn-off (49): side-by-side barrels, two hammers, the short bent stock with a heel.
CUSTOM.toz66 = function(A)
    local M = measured(A, 49, 2.0)
    M.P({ 33, 1.2, 34, 1.3, 36, 3.0, 38, 3.7, 40, 4.3, 42, 5.0, 44, 5.7, 45.4, 5.2, 46.6, 4.9, 48, 7.0, 49, 8.4, 48.6, 12.0, 46.4, 13.0,
        44.4, 11.9, 42, 10.3, 40, 9.0, 38, 8.0, 36, 8.3, 33, 7.6 }, "walnut")
    M.L({ 36, 4.4, 45, 8.6 }, 0.3, "000000", 0.25); M.L({ 38, 7.2, 46, 10.8 }, 0.3, "000000", 0.2)
    M.R(0, 31, 0.7, 3.0, "gunmetal", 0.2) -- the barrels, side by side
    M.D(0.4, 31, 0.75, 1.2, "b4c0d0", 0.5)
    M.L({ 0, 1.9, 31, 1.9 }, 0.3, "000000", 0.5)
    for _, u in ipairs({ 0.2, 9, 18 }) do M.R(u, u + 0.9, 0.7, 3.0, "steel", 0.1) end
    M.P({ 4, 2.6, 29, 2.6, 29.8, 5.8, 22, 5.5, 12, 5.1, 4, 4.4 }, "walnut") -- the forend
    M.R(26.4, 36, 0.3, 6.6, "steel", 0.6) -- the receiver
    M.P({ 29.4, 0.6, 30.2, 0.0, 31.4, 0.5, 31.6, 2.0, 30.2, 2.4 }, "steel") -- the hammers
    M.L({ 28, 2.4, 34, 2.4, 34.6, 5.0, 28.4, 5.0, 28, 2.4 }, 0.3, "2a2a2e", 0.55)
    M.guard(32.2, 36.4, 6.6, 9.4)
    M.bore(0, 1.9)
end
-- Winchester 1300 (52): no stock, a pistol grip; barrel over the magazine tube, the black pump.
CUSTOM.winchester1300 = function(A)
    local M = measured(A, 52, 1.5)
    M.grip(43.0, 48.2, 4.4, 47.2, 52.0, 12.5, "poly")
    for v = 7.2, 11.6, 1.2 do M.L({ 45 + (v - 7) * 0.5, v, 47.4 + (v - 7) * 0.5, v }, 0.3, "000000", 0.4) end
    M.R(1, 30.6, 0.8, 4.4, "black", 0.2) -- backing between barrel and tube
    M.R(0, 30, 0.8, 2.3, "gunmetal", 0.2) -- barrel
    M.R(2, 28.6, 2.9, 4.4, "gunmetal", 0.2) -- magazine tube
    M.D(0.6, 30, 0.85, 1.25, "b4c0d0", 0.5)
    M.R(15.4, 28.8, 2.4, 5.8, "poly", 0.8) -- the pump
    for u = 16.4, 27.8, 1.2 do M.L({ u, 3.0, u, 5.3 }, 0.3, "6e6e7c", 0.4) end
    M.R(28.4, 38.4, 0.4, 6.0, "steel", 0.5) -- the receiver, steel in front
    M.R(37.4, 44.4, 0.4, 6.0, "black", 0.5)
    M.D(30.4, 35.6, 1.4, 2.6, "0b0b0c", 0.8)
    M.R(0.4, 1.4, -0.1, 0.9, "steel", 0.1) -- bead
    M.guard(36.4, 44.0, 6.0, 7.9)
    M.bore(0, 1.5)
end
-- Mossberg 590 (70): the black synthetic stock with its drop, steel receiver, ribbed pump.
CUSTOM.mossberg590 = function(A)
    local M = measured(A, 70, 2.5)
    M.P({ 45, 2.2, 49, 3.0, 51, 3.9, 53, 4.3, 56, 3.8, 60, 4.2, 66, 4.8, 70, 5.4, 70, 14.1, 66, 12.7, 62, 11.0, 58, 9.4, 55, 8.8,
        52.6, 9.8, 50.6, 8.6, 49.6, 6.4, 45, 6.4 }, "poly")
    for v = 10, 13, 1.1 do M.L({ 68.2, v, 70, v + 0.6 }, 0.3, "000000", 0.4) end
    M.R(0, 36, 1.7, 5.6, "black", 0.2) -- backing between barrel and tube
    M.R(0, 36, 1.7, 3.3, "gunmetal", 0.2) -- barrel
    M.R(2, 34, 3.9, 5.6, "gunmetal", 0.2) -- magazine tube
    M.D(0.6, 36, 1.75, 2.15, "b4c0d0", 0.5)
    M.R(0.2, 1.6, 1.7, 5.7, "steel", 0.1) -- the end cap
    M.R(14.2, 29.4, 1.9, 6.5, "poly", 1.0) -- the pump
    for u = 15.4, 28.6, 1.3 do M.L({ u, 2.4, u, 6.0 }, 0.3, "7c7c88", 0.4) end
    M.R(33.4, 48.4, 1.2, 6.6, "steel", 0.6) -- the receiver
    M.D(37.6, 44, 3.0, 4.2, "0b0b0c", 0.8)
    M.P({ 1.4, 1.8, 1.8, 0.7, 2.6, 0.7, 3.0, 1.8 }, "steel") -- front sight
    M.P({ 41, 1.4, 41.6, 0.2, 42.6, 0.2, 43.2, 1.4 }, "steel") -- rear sight
    M.guard(43.4, 48.6, 6.4, 8.4)
    M.bore(0, 2.5)
end
-- TOZ-106 (66): wooden forend and receiver, the wooden pistol grip, the wire stock (it starts in the
-- wood, behind the grip).
CUSTOM.toz106 = function(A)
    local M = measured(A, 66, 1.6)
    M.R(36.6, 63.6, 4.6, 6.4, "steel", 0.3) -- wire stock
    M.R(63.2, 65.8, 4.6, 12.2, "steel", 0.5)
    M.D(63.6, 64.2, 5.2, 11.6, "9aa2ae", 0.5)
    M.P({ 7.6, 0.9, 9, 0.7, 20, 0.7, 21, 0.3, 36, 0.3, 38, 1.0, 39.2, 3.0, 39.0, 7.4, 34, 7.0, 28, 6.9, 20, 5.6, 14, 5.3, 8, 4.7 }, "walnut")
    M.grip(35.6, 40.6, 6.6, 38.4, 42.8, 14.8, "walnut")
    M.L({ 36.4, 8.6, 38.6, 13.8 }, 0.3, "000000", 0.25)
    M.R(0, 8.6, 0.8, 2.5, "gunmetal", 0.2) -- barrel
    M.R(1.0, 2.2, -0.4, 0.9, "steel", 0.1) -- front sight
    M.R(20, 29.4, 0.3, 3.0, "steel", 0.3) -- receiver
    M.D(21, 28, 0.35, 0.8, "b4c0d0", 0.5)
    M.R(28.6, 30.4, 2.4, 6.0, "steel", 0.3) -- bolt handle
    M.guard(30, 35.4, 6.9, 8.6)
    M.bore(0, 1.6)
end
-- KS-23 (73): the thick barrel, the long ribbed forend, a plain dark-wood stock.
CUSTOM.ks23 = function(A)
    local M = measured(A, 73, 2.2)
    M.P({ 46, 0.9, 48.4, 0.7, 50, 1.5, 52, 2.6, 54, 3.8, 58, 3.5, 62, 4.1, 66, 4.7, 70, 5.0, 73, 5.3, 73, 14.6, 72, 14.6, 68, 13.1,
        64, 11.4, 60, 9.6, 56, 9.1, 54, 9.3, 52.4, 6.4, 50, 5.8, 46, 6.4 }, "mahogany")
    M.L({ 52, 4.6, 70, 7.8 }, 0.3, "000000", 0.2); M.L({ 56, 7.6, 72, 11.2 }, 0.3, "000000", 0.2)
    M.R(0, 40, 1.2, 3.2, "gunmetal", 0.2) -- the thick barrel
    M.D(0.6, 40, 1.25, 1.75, "b4c0d0", 0.5)
    M.R(0.2, 1.4, 1.1, 3.3, "steel", 0.1) -- muzzle ring
    M.R(14, 34.8, 1.6, 6.5, "poly", 1.0) -- the long forend
    for u = 15.2, 33.8, 1.5 do M.L({ u, 2.4, u, 6.0 }, 0.3, "7c7c88", 0.4) end
    M.P({ 33.4, 0.9, 38, 0.3, 43, 0.3, 44, 0.6, 47.4, 0.6, 48.8, 1.4, 48.8, 5.8, 44, 6.4, 34, 6.6, 33.4, 6.0 }, "gunmetal") -- receiver
    M.D(36, 42, 1.4, 2.8, "0b0b0c", 0.8)
    M.D(36.4, 47, 0.4, 0.8, "b4c0d0", 0.5)
    M.guard(42, 46.8, 6.2, 7.9)
    M.bore(0, 2.2)
end
-- SPAS-12 (68): the grey receiver, the black forend over the magazine tube, a folding stock.
CUSTOM.spas12 = function(A)
    local M = measured(A, 68, 3.2)
    -- the folding stock: its bar starts inside the receiver, the butt plate with its holes closes it
    M.P({ 48.4, 2.4, 51, 3.0, 54, 4.1, 58, 5.2, 66, 5.2, 66, 8.2, 58, 7.7, 54, 6.3, 50.4, 5.6, 48.4, 5.4 }, "poly")
    M.R(65.4, 68, 5.2, 12.7, "poly", 0.4)
    for _, v in ipairs({ 6.4, 8.2, 10.0 }) do M.D(66, 67.4, v, v + 0.9, "000000", 0.75) end
    M.grip(46.8, 51.6, 5.4, 48.8, 53.0, 14.1, "poly")
    for v = 8, 13, 1.3 do M.L({ 48.2 + (v - 8) * 0.3, v, 51 + (v - 8) * 0.3, v }, 0.3, "000000", 0.4) end
    M.R(0.4, 31.6, 2.3, 6.1, "black", 0.2) -- backing between barrel and tube
    M.R(0, 14.5, 2.3, 4.2, "gunmetal", 0.2) -- barrel
    M.R(0.6, 31.6, 4.4, 6.1, "gunmetal", 0.2) -- magazine tube
    M.D(0.6, 14.5, 2.35, 2.75, "b4c0d0", 0.5)
    M.R(14.2, 31.6, 2.2, 7.5, "poly", 0.9) -- the forend
    for u = 15.4, 30.6, 1.5 do M.L({ u, 3.0, u, 7.1 }, 0.3, "7c7c88", 0.4) end
    M.P({ 30.6, 2.0, 32, 1.7, 47.6, 1.6, 49, 1.9, 50.4, 3.4, 50.4, 6.4, 30.6, 6.6 }, "steel") -- the receiver
    M.D(32, 38, 2.6, 3.8, "0b0b0c", 0.7)
    M.L({ 38.4, 2.2, 48.4, 2.2 }, 0.3, "2a2a2e", 0.6)
    M.D(32.4, 48.4, 1.65, 2.0, "c6d0de", 0.5)
    M.P({ 3.6, 2.3, 4.0, 0.9, 5.0, 0.9, 5.4, 2.3 }, "steel") -- front sight
    M.guard(41.6, 47.8, 6.4, 8.8)
    M.bore(0, 3.2)
end
-- Benelli M1014 (71): barrel and tube, the black forend, ghost-ring receiver, a stock like a bent bar.
CUSTOM.benelli = function(A)
    local M = measured(A, 71, 3.2)
    -- the stock: the tube that carries it runs out of the receiver, the angular body takes it over
    M.R(46, 59, 4.0, 5.8, "steel", 0.3)
    M.P({ 52, 3.4, 54, 3.1, 58, 3.3, 62, 3.8, 66, 4.0, 70, 4.5, 71, 4.8, 71, 12.6, 68, 13.1, 66, 10.0, 62, 8.8, 58, 7.8, 54, 6.8, 52, 6.4 }, "poly")
    M.D(66.4, 70.6, 4.2, 4.7, "8a8a98", 0.5)
    M.grip(46.4, 51.8, 6.2, 48.6, 53.2, 14.0, "poly")
    for v = 8.4, 13, 1.3 do M.L({ 47.8 + (v - 8) * 0.3, v, 50.8 + (v - 8) * 0.3, v }, 0.3, "000000", 0.4) end
    M.R(0.4, 34.4, 2.4, 6.4, "black", 0.2) -- backing between barrel and tube
    M.R(0, 34, 2.4, 4.3, "gunmetal", 0.2) -- barrel
    M.R(2, 34.4, 4.6, 6.4, "gunmetal", 0.2) -- magazine tube
    M.D(0.6, 34, 2.45, 2.85, "b4c0d0", 0.5)
    M.R(17.6, 41, 2.2, 6.9, "poly", 0.9) -- the forend
    M.L({ 18.6, 4.4, 40, 4.4 }, 0.3, "7c7c88", 0.4)
    M.P({ 33.6, 1.4, 36, 0.9, 44, 0.5, 46, 0.9, 47.6, 1.4, 48.4, 5.4, 47.6, 8.0, 36, 7.2, 33.6, 6.6 }, "black") -- the receiver
    M.L({ 37, 2.6, 46, 2.6 }, 0.3, "7c7c88", 0.5)
    M.D(36, 47, 0.55, 0.95, "8a8a98", 0.5)
    M.P({ 3.4, 2.4, 3.8, 0.7, 4.8, 0.7, 5.2, 2.4 }, "steel") -- front sight
    M.R(40, 45, 0.3, 1.2, "black", 0.3) -- ghost ring
    M.guard(41.4, 47.4, 6.9, 8.6)
    M.bore(0, 3.2)
end
-- Protecta (62): the thick barrel, the drum, the vertical foregrip, the wire stock.
CUSTOM.protecta = function(A)
    local M = measured(A, 62, 4.9)
    M.R(41.4, 58.8, 5.6, 7.8, "poly", 0.3) -- the wire stock's bar, from inside the body
    M.R(58.4, 62, 4.6, 13.4, "poly", 0.5)
    M.D(58.8, 59.4, 5.2, 12.8, "8a8a98", 0.45)
    M.R(0, 27, 3.8, 6.1, "gunmetal", 0.8) -- the thick barrel, into the drum
    M.D(0.8, 27, 3.85, 4.3, "b4c0d0", 0.5)
    M.R(16.8, 19.4, 5.8, 11.8, "poly", 0.5) -- the vertical foregrip
    for v = 7.2, 11, 1.3 do M.L({ 17, v, 19.2, v }, 0.3, "000000", 0.4) end
    M.P({ 31.2, 2.4, 36, 2.4, 41, 2.6, 42.4, 4.6, 42.2, 9.4, 31.2, 9.8 }, "poly") -- the body behind the drum
    -- the drum seen from the side is a rounded block (its axis runs along the barrel): ribbed, a plate on it
    M.R(25.4, 33.8, 2.4, 13.0, "black", 1.6)
    for v = 4.2, 12, 1.6 do M.L({ 26, v, 33.2, v }, 0.3, "7c7c88", 0.45) end
    M.R(27.4, 31.8, 6.0, 9.6, "steel", 0.5)
    M.D(27.8, 31.4, 6.3, 6.8, "c6d0d8", 0.5)
    M.P({ 23.4, 3.8, 23.8, 0.0, 25.2, 0.0, 25.6, 3.8 }, "steel") -- front sight
    M.P({ 32.4, 2.8, 33.0, 0.0, 34.4, 0.0, 35.0, 2.8 }, "steel") -- rear sight
    M.grip(37.0, 41.8, 8.0, 38.2, 42.4, 14.2, "poly")
    for v = 10, 13.6, 1.2 do M.L({ 38.2 + (v - 10) * 0.2, v, 41.4 + (v - 10) * 0.2, v }, 0.3, "000000", 0.4) end
    M.guard(33.4, 38.4, 9.4, 11.6)
    M.bore(0, 4.9)
end
-- USAS-12 (68): as the Zone has it, an AR-style body with a drum, a rail handguard and a long brake.
CUSTOM.usas12 = function(A)
    local M = measured(A, 68, 4.5)
    M.R(48.6, 66.4, 3.1, 7.3, "poly", 0.5) -- stock tube, from inside the receiver
    M.R(66, 68, 3.1, 12.4, "poly", 0.5)
    M.D(66.5, 67.1, 3.8, 11.8, "8a8a98", 0.45)
    -- the long muzzle device, slotted, on the barrel that runs through the handguard
    M.R(0, 8.4, 2.8, 6.2, "black", 0.6)
    for u = 1.2, 6.6, 1.4 do M.D(u, u + 0.5, 3.2, 5.8, "000000", 0.8) end
    M.D(0.4, 7.6, 2.9, 3.3, "8a8a98", 0.5)
    -- the rail handguard: top and bottom rails with their teeth, the vent holes between
    M.R(7.2, 27.8, 1.9, 7.6, "gunmetal", 0.5)
    for u = 8, 27, 0.9 do M.D(u, u + 0.45, 1.5, 2.1, "000000", 0.9); M.D(u, u + 0.45, 7.4, 8.0, "000000", 0.9) end
    for u = 9, 26, 2.0 do M.D(u, u + 0.9, 3.2, 4.2, "000000", 0.85); M.D(u, u + 0.9, 5.0, 6.0, "000000", 0.85) end
    -- the receiver and the lower, the drum (a round one) hanging in the magazine well
    M.R(26.8, 50.4, 1.6, 8.8, "gunmetal", 0.6)
    M.R(27.4, 48.6, 8.4, 13.6, "poly", 0.5)
    -- the drum: a tall rounded block, ribbed, with a base plate and a bright edge
    M.R(28.2, 36.4, 8.4, 20.9, "black", 1.8)
    for v = 10.6, 19.6, 1.8 do M.L({ 28.8, v, 35.8, v }, 0.3, "7c7c88", 0.45) end
    M.R(28.6, 36.0, 19.6, 20.9, "steel", 0.5)
    M.D(29.2, 29.7, 9.2, 19.2, "9a9aa8", 0.4)
    M.grip(43.0, 47.6, 12.4, 45.0, 49.2, 18.6, "poly")
    for v = 14.2, 18, 1.2 do M.L({ 44.4 + (v - 14) * 0.4, v, 47.2 + (v - 14) * 0.4, v }, 0.3, "000000", 0.4) end
    M.guard(40, 44.6, 12.4, 15.0)
    M.D(36, 49, 3.0, 4.2, "000000", 0.6) -- ejection port
    M.P({ 8, 2.0, 8.4, 0.6, 9.8, 0.6, 10.2, 2.0 }, "steel") -- front sight
    M.P({ 37.6, 1.8, 38.2, 0.0, 41, 0.0, 41.8, 1.8 }, "steel") -- rear sight
    M.bore(0, 4.5)
end
-- (The AA-12 is not in the list for now: it has no reference picture to draw it from.)

-- ---------------------------------------------------------------- older rifles, snipers, machine guns (measured)
-- SKS (72): wood stock and handguard, the steel cover over the receiver, gas tube on the barrel.
CUSTOM.sks = function(A)
    local M = measured(A, 72, 2.5)
    M.P({ 16, 2.4, 33, 2.4, 33.4, 3.4, 51, 3.4, 52, 2.8, 54, 4.1, 66, 4.1, 68, 4.4, 72, 4.4, 72, 11.0, 70.4, 11.9, 62, 10.0, 56, 8.8,
        54, 7.5, 52, 6.6, 46, 6.6, 36, 6.0, 34, 5.2, 24, 5.0, 20, 4.4, 16, 3.8 }, "walnut")
    M.R(0, 15, 1.9, 3.1, "blued", 0.2) -- barrel
    M.P({ 1.4, 1.9, 1.8, 0.0, 2.8, 0.0, 3.2, 1.9 }, "blued") -- front sight
    M.R(13, 30, 0.6, 1.9, "steel", 0.2) -- gas tube
    M.R(28, 51, 0.6, 3.4, "steel", 0.4) -- receiver cover
    M.D(36, 44, 1.2, 2.4, "0b0b0c", 0.8)
    M.R(35.8, 40.4, 5.6, 8.5, "steel", 0.3) -- the magazine's floor plate and bayonet
    M.guard(44, 50, 6.6, 8.8)
    M.bore(0, 2.5)
end
-- Mosin (86): long wood stock with the handguard, bands, the bolt handle and its knob.
CUSTOM.mosin = function(A)
    local M = measured(A, 86, 2.4)
    M.P({ 5, 1.8, 8, 1.0, 26, 1.4, 30, 1.2, 38, 1.4, 52, 1.4, 58, 1.2, 62, 1.0, 63.4, 3.1, 66, 3.8, 70, 4.1, 74, 3.7, 78, 3.5, 82, 4.8,
        86, 6.2, 86, 10.7, 84, 14.5, 80, 13.5, 76, 12.4, 72, 11.1, 68, 9.7, 64, 7.9, 62, 7.3, 60, 9.3, 56, 9.3, 52, 8.3, 46, 6.6,
        40, 6.4, 36, 5.9, 30, 5.4, 26, 5.2, 20, 4.5, 8, 4.5, 5, 3.8 }, "wood")
    M.R(0, 8, 1.7, 3.1, "blued", 0.2) -- barrel
    M.P({ 1.4, 1.7, 1.8, 0.0, 2.8, 0.0, 3.2, 1.7 }, "blued") -- front sight
    M.R(18, 19.4, 0.9, 4.7, "steel", 0.1); M.R(26, 27.4, 0.9, 5.3, "steel", 0.1) -- the bands
    M.R(38, 54, 0.4, 3.2, "steel", 0.3) -- receiver
    M.R(49.4, 50.6, 1.4, 3.0, "steel", 0.2)
    M.P({ 48.6, 1.4, 48.4, 0.3, 50.4, 0.3, 50.6, 1.4 }, "steel") -- bolt knob
    M.guard(46, 53, 6.9, 8.6)
    M.bore(0, 2.4)
end
-- Lee-Enfield (80, no reference picture, from the real rifle): wood to the nose cap,
-- the magazine box under the receiver, the bolt knob.
CUSTOM.enfield = function(A)
    local M = measured(A, 80, 2.6)
    M.P({ 4, 2.0, 6, 1.4, 34, 1.4, 48, 1.4, 52, 1.0, 56, 1.0, 58, 3.2, 62, 4.0, 68, 3.8, 74, 4.4, 80, 5.6, 80, 10.6, 76, 12.8, 70, 11.6,
        64, 9.4, 58, 8.0, 54, 7.4, 48, 7.2, 36, 6.4, 20, 5.2, 8, 4.8, 4, 4.0 }, "wood")
    M.R(0, 5, 1.7, 3.2, "blued", 0.2) -- barrel and nose cap
    M.P({ 0.8, 1.7, 1.2, 0.2, 2.2, 0.2, 2.6, 1.7 }, "blued") -- front sight
    M.R(36, 54, 0.4, 2.8, "steel", 0.3) -- receiver
    M.R(40, 52, 0.0, 0.6, "steel", 0.1) -- rear sight
    M.R(37, 46, 6.0, 10.2, "steel", 0.4) -- the magazine box
    M.P({ 53.6, 1.6, 53.4, 0.4, 55.4, 0.4, 55.6, 1.6 }, "steel") -- bolt knob
    M.guard(47, 53.6, 7.0, 8.8)
    M.bore(0, 2.6)
end
-- SVDS (80): the slotted black handguard, a curved box magazine, the folded-out skeleton stock.
CUSTOM.svds = function(A)
    local M = measured(A, 80, 3.4)
    M.P({ 60, 6.2, 62, 6.2, 79, 10.8, 79, 12, 77.4, 12 }, "black") -- the lower stock bar
    M.R(61, 78, 3.2, 4.4, "black", 0.3)
    M.R(63, 76, 1.9, 3.8, "black", 0.5) -- cheek piece
    M.R(78, 80, 2.9, 12, "black", 0.5) -- butt
    M.R(0, 16, 2.7, 4.3, "blued", 0.2) -- barrel
    M.R(0, 2.8, 2.4, 4.5, "black", 0.4) -- flash hider
    M.P({ 2.4, 2.4, 2.8, 0.0, 3.8, 0.0, 4.2, 2.4 }, "blued") -- front sight
    M.R(15, 35, 1.1, 5.4, "black", 0.6) -- handguard
    for u = 17, 31, 3.4 do M.D(u, u + 2.4, 3.0, 3.8, "5c5c64", 0.45) end
    M.P({ 34, 1.5, 36, 0.8, 40, 0.5, 42, 1.3, 60, 1.3, 61, 2.2, 61, 5.6, 34, 5.6 }, "black") -- receiver
    M.mag(45.8, 49.8, 5.6, 43.4, 48.4, 12.8, "black", 4)
    M.guard(50.4, 57.4, 5.6, 9.6)
    M.grip(57.2, 61, 5.6, 58, 62, 12.8, "black")
    M.D(37, 42, 1.2, 2.6, "0b0b0c", 0.5)
    M.bore(0, 3.4)
end
-- SV-98 (84): the green thumbhole stock with its slots, the long barrel, the scope.
CUSTOM.sv98 = function(A)
    local M = measured(A, 84, 8.25)
    M.R(0, 40, 7.4, 9.1, "blued", 0.2) -- barrel
    M.R(0, 6, 5.8, 9.6, "black", 0.5) -- muzzle brake
    M.R(1.4, 2.8, 4.6, 6.2, "black", 0.2) -- front sight
    M.P({ 29, 9.4, 40, 9.0, 52, 8.6, 58, 8.8, 62, 9.1, 84, 9.6, 84, 17.9, 72, 18.4, 62, 18.4, 60, 14.2, 56, 14.5, 52, 14.0,
        50, 13.8, 48, 12.8, 36, 12.5, 32, 11.9, 29, 11.1 }, "teal")
    M.H({ 63, 11.0, 69, 10.6, 70, 12.4, 68, 14.8, 63.4, 14.6, 61.6, 12.8 }) -- thumbhole
    M.H({ 33, 9.8, 42, 9.8, 42, 10.9, 33, 10.9 }); M.H({ 44, 9.8, 50, 9.8, 50, 11.0, 44, 11.0 }) -- fore-end slots
    M.D(82, 84, 9, 17.5, "0b0b0c", 0.65) -- butt pad
    M.R(40, 62, 6.6, 9.4, "black", 0.5) -- receiver
    M.R(41, 62, 2.0, 5.2, "black", 0.9) -- scope
    M.R(38.4, 42.6, 1.4, 5.8, "black", 0.6); M.R(60, 63.4, 1.8, 5.4, "black", 0.5)
    M.R(49, 51.6, 0.3, 2.2, "black", 0.3)
    M.R(44, 47, 5.2, 7.2, "black", 0.2); M.R(54, 57, 5.2, 7.2, "black", 0.2) -- mounts
    M.D(38.4, 39, 2.0, 5.2, "6fa7bf", 0.8)
    M.bore(0, 8.25)
end
-- Remington 700 (78): dark textured wood stock, the box magazine, a big scope.
CUSTOM.remington700 = function(A)
    local M = measured(A, 78, 7.0)
    M.R(0, 22, 6.2, 7.8, "blued", 0.2) -- barrel
    M.R(0, 3, 5.9, 8.1, "black", 0.4) -- muzzle device
    M.P({ 19, 7.4, 30, 7.6, 42, 8.0, 54, 8.6, 58, 8.4, 60, 8.4, 78, 8.6, 78, 18.6, 76, 18.4, 72, 17.8, 68, 15.7, 64, 14.3, 62, 13.8,
        58, 15.6, 56, 12.1, 54, 11.0, 44, 10.2, 30, 10.0, 24, 10.4, 19, 9.7 }, "walnut")
    M.R(30, 54, 6.2, 9.0, "blued", 0.4) -- receiver
    M.R(44, 50.4, 10.0, 14.6, "black", 0.5) -- magazine box
    M.guard(50.4, 57, 10.4, 13.6)
    M.P({ 53, 6.8, 53.4, 6.0, 55.6, 6.4, 56, 7.4 }, "steel") -- bolt handle
    M.P({ 29, 1.5, 31, 1.3, 38, 2.2, 54, 2.4, 56, 2.6, 56, 4.6, 54, 4.8, 38, 4.8, 31, 4.6, 29, 4.3 }, "black") -- scope
    M.R(44.5, 47, 0.0, 2.2, "black", 0.3)
    M.R(33, 36, 4.6, 6.4, "black", 0.2); M.R(48, 51, 4.8, 6.6, "black", 0.2) -- mounts
    M.D(29.2, 29.8, 2.0, 4.0, "6fa7bf", 0.8)
    M.bore(0, 7.0)
end
-- L96A1 (82): the green skeleton stock with its thumbhole, a heavy barrel and brake, the scope
-- between two flip-up sight arms.
CUSTOM.l96 = function(A)
    local M = measured(A, 82, 9.4)
    M.R(0, 40, 8.4, 10.4, "blued", 0.2) -- barrel
    M.R(0, 4.4, 8.2, 10.4, "black", 0.4)
    M.R(4.4, 8.0, 6.6, 10.8, "black", 0.4) -- brake / front post
    M.P({ 28, 10.4, 40, 10.0, 46, 9.8, 56, 9.2, 62, 10.4, 70, 9.3, 80, 9.8, 82, 12, 82, 19.4, 70, 16.6, 66, 18.8, 62, 19.9, 60, 19.7,
        56, 16.3, 54, 15.2, 52, 17.4, 48, 16.8, 46, 14.3, 42, 13.2, 38, 12.9, 34, 12.9, 30, 13.8 }, "od")
    M.H({ 56.6, 13.4, 62, 13.0, 63, 16.4, 58, 16.9, 56.6, 15.4 })
    M.R(40, 58, 7.8, 11.2, "black", 0.4) -- receiver
    M.R(42.4, 60, 4.4, 7.4, "black", 1.0) -- scope
    M.R(40.6, 44.4, 4.0, 7.8, "black", 0.5); M.R(58, 62, 4.2, 7.6, "black", 0.5)
    M.L({ 40.6, 0, 40.6, 5.0 }, 0.5, "0b0b0c", 1); M.L({ 62.6, 0, 62.6, 5.0 }, 0.5, "0b0b0c", 1) -- the sight arms
    M.L({ 40.6, 0, 44, 0 }, 0.5, "0b0b0c", 1); M.L({ 59.4, 0, 62.6, 0 }, 0.5, "0b0b0c", 1)
    M.D(42, 42.6, 4.6, 7.2, "6fa7bf", 0.8)
    M.bore(0, 9.4)
end
-- Barrett M98B (86): a skeleton frame, the scope on its rail, the big magazine, the pistol grip.
CUSTOM.m98b = function(A)
    local M = measured(A, 86, 7.65)
    local DARK = "0b0b0c"
    -- the skeleton stock frame: the monopod leg behind everything, the frame with its two openings,
    -- the vertical posts between them, the cheek slab on top, the butt pad
    M.R(78.6, 80.2, 11.6, 18.2, "black", 0.2) -- monopod leg
    M.R(77.6, 81.2, 17.6, 18.5, "black", 0.2)
    M.P({ 66, 5.4, 82.4, 5.4, 82.4, 12.0, 80.6, 12.0, 76, 11.2, 70.4, 10.9, 66.4, 9.2 }, "black")
    M.H({ 66.8, 7.0, 72.4, 7.0, 72.4, 8.8, 67.6, 8.9 })
    M.H({ 73.6, 7.6, 79.0, 7.6, 79.0, 9.9, 74.2, 10.0, 73.6, 9.4 })
    M.R(72.2, 81.4, 4.8, 6.6, "black", 0.4) -- cheek slab
    M.R(82.2, 85.6, 5.0, 15.6, "black", 0.5) -- butt pad
    M.D(82.6, 83.2, 6, 14.6, "3a3a3e", 0.6)
    M.P({ 78.2, 8.3, 80.6, 8.0, 80.8, 10.8, 78.6, 10.8 }, "tan") -- cheek-height knob
    -- barrel and muzzle brake
    M.R(3.5, 36, 7.1, 8.3, "blued", 0.2)
    M.R(0, 3.8, 6.6, 8.7, "black", 0.4)
    for _, u in ipairs({ 1.0, 2.0, 3.0 }) do M.L({ u, 6.8, u, 8.5 }, 0.3, DARK, 0.8) end
    M.P({ 30.4, 8.4, 32.6, 8.0, 33.2, 9.6, 31.2, 10.8, 30.2, 10.2 }, "tan") -- a tan grip on the fore-end's front
    -- the fore-end: top and bottom rails, the slots
    M.P({ 31.4, 8.2, 33, 6.0, 35, 5.3, 52, 5.3, 52, 9.4, 36, 9.4, 34, 9.0 }, "black")
    for u = 35.5, 51, 1.0 do M.D(u, u + 0.5, 4.9, 5.4, "2c2c31", 0.9) end
    for u = 35.5, 43, 1.0 do M.D(u, u + 0.5, 9.3, 9.8, "2c2c31", 0.9) end
    for u = 36, 46, 5 do M.D(u, u + 3.6, 6.4, 7.2, "000000", 0.45) end
    -- the upper receiver with its rail and the bright ejection port; the long rail back to the stock
    M.R(52, 72.6, 5.3, 9.6, "black", 0.3)
    for u = 52.5, 71.5, 1.0 do M.D(u, u + 0.5, 4.9, 5.4, "2c2c31", 0.9) end
    M.D(47.5, 52.6, 6.2, 7.3, "9a9aa0", 0.85)
    M.L({ 54, 7.6, 71, 7.6 }, 0.3, "000000", 0.45)
    -- the lower receiver and magazine well, the trigger guard, the grip
    M.P({ 51.6, 9.4, 66.0, 9.4, 66.2, 12.4, 61.0, 12.8, 61.0, 15.3, 51.8, 15.3 }, "black")
    M.D(52.2, 60.6, 14.0, 15.1, "1c1c20", 0.8)
    M.D(52.6, 58, 10.2, 12.0, "000000", 0.35)
    M.guard(58.8, 64.6, 12.4, 15.0)
    M.grip(64.4, 68.2, 11.4, 66.8, 70.6, 18.5, "black")
    for v = 14.2, 17.4, 1.2 do M.L({ 65.2, v, 66.6, v }, 0.3, "000000", 0.5) end
    -- the scope: front bell, tube, eyepiece, turret, two mounts
    M.R(44, 63.6, 1.5, 4.6, "black", 1.0)
    M.R(40, 44.4, 0.6, 5.0, "black", 0.6)
    M.R(63.2, 66.4, 1.0, 5.0, "black", 0.6)
    M.R(53.8, 56.4, 0.1, 1.8, "black", 0.3)
    M.R(51.8, 53.6, 4.5, 5.4, "black", 0.2); M.R(56.6, 58.4, 4.5, 5.4, "black", 0.2)
    M.D(40, 40.7, 1.2, 4.4, "6fa7bf", 0.8)
    M.bore(0, 7.65)
end
-- PKM (84): the thumbhole wood stock, the ammo box on the feed, the tall bipod folded down.
CUSTOM.pkm = function(A)
    local M = measured(A, 84, 4.65)
    local DARK = "0b0b0c"
    -- the bipod: the telescoping leg with its collar and foot, down from the gas tube
    M.R(20.6, 22.2, 7.2, 22.6, "black", 0.3)
    M.R(20.2, 22.6, 12.2, 13.2, "steel", 0.2) -- the leg's collar
    M.R(19.2, 23.6, 22.4, 23.4, "black", 0.3) -- foot
    -- barrel, flash hider, the caged front sight on its block
    M.R(0, 40, 4.0, 5.4, "black", 0.3)
    M.R(0, 3.4, 3.5, 6.0, "black", 0.4)
    M.L({ 1.2, 3.7, 1.2, 5.8 }, 0.3, "5c5c64", 0.6); M.L({ 2.2, 3.7, 2.2, 5.8 }, 0.3, "5c5c64", 0.6)
    M.P({ 3.2, 4.0, 3.5, 1.4, 4.0, 0.0, 5.3, 0.0, 5.8, 1.4, 6.1, 4.0 }, "black")
    M.H({ 4.1, 3.2, 4.3, 1.8, 5.0, 1.8, 5.2, 3.2 })
    -- the gas block and the gas tube with its piston housing under the barrel
    M.P({ 15.4, 5.2, 16.2, 5.2, 19.4, 5.2, 19.6, 8.2, 16.2, 8.4, 15.4, 7.4 }, "black")
    M.R(19, 37, 5.8, 7.4, "black", 0.3)
    M.L({ 20.5, 6.1, 36, 6.1 }, 0.3, "5c5c64", 0.4)
    -- the vented barrel shroud ahead of the receiver, with its upper wooden handguard
    M.R(26, 40.4, 3.4, 8.2, "black", 0.5)
    for u = 27.2, 38.8, 1.8 do M.D(u, u + 0.9, 4.6, 5.4, "000000", 0.6); M.D(u, u + 0.9, 6.4, 7.2, "000000", 0.6) end
    M.R(38.2, 43.6, 0.9, 2.5, "wood", 0.4)
    -- the receiver: feed cover with its seam and hinge, the rear sight, the belt slot
    M.P({ 40, 3.0, 41.4, 1.6, 44, 1.2, 50, 1.2, 50.4, 0.3, 53.8, 0.3, 54.2, 1.6, 58, 1.8, 60, 1.8, 61.4, 2.8, 62, 5.4, 62, 8.0, 40, 8.4 }, "blued")
    M.L({ 43.4, 2.8, 58.6, 2.8 }, 0.35, DARK, 0.6)
    M.L({ 43.4, 5.6, 61, 5.6 }, 0.35, DARK, 0.45)
    M.D(41.8, 45.4, 4.2, 6.4, "000000", 0.65) -- where the belt enters
    M.D(51.2, 52.6, 0.7, 1.4, "000000", 0.9) -- rear sight hole
    M.D(46, 56, 6.4, 7.4, "000000", 0.4) -- ejection port
    M.D(58.4, 60.2, 3.6, 5.0, "3a3a3e", 0.6)
    -- the ammo box hanging on the feed, with its latch
    M.R(42, 48.6, 8.0, 19.6, "od", 0.5)
    M.D(43, 47.6, 8.6, 9.6, "2c3222", 0.8)
    M.D(43.4, 47.2, 12.6, 15.0, "3a4630", 0.55)
    -- trigger guard and grip
    M.guard(51.2, 57.2, 8.0, 9.8)
    M.grip(57.2, 61.8, 8.0, 59.4, 63.4, 15.4, "wood")
    -- the thumbhole stock: the top bar, the hole, the lower bar that falls from the wrist, the butt plate
    M.P({ 61.8, 4.4, 69, 4.4, 70.4, 3.7, 82, 3.2, 83.2, 3.0, 84, 3.6, 84, 8, 83.4, 12.2, 81, 12.2, 76, 11.4, 72.6, 12.4,
        70, 11.0, 66.6, 8.6, 64, 8.0, 61.8, 8.0 }, "wood")
    M.H({ 70.6, 5.6, 80.6, 5.3, 81.6, 6.0, 81.4, 7.8, 76, 8.0, 72.2, 7.4 })
    M.R(82.6, 84.2, 2.8, 12.2, "black", 0.5)
    M.bore(0, 4.65)
end
-- PKP (84): the black polymer thumbhole stock, the thick shrouded barrel, ammo box, carry handle.
CUSTOM.pkp = function(A)
    local M = measured(A, 84, 4.85)
    local DARK = "0b0b0c"
    -- the thick barrel with its cooling slots, the flash hider
    M.R(0, 40, 3.9, 5.8, "black", 0.3)
    M.R(0, 3.2, 3.6, 6.2, "black", 0.4)
    M.L({ 1.2, 3.8, 1.2, 5.9 }, 0.3, "5c5c64", 0.6)
    for u = 8, 24, 2.0 do M.D(u, u + 0.9, 4.5, 5.2, "000000", 0.45) end
    -- the front sight: the tall hooded post on the block that is also the gas block
    M.R(2.6, 5.2, 5.6, 8.3, "black", 0.4)
    M.P({ 3.2, 4.0, 3.4, 0.0, 4.6, 0.0, 4.8, 4.0 }, "black")
    M.D(3.6, 4.4, 0.6, 1.8, "3a3a3e", 0.8)
    -- the gas tube under the barrel, with its bumps
    M.R(5, 37, 6.0, 7.6, "black", 0.3)
    M.R(8.4, 13.8, 5.8, 7.9, "black", 0.4)
    M.R(17.2, 18.6, 6.4, 7.9, "black", 0.3); M.R(22, 23.6, 6.4, 7.9, "black", 0.3)
    -- the carry handle: a bar rising off the barrel, along the top, down again, with its stay
    M.L({ 19.2, 4.0, 25.4, 1.1, 36.4, 1.1, 36.8, 4.0 }, 0.75, DARK, 1)
    M.L({ 27.6, 1.1, 27.6, 3.9 }, 0.7, DARK, 1)
    M.R(34.6, 37.6, 3.2, 5.0, "black", 0.3) -- the rear foot on the shroud
    -- the receiver: feed cover with its hinge bumps, the dust cover's sloped back, panel lines
    M.P({ 38.6, 3.4, 40.4, 2.0, 44, 1.2, 50, 0.8, 51, 0.1, 54, 0.1, 55, 0.9, 59, 1.0, 60.6, 2.4, 61.6, 4.4, 62, 8.0, 38.6, 8.0 }, "black")
    M.L({ 42, 3.0, 60, 3.0 }, 0.35, "3a3a3e", 0.7)
    M.L({ 42, 5.6, 58, 5.6 }, 0.35, "3a3a3e", 0.6)
    M.D(50, 57, 3.6, 5.2, "000000", 0.5) -- ejection port
    M.D(52, 53.4, 0.4, 1.1, "6a6a70", 0.7)
    -- the belt entering from the box: a few copper-tipped rounds
    for i, v in ipairs({ 2.4, 3.8, 5.2, 6.6 }) do M.D(38.8 + (i % 2) * 1.8, 40.2 + (i % 2) * 1.8, v, v + 0.7, "c4742a", 0.9) end
    -- the ammo box with its latch
    M.R(40.4, 46.6, 8.0, 20.3, "od", 0.5)
    M.D(41.4, 45.6, 8.6, 9.6, "2c3222", 0.8)
    M.D(41.8, 45.4, 12.2, 15.0, "3a4630", 0.55)
    -- trigger guard and grip
    M.guard(50.8, 56.8, 8.0, 9.8)
    M.grip(56, 61, 8.0, 57.8, 62.2, 16.2, "black")
    -- the thumbhole stock: top bar, the hole with its slanted front, the lower bar, the butt plate with its bump
    M.P({ 61.6, 4.6, 67, 4.6, 68.4, 3.6, 82, 3.0, 83, 2.2, 84, 3.0, 84, 11.3, 80, 11.6, 72, 11.8, 70, 11.0, 66, 8.2, 61.6, 8.0 }, "black")
    M.H({ 70.6, 5.4, 78.4, 5.2, 79.4, 6.0, 79.2, 7.8, 73, 7.8, 70.4, 7.4 })
    M.D(81.8, 82.4, 3.4, 11.0, "3a3a3e", 0.6)
    M.bore(0, 4.85)
end
-- M249 (73): pale desert polymer, the brass-coloured box, the slim barrel with its sight post.
CUSTOM.m249 = function(A)
    local M = measured(A, 73, 5.05)
    -- the stock: the swan-neck dip behind the receiver, the butt plate and its screw
    M.P({ 55, 4.6, 56, 4.2, 57.4, 4.6, 59, 5.6, 61, 6.2, 63, 6.4, 66, 6.3, 69, 5.8, 71, 5.2, 72, 4.9, 73, 4.9, 73, 13.4, 72, 13.8,
        70, 12.4, 68, 10.5, 66, 10.2, 62, 10.2, 58, 9.8, 55, 9.8 }, "sand")
    M.R(71.8, 73.2, 4.8, 13.6, "black", 0.4)
    M.D(69.4, 70.1, 6.9, 7.6, "000000", 0.8)
    -- barrel, flash hider, the gas block with the front sight post (and its ring) and the folded bipod leg
    M.R(0.6, 16, 4.1, 5.9, "black", 0.2)
    M.R(0, 1.2, 3.8, 6.2, "black", 0.3)
    M.R(12, 17.6, 4.0, 8.0, "black", 0.4)
    M.P({ 13.4, 4.2, 13.8, 0.0, 15.2, 0.0, 15.6, 4.2 }, "black")
    M.D(14.0, 14.9, 1.8, 2.6, "b3a784", 0.9) -- the ring of the sight
    M.P({ 15.4, 7.6, 17.2, 7.6, 17.4, 11.2, 16.6, 11.4 }, "black")
    -- the sand handguard: its vent holes, the heat-shield bracket, the lower panel and its highlight
    M.P({ 17.8, 4.4, 20, 4.2, 34, 4.2, 35, 4.8, 35, 9.8, 24, 9.8, 22, 9.0, 20, 8.6, 17.8, 7.4 }, "sand")
    M.D(18.8, 20.2, 4.6, 5.6, "000000", 0.75); M.D(18.8, 20.2, 6.8, 7.8, "000000", 0.75)
    M.D(21.0, 22.8, 8.0, 9.4, "5a4630", 0.8)
    M.L({ 27, 4.6, 27.4, 5.8, 32, 9.0 }, 0.6, "2a2a2e", 0.9)
    M.L({ 20, 6.0, 33, 6.0 }, 0.35, "6a5d44", 0.7)
    M.D(24, 33, 8.2, 9.0, "f4ecd2", 0.5)
    -- the top rail along the feed tray cover
    M.R(18, 52, 2.7, 4.2, "black", 0.2)
    for u = 19, 51, 1.2 do M.D(u, u + 0.5, 2.5, 3.0, "000000", 0.7) end
    -- the receiver: the black feed tray cover, grooves, the rear sight with its hole, rivets
    M.P({ 34, 3.6, 36, 3.4, 52, 3.4, 54, 4.4, 55, 5.0, 55, 10.0, 34, 10.3 }, "sand")
    M.R(40, 50, 4.4, 6.4, "black", 0.3)
    M.L({ 36, 7.6, 54, 7.6 }, 0.35, "6a5d44", 0.7); M.L({ 36, 9.0, 54, 9.0 }, 0.35, "6a5d44", 0.7)
    M.P({ 48.6, 3.4, 49.4, 2.2, 52.6, 2.2, 53.2, 3.4 }, "black")
    M.D(50.2, 51.4, 2.5, 3.1, "b3a784", 0.9)
    for _, v in ipairs({ 5.8, 6.8, 7.8 }) do M.D(55.2, 55.8, v, v + 0.6, "000000", 0.85) end
    -- the ammo box with its highlight
    M.R(36, 41.2, 10.0, 18.4, "brass", 0.6)
    M.D(36.6, 40.6, 12.0, 13.4, "fff6b0", 0.55)
    -- the trigger group: black housing, guard, trigger, the sand grip
    M.R(44.4, 55, 9.6, 11.0, "black", 0.3)
    M.guard(42.4, 47.4, 10.4, 13.2)
    M.grip(47.4, 52.2, 10.6, 49.6, 53.4, 18.0, "sand")
    M.bore(0, 5.05)
end
-- M60 (78): the black body with the perforated handguard, the grip housing and the big butt.
CUSTOM.m60 = function(A)
    local M = measured(A, 78, 8.0)
    local DARK = "0b0b0c"
    -- the barrel and its slotted flash hider (a bright slot shows through)
    M.R(0, 26, 7.3, 8.7, "black", 0.2)
    M.R(0, 5.4, 7.1, 9.0, "black", 0.4)
    M.D(0.6, 4.8, 7.8, 8.3, "d0d0d4", 0.65)
    M.L({ 1.8, 7.2, 1.8, 8.9 }, 0.3, DARK, 0.8); M.L({ 3.2, 7.2, 3.2, 8.9 }, 0.3, DARK, 0.8)
    -- the A-frame front sight
    M.P({ 6.4, 7.3, 7.0, 2.5, 7.7, 2.5, 9.6, 7.3 }, "black")
    M.L({ 7.4, 3.2, 8.7, 6.8 }, 0.35, "5c5c64", 0.6)
    -- the gas cylinder under the barrel with its row of vent holes, the bipod mount
    M.R(4.2, 25, 8.8, 11.2, "black", 0.5)
    for u = 6, 23.4, 1.8 do M.D(u, u + 0.9, 9.6, 10.5, "000000", 0.7) end
    for u = 6.4, 24, 1.8 do M.D(u, u + 0.7, 7.6, 8.2, "000000", 0.6) end -- vents along the barrel
    M.R(22.4, 24.6, 9.4, 12.6, "black", 0.3)
    -- the long handguard: ribbed top, vent slots, the receiver front behind it
    M.R(25.6, 44.6, 6.3, 12.8, "black", 0.5)
    for u = 26.4, 43.8, 1.1 do M.L({ u, 6.6, u, 7.5 }, 0.3, "5c5c64", 0.5) end
    for u = 27, 43, 2.4 do M.D(u, u + 1.4, 9.4, 10.6, "000000", 0.6) end
    -- receiver and stock in one body: the raised feed cover, the long flat top, the stepped butt
    M.P({ 44, 6.6, 46, 5.5, 50, 5.1, 52, 4.7, 58, 4.7, 60, 5.0, 62, 5.3, 72, 5.3, 73, 5.0, 75, 4.7, 77, 4.3, 78, 4.5, 78, 15.4, 74, 15.2,
        72, 14.2, 70, 12.6, 68, 11.6, 66, 11.4, 60, 11.3, 58, 12.6, 56, 12.8, 44, 12.8 }, "black")
    M.L({ 46, 7.0, 76, 7.0 }, 0.35, "3a3a3e", 0.5)
    M.L({ 60, 9.0, 73, 9.0 }, 0.35, "3a3a3e", 0.45)
    M.D(49, 61.5, 11.2, 11.8, "d8d8dc", 0.85) -- the bright slot under the receiver
    M.D(48, 58, 7.6, 8.8, "000000", 0.4) -- the feed tray
    -- the tall rear sight leaf and its ladder
    M.R(45.2, 46.4, 0.4, 5.4, "black", 0.2)
    for v = 1.2, 4.2, 1.0 do M.D(44.8, 46.8, v, v + 0.35, "5c5c64", 0.8) end
    -- trigger housing, grip, the grip's front bar
    M.R(47.4, 56.6, 12.7, 15.6, "black", 0.5)
    M.grip(51.4, 56.2, 15.4, 53.6, 58.2, 18.4, "black")
    M.guard(47.6, 52, 15.4, 17.2)
    M.D(77, 77.8, 5.0, 15.0, "3a3a3e", 0.6) -- butt plate
    M.bore(0, 8.0)
end
-- (The OTs-12 Tiss and the AK-9 are not in the list for now: no reference pictures.)

local function sideShapes(s, tag)
    local S, A = shapeList()
    local own = CUSTOM[s.custom or tag]
    if own then -- a gun with its own measured outline
        own(A, s)
        return S
    end
    local rect, poly, d, l = A.rect, A.poly, A.d, A.l
    local x = BUTT
    local furn = s.furn or "black"
    local DARK = "0b0b0c"

    -- stock
    local st = s.stock
    if s.bullpup then
        poly(bevel(x - 3, 45.5, 3, 8.8, 0.9), furn) -- butt pad
        d(x - 0.8, 46.2, 0.8, 7.4, DARK, 0.6)
        x = x - 2.5
    elseif st then
        local L, c = st.len, st.col or furn
        if st.kind == "solid" then -- polymer slab: straight top, the underside drops to the butt
            local p = { x - L, 46.0, x - 1, 45.8, x, 46.7, x, 54.3, x - 1, 55.1 }
            curve(p, x - 1, 55.1, x - L * 0.5, 52.6, x - L, 50.0)
            poly(p, c)
            d(x - 1, 46.4, 1, 8.2, DARK, 0.7) -- butt plate
        elseif st.kind == "wood" then -- Kalashnikov wood: a drop to the butt, a curved underside
            local p = { x - L, 46.0, x - 1.2, 47.9, x, 48.8, x, 55.6, x - 1, 56.6 }
            curve(p, x - 1, 56.6, x - L * 0.45, 53.6, x - L, 50.0)
            poly(p, c)
            d(x - 1, 48.8, 1, 7.2, DARK, 0.7)
            l({ x - L + 2, 47.0, x - 3, 49.4 }, 0.35, "000000", 0.25) -- grain
        elseif st.kind == "thumb" then -- skeleton stock with a thumbhole (SVD, PKM, VSS)
            local p = { x - L, 46.0, x - 1, 45.8, x, 46.6, x, 54.6, x - 1, 55.3, x - L * 0.42, 54.7 }
            curve(p, x - L * 0.42, 54.7, x - L * 0.47, 51.0, x - L * 0.56, 50.5, 4)
            curve(p, x - L * 0.56, 50.5, x - L * 0.85, 50.2, x - L, 51.0, 4)
            poly(p, c)
            local hp = { x - L * 0.66, 48.2 }
            curve(hp, x - L * 0.66, 48.2, x - L * 0.4, 47.4, x - L * 0.16, 47.9, 4)
            hp[#hp + 1], hp[#hp + 2] = x - L * 0.14, 51.6
            curve(hp, x - L * 0.14, 51.6, x - L * 0.2, 52.6, x - L * 0.32, 52.4, 3)
            curve(hp, x - L * 0.32, 52.4, x - L * 0.42, 49.4, x - L * 0.66, 49.6, 4)
            A.hole(hp)
            d(x - 1, 46.4, 1, 8.2, DARK, 0.7)
        elseif st.kind == "fold" then -- skeleton / folding stock: a frame of tubes
            poly(bevel(x - L, 46.3, L, 1.4, 0.6), c)
            poly({ x - L, 49.4, x - L + 1.6, 49.4, x - 0.6, 53.4, x - 0.6, 55 }, c)
            poly(bevel(x - 1.8, 45.9, 1.8, 9.3, 0.7), c)
        elseif st.kind == "tube" then -- buffer tube and an angled block stock
            poly(bevel(x - L, 46.8, L - 6, 2.2, 0.6), "black")
            local p = { x - 8.5, 45.6, x - 0.6, 45.4, x, 46.2, x, 54.2, x - 0.8, 54.9, x - 5.2, 52.9 }
            curve(p, x - 5.2, 52.9, x - 7.6, 51.4, x - 8.5, 49.4, 3)
            poly(p, c)
            d(x - 7, 47.4, 5, 0.6, DARK, 0.5)
        elseif st.kind == "wire" then
            poly(bevel(x - L, 46.8, L, 1, 0.4), c)
            poly(bevel(x - L, 52.4, L, 1, 0.4), c)
            poly(bevel(x - 1.6, 46.8, 1.6, 6.6, 0.6), c)
        elseif st.kind == "wrist" then -- classic stock: comb, then a curve up into the slim wrist
            local p = { x - L, 46.2, x - 1, 45.8, x, 46.6, x, 54.6, x - 1, 55.4 }
            curve(p, x - 1, 55.4, x - L * 0.38, 53.8, x - L * 0.62, 50.8, 5)
            p[#p + 1], p[#p + 2] = x - L, 50.5
            poly(p, c)
            d(x - 1, 46.4, 1, 8.2, DARK, 0.7)
        end
        x = x - L
    end

    -- receiver (bevelled; Kalashnikovs: the dust cover and the rear sight block)
    local r = s.recv
    local rx = x - r.len
    local rh = (r.h or 6) * 0.78
    if s.ak and r.len >= 12 then
        poly({ rx, TOPY + 0.4, rx + 0.8, TOPY - 0.9, rx + 4.4, TOPY - 0.9, rx + 5, TOPY,
            rx + r.len - 1.6, TOPY, rx + r.len, TOPY + 1.4, rx + r.len, TOPY + rh, rx + 0.6, TOPY + rh, rx, TOPY + rh - 0.6 }, r.col or "blued")
        l({ rx + 5.4, TOPY + 0.5, rx + r.len - 1.8, TOPY + 0.5 }, 0.35, "000000", 0.35) -- dust cover edge
    else
        poly(bevel(rx, TOPY, r.len, rh, 0.8), r.col or "blued")
    end
    if r.len >= 8 then
        d(rx + r.len * 0.4, TOPY + 1.1, r.len * 0.28, 1.1, DARK, 0.85) -- ejection port
        l({ rx + r.len - 2.5, TOPY + 3.2, rx + r.len * 0.55, TOPY + 2.4 }, 0.5, DARK, 0.6) -- selector / seam
    end
    -- pistol grip (bullpups: forward, under the receiver's front half): a curved
    -- backstrap, a rounded bottom
    local bottom = TOPY + rh
    if s.grip ~= false then
        local gx = s.bullpup and (rx + r.len * 0.3) or (x - 3.5)
        local p = { gx - 3.5, bottom - 0.4, gx - 0.2, bottom - 0.4 }
        curve(p, gx - 0.2, bottom - 0.4, gx + 0.6, bottom + 3.4, gx + 2.4, bottom + 8.0, 5)
        curve(p, gx + 2.4, bottom + 8.0, gx + 2.0, bottom + 9.2, gx + 0.4, bottom + 9.0, 3)
        p[#p + 1], p[#p + 2] = gx - 1.0, bottom + 8.7
        curve(p, gx - 1.0, bottom + 8.7, gx - 2.0, bottom + 4.0, gx - 3.5, bottom - 0.4, 5)
        p[#p - 1], p[#p] = nil, nil -- the last point is the first: drop it
        poly(p, s.gripCol or furn)
        local tg = { gx - 3.4, bottom + 0.1 }
        curve(tg, gx - 3.4, bottom + 0.1, gx - 7, bottom + 0.2, gx - 6.4, bottom + 2.4, 4)
        curve(tg, gx - 6.4, bottom + 2.4, gx - 5.6, bottom + 3.6, gx - 2.8, bottom + 3.2, 4)
        l(tg, 0.6, OUTLINE, 1) -- trigger guard
        l({ gx - 4.4, bottom, gx - 4.8, bottom + 1.2, gx - 4.4, bottom + 2.2 }, 0.5, "3a3a3e", 1) -- trigger
    end
    -- magazine: under the receiver front (bullpups: behind the grip)
    local m = s.mag
    if m then
        local mx = s.bullpup and (x - 5) or (rx + 6.5)
        -- magazines are a big, readable part of a gun (about a quarter of its length on
        -- the reference pictures): the listed lengths are scaled up here
        local c, len = m.col or r.col or "blued", (m.len or 12) * 1.4
        local top = bottom - 0.3
        local mw = 4.6
        if m.kind == "curved" then
            local k = len * (m.curve or 0.45)
            -- a true arc: both edges are curves bending forward towards the bottom
            local p = { mx, top, mx - mw, top }
            curve(p, mx - mw, top, mx - mw - k * 0.12, top + len * 0.6, mx - mw - k, top + len, 8)
            curve(p, mx - mw - k, top + len, mx - mw * 0.5 - k, top + len + 1.2, mx - k + 0.4, top + len + 0.6, 3)
            curve(p, mx - k + 0.4, top + len + 0.6, mx + 0.2 - k * 0.1, top + len * 0.55, mx, top, 8)
            p[#p - 1], p[#p] = nil, nil
            poly(p, c)
            -- ribs following the arc (where the edges are at that height)
            for i = 1, 4 do
                local t = i / 5
                local off = k * t * t
                l({ mx - off * 0.85 - 0.3, top + len * t, mx - mw - off, top + len * t + 0.2 }, 0.35, DARK, 0.45)
            end
        elseif m.kind == "straight" then
            local k = len * 0.12
            local p = { mx, top, mx - mw, top, mx - mw - k, top + len - 0.8, mx - mw - k + 0.8, top + len,
                mx - k - 0.6, top + len, mx - k, top + len - 0.8 }
            poly(p, c)
            l({ mx - 0.9, top + 1, mx - 0.9 - k * 0.9, top + len - 1 }, 0.35, DARK, 0.4)
            d(mx - mw - k + 0.4, top + len - 1.2, mw - 0.6, 0.8, DARK, 0.5) -- base plate
        elseif m.kind == "drum" then
            poly({ mx - 1, top, mx - 8, top, mx - 10, top + 3.5, mx - 8, top + 8, mx - 1, top + 8, mx + 1, top + 3.5 }, c)
            d(mx - 6, top + 3, 3, 2, DARK, 0.5)
        elseif m.kind == "belt" then
            rect(mx - 9, top, 9, 7, c)
            d(mx - 8, top + 1, 7, 0.6, DARK, 0.5)
            if m.brass then -- the belt hanging into the gun
                rect(mx - 11.5, top, 2.2, 10, "brass")
                for yy = top + 1, top + 9, 1.4 do l({ mx - 11.5, yy, mx - 9.3, yy }, 0.3, "4a3610", 0.8) end
            end
        elseif m.kind == "top" then
            rect(rx + 2, TOPY - 2.6, r.len - 6, 2.6, c)
        end
    end
    x = rx

    -- handguard, gas tube
    local g = s.guard
    if g then
        local gh = (g.h or 5) * 0.78
        -- tapered towards the front, rounded ends
        local gx0 = x - g.len
        poly({ gx0 + 0.6, 46.5, x - 0.4, 46.2, x, 46.7, x, 46.2 + gh - 0.3, x - 0.6, 46.2 + gh,
            gx0 + 1.2, 46.2 + gh - 0.5, gx0, 46.2 + gh - 1.4, gx0, 47.2 }, g.col or furn)
        for i = 0, math.floor((g.len - 3) / 2.6) do d(x - g.len + 1.4 + i * 2.6, 46.9 + gh * 0.35, 1.1, 0.6, DARK, 0.45) end
        if s.gas then rect(x - g.len - 1, 44.7, g.len + 1, 1.3, "blued") end
        x = x - g.len
    end
    -- under-barrel helical magazine (Bizon)
    if m and m.kind == "helix" then
        rect(x, 50, (rx - x) + 4, 3.2, m.col or "black")
        for xx = x + 1, rx + 3, 1.5 do l({ xx, 50.2, xx + 0.8, 53 }, 0.3, "4a4a50", 0.5) end
    end

    -- barrels
    local b = s.barrel or 10
    if s.dbl then
        rect(x - b, 45.6, b, 1.5, "steel")
        rect(x - b, 47.1, b, 1.5, "steel")
    elseif b > 0 then
        rect(x - b, 46.8, b, s.thick and 2.2 or 1.4, s.barrelCol or "steel")
    end
    -- shotgun magazine tube and pump under the barrel
    if s.tube then rect(x - s.tube, 48.5, s.tube, 1.5, "steel") end
    if s.pump then
        rect(x - s.pump - 2, 47.9, s.pump, 3.2, s.pumpCol or furn)
        for i = 1, math.floor(s.pump / 1.6) - 1 do l({ x - s.pump - 2 + i * 1.6, 48.3, x - s.pump - 2 + i * 1.6, 50.7 }, 0.35, DARK, 0.5) end
    end
    -- old rifles: the wooden forend under the barrel
    if s.forend then rect(x - s.forend, 47.8, s.forend, 2.3, s.forendCol or furn) end
    -- front sight post near the muzzle (Kalashnikovs, SVD, PKM)
    if s.fsight and b >= 6 then rect(x - b + 1.8, 44.7, 1.3, 2.2, "blued") end
    x = x - b
    if s.sil then
        poly(bevel(x - s.sil, 45.6, s.sil, 3.8, 1.1), "black")
        d(x - s.sil + 1, 46.1, s.sil - 2, 0.5, "5a5a62", 0.5)
        x = x - s.sil
    elseif s.brake then -- a muzzle brake / flash hider: a short cone with slots
        poly({ x - 3.6, 46.0, x - 0.3, 46.4, x, 46.8, x, 48.0, x - 0.3, 48.4, x - 3.6, 48.8 }, "steel")
        l({ x - 1.2, 46.5, x - 1.2, 48.4 }, 0.35, DARK, 0.8)
        l({ x - 2.4, 46.3, x - 2.4, 48.6 }, 0.35, DARK, 0.8)
        x = x - 3.6
    end
    d(x - 0.2, 46.9, 0.5, 1.2, "000000", 0.9) -- the bore

    -- on top
    if s.sight == "scope" then
        local sx = rx + 1
        poly(bevel(sx, TOPY - 4, 14, 2.2, 0.6), "black")
        poly({ sx - 2.4, TOPY - 5.2, sx + 0.4, TOPY - 4.4, sx + 0.4, TOPY - 1.4, sx - 2.4, TOPY - 0.6 }, "black") -- objective bell
        poly({ sx + 13.4, TOPY - 4.4, sx + 15.6, TOPY - 4.9, sx + 15.6, TOPY - 1.1, sx + 13.4, TOPY - 1.6 }, "black") -- eyepiece
        poly(bevel(sx + 4.6, TOPY - 1.9, 2.4, 1.9, 0.4), "black")
        poly(bevel(sx + 9.4, TOPY - 1.9, 2.4, 1.9, 0.4), "black")
        d(sx - 2.1, TOPY - 4.4, 0.6, 3, "6fa7bf", 0.9) -- lens glint
        l({ sx + 6, TOPY - 4, sx + 6, TOPY - 5.2 }, 0.8, "222226", 1) -- turret
    elseif s.sight == "dot" then
        rect(rx + 3, TOPY - 2.6, 5, 2.6, "black")
        d(rx + 2.9, TOPY - 2.1, 0.5, 1.4, "6fa7bf", 0.8)
        rect(rx + 1, TOPY - 0.8, r.len - 2, 0.8, "black") -- rail
    elseif s.sight == "handle" then
        rect(rx + 2, TOPY - 3.4, r.len - 4, 1.6, r.col or "black")
        rect(rx + 3, TOPY - 1.8, 1.6, 1.8, r.col or "black")
        rect(rx + r.len - 4.6, TOPY - 1.8, 1.6, 1.8, r.col or "black")
    end
    if s.foregrip then -- vertical grip under the handguard (AUG)
        poly({ rx - 2, bottom - 0.5, rx + 0.4, bottom - 0.5, rx + 0.2, bottom + 6, rx - 2.2, bottom + 6 }, furn)
    end
    if s.bipod then
        local bx = s.bipodAt and (x + s.bipodAt) or (x + 6)
        poly({ bx, 48.4, bx + 0.8, 48.4, bx - 3, 57, bx - 3.8, 57 }, "black")
        poly({ bx + 1.6, 48.4, bx + 2.4, 48.4, bx + 5, 57, bx + 4.2, 57 }, "black")
    end
    return S
end

-- Pistols and revolvers (side view).
local function pistolShapes(s)
    local S, A = shapeList()
    local rect, poly, d, l = A.rect, A.poly, A.d, A.l
    local L, back = s.len or 16, 70
    local c = s.col or "black"
    local DARK = "0b0b0c"
    if s.revolver then
        rect(back - 7, 45.2, 7, 4.4, c)                   -- frame
        rect(back - 12, 45, 5, 5, c)                      -- cylinder
        for i = 1, 2 do l({ back - 12 + i * 1.7, 45.4, back - 12 + i * 1.7, 49.6 }, 0.35, DARK, 0.6) end
        rect(back - 12 - L, 45.4, L, 2.4, c)              -- barrel
        poly({ back - 2.6, 49.4, back + 0.6, 49.4, back + 3.4, 57, back + 0.2, 57.2 }, s.gripCol or "wood")
        l({ back - 7, 49.6, back - 8.6, 51.8, back - 5, 52 }, 0.55, OUTLINE, 1)
    else
        poly({ back - L, 45.6, back - L + 0.6, 45.2, back - 0.4, 45.2, back, 45.6, back, 48.6, back - L, 48.6 }, c) -- slide
        for i = 1, 3 do l({ back - 1 - i * 1, 45.5, back - 1 - i * 1, 48.2 }, 0.3, DARK, 0.6) end -- serrations
        d(back - L * 0.55, 45.8, L * 0.25, 0.9, DARK, 0.7) -- ejection port
        poly(bevel(back - L + 1.5, 48.6, L - 3.5, 1.6, 0.5), s.frame or c) -- frame / dust cover
        -- the grip: a beavertail at the top, a curved backstrap, a rounded bottom
        local g = { back - 4.6, 49.4, back - 0.6, 49.2, back + 0.6, 49.9 }
        curve(g, back + 0.6, 49.9, back + 0.4, 53, back + 2.4, 57.2, 5)
        curve(g, back + 2.4, 57.2, back + 1.8, 58.4, back + 0.2, 58.2, 3)
        g[#g + 1], g[#g + 2] = back - 1.8, 58.0
        curve(g, back - 1.8, 58.0, back - 2.6, 53.4, back - 4.6, 50.6, 5)
        poly(g, s.gripCol or s.frame or c)
        local tg = { back - 4.8, 50.3 }
        curve(tg, back - 4.8, 50.3, back - 8.2, 50.3, back - 7.4, 52.4, 4)
        curve(tg, back - 7.4, 52.4, back - 6.6, 53.0, back - 4.4, 52.6, 3)
        l(tg, 0.55, OUTLINE, 1) -- trigger guard
        l({ back - 5.8, 50.2, back - 6.2, 51.2, back - 5.8, 52 }, 0.45, "3a3a3e", 1)
        if s.sil then rect(back - L - s.sil, 45.3, s.sil, 3.2, "black") end
        d(back - L - (s.sil or 0) - 0.2, 46.2, 0.5, 1, "000000", 0.9)
    end
    return S
end

-- Top view (seen from above, butt up, muzzle down): from the same description.
local TX, TY, F = 44, 38, 0.55
local function topShapes(s)
    local S, A = shapeList()
    local rect, d = A.rect, A.d
    S.across = true -- shade left to right: the gun is seen from above
    local y = TY
    local furn = s.furn or "black"
    if s.pistol then
        local L = (s.len or 16) * F + 4
        rect(TX - 1.6, y + 4, 3.2, L, s.col or "black")
        if s.sil then rect(TX - 1.6, y + 4 + L, 3.2, s.sil * F, "black") end
        return S
    end
    local function seg(len, w, c) local h = math.max(1, len * F); rect(TX - w / 2, y, w, h, c); y = y + h end
    if s.bullpup then seg(3, 5, furn)
    elseif s.stock then
        local st = s.stock
        local h = st.len * F
        if st.kind == "fold" or st.kind == "wire" then
            rect(TX - 1.6, y, 0.9, h, st.col or furn); rect(TX + 0.7, y, 0.9, h, st.col or furn); rect(TX - 1.6, y, 3.2, 0.9, st.col or furn)
            y = y + h
        elseif st.kind == "tube" then
            rect(TX - 1.7, y, 3.4, 4, st.col or furn); rect(TX - 0.9, y + 4, 1.8, h - 4, "black"); y = y + h
        else seg(st.len, 3.4, st.col or furn) end
    end
    local ry = y
    seg(s.recv.len, (s.recv.h and s.recv.h > 6) and 5 or 4.4, s.recv.col or "blued")
    rect(TX + 2.2, ry + 2, 1.8, 1.4, "steel") -- charging / bolt handle
    if s.guard then seg(s.guard.len, 3.8, s.guard.col or furn) end
    local b = s.barrel or 10
    if s.forend then rect(TX - 1.6, y, 3.2, s.forend * F, s.forendCol or furn) end
    if b > 0 then seg(b, s.dbl and 3 or (s.thick and 2 or 1.4), s.barrelCol or "steel") end
    if s.sil then seg(s.sil, 3, "black") elseif s.brake then seg(2.8, 2.2, "steel") end
    d(TX - 0.5, y - 0.4, 1, 0.5, "000000", 0.8)
    if s.sight == "scope" then rect(TX - 1.3, ry - 1, 2.6, 9, "black") end
    if s.sight == "dot" then rect(TX - 1.3, ry + 1, 2.6, 3, "black") end
    if s.mag and s.mag.kind == "top" then rect(TX - 1.8, ry, 3.6, s.recv.len * F, s.mag.col or "tan") end
    return S
end

-- ---------------------------------------------------------------- drawing
local function shade(c)
    local set = COL[c] or COL.black
    return set[1], set[2], set[3]
end

-- filled polygon, concave ones too (LÖVE's polygon fill is for convex shapes)
local function fillPoly(pts)
    local ok, tris = pcall(love.math.triangulate, pts)
    if not ok then love.graphics.polygon("fill", pts) return end
    for _, t in ipairs(tris) do love.graphics.polygon("fill", t) end
end

-- a colour: a hex string or an {r, g, b} table
local function rgb(c)
    if type(c) == "table" then return c[1], c[2], c[3] end
    return hex(c)
end
local function mix(a, b, t)
    local ar, ag, ab = rgb(a)
    local br, bg, bb = rgb(b)
    return ar + (br - ar) * t, ag + (bg - ag) * t, ab + (bb - ab) * t
end
local function mixT(a, b, t) return { mix(a, b, t) } end

-- a shape's box (for its gradient)
local function bounds(sh)
    if sh[1] == "rect" then return sh[2], sh[3], sh[2] + sh[4], sh[3] + sh[5] end
    local p = sh[2]
    local x0, y0, x1, y1 = p[1], p[2], p[1], p[2]
    for i = 1, #p, 2 do
        x0, x1 = math.min(x0, p[i]), math.max(x1, p[i])
        y0, y1 = math.min(y0, p[i + 1]), math.max(y1, p[i + 1])
    end
    return x0, y0, x1, y1
end

local function solid(sh)
    if sh[1] == "rect" then love.graphics.rectangle("fill", sh[2], sh[3], sh[4], sh[5]) else fillPoly(sh[2]) end
end

-- Draws a shape list at the current transform (the caller scales it up 4x):
-- a thin dark outline, each part shaded with a gradient (light edge, mid, dark
-- edge: top to bottom in side views, left to right from above), then details.
local O = 0.32 -- outline width (a thick one makes slim guns look fat at 100 px)
local function drawShapes(S)
    local lg = love.graphics
    lg.setColor(hex(OUTLINE))
    for _, sh in ipairs(S) do
        if sh[1] == "rect" then
            lg.rectangle("fill", sh[2] - O, sh[3] - O, sh[4] + 2 * O, sh[5] + 2 * O)
        elseif sh[1] == "poly" then
            for _, o in ipairs({ { -O, 0 }, { O, 0 }, { 0, -O }, { 0, O }, { -O, -O }, { O, O }, { -O, O }, { O, -O } }) do
                lg.push(); lg.translate(o[1], o[2]); fillPoly(sh[2]); lg.pop()
            end
        end
    end
    -- Shading that follows each part's outline: a lit band along every edge that
    -- faces up (left, seen from above), a shadow band along every edge that faces
    -- down, a soft gradient in between, then a material texture (wood grain,
    -- worn-metal speckle). Stencil levels: 1 = in the part, 2 = not the shadow
    -- band, 3 = the body (not the lit band either).
    local E = 0.55
    local ex, ey = 0, E
    if S.across then ex, ey = E, 0 end
    local rng = love.math.newRandomGenerator(7)
    for _, sh in ipairs(S) do
        if sh[1] == "rect" or sh[1] == "poly" then
            local c = sh[#sh]
            local dark, mid, light = shade(c)
            local x0, y0, x1, y1 = bounds(sh)
            local function box() lg.rectangle("fill", x0 - 1, y0 - 1, x1 - x0 + 2, y1 - y0 + 2) end
            lg.stencil(function() solid(sh) end, "replace", 1)
            lg.setStencilTest("greater", 0)
            lg.setColor(mix(dark, "000000", 0.15)); box()
            lg.stencil(function() lg.push(); lg.translate(-ex, -ey); solid(sh); lg.pop() end, "increment", 1, true)
            lg.setStencilTest("equal", 2)
            lg.setColor(mix(mid, light, 0.75)); box()
            lg.stencil(function() lg.push(); lg.translate(ex, ey); solid(sh); lg.pop() end, "increment", 1, true)
            lg.setStencilTest("equal", 3)
            local span = S.across and (x1 - x0) or (y1 - y0)
            local n = math.max(3, math.ceil(span * 4))
            for i = 0, n - 1 do
                local t = (i + 0.5) / n
                lg.setColor(mix(mixT(mid, light, 0.35), mixT(mid, dark, 0.45), t))
                if S.across then
                    lg.rectangle("fill", x0 + span * i / n, y0, span / n + 0.02, y1 - y0)
                else
                    lg.rectangle("fill", x0, y0 + span * i / n, x1 - x0, span / n + 0.02)
                end
            end
            -- texture, inside the part
            lg.setStencilTest("greater", 0)
            if c == "wood" or c == "oak" then
                for _ = 1, math.floor((x1 - x0) * (y1 - y0) / 6) + 2 do
                    local gy = y0 + rng:random() * (y1 - y0)
                    local gx = x0 + rng:random() * (x1 - x0)
                    local r, g, b = rgb(rng:random() < 0.5 and dark or light)
                    lg.setColor(r, g, b, 0.22)
                    lg.setLineWidth(0.25)
                    lg.line(gx, gy, gx + 2 + rng:random() * 5, gy + (rng:random() - 0.5) * 0.6)
                end
            elseif c ~= "glass" and c ~= "smoke" and c ~= "brass" then
                for _ = 1, math.floor((x1 - x0) * (y1 - y0) / 2) + 2 do
                    local r, g, b = rgb(rng:random() < 0.55 and light or "000000")
                    lg.setColor(r, g, b, 0.10 + rng:random() * 0.08)
                    lg.rectangle("fill", x0 + rng:random() * (x1 - x0), y0 + rng:random() * (y1 - y0), 0.3, 0.3)
                end
            end
            lg.setStencilTest()
        end
    end
    -- holes: an outline ring, then cut out to transparent
    for _, sh in ipairs(S) do
        if sh[1] == "hole" then
            lg.setColor(hex(OUTLINE))
            for _, o in ipairs({ { -O, 0 }, { O, 0 }, { 0, -O }, { 0, O } }) do
                lg.push(); lg.translate(o[1], o[2]); fillPoly(sh[2]); lg.pop()
            end
        end
    end
    lg.setBlendMode("replace")
    lg.setColor(0, 0, 0, 0)
    for _, sh in ipairs(S) do
        if sh[1] == "hole" then fillPoly(sh[2]) end
    end
    lg.setBlendMode("alpha")
    for _, sh in ipairs(S) do
        if sh[1] == "d" then
            local r, g, b = hex(sh[6])
            lg.setColor(r, g, b, sh[7])
            lg.rectangle("fill", sh[2], sh[3], sh[4], sh[5])
        elseif sh[1] == "l" then
            local r, g, b = hex(sh[4])
            lg.setColor(r, g, b, sh[5])
            lg.setLineWidth(sh[3])
            lg.setLineJoin("miter")
            lg.line(sh[2])
        end
    end
end

-- ---------------------------------------------------------------- the guns
-- Family helpers: a description with the family's usual parts, changed by t.
local function merge(base, t)
    for k, v in pairs(t or {}) do base[k] = v end
    return base
end
local function ak(t)
    local look = merge({ furn = "wood", stock = { kind = "wood", len = 18 }, recv = { len = 17, col = "blued" },
        mag = { kind = "curved", len = 12, col = "blued" }, guard = { len = 10 }, barrel = 17, gas = true, brake = true,
        fsight = true, ak = true }, t)
    -- Kalashnikov magazines: a steady forward curve (measured on the AK reference)
    if look.mag and look.mag.kind == "curved" then
        look.mag.curve = look.mag.curve or 0.32
        look.mag.len = (look.mag.len or 12) * 0.88 -- about a fifth of the gun's length
    end
    return look
end
local function ar(t)
    return merge({ furn = "black", stock = { kind = "tube", len = 18 }, recv = { len = 17, col = "black" },
        mag = { kind = "straight", len = 11 }, guard = { len = 13 }, barrel = 10, brake = true, sight = "dot" }, t)
end
local function bullpup(t)
    return merge({ bullpup = true, furn = "black", recv = { len = 34, col = "black", h = 7 },
        mag = { kind = "straight", len = 10 }, guard = { len = 8 }, barrel = 10, brake = true }, t)
end
local function smg(t)
    return merge({ furn = "black", stock = { kind = "fold", len = 14, col = "steel" }, recv = { len = 14, col = "black" },
        mag = { kind = "straight", len = 12 }, guard = { len = 6 }, barrel = 4 }, t)
end
local function pistol(t) return merge({ pistol = true, len = 16, col = "black" }, t) end
local function pump(t)
    return merge({ furn = "wood", stock = { kind = "solid", len = 18 }, recv = { len = 12, col = "blued" },
        barrel = 28, tube = 20, pump = 9 }, t)
end
local function classic(t) -- full-length wooden stock, no pistol grip
    return merge({ furn = "oak", grip = false, stock = { kind = "wrist", len = 26 }, recv = { len = 10, col = "steel" },
        guard = { len = 26, h = 4 }, barrel = 10 }, t)
end
local function sniper(t)
    return merge({ furn = "black", stock = { kind = "thumb", len = 22 }, recv = { len = 16, col = "blued" },
        mag = { kind = "straight", len = 6 }, guard = { len = 18 }, barrel = 16, sight = "scope", brake = true }, t)
end
local function mg(t)
    return merge({ furn = "wood", stock = { kind = "thumb", len = 18 }, recv = { len = 22, col = "steel" },
        mag = { kind = "belt", col = "od", brass = true }, guard = { len = 6 }, barrel = 24, gas = true, brake = true,
        bipod = true, fsight = true }, t)
end

EZ.GUN_LOOKS = {
    -- pistols
    pm = pistol({ len = 14, col = "blued" }), pb = pistol({ len = 14, col = "blued", sil = 10 }),
    fort12 = pistol({ len = 15 }), aps = pistol({ len = 18, col = "blued" }), gsh18 = pistol({ len = 16 }),
    hpsa = pistol({ len = 16, col = "blued", gripCol = "wood" }), beretta = pistol({ len = 17 }),
    colt1911 = pistol({ len = 17, col = "steel", gripCol = "wood" }), walther = pistol({ len = 15, frame = "od" }),
    sig220 = pistol({ len = 16 }), usp = pistol({ len = 17 }), glock = pistol({ len = 15 }),
    deagle = pistol({ len = 21, col = "chrome" }), sr1m = pistol({ len = 17 }), fiveseven = pistol({ len = 17, frame = "tan" }),
    mp412 = pistol({ revolver = true, len = 12, col = "black" }),
    -- submachine guns
    bizon = ak({ furn = "black", stock = { kind = "fold", len = 14, col = "steel" }, recv = { len = 14, col = "black" },
        mag = { kind = "helix", col = "black" }, guard = { len = 7 }, barrel = 4, gas = false, brake = false }),
    kiparis = smg({ stock = { kind = "wire", len = 12, col = "steel" }, recv = { len = 12 }, mag = { kind = "straight", len = 10 } }),
    mp5 = smg({ stock = { kind = "solid", len = 15 }, mag = { kind = "curved", len = 11, curve = 0.25 }, guard = { len = 8 } }),
    mp5sd = smg({ stock = { kind = "solid", len = 15 }, mag = { kind = "curved", len = 11, curve = 0.25 }, guard = { len = 4 }, barrel = 0, sil = 14 }),
    mp7 = smg({ stock = { kind = "tube", len = 10 }, recv = { len = 13 }, mag = { kind = "grip" }, guard = { len = 4 }, sight = "dot" }),
    ump45 = smg({ stock = { kind = "fold", len = 14, col = "black" }, recv = { len = 15 }, mag = { kind = "straight", len = 11 } }),
    p90 = { custom = "p90", furn = "black", bullpup = true, grip = true, recv = { len = 28, col = "black", h = 7 },
        mag = { kind = "top", col = "tan" }, barrel = 4 },
    vityaz = ak({ furn = "black", stock = { kind = "fold", len = 15, col = "black" }, recv = { len = 15, col = "black" },
        mag = { kind = "straight", len = 14, col = "black" }, guard = { len = 7 }, barrel = 5, gas = false }),
    pp2000 = smg({ custom = "pp2000", stock = false, recv = { len = 13 }, mag = { kind = "grip" }, guard = { len = 3 }, barrel = 3 }),
    uzi = smg({ stock = false, recv = { len = 14, col = "steel" }, mag = { kind = "grip" }, guard = { len = 2 }, barrel = 3 }),
    vector = smg({ custom = "vector", stock = { kind = "fold", len = 13, col = "black" }, recv = { len = 15, h = 8 }, mag = { kind = "straight", len = 12 },
        sight = "dot" }),
    -- shotguns
    toz34 = { furn = "wood", grip = false, stock = { kind = "wrist", len = 20 }, recv = { len = 8, col = "steel" },
        barrel = 30, dbl = true, forend = 10 },
    -- sawn-offs: a curved stub of a stock, and still most of the barrels
    toz34short = { furn = "wood", grip = false, stock = { kind = "wood", len = 10 }, recv = { len = 7, col = "steel" }, barrel = 22, dbl = true, forend = 9 },
    toz66 = { furn = "oak", grip = false, stock = { kind = "wood", len = 10 }, recv = { len = 7, col = "blued" }, barrel = 20, dbl = true, forend = 8 },
    remington870 = pump({}),
    winchester1300 = pump({ furn = "black", recv = { len = 12, col = "black" } }),
    mossberg590 = pump({ furn = "black", recv = { len = 12, col = "black" }, thick = true }),
    spas12 = pump({ furn = "black", stock = { kind = "fold", len = 18, col = "black" }, recv = { len = 13, col = "black" }, thick = true }),
    saiga12 = ak({ furn = "black", stock = { kind = "fold", len = 18, col = "black" }, mag = { kind = "straight", len = 10, col = "black" },
        guard = { len = 11 }, barrel = 14, brake = false }),
    protecta = { furn = "black", stock = { kind = "fold", len = 16, col = "black" }, recv = { len = 12, col = "black" },
        mag = { kind = "drum", col = "black" }, guard = { len = 6 }, barrel = 22 },
    usas12 = ar({ stock = { kind = "solid", len = 16 }, recv = { len = 18 }, mag = { kind = "drum" }, sight = "handle", barrel = 12, brake = false }),
    benelli = pump({ furn = "black", stock = { kind = "tube", len = 18 }, recv = { len = 13, col = "black" }, pump = false, forend = 12,
        barrel = 24, tube = 18 }),
    ks23 = pump({ thick = true, barrel = 24, tube = 18, pump = 10 }),
    toz106 = { furn = "black", stock = { kind = "fold", len = 14, col = "steel" }, recv = { len = 11, col = "blued" },
        mag = { kind = "straight", len = 5 }, guard = { len = 6 }, barrel = 16 },
    -- Kalashnikovs
    ak74 = ak({ mag = { kind = "curved", len = 12, col = "plum" } }),
    aks74 = ak({ stock = { kind = "fold", len = 20, col = "steel" }, mag = { kind = "curved", len = 12, col = "plum" } }),
    ak74m = ak({ furn = "black", mag = { kind = "curved", len = 12, col = "plum" }, stock = { kind = "solid", len = 20 } }),
    aks74u = ak({ stock = { kind = "fold", len = 16, col = "steel" }, recv = { len = 14, col = "blued" }, mag = { kind = "curved", len = 11, col = "plum" },
        guard = { len = 7 }, barrel = 3 }),
    ak101 = ak({ furn = "black", stock = { kind = "solid", len = 20 }, mag = { kind = "curved", len = 11, col = "black" } }),
    ak105 = ak({ furn = "black", stock = { kind = "solid", len = 20 }, mag = { kind = "curved", len = 12, col = "plum" }, barrel = 7 }),
    ak12 = ak({ furn = "black", stock = { kind = "tube", len = 20 }, mag = { kind = "curved", len = 12, col = "black" }, sight = "dot", gas = false }),
    akm = ak({ mag = { kind = "curved", len = 13, col = "blued" } }),
    akms = ak({ stock = { kind = "fold", len = 20, col = "steel" }, mag = { kind = "curved", len = 13, col = "blued" } }),
    an94 = ak({ furn = "black", stock = { kind = "solid", len = 20 }, recv = { len = 18, col = "black" },
        mag = { kind = "curved", len = 12, col = "black" }, guard = { len = 15 }, barrel = 10, sight = "dot" }),
    groza = bullpup({ mag = { kind = "curved", len = 10 }, recv = { len = 26, col = "black", h = 7 }, guard = { len = 6 }, barrel = 6 }),
    val = ak({ furn = "black", stock = { kind = "fold", len = 18, col = "steel" }, recv = { len = 15, col = "blued" },
        mag = { kind = "straight", len = 9, col = "black" }, guard = false, barrel = 0, sil = 22, gas = false, brake = false }),
    ["9a91"] = ak({ furn = "black", stock = { kind = "fold", len = 14, col = "steel" }, recv = { len = 14, col = "black" },
        mag = { kind = "straight", len = 10, col = "black" }, guard = { len = 7 }, barrel = 5, gas = false }),
    sr3m = ak({ furn = "black", stock = { kind = "fold", len = 14, col = "steel" }, recv = { len = 15, col = "blued" },
        mag = { kind = "curved", len = 12, col = "black" }, guard = { len = 8 }, barrel = 3, gas = false }),
    -- Western rifles
    sig550 = ar({ furn = "oblack", stock = { kind = "fold", len = 18, col = "oblack" }, recv = { len = 16, col = "oblack" },
        mag = { kind = "curved", len = 11, col = "smoke", curve = 0.3 }, guard = { len = 15 }, barrel = 15, sight = false, fsight = true }),
    l85 = bullpup({ sight = "scope", mag = { kind = "straight", len = 10 } }),
    lr300 = ar({ stock = { kind = "fold", len = 17, col = "black" } }),
    m4 = ar({ barrel = 8 }),
    m16 = ar({ custom = "m16", stock = { kind = "solid", len = 20 }, guard = { len = 15 }, barrel = 14, sight = "handle" }),
    hk416 = ar({ barrel = 8, guard = { len = 14 } }),
    g36 = ar({ stock = { kind = "fold", len = 18, col = "black" }, mag = { kind = "straight", len = 11, col = "glass" }, sight = "handle" }),
    f2000 = bullpup({ furn = "steel", recv = { len = 34, col = "steel", h = 8 }, sight = "dot", guard = { len = 10 } }),
    famas = bullpup({ sight = "handle", mag = { kind = "straight", len = 9 }, guard = { len = 7 } }),
    tar21 = bullpup({ furn = "od", recv = { len = 32, col = "black", h = 7 }, sight = "dot" }),
    aug = bullpup({ furn = "od", recv = { len = 34, col = "od", h = 7 }, sight = "scope", mag = { kind = "straight", len = 10, col = "smoke" },
        guard = false, barrel = 15, foregrip = true }),
    galil = ar({ furn = "wood", stock = { kind = "fold", len = 18, col = "steel" }, recv = { len = 17, col = "blued" },
        mag = { kind = "curved", len = 12, col = "blued" }, sight = false }),
    scarl = ar({ furn = "tan", stock = { kind = "solid", len = 17 }, recv = { len = 18, col = "tan" } }),
    scarh = ar({ furn = "tan", stock = { kind = "solid", len = 17 }, recv = { len = 18, col = "tan" }, mag = { kind = "straight", len = 9 }, barrel = 12 }),
    fal = ar({ furn = "wood", stock = { kind = "solid", len = 22 }, recv = { len = 19, col = "blued" }, mag = { kind = "straight", len = 9, col = "blued" },
        guard = { len = 12 }, barrel = 14, sight = false, fsight = true }),
    -- older rifles
    sks = classic({ stock = { kind = "wrist", len = 24 }, recv = { len = 11, col = "steel" }, guard = { len = 16, h = 4 },
        mag = { kind = "straight", len = 3, col = "steel" }, barrel = 12, gas = true }),
    mosin = classic({ stock = { kind = "wrist", len = 28 }, guard = { len = 30, h = 4 }, barrel = 12 }),
    enfield = classic({ furn = "wood", stock = { kind = "wrist", len = 26 }, guard = { len = 26, h = 4 },
        mag = { kind = "straight", len = 4, col = "steel" }, barrel = 8 }),
    -- marksman and sniper rifles
    svd = sniper({ furn = "wood", mag = { kind = "straight", len = 7 }, guard = { len = 10 }, barrel = 26, fsight = true }),
    svds = sniper({ stock = { kind = "fold", len = 20, col = "black" }, mag = { kind = "straight", len = 7 }, guard = { len = 14 }, barrel = 14 }),
    svu = bullpup({ sight = "scope", recv = { len = 32, col = "black", h = 7 }, mag = { kind = "straight", len = 7 }, guard = { len = 10 }, barrel = 14 }),
    vsk94 = ak({ furn = "black", stock = { kind = "thumb", len = 16 }, recv = { len = 14, col = "black" }, mag = { kind = "straight", len = 10, col = "black" },
        guard = { len = 7 }, barrel = 0, sil = 14, sight = "scope", gas = false, brake = false }),
    vss = sniper({ furn = "wood", stock = { kind = "thumb", len = 18 }, recv = { len = 14, col = "blued" }, mag = { kind = "curved", len = 9 },
        guard = false, barrel = 0, sil = 22, brake = false }),
    mk14 = ar({ stock = { kind = "tube", len = 18 }, recv = { len = 18, col = "steel" }, mag = { kind = "straight", len = 8 },
        guard = { len = 14 }, barrel = 14, sight = "scope" }),
    sv98 = sniper({ furn = "od", guard = { len = 20 }, barrel = 14, sil = 10, brake = false, bipod = true, bipodAt = 18 }),
    remington700 = sniper({ furn = "wood", grip = false, stock = { kind = "wrist", len = 24 }, guard = { len = 18 }, barrel = 16, mag = false, brake = false }),
    l96 = sniper({ furn = "od", guard = { len = 18 }, barrel = 18, bipod = true, bipodAt = 20 }),
    m98b = sniper({ furn = "tan", stock = { kind = "tube", len = 20, col = "tan" }, recv = { len = 18, col = "black" }, guard = { len = 18 },
        barrel = 18, bipod = true, bipodAt = 20 }),
    -- machine guns
    pkm = mg({}),
    pkp = mg({ gas = false, thick = true, barrelCol = "black" }),
    rpk = ak({ stock = { kind = "wood", len = 20 }, mag = { kind = "curved", len = 15, col = "blued" }, barrel = 22, bipod = true }),
    rpk74 = ak({ stock = { kind = "wood", len = 20 }, mag = { kind = "curved", len = 15, col = "plum" }, barrel = 22, bipod = true }),
    m249 = mg({ furn = "black", stock = { kind = "solid", len = 16 }, recv = { len = 22, col = "black" }, mag = { kind = "belt", col = "od" },
        gas = false, barrel = 20 }),
    m60 = mg({ furn = "black", stock = { kind = "solid", len = 18 }, recv = { len = 20, col = "black" }, guard = { len = 10 },
        gas = false, barrel = 22, bipodAt = 2 }),
}

-- ---------------------------------------------------------------- pictures
local cache = {}

-- The tag's picture for a view ("side" or "top"), drawn once; nil if the gun has no look.
function EZ.gunPicture(tag, view)
    local look = EZ.GUN_LOOKS[tag]
    if not look or not (love.graphics and love.graphics.newCanvas) then return nil end
    local key = view .. ":" .. tag
    if cache[key] then return cache[key] end
    local S
    if view == "top" then S = topShapes(look)
    elseif look.pistol and not CUSTOM[look.custom or tag] then S = pistolShapes(look)
    else S = sideShapes(look, tag) end
    -- Drawn at 4x, then halved twice (smooth edges and shading, like the game's
    -- pictures, which are scaled-down paintings rather than pixel art).
    local lg = love.graphics
    local big = lg.newCanvas(400, 400)
    local half = lg.newCanvas(200, 200)
    local canvas = lg.newCanvas(100, 100)
    big:setFilter("linear", "linear")
    half:setFilter("linear", "linear")
    lg.push("all")
    lg.origin()
    lg.setCanvas({ big, stencil = true })
    lg.clear(0, 0, 0, 0)
    lg.setBlendMode("alpha")
    lg.scale(4, 4)
    drawShapes(S)
    lg.origin()
    lg.setColor(1, 1, 1, 1)
    lg.setBlendMode("alpha", "premultiplied")
    lg.setCanvas(half)
    lg.clear(0, 0, 0, 0)
    lg.draw(big, 0, 0, 0, 0.5, 0.5)
    lg.setCanvas(canvas)
    lg.clear(0, 0, 0, 0)
    lg.draw(half, 0, 0, 0, 0.5, 0.5)
    lg.pop()
    local image = lg.newImage(canvas:newImageData())
    big:release(); half:release(); canvas:release()
    cache[key] = image
    return image
end
