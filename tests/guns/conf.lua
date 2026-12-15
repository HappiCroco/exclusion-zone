function love.conf(t)
    t.identity = "exclusionZoneGunsTest"
    t.window = nil
    t.modules.graphics, t.modules.window, t.modules.audio, t.modules.sound = false, false, false, false
end
