-- Game Title: Panda's Quest

-- Game states
GAME_STATE = {
    MENU = 0,
    LEVEL1 = 1,
    INTRO = 2,
    GAME_OVER = 3,
    LEVEL2 = 4
}

current_state = GAME_STATE.MENU

-- Menu variables
menu_selection = 1
menu_options = {"LEVEL 1 - LOOKS CAN BE DECEIVING", "LEVEL 2 - HIDDEN DEPTHS"}

-- Player variables
herox = 8
heroy = 120
jumping = false
jump_speed = -4
gravity = 0.3
jumps_remaining = 2
anim_time = 0
walk_frame = 1
flip = 0
attacking = false
attack_frame = 0
player_health = 5
hurt_cooldown = 0
score = 0

-- Game over state
game_over = false

-- Level-specific variables
level_complete = false
intro_timer = 0

-- Enemy, coin, and chest lists
enemies = {}
coins = {}
chest = nil

-- Level design
LEVEL1_DATA = {
    enemies = {
        {x = 180, y = 80, health = 2, sprite = 10},
        {x = 150, y = 40, health = 2, sprite = 10},
        {x = 200, y = 40, health = 2, sprite = 10}
    },
    coins = {
        {x = 80, y = 120, sprite = 8},
        {x = 120, y = 80, sprite = 8},
        {x = 160, y = 120, sprite = 8}
    },
    map_offset = 0,
    chest = {
        x = 200, -- Map (25, 5) = (25*8, 5*8) = (200, 40)
        y = 40,
        sprite_closed = 32,
        sprite_open = 33
    }
}

LEVEL2_DATA = {
    enemies = {
        {x = 216, y = 16, health = 2, sprite = 12},
        {x = 232, y = 120, health = 2, sprite = 12},
        {x = 72, y = 120, health = 2, sprite = 12}
    },
    coins = {
        {x = 8, y = 56, sprite = 8},
        {x = 216, y = 16, sprite = 8},
        {x = 72, y = 56, sprite = 8}
    },
    map_offset = 30,
    chest = {
        x = 144, -- Map (48, 5) = (48*8 - 30*8, 5*8) = (144, 40)
        y = 40,
        sprite_closed = 32,
        sprite_open = 33
    }
}

-- Checks if a tile at (tileX, tileY) is solid (tile IDs 16, 17, or 18).
-- Adjusts tileX for Level 2's map offset.
function isSolidTile(tileX, tileY)
    local tileID = mget(tileX + (current_state == GAME_STATE.LEVEL2 and LEVEL2_DATA.map_offset or 0), tileY)
    return tileID == 16 or tileID == 17 or tileID == 18
end

-- Resets game state for the specified level (LEVEL1 or LEVEL2).
-- Initializes player position, health, enemies, coins, and chest.
function resetGame(level)
    herox = 8
    heroy = 120
    player_health = 5
    hurt_cooldown = 0
    game_over = false
    level_complete = false
    
    local level_data = level == GAME_STATE.LEVEL2 and LEVEL2_DATA or LEVEL1_DATA
    enemies = {}
    for i, enemy in ipairs(level_data.enemies) do
        table.insert(enemies, {
            x = enemy.x,
            y = enemy.y,
            health = enemy.health,
            sprite = enemy.sprite
        })
    end
    
    coins = {}
    for i, coin in ipairs(level_data.coins) do
        table.insert(coins, {
            x = coin.x,
            y = coin.y,
            sprite = coin.sprite
        })
    end
    
    chest = {
        x = level_data.chest.x,
        y = level_data.chest.y,
        sprite_closed = level_data.chest.sprite_closed,
        sprite_open = level_data.chest.sprite_open,
        has_opened = false
    }
end

-- Main game loop, called every frame.
-- Clears screen and directs to appropriate state handler (menu, intro, game, or game over).
function TIC()
    cls()
    
    if current_state == GAME_STATE.MENU then
        drawMenu()
    elseif current_state == GAME_STATE.INTRO then
        drawIntro()
    elseif current_state == GAME_STATE.LEVEL1 or current_state == GAME_STATE.LEVEL2 then
        runGame()
    elseif current_state == GAME_STATE.GAME_OVER then
        drawGameOver()
    end
end

-- Draws the main menu screen.
-- Displays title, level options, and handles navigation/selection with up/down and Z keys.
function drawMenu()
    print("PANDA'S QUEST", 50, 30, 15, false, 2)
    
    for i, option in ipairs(menu_options) do
        local color = i == menu_selection and 11 or 12
        print(option, 40, 70 + i * 20, color, false, 1)
    end
    
    print("PRESS Z TO START", 60, 130, 13)
    
    if btnp(0) and menu_selection > 1 then
        menu_selection = menu_selection - 1
    end
    if btnp(1) and menu_selection < #menu_options then
        menu_selection = menu_selection + 1
    end
    
    if btnp(4) then
        current_state = GAME_STATE.INTRO
        intro_timer = 180
        resetGame(menu_selection == 1 and GAME_STATE.LEVEL1 or GAME_STATE.LEVEL2)
    end
end

-- Displays the intro screen for the selected level.
-- Shows level name and tagline, transitions to game after 180 frames.
function drawIntro()
    if current_state == GAME_STATE.INTRO then
        if menu_selection == 1 then
            print("LEVEL 1", 100, 50, 12)
            print("LOOKS CAN BE DECEIVING", 50, 70, 12)
        else
            print("LEVEL 2", 100, 50, 12)
            print("HIDDEN DEPTHS", 80, 70, 12)
        end
        print("GET READY!", 90, 90, 11)
        
        intro_timer = intro_timer - 1
        if intro_timer <= 0 then
            current_state = menu_selection == 1 and GAME_STATE.LEVEL1 or GAME_STATE.LEVEL2
        end
    end
end

-- Handles gameplay logic for Level 1 and Level 2.
-- Manages map, coins, chest, player movement, enemies, goals, and rendering.
function runGame()
    -- Load level data based on current state
    local level_data = current_state == GAME_STATE.LEVEL2 and LEVEL2_DATA or LEVEL1_DATA
    
    -- Draw the map at the appropriate offset
    map(level_data.map_offset, 0, 30, 17, 0, 0)
    
    -- Handle coin collection
    local coins_to_remove = {}
    for i, coin in ipairs(coins) do
        local distanceX = math.abs(herox - coin.x)
        local distanceY = math.abs(heroy - coin.y)
        if distanceX < 6 and distanceY < 6 then
            table.insert(coins_to_remove, i)
            score = score + 10
        else
            local anim_frame = (time()//200 % 2)
            spr(coin.sprite + anim_frame, coin.x, coin.y)
        end
    end
    
    -- Remove collected coins
    for i = #coins_to_remove, 1, -1 do
        table.remove(coins, coins_to_remove[i])
    end
    
    -- Handle chest interaction
    if chest then
        local distanceX = math.abs(herox - chest.x)
        local distanceY = math.abs(heroy - chest.y)
        if distanceX < 6 and distanceY < 6 and not chest.has_opened then
            score = score + 50
            chest.has_opened = true
        end
        local sprite = chest.has_opened and chest.sprite_open or chest.sprite_closed
        spr(sprite, chest.x, chest.y)
    end
    
    -- Handle player movement (left/right)
    local moving = false
    local newx = herox
    local newy = heroy

    if btn(2) then
        newx = herox - 1.5
        flip = 1
        moving = true
    end
    
    if btn(3) then
        newx = herox + 1.5
        flip = 0
        moving = true
    end

    -- Check for solid tiles to prevent walking through walls
    local leftTileX = math.floor(newx / 8)
    local rightTileX = math.floor((newx + 7) / 8)
    local tileY = math.floor((heroy + 7) / 8)
    if not (isSolidTile(leftTileX, tileY) or isSolidTile(rightTileX, tileY)) then
        herox = newx
        if herox < 0 then herox = 0 end
        if herox > 232 then herox = 232 end
    end

    -- Check for ground collision to reset jumps
    local bottomTileX = math.floor((herox + 4) / 8)
    local bottomTileY = math.floor((heroy + 8) / 8)
    if isSolidTile(bottomTileX, bottomTileY) and jump_speed >= 0 then
        heroy = (bottomTileY - 1) * 8
        jumps_remaining = 2
        jumping = false
        jump_speed = 0
    else
        jumping = true
    end
    
    -- Handle jumping (up to two jumps)
    if btnp(0) and (not jumping or jumps_remaining > 0) then
        jumping = true
        jump_speed = -4
        jumps_remaining = jumps_remaining - 1
    end
    
    -- Apply gravity and check for ceiling collision
    if jumping then
        newy = heroy + jump_speed
        jump_speed = jump_speed + gravity
        local topTileX = math.floor((herox + 4) / 8)
        local topTileY = math.floor(newy / 8)
        if newy < heroy and isSolidTile(topTileX, topTileY) then
            newy = (topTileY + 1) * 8
            jump_speed = 0
        end
        heroy = newy
    end
    
    -- Check if player reached the level goal
    local playerTileX = math.floor(herox / 8)
    local playerTileY = math.floor(heroy / 8)
    if (current_state == GAME_STATE.LEVEL1 and playerTileX == 29 and playerTileY == 2) or
       (current_state == GAME_STATE.LEVEL2 and herox >= 208 and herox < 216 and heroy >= 40 and heroy < 48) then
        level_complete = true
        game_over = true
    end

    -- Determine player sprite based on state (hurt, attacking, jumping, moving)
    local sprite_id = 0
    
    if hurt_cooldown > 0 and time()%10 < 5 then
        sprite_id = 5
    elseif attacking then
        sprite_id = 4 + attack_frame//5
        attack_frame = attack_frame + 1
        if attack_frame > 10 then
            attacking = false
            attack_frame = 0
        end
    elseif jumping then
        sprite_id = 3
    elseif moving then
        anim_time = anim_time + 1
        if anim_time > 10 then
            anim_time = 0
            walk_frame = 3 - walk_frame
        end
        sprite_id = walk_frame
    end
    
    -- Initiate attack when Z is pressed
    if btnp(4) and not attacking then
        attacking = true
        attack_frame = 0
    end
    
    -- Handle enemy movement and attacks
    local to_remove = {}
    
    for i, enemy in ipairs(enemies) do
        if enemy.health > 0 then
            -- Move enemy toward player
            local newEnemyX = enemy.x
            if herox > enemy.x then
                newEnemyX = enemy.x + 0.5
            else
                newEnemyX = enemy.x - 0.5
            end
            
            -- Check for solid tiles to prevent enemy walking through walls
            local leftTileX = math.floor(newEnemyX / 8)
            local rightTileX = math.floor((newEnemyX + 7) / 8)
            local tileY = math.floor((enemy.y + 7) / 8)
            if not (isSolidTile(leftTileX, tileY) or isSolidTile(rightTileX, tileY)) then
                enemy.x = newEnemyX
            end
            
            -- Apply gravity to enemy if not on solid ground
            local newEnemyY = enemy.y
            if not isSolidTile(math.floor((enemy.x + 4) / 8), math.floor((enemy.y + 8) / 8)) then
                newEnemyY = enemy.y + gravity
            end
            enemy.y = newEnemyY
            
            -- Check if player attack hits enemy
            local distanceX = math.abs(herox - enemy.x)
            local distanceY = math.abs(heroy - enemy.y)
            
            if attacking and distanceX < 16 and distanceY < 12 then
                enemy.health = enemy.health - 1
                if enemy.health <= 0 then
                    table.insert(to_remove, i)
                end
            end
            
            -- Render enemy with animation
            local anim_frame = (time()//200 % 2)
            spr(enemy.sprite + anim_frame, enemy.x, enemy.y)
        end
    end
    
    -- Remove defeated enemies
    for i = #to_remove, 1, -1 do
        table.remove(enemies, to_remove[i])
        score = score + 50
    end
    
    -- Handle enemy attacks on player
    if hurt_cooldown <= 0 then
        for _, enemy in ipairs(enemies) do
            if enemy.health > 0 then
                local distanceX = math.abs(herox - enemy.x)
                local distanceY = math.abs(heroy - enemy.y)
                
                if distanceX < 4 and distanceY < 4 then
                    player_health = player_health - 1
                    hurt_cooldown = 30
                    herox = herox + (herox > enemy.x and 10 or -10)
                    if player_health <= 0 then
                        game_over = true
                    end
                    break
                end
            end
        end
    else
        hurt_cooldown = hurt_cooldown - 1
    end
    
    -- Render player sprite
    spr(sprite_id, herox, heroy, 0, 1, flip)
    
    -- Draw health bar
    for i=1,player_health do
        spr(6, 10*i, 10)
    end
    
    -- Display score
    print("SCORE: "..score, 180, 10, 12)
    
    -- Transition to game over if game ended
    if game_over then
        current_state = GAME_STATE.GAME_OVER
    end
end

-- Draws the game over screen.
-- Shows completion or failure message, score, and menu options.
function drawGameOver()
    cls()
    if level_complete then
        print("LEVEL COMPLETE!", 80, 60, 11)
        print("SCORE: "..score, 90, 70, 12)
        print("PRESS Z TO MAIN MENU", 60, 100, 13)
        if current_state == GAME_STATE.LEVEL1 then
            print("PRESS A TO NEXT LEVEL", 60, 110, 13)
        end
    else
        print("GAME OVER!", 90, 60, 12)
        print("SCORE: "..score, 90, 70, 12)
        print("PRESS Z TO MAIN MENU", 60, 100, 13)
    end
    
    if btnp(4) then
        current_state = GAME_STATE.MENU
        menu_selection = 1
    elseif btnp(5) and level_complete and current_state == GAME_STATE.LEVEL1 then
        current_state = GAME_STATE.INTRO
        intro_timer = 180
        menu_selection = 2
        resetGame(GAME_STATE.LEVEL2)
    end
end