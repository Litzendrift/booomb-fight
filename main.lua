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
        color = {1, 0, 1, 1}
    }

    --green
    PlayerTwo = {
        x = (WindowTileWidth - 1) * TileSize,
        y = (math.floor(WindowTileHeight / 2 + 0.5) - 1) * TileSize,
        color = {0, 1, 0, 1}
    }
end

function love.update(dt)
    local function processPlayerMovement(player)
        if not (player.direction) then
            return
        end

        if player.direction == "up" then
            player.y = player.y - 2
        elseif player.direction == "down" then
            player.y = player.y + 2
        elseif player.direction == "left" then
            player.x = player.x - 2
        elseif player.direction == "right" then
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

function love.keypressed(key, scancode, isrepeat)
   if key == "escape" then
      love.event.quit()
   end

   -- playerOne movement controls
   if key == "w" then
        PlayerOne.direction = "up"
   end
   if key == "a" then
        PlayerOne.direction = "left"
   end
   if key == "s" then
        PlayerOne.direction = "down"
   end
   if key == "d" then
        PlayerOne.direction = "right"
   end

   -- PlayerTwo movement controls
   if key == "up" then
        PlayerTwo.direction = "up"
   end
   if key == "left" then
        PlayerTwo.direction = "left"
   end
   if key == "down" then
        PlayerTwo.direction = "down"
   end
   if key == "right" then
        PlayerTwo.direction = "right"
   end
end

function love.keyreleased()
    
end