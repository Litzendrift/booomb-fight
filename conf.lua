function love.conf(t)
    t.identity = "boomb-fight"
    t.version = "11.5"
    t.console = false

    -- Native game resolution. Web builds (love.js) need an explicit canvas
    -- size since there is no desktop to query.
    t.window.width = 600
    t.window.height = 600
    t.window.title = "Boomb Fight!"

    -- resizable=true here breaks love.js (canvas collapses to ~1x1).
    -- Desktop enables resizing via setMode in src/startup/gameStart.lua.
    t.window.resizable = false
    t.window.borderless = true
    t.window.fullscreen = false
    t.window.vsync = 1

    t.window.highdpi = true
end