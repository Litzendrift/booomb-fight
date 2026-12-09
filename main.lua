function love.load()
    --Lume = require("libraries.lume")
    Timer = require("libraries.timer")
    Utils = require("utils")

    GrassTileImage = love.graphics.newImage("/images/gras428.jpg")
    StoneTileImage = love.graphics.newImage("/images/blocks1.jpg")
    CrateTileImage = love.graphics.newImage("/images/crate1_diffuse.png")

    ExplosionSoundEffect = love.audio.newSource("/sounds/explosion.wav", "static")

    WindowWidth, WindowHeight = 600, 600
    WindowTileWidth, WindowTileHeight = 15, 15

    TileSize = 40
    MapStartX, MapStartY = 0, 0

    Map = {}

    for x = 1, WindowTileWidth do
        Map[x] = {}

        for y = 1, WindowTileHeight do
            local tile = {
                tileX = x,
                tileY = y,
            }
            tile.x = (tile.tileX - 1) * TileSize + MapStartX
            tile.y = (tile.tileY - 1) * TileSize + MapStartY
            
            Map[x][y] = tile
        end
    end

    -- for the map borders
    for x = 1, WindowTileWidth do
        for y = 1, WindowTileHeight do
            Map[x][1] = {
                tileX = x,
                tileY = 1,
                isStone = true,
                collision = true,
            }
            Map[x][1].x = (Map[x][1].tileX - 1) * TileSize + MapStartX
            Map[x][1].y = (Map[x][1].tileY - 1) * TileSize + MapStartY

            Map[1][y] = {
                tileX = 1,
                tileY = y,
                isStone = true,
                collision = true,
            }
            Map[1][y].x = (Map[1][y].tileX - 1) * TileSize + MapStartX
            Map[1][y].y = (Map[1][y].tileY - 1) * TileSize + MapStartY

            Map[WindowTileWidth][y] = {
                tileX = WindowTileWidth,
                tileY = y,
                isStone = true,
                collision = true,
            } 
            Map[WindowTileWidth][y].x = (Map[WindowTileWidth][y].tileX - 1) * TileSize + MapStartX
            Map[WindowTileWidth][y].y = (Map[WindowTileWidth][y].tileY - 1) * TileSize + MapStartY

            Map[x][WindowTileHeight] = {
                tileX = x,
                tileY = WindowTileHeight,
                isStone = true,
                collision = true,
            }
            Map[x][WindowTileHeight].x = (Map[x][WindowTileHeight].tileX - 1) * TileSize + MapStartX
            Map[x][WindowTileHeight].y = (Map[x][WindowTileHeight].tileY - 1) * TileSize + MapStartY
        end
    end

    for x = 3, WindowTileWidth - 2 do
        for y = 3, WindowTileHeight - 2, 2 do
            local tile = Map[x][y]
            if (x % 2 ~= 0) then
                tile.isStone = true
                tile.collision = true
            end
        end
    end

    local playerOneTileX = 2
    local playerOneTileY = 2
    local playerTwoTileX = 14
    local playerTwoTileY = 14
    -- for the crates
    for x = 2, WindowTileWidth - 1 do
        for y = 2, WindowTileHeight - 1 do
            local tile = Map[x][y]

            if ((x == playerOneTileX) and (y == playerOneTileY)) or
                ((x == playerOneTileX + 1) and (y == playerOneTileY)) or
                (x == playerOneTileX) and (y == playerOneTileY + 1) then
                goto continue
            end

            if ((x == playerTwoTileX) and (y == playerTwoTileY)) or
                ((x == playerTwoTileX - 1) and (y == playerTwoTileY)) or
                (x == playerTwoTileX) and (y == playerTwoTileY - 1) then
                goto continue
            end
        
            if tile.isStone then
                goto continue
            end

            tile.isStone = false
            tile.isCrate = true
            tile.collision = true

            ::continue::
        end
    end

    PlayerSize = 25
    PlayerPad = (TileSize - 30) / 2

    BoombCooldownTime = 3
    BoombDetonateTime = 2
    BoombSize = 20
    BoombCounter = 0
    Boombs = {}

    ExplosionEffectWidth = 35
    ExplosionEffectPad = (TileSize - ExplosionEffectWidth) / 2
    ExplosionEffects = {}

    Winner = false

    -- magenta
    PlayerOne = {
        alive = true,
        name = "PlayerOne",
        x = TileSize + PlayerPad,
        y = TileSize + PlayerPad,
        color = {1, 0, 1, 1},
        controls = {"w", "a", "s", "d", "q"},
        currentMoveKeyIndex = false,

        -- initial facing to right
        directionX = 1,
        directionY = 0,

        boombCooldown = false,

        speed = 2,

        collisionOn = false,
    }

    --green
    PlayerTwo = {
        alive = true,
        name = "PlayerTwo",
        x = (WindowTileWidth - 2) * TileSize + PlayerPad,
        y = (WindowTileHeight - 2) * TileSize + PlayerPad,
        color = {0, 1, 0, 1},
        controls = {"p", "l", ";", "'", "o"},
        currentMoveKeyIndex = false,

        -- initial facing to left
        directionX = -1,
        directionY = 0,

        boombCooldown = false,

        speed = 2,

        collisionOn = false,
    }

    HeldDownKeys = {}
end

local function killPlayer(plr)
    plr.alive = false
end

local function checkWinner(plr)
        if PlayerOne.name == plr.name then
            -- thus PlayerTwo is the winner
            Winner = PlayerTwo.name
        end

        if PlayerTwo.name == plr.name then
            -- thus PlayerOne is the winner
            Winner = PlayerOne.name
        end
    end


function love.update(dt)
    Timer.update(dt)

    local function checkTile(plr)
        local leftX = plr.x
        local rightX = plr.x + PlayerSize
        local topY = plr.y
        local bottomY = plr.y + PlayerSize

        local plrLeftCol = math.floor(leftX / TileSize) + 1
        local plrRightCol = math.floor(rightX / TileSize) + 1
        local plrTopRow = math.floor(topY / TileSize) + 1
        local plrBottomRow = math.floor(bottomY / TileSize) + 1

        local tile1, tile2

        -- up
        if (plr.directionX == 0 and plr.directionY == -1) then
            plrTopRow = math.floor((plr.y - plr.speed) / TileSize) + 1
            
            tile1 = Map[plrLeftCol][plrTopRow]
            tile2 = Map[plrRightCol][plrTopRow]

        -- left
        elseif (plr.directionX == -1 and plr.directionY == 0) then
            plrLeftCol = math.floor((plr.x - plr.speed) / TileSize) + 1
            --print("tile1: ", plrLeftCol, plrTopRow, "\ntile2: ", plrRightCol, plrTopRow)

            tile1 = Map[plrLeftCol][plrTopRow]
            tile2 = Map[plrLeftCol][plrBottomRow]

        -- down
        elseif (plr.directionX == 0 and plr.directionY == 1) then
            plrBottomRow = math.floor((bottomY + plr.speed) / TileSize) + 1

            tile1 = Map[plrLeftCol][plrBottomRow]
            tile2 = Map[plrRightCol][plrBottomRow]

        -- right
        elseif (plr.directionX == 1 and plr.directionY == 0) then
            plrRightCol = math.floor((rightX + plr.speed) / TileSize) + 1
            
            tile1 = Map[plrRightCol][plrTopRow]
            tile2 = Map[plrRightCol][plrBottomRow]
        end

        if (tile1.collision == true) or (tile2.collision == true) then
            plr.collisionOn = true
        end
    end

    local function checkBomb(plr, explosionEffect, boomb)
        local plrCenterX = plr.x + PlayerSize / 2
        local plrCenterY = plr.y + PlayerSize / 2

        local horizontalTopY = explosionEffect.y
        local horizontalBottomY = explosionEffect.y + TileSize
        local horizontalLeftX = explosionEffect.x - boomb.lengthLeft * TileSize
        local horizontalRightX = explosionEffect.x + boomb.lengthRight * TileSize + TileSize - ExplosionEffectPad * 2

        local verticleLeftX = explosionEffect.x
        local verticleRightX = explosionEffect.x + TileSize
        local verticleTopY = explosionEffect.y - boomb.heightUp * TileSize
        local verticleBottomY = explosionEffect.y + boomb.heightDown * TileSize + TileSize - ExplosionEffectPad * 2

        if (plrCenterX <= horizontalRightX) and (plrCenterX >= horizontalLeftX) and (plrCenterY >= horizontalTopY) and (plrCenterY <= horizontalBottomY) then
            print("yes is hit")
            killPlayer(plr)
            checkWinner(plr)
            return true
        end

        if (plrCenterX <= verticleRightX) and (plrCenterX >= verticleLeftX) and (plrCenterY >= verticleTopY) and (plrCenterY <= verticleBottomY) then
            print("yes is hit")
            killPlayer(plr)
            checkWinner(plr)
            return true
        end

        return false
    end

    local function processPlayerMovement(plr)
        if not plr.alive then
            return
        end
        local controls = plr.controls
        
        if HeldDownKeys[controls[1]] == true then
            plr.directionX = 0
            plr.directionY = -1
        elseif HeldDownKeys[controls[2]] == true then
            plr.directionX = -1
            plr.directionY = 0
        elseif HeldDownKeys[controls[3]] == true then
            plr.directionX = 0
            plr.directionY = 1
        elseif HeldDownKeys[controls[4]] == true then
            plr.directionX = 1
            plr.directionY = 0
        end

        -- check tile collision
        plr.collisionOn = false
        checkTile(plr)

        -- if collision is false, player can move
        if (plr.collisionOn == false) then
            
            if (plr.directionX == 0 and plr.directionY == -1) and HeldDownKeys[controls[1]] == true then
                plr.y = plr.y - plr.speed
            -- left
            elseif (plr.directionX == -1 and plr.directionY == 0) and HeldDownKeys[controls[2]] == true then
                plr.x = plr.x - plr.speed
            -- down
            elseif (plr.directionX == 0 and plr.directionY == 1) and HeldDownKeys[controls[3]] == true then
                plr.y = plr.y + plr.speed
            -- right
            elseif (plr.directionX == 1 and plr.directionY == 0) and HeldDownKeys[controls[4]] == true then
                plr.x = plr.x + plr.speed
            end

        end

        -- check if player touching the explosion effect
        for _, boomb in pairs(Boombs) do
            if not boomb then
                goto continue
            end

            local explosionEffect = ExplosionEffects[boomb.id]
            if not explosionEffect then
                goto continue
            end
            checkBomb(plr, explosionEffect, boomb)

            ::continue::
        end
    end
    
    processPlayerMovement(PlayerOne)
    processPlayerMovement(PlayerTwo)
end

function love.draw()

    for x = 1, WindowTileWidth do
        for y = 1, WindowTileHeight do
            local tile = Map[x][y]
            love.graphics.setColor({1, 1, 1, 1})
            local image
            if (tile.isStone) then
                image = StoneTileImage
            elseif (tile.isCrate) then
                image = CrateTileImage
            elseif (not tile.isStone) then
                image = GrassTileImage
            end
            local targetWidth, targetHeight = TileSize, TileSize
            local scaleX = targetWidth / image:getWidth()
            local scaleY = targetHeight / image:getHeight()
            love.graphics.draw(image, tile.x, tile.y, 0, scaleX, scaleY)
        end
    end

    for _, boomb in pairs(Boombs) do
        if not boomb then
            goto continue
        end
        love.graphics.setColor({0, 0, 0, 1})
        love.graphics.setPointSize(10)
        love.graphics.points(boomb.x, boomb.y)
        ::continue::
    end

    if PlayerOne.alive then
        love.graphics.setColor(PlayerOne.color)
        love.graphics.rectangle("fill", PlayerOne.x, PlayerOne.y, PlayerSize, PlayerSize) 
    end

    if PlayerTwo.alive then
        love.graphics.setColor(PlayerTwo.color)
        love.graphics.rectangle("fill", PlayerTwo.x, PlayerTwo.y, PlayerSize, PlayerSize)
    end
    
    for _, explosionEffect in pairs(ExplosionEffects) do
        if not explosionEffect then
            goto continue
        end
        love.graphics.setColor({252 / 255, 57 / 255, 22 / 255, 0.5})
        love.graphics.rectangle("fill", explosionEffect.x, explosionEffect.y, explosionEffect.lengthRight, ExplosionEffectWidth)
        love.graphics.rectangle("fill", explosionEffect.x, explosionEffect.y, ExplosionEffectWidth, explosionEffect.heightDown)
        love.graphics.rectangle("fill", explosionEffect.x, explosionEffect.y, -explosionEffect.lengthLeft, ExplosionEffectWidth)
        love.graphics.rectangle("fill", explosionEffect.x, explosionEffect.y, ExplosionEffectWidth, -explosionEffect.heightUp)

        love.graphics.setColor({1, 1, 1, 0.5})
        love.graphics.rectangle("fill", explosionEffect.x + 5, explosionEffect.y + 5, explosionEffect.lengthRight - 10, ExplosionEffectWidth - 10)
        love.graphics.rectangle("fill", explosionEffect.x + 5, explosionEffect.y + 5, ExplosionEffectWidth - 10, explosionEffect.heightDown - 10)
        love.graphics.rectangle("fill", explosionEffect.x + 5, explosionEffect.y + 5, -(explosionEffect.lengthLeft), ExplosionEffectWidth - 10)
        love.graphics.rectangle("fill", explosionEffect.x + 5, explosionEffect.y + 5, ExplosionEffectWidth - 10, -(explosionEffect.heightUp))

        love.graphics.setColor({0, 0, 0, 1})
        love.graphics.setPointSize(1)
        love.graphics.points(explosionEffect.x, explosionEffect.y)
        ::continue::
    end

    if Winner then
        local font = love.graphics.newFont(30)
        local text = Winner .. " wins!"
        love.graphics.setColor({1, 1, 1, 1})
        love.graphics.setFont(font)
        love.graphics.print(text, math.floor(WindowWidth / 2  - font:getWidth(text) / 2), math.floor(WindowHeight / 2 - font:getHeight() / 2))
    end
end

local function boombExplode(boomb)
    print("boomb explode")

    ExplosionSoundEffect:play()

    local function checkPlayerBoombed(plr, explosionEffect)
        local plrCenterX = plr.x + PlayerSize / 2
        local plrCenterY = plr.y + PlayerSize / 2

        local horizontalTopY = explosionEffect.y
        local horizontalBottomY = explosionEffect.y + TileSize
        local horizontalLeftX = explosionEffect.x - boomb.lengthLeft * TileSize
        local horizontalRightX = explosionEffect.x + boomb.lengthRight * TileSize + TileSize - ExplosionEffectPad * 2

        local verticleLeftX = explosionEffect.x
        local verticleRightX = explosionEffect.x + TileSize
        local verticleTopY = explosionEffect.y - boomb.heightUp * TileSize
        local verticleBottomY = explosionEffect.y + boomb.heightDown * TileSize + TileSize - ExplosionEffectPad * 2

        if (plrCenterX <= horizontalRightX) and (plrCenterX >= horizontalLeftX) and (plrCenterY >= horizontalTopY) and (plrCenterY <= horizontalBottomY) then
            print("yes is hit")
            killPlayer(plr)
            checkWinner(plr)
            return true
        end

        if (plrCenterX <= verticleRightX) and (plrCenterX >= verticleLeftX) and (plrCenterY >= verticleTopY) and (plrCenterY <= verticleBottomY) then
            print("yes is hit")
            killPlayer(plr)
            checkWinner(plr)
            return true
        end

        return false
    end

    local function checkHitCrate(boomb)
        print("explosion", boomb.lengthRight, boomb.lengthLeft, boomb.heightUp, boomb.heightDown)

        boomb.cratesToDestroy = {}

        for i = 0, boomb.lengthRight do
            local tile = Map[boomb.tileX + i][boomb.tileY]
            if tile.isCrate then
                boomb.lengthRight = i - 1
                table.insert(boomb.cratesToDestroy, tile)
                break
            end
        end

        for i = 0, boomb.lengthLeft do
            local tile = Map[boomb.tileX - i][boomb.tileY]
            if tile.isCrate then
                boomb.lengthLeft = i - 1
                table.insert(boomb.cratesToDestroy, tile)
                break
            end
        end

        for i = 0, boomb.heightUp do
            local tile = Map[boomb.tileX][boomb.tileY - i]
            if tile.isCrate then
                boomb.heightUp = i - 1
                table.insert(boomb.cratesToDestroy, tile)
                break
            end
        end

        for i = 0, boomb.heightDown do
            local tile = Map[boomb.tileX][boomb.tileY + i]
            if tile.isCrate then
                boomb.heightDown = i - 1
                table.insert(boomb.cratesToDestroy, tile)
                break
            end
        end

        print("explosion2", boomb.lengthRight, boomb.lengthLeft, boomb.heightUp, boomb.heightDown)
    end

    local function destroyCrate(boomb)
        for _, crateTile in pairs(boomb.cratesToDestroy) do
            crateTile.isCrate = false
            crateTile.collision = false
        end
    end

    checkHitCrate(boomb)

    local explosionEffect = {
        x = (boomb.tileX - 1) * TileSize + ExplosionEffectPad,
        y = (boomb.tileY - 1) * TileSize + ExplosionEffectPad,
        lengthRight = boomb.lengthRight * TileSize + TileSize - ExplosionEffectPad * 2,
        heightDown = boomb.heightDown * TileSize + TileSize - ExplosionEffectPad * 2,
        lengthLeft = boomb.lengthLeft * TileSize,
        heightUp = boomb.heightUp * TileSize,
    }

    destroyCrate(boomb)

    checkPlayerBoombed(PlayerOne, explosionEffect)
    checkPlayerBoombed(PlayerTwo, explosionEffect)

    ExplosionEffects[boomb.id] = explosionEffect

    Timer.after(1, function ()
        ExplosionEffects[boomb.id] = false
        Boombs[boomb.id] = false
    end)
end

local function dropBoomb(plr)
    if not plr.alive then
        return
    end

    if plr.boombCooldown then
        return
    end
    plr.boombCooldown = true
    Timer.after(BoombCooldownTime, function() plr.boombCooldown = false end)

    local boomb = {}

    boomb.id = BoombCounter
    BoombCounter = BoombCounter + 1

    local playerCenterX = (plr.x + PlayerSize / 2)
    local playerCenterY = (plr.y + PlayerSize / 2)
    local playerTileX = math.floor((playerCenterX / TileSize) + 1)
    local playerTileY = math.floor((playerCenterY / TileSize) + 1)

    local boombTileX = playerTileX
    local boombTileY = playerTileY

    local boombX = (boombTileX - 1) * TileSize + BoombSize
    local boombY = (boombTileY - 1) * TileSize + BoombSize

    boomb.x = boombX
    boomb.y = boombY
    boomb.tileX = boombTileX
    boomb.tileY = boombTileY

    print(boombX, boombY - 1)

    for i = 0, 3 do
        if Map[boombTileX + i][boombTileY].isStone then
            boomb.lengthRight = i - 1
            break
        end
        boomb.lengthRight = 3
    end
    for i = 0, 3 do
        if Map[boombTileX - i][boombTileY].isStone then
            boomb.lengthLeft = i - 1
            break
        end
        boomb.lengthLeft = 3
    end
    for i = 0, 3 do
        if Map[boombTileX][boombTileY - i].isStone then
            boomb.heightUp = i - 1
            break
        end
        boomb.heightUp = 3
    end
    for i = 0, 3 do
        if Map[boombTileX][boombTileY + i].isStone then
            boomb.heightDown = i - 1
            break
        end
        boomb.heightDown = 3
    end
    print(boomb.lengthRight, boomb.lengthLeft, boomb.heightUp, boomb.heightDown)

    print(plr.name .. " drop boomb")
    print("player is at tile", playerTileX, playerTileY)
    print("boomb is at tile", boombTileX, boombTileY)

    Boombs[boomb.id] = boomb

    Timer.after(BoombDetonateTime, function ()
        boombExplode(boomb)
    end)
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

    if (key == PlayerOne.controls[5]) then
        dropBoomb(PlayerOne)
        return
    end
    if (key == PlayerTwo.controls[5]) then
        dropBoomb(PlayerTwo)
        return
    end

    HeldDownKeys[key] = true
end

function love.keyreleased(key)
    HeldDownKeys[key] = false
end