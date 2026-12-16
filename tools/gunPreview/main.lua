-- The Zone guns' drawn pictures (script_gunPictures.lua), next to some of the game's own.
--   lovec tools/gunPreview
-- Writes tools/gunPreview/out/guns.png: per gun the side view x3, the top view x2 and
-- both at game size, grouped by kind. The first rows are the game's own guns (from
-- <workspace>/vanilla-src/sprites) for comparison, so the out folder is git-ignored
-- (game art never goes into the repository).
local HERE = (love.filesystem.getSource():gsub("[/\\]+$", ""))
local MOD = HERE .. "/../../"
local SPRITES = MOD .. "../../vanilla-src/sprites/"

local function imageFrom(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local bytes = f:read("*a")
    f:close()
    return love.graphics.newImage(love.image.newImageData(love.filesystem.newFileData(bytes, path)))
end

-- lovec tools/gunPreview ak74m aug sig550 ...  -> out/closeup.png: those guns' side views x6
local function closeup(EZ, tags)
    local lg = love.graphics
    local sheet = lg.newCanvas(600, 210 * #tags)
    lg.setCanvas(sheet)
    lg.clear(0.85, 0.85, 0.83, 1)
    for i, tag in ipairs(tags) do
        local pic = EZ.gunPicture(tag, "side")
        if pic then
            -- the picture itself, at the size the game draws it: out/side_<tag>.png
            local one = lg.newCanvas(100, 100)
            lg.setCanvas(one)
            lg.clear(0, 0, 0, 0)
            lg.setColor(1, 1, 1, 1)
            lg.draw(pic, 0, 0)
            lg.setCanvas(sheet)
            local f1 = assert(io.open(HERE .. "/out/side_" .. tag .. ".png", "wb"))
            f1:write(one:newImageData():encode("png"):getString())
            f1:close()
            pic:setFilter("linear", "linear")
            lg.setColor(1, 1, 1, 1)
            lg.draw(pic, 0, (i - 1) * 210 - 30 * 6 + 10, 0, 6, 6)
            lg.setColor(0, 0, 0, 1)
            lg.print(EZ.GUNS[tag] and EZ.GUNS[tag].name or tag, 8, (i - 1) * 210 + 4)
        end
    end
    lg.setCanvas()
    local f = assert(io.open(HERE .. "/out/closeup.png", "wb"))
    f:write(sheet:newImageData():encode("png"):getString())
    f:close()
end

-- lovec tools/gunPreview --ref <folder>  -> out/compare.png: each <tag>.png reference
-- picture in that folder next to our side view of that gun. Reference pictures stay
-- outside the repository (the out folder is git-ignored).
-- Extra arguments: --ref <folder> [zoom [x0 [y0 [cellHeight]]]]: our picture at that zoom,
-- starting at picture x0, y0 (pistols: 10 45 44 170).
local function compare(EZ, folder, zoom, x0, y0, cellH)
    local lg = love.graphics
    local list = {}
    for tag in pairs(EZ.GUNS) do
        local ref = imageFrom(folder .. "/" .. tag .. ".png")
        if ref then list[#list + 1] = { tag = tag, ref = ref } end
    end
    table.sort(list, function(a, b) return a.tag < b.tag end)
    zoom, x0, y0 = zoom or 2.8, x0 or 0, y0 or 30
    local COLS, CW, CH = 3, 600, cellH or 130
    local sheet = lg.newCanvas(COLS * CW, math.ceil(#list / COLS) * CH)
    lg.setCanvas(sheet)
    lg.clear(0.82, 0.82, 0.8, 1)
    for i, e in ipairs(list) do
        local x, y = ((i - 1) % COLS) * CW, math.floor((i - 1) / COLS) * CH
        lg.setColor(0, 0, 0, 1)
        lg.print(EZ.GUNS[e.tag].name, x + 6, y + 4)
        lg.setColor(1, 1, 1, 1)
        local w, h = e.ref:getDimensions()
        local s = math.min(270 / w, (CH - 30) / h)
        e.ref:setFilter("linear", "linear")
        lg.draw(e.ref, x + 10, y + 22, 0, s, s)
        local pic = EZ.gunPicture(e.tag, "side")
        pic:setFilter("linear", "linear")
        lg.setScissor(x + 300, y + 20, 290, CH - 22)
        lg.draw(pic, x + 300 - x0 * zoom, y + 20 - y0 * zoom, 0, zoom, zoom)
        lg.setScissor()
    end
    lg.setCanvas()
    local f = assert(io.open(HERE .. "/out/compare.png", "wb"))
    f:write(sheet:newImageData():encode("png"):getString())
    f:close()
    return #list
end

-- lovec tools/gunPreview --sheet <refFolder> <name> <tag> <tag> ...  -> out/<name>.png: one row
-- per gun, two guns across; each gun's reference (when the folder has one) on the left and our
-- side view on the right, both cropped to the gun and enlarged to the same size.
local function bounds(pic)
    local lg = love.graphics
    local c = lg.newCanvas(100, 100)
    lg.setCanvas(c)
    lg.clear(0, 0, 0, 0)
    lg.setColor(1, 1, 1, 1)
    lg.draw(pic, 0, 0)
    lg.setCanvas()
    local d = c:newImageData()
    local x0, y0, x1, y1 = 100, 100, -1, -1
    for y = 0, 99 do
        for x = 0, 99 do
            if select(4, d:getPixel(x, y)) > 0.15 then
                x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
            end
        end
    end
    return x0, y0, x1 - x0 + 1, y1 - y0 + 1
end

local function makeSheet(EZ, folder, name, tags)
    local lg = love.graphics
    local COLS, CW, CH = 2, 640, 170
    local rows = math.ceil(#tags / COLS)
    local out = lg.newCanvas(COLS * CW, rows * CH)
    lg.setCanvas(out)
    lg.clear(0.82, 0.82, 0.8, 1)
    local font = lg.newFont(13)
    lg.setFont(font)
    for i, tag in ipairs(tags) do
        local x, y = ((i - 1) % COLS) * CW, math.floor((i - 1) / COLS) * CH
        lg.setColor(0.2, 0.2, 0.2, 1)
        lg.print((EZ.GUNS[tag] and EZ.GUNS[tag].name or tag), x + 8, y + 4)
        local fitW, fitH = 300, CH - 30
        local ref = imageFrom(folder .. "/" .. tag .. ".png")
        local pic = EZ.gunPicture(tag, "side")
        local bx, by, bw, bh = bounds(pic)
        lg.setCanvas(out) -- bounds() drew on a canvas of its own
        -- the same enlargement for both: the reference's length matches ours
        local s = math.min(fitW / bw, fitH / bh)
        lg.setColor(1, 1, 1, 1)
        if ref then
            local w, h = ref:getDimensions()
            local rs = math.min(fitW / w, fitH / h)
            ref:setFilter("linear", "linear")
            lg.draw(ref, x + 8, y + 24, 0, rs, rs)
        else
            lg.setColor(0.4, 0.4, 0.4, 1)
            lg.print("(no reference picture)", x + 8, y + 70)
            lg.setColor(1, 1, 1, 1)
        end
        pic:setFilter("linear", "linear")
        lg.draw(pic, love.graphics.newQuad(bx, by, bw, bh, 100, 100), x + 8 + fitW + 16, y + 24, 0, s, s)
    end
    lg.setCanvas()
    local path = HERE .. "/out/" .. name .. ".png"
    local f = assert(io.open(path, "wb"))
    f:write(out:newImageData():encode("png"):getString())
    f:close()
    return path
end

function love.load(args)
    exclusionZone = {}
    weaponCreator = function() end
    assert(loadfile(MOD .. "script_guns.lua"))()
    assert(loadfile(MOD .. "script_gunPictures.lua"))()
    local EZ = exclusionZone
    local lg = love.graphics
    if args and args[1] == "--sheet" then
        local tags = {}
        for i = 4, #args do tags[#tags + 1] = args[i] end
        print("wrote " .. makeSheet(EZ, args[2], args[3], tags))
        love.event.quit(0)
        return
    end
    if args and args[1] == "--ref" then
        print(compare(EZ, args[2], tonumber(args[3]), tonumber(args[4]), tonumber(args[5]), tonumber(args[6])) .. " guns compared")
        love.event.quit(0)
        return
    end
    if args and #args > 0 then
        closeup(EZ, args)
        print("closeup of " .. table.concat(args, ", "))
        love.event.quit(0)
        return
    end
    lg.setDefaultFilter("nearest", "nearest")

    local cells = {}
    for _, tag in ipairs({ "stg44", "k98", "mp40", "shotgun", "mg42", "scopedK98", "fg42", "m1Carbine" }) do
        local side, top = imageFrom(SPRITES .. "side_" .. tag .. ".png"), imageFrom(SPRITES .. "top_" .. tag .. ".png")
        if side and top then cells[#cells + 1] = { name = "game: " .. tag, side = side, top = top, game = true } end
    end
    local order = { pistol = 1, smg = 2, shotgun = 3, rifle = 4, dmr = 5, sniper = 6, lmg = 7 }
    local tags = {}
    for tag in pairs(EZ.GUNS) do tags[#tags + 1] = tag end
    table.sort(tags, function(a, b)
        local ka, kb = order[EZ.GUNS[a].kind], order[EZ.GUNS[b].kind]
        if ka ~= kb then return ka < kb end
        return EZ.GUNS[a].name < EZ.GUNS[b].name
    end)
    local missing = {}
    for _, tag in ipairs(tags) do
        local side, top = EZ.gunPicture(tag, "side"), EZ.gunPicture(tag, "top")
        if side and top then
            cells[#cells + 1] = { name = EZ.GUNS[tag].name, side = side, top = top }
        else
            missing[#missing + 1] = tag
        end
    end

    local COLS, CW, CH = 4, 400, 150
    local rows = math.ceil(#cells / COLS)
    local sheet = lg.newCanvas(COLS * CW, rows * CH)
    lg.setCanvas(sheet)
    lg.clear(0.27, 0.28, 0.23, 1)
    local font = lg.newFont(13)
    lg.setFont(font)
    for i, c in ipairs(cells) do
        local x, y = ((i - 1) % COLS) * CW, math.floor((i - 1) / COLS) * CH
        lg.setColor(c.game and { 0.2, 0.17, 0.12, 1 } or { 0.21, 0.22, 0.18, 1 })
        lg.rectangle("fill", x + 2, y + 2, CW - 4, CH - 4)
        lg.setColor(1, 0.88, 0.55, 1)
        lg.print(c.name, x + 8, y + 6)
        lg.setColor(1, 1, 1, 1)
        -- side view x3 (the part of the 100x100 picture where the gun is)
        lg.setScissor(x + 4, y + 24, 300, 120)
        lg.draw(c.side, x + 4, y + 24 - 30 * 3, 0, 3, 3)
        lg.setScissor()
        -- top view x2
        lg.setScissor(x + 300, y + 24, 50, 124)
        lg.draw(c.top, x + 300 - 30 * 2, y + 24 - 34 * 2, 0, 2, 2)
        lg.setScissor()
        -- game size (the hover card shows the side view about this big)
        lg.draw(c.side, x + 345, y + 100, 0, 0.5, 0.5, 50, 50)
        lg.draw(c.top, x + 380, y + 60, 0, 0.6, 0.6, 50, 50)
    end
    lg.setCanvas()
    local out = HERE .. "/out/guns.png"
    local f = assert(io.open(out, "wb"))
    f:write(sheet:newImageData():encode("png"):getString())
    f:close()
    print(("%d guns drawn, %d missing %s -> %s"):format(#tags - #missing, #missing, table.concat(missing, ","), out))
    love.event.quit(#missing == 0 and 0 or 1)
end
