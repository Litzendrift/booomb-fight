function love.load()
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

    -- magenta
    PlayerOne = {
        x = 0,
        y = (math.floor(WindowTileHeight / 2 + 0.5) - 1) * TileSize,
        color = {1, 0, 1, 1},
        controls = {"w", "a", "s", "d", "q"},
    }

    --green
    PlayerTwo = {
        x = (WindowTileWidth - 1) * TileSize,
        y = (math.floor(WindowTileHeight / 2 + 0.5) - 1) * TileSize,
        color = {0, 1, 0, 1},
        controls = {"p", "l", ";", "'", "o"},
    }

    HeldDownKeys = {}
end

function love.update(dt)
    local function processPlayerMovement(player)
        local controls = player.controls
        if HeldDownKeys[controls[1]] == true then
            player.y = player.y - 2
        elseif HeldDownKeys[controls[2]] == true then
            player.x = player.x - 2
        elseif HeldDownKeys[controls[3]] == true then
            player.y = player.y + 2
        elseif HeldDownKeys[controls[4]] == true then
            player.x = player.x + 2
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
    love.graphics.rectangle("fill", PlayerOne.x, PlayerOne.y, 30, 30)

    love.graphics.setColor(PlayerTwo.color)
    love.graphics.rectangle("fill", PlayerTwo.x, PlayerTwo.y, 30, 30)
end

local function dropBoomb(player)

end

function love.keypressed(key, scancode, isrepeat)
   if key == "escape" then
      love.event.quit()
   end
   HeldDownKeys[key] = true
   -- PlayerOne drop boomb
   if key == "q" then
    dropBoomb(PlayerOne)
   end

   -- PlayerTwo drop boomb
   if key == "o" then
    dropBoomb(PlayerOne)
   end
end

function love.keyreleased(key)
    HeldDownKeys[key] = false
end