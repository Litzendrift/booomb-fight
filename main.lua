function love.load()
    --Lume = require("libraries.lume")
    Utils = require("utils")

    WindowWidth, WindowHeight = 600, 600
    WindowTileWidth, WindowTileHeight = 15, 15

    TileSize = 40
    MapStartX, MapStartY = 0, 0

    Map = {}

    StartColor = {1, 1, 1, 1}
    OtherColor = {1, 0, 0, 1}

    for x = 1, WindowTileWidth do
        Map[x] = {}

        for y = 1, WindowTileHeight do
            local tile = {
                tileX = x,
                tileY = y,
            }
            tile.x = (tile.tileX - 1) * TileSize + MapStartX
            tile.y = (tile.tileY - 1) * TileSize + MapStartY

            tile.color = StartColor
            if (tile.tileY % 2 == 0) then
                tile.color = OtherColor
            end
            
            Map[x][y] = tile
        end
        if (StartColor[1] == 1 and StartColor[2] == 1 and StartColor[3] == 1 and StartColor[4] == 1) then
            StartColor = {1, 0, 0, 1}
            OtherColor = {1, 1, 1, 1}
        else
            StartColor = {1, 1, 1, 1}
            OtherColor = {1, 0, 0, 1}
        end

    end

    PlayerSize = 30
    PlayerPad = (TileSize - 30) / 2
    -- magenta
    PlayerOne = {
        x = 0 + PlayerPad,
        y = (math.floor(WindowTileHeight / 2 + 0.5) - 1) * TileSize + PlayerPad,
        color = {1, 0, 1, 1},
        controls = {"w", "a", "s", "d", "q"},
        currentMoveKey = false,
    }

    --green
    PlayerTwo = {
        x = (WindowTileWidth - 1) * TileSize + PlayerPad,
        y = (math.floor(WindowTileHeight / 2 + 0.5) - 1) * TileSize + PlayerPad,
        color = {0, 1, 0, 1},
        controls = {"p", "l", ";", "'", "o"},
        currentMoveKey = false,
    }

    HeldDownKeys = {}

    ControlFunctions = {
        function(plr)
            plr.y = plr.y -2
        end,
        function(plr)
            plr.x = plr.x - 2
        end,
        function(plr)
            plr.y = plr.y + 2
        end,
        function(plr)
            plr.x = plr.x + 2
        end,
    }
end

function love.update(dt)
    local function processPlayerMovement(plr)
        local controls = plr.controls
        if plr.currentMoveKeyIndex and HeldDownKeys[controls[plr.currentMoveKeyIndex]] then
            ControlFunctions[plr.currentMoveKeyIndex](plr)
            return
        end

        if HeldDownKeys[controls[1]] == true then
            ControlFunctions[1](plr)
        elseif HeldDownKeys[controls[2]] == true then
            ControlFunctions[2](plr)
        elseif HeldDownKeys[controls[3]] == true then
            ControlFunctions[3](plr)
        elseif HeldDownKeys[controls[4]] == true then
            ControlFunctions[4](plr)
        end
    end
    
    processPlayerMovement(PlayerOne)
    processPlayerMovement(PlayerTwo)
end

function love.draw()

    for x = 1, WindowTileWidth do
        for y = 1, WindowTileHeight do
            local tile = Map[x][y]
            love.graphics.setColor(tile.color)
            love.graphics.rectangle("fill", tile.x, tile.y, TileSize, TileSize)
        end
    end

    love.graphics.setColor(PlayerOne.color)
    love.graphics.rectangle("fill", PlayerOne.x, PlayerOne.y, PlayerSize, PlayerSize)

    love.graphics.setColor(PlayerTwo.color)
    love.graphics.rectangle("fill", PlayerTwo.x, PlayerTwo.y, PlayerSize, PlayerSize)
end

local function dropBoomb(player)

end

function love.keypressed(key, scancode, isrepeat)
    if key == "escape" then
        love.event.quit()
    end

    if (HeldDownKeys[key] == false) then
        -- give priority to most recent action
        -- check if key is one of the controls (movement) of one of the players
        local flag = nil
        local index = nil

        for i = 1, 4 do
            if key == PlayerOne.controls[i] then
                flag = PlayerOne
                index = i
            end
            if key == PlayerTwo.controls[i] then
                flag = PlayerTwo
                index = i
            end
        end

        -- give priority for the movement
        if flag then
            flag.currentMoveKeyIndex = index
        end
    end

    HeldDownKeys[key] = true
end

function love.keyreleased(key)
    HeldDownKeys[key] = false
end