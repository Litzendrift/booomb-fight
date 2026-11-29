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
end

function love.update(dt)

end

function love.draw()

    for x = 1, WindowTileWidth do
        for y = 1, WindowTileHeight do
            local tile = Map[x][y]
            love.graphics.setColor(tile.color)
            love.graphics.rectangle("fill", tile.x, tile.y, TileSize, TileSize)
        end
    end

end

function love.keypressed(key, scancode, isrepeat)
   if key == "escape" then
      love.event.quit()
   end
end