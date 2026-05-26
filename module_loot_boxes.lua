-- module_loot_boxes.lua

local Public = {}

local Memory = require 'memory'

local Math = require 'math'

local table_of_chests = { 'wooden-chest', 'iron-chest', 'steel-chest' }

local loot_chest_wooden = {}

loot_chest_wooden[ 1 ] = { name = 'coal', count = 42 }

loot_chest_wooden[ 2 ] = { name = 'raw-fish', count = 10 }

loot_chest_wooden[ 3 ] = { name = 'repair-pack', count = 30 }

loot_chest_wooden[ 4 ] = { name = 'modular-armor', count = 1 }

loot_chest_wooden[ 5 ] = { name = 'night-vision-equipment', count = 1 }

loot_chest_wooden[ 6 ] = { name = 'discharge-defense-equipment', count = 1 }

loot_chest_wooden[ 7 ] = { name = 'personal-laser-defense-equipment', count = 1 }

loot_chest_wooden[ 8 ] = { name = 'solar-panel-equipment', count = 10 }

loot_chest_wooden[ 9 ] = { name = 'solid-fuel', count = 10 }

local loot_chest_iron = {}

loot_chest_iron[ 1 ] = { name = 'car', count = 1 }

loot_chest_iron[ 2 ] = { name = 'construction-robot', count = 10 }

loot_chest_iron[ 3 ] = { name = 'defender-capsule', count = 10 }

loot_chest_iron[ 4 ] = { name = 'land-mine', count = 25 }

loot_chest_iron[ 5 ] = { name = 'stone-wall', count = 50 }

loot_chest_iron[ 6 ] = { name = 'piercing-rounds-magazine', count = 100 }

loot_chest_iron[ 7 ] = { name = 'piercing-shotgun-shell', count = 20 }

loot_chest_iron[ 8 ] = { name = 'flamethrower-ammo', count = 20 }

loot_chest_iron[ 9 ] = { name = 'rocket', count = 100 }

loot_chest_iron[ 10 ] = { name = 'grenade', count = 50 }

loot_chest_iron[ 11 ] = { name = 'cannon-shell', count = 50 }

loot_chest_iron[ 12 ] = { name = 'power-armor', count = 1 }

loot_chest_iron[ 13 ] = { name = 'battery-equipment', count = 1 }

loot_chest_iron[ 14 ] = { name = 'personal-roboport-equipment', count = 1 }

loot_chest_iron[ 15 ] = { name = 'energy-shield-equipment', count = 1 }

loot_chest_iron[ 16 ] = { name = 'exoskeleton-equipment', count = 1 }

loot_chest_iron[ 17 ] = { name = 'rocket-fuel', count = 2 }

local loot_chest_steel = {}

loot_chest_steel[ 1 ] = { name = 'tank', count = 1 }

loot_chest_steel[ 2 ] = { name = 'destroyer-capsule', count = 10 }

loot_chest_steel[ 3 ] = { name = 'distractor-capsule', count = 10 }

loot_chest_steel[ 4 ] = { name = 'gun-turret', count = 10 }

loot_chest_steel[ 5 ] = { name = 'uranium-rounds-magazine', count = 50 }

loot_chest_steel[ 6 ] = { name = 'explosive-rocket', count = 50 }

loot_chest_steel[ 7 ] = { name = 'cluster-grenade', count = 25 }

loot_chest_steel[ 8 ] = { name = 'explosive-cannon-shell', count = 25 }

loot_chest_steel[ 9 ] = { name = 'uranium-cannon-shell', count = 25 }

loot_chest_steel[ 10 ] = { name = 'explosive-uranium-cannon-shell', count = 25 }

loot_chest_steel[ 11 ] = { name = 'power-armor-mk2', count = 1 }

loot_chest_steel[ 12 ] = { name = 'battery-mk2-equipment', count = 1 }

loot_chest_steel[ 13 ] = { name = 'personal-roboport-mk2-equipment', count = 1 }

loot_chest_steel[ 14 ] = { name = 'energy-shield-mk2-equipment', count = 1 }

loot_chest_steel[ 15 ] = { name = 'fusion-reactor-equipment', count = 1 }

loot_chest_steel[ 16 ] = { name = 'nuclear-fuel', count = 1 }

function Public.on_chunk_generated( event )

    if event.surface.name == 'nauvis' then return end

    local global_memory = Memory.get_global_memory()

    local chunk_position = { x = event.area.left_top.x, y = event.area.left_top.y }

    for x = 0, 31 do

        for y = 0, 31 do

            if Math.random( 1, global_memory.loot_box_chance ) == 1 then

                local tile_position = { x = chunk_position.x + x, y = chunk_position.y + y }

                if event.surface.can_place_entity( { name = 'wooden-chest', force = 'enemy', position = tile_position } ) then

                    local chest_name = table_of_chests[ Math.random( 1, #table_of_chests ) ]

                    event.surface.create_entity( { name = chest_name, force = 'enemy', position = tile_position } )

                end

            end

        end

    end

end

function Public.on_player_died( event )

    -- if not ( event.cause and event.cause.valid ) then return end

    -- local player_cause = nil

    -- if event.cause.name == 'character' then

    --     player_cause = event.cause.player

    -- elseif event.cause.type == 'car' then

    --     local driver = event.cause.get_driver()

    --     if driver and driver.player then player_cause = driver.player end

    -- end

    -- if not ( player_cause and player_cause.valid ) then return end

    -- local player_cause_inventory = player_cause.get_inventory( defines.inventory.character_main )

    local player_died = game.get_player( event.player_index )

    if not ( player_died and player_died.valid ) then return end

    local player_died_corpse = player_died.surface.find_entity( 'character-corpse', player_died.position )

    if player_died.index == player_died_corpse.character_corpse_player_index and player_died_corpse.has_items_inside() then

        local chest_inventory = player_died.surface.create_entity( { name = 'steel-chest', position = player_died.position, force = 'neutral' } )

        for name, count in pairs( player_died_corpse.get_inventory( defines.inventory.character_corpse ).get_contents() ) do

            local earned_loot = { name = name, count = count }

            -- Invalid ItemID: expected LuaItemPrototype, LuaItemStack, LuaItem or string.
            -- stack traceback:
            --     [C]: in function 'can_insert'
            --     __level__/module_loot_boxes.lua:169: in function 'on_player_died'

            -- if chest_inventory and chest_inventory.can_insert( earned_loot ) then

            --     chest_inventory.insert( earned_loot )

            -- end

            -- if player_cause_inventory and player_cause_inventory.can_insert( earned_loot ) then

            --     player_cause_inventory.insert( earned_loot )

            -- end

        end

        player_died_corpse.clear_items_inside()

    end

    player_died_corpse.destroy()

end

function Public.on_entity_died( event )

    if not ( event.entity and event.entity.valid ) then return end

    event.loot.clear()

    if not ( event.cause and event.cause.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_stage ~= 'ongoing_game' then return end

    local player_cause = nil

    if event.cause.name == 'character' then

        player_cause = event.cause.player

    elseif event.cause.type == 'car' then

        local driver = event.cause.get_driver()

        if driver and driver.player then player_cause = driver.player end

    end

    if not player_cause then return end

    local player_cause_inventory = player_cause.get_inventory( defines.inventory.character_main )

    if event.entity.type == 'tree' then event.loot.insert( { name = 'wood', count = 4 } ) end

    if event.entity.type == 'container' and event.entity.force.name == 'enemy' then

        if event.cause.name == 'character' or event.cause.type == 'car' then

            global_memory.game_players_memory[ player_cause.index ].boxes_looted = global_memory.game_players_memory[ player_cause.index ].boxes_looted + 1

        end

        local chosen_loot = {}

        if event.entity.name == 'wooden-chest' then chosen_loot = loot_chest_wooden[ Math.random( 1, #loot_chest_wooden ) ] end

        if event.entity.name == 'iron-chest' then chosen_loot = loot_chest_iron[ Math.random( 1, #loot_chest_iron ) ] end

        if event.entity.name == 'steel-chest' then chosen_loot = loot_chest_steel[ Math.random( 1, #loot_chest_steel ) ] end

        if player_cause_inventory and player_cause_inventory.can_insert( chosen_loot ) then

            player_cause_inventory.insert( chosen_loot )

            player_cause.create_local_flying_text( { position = event.entity.position, text = '[font=count-font]+' .. chosen_loot.count .. ' [item=' .. chosen_loot.name .. '][/font]', color = { r = 220, g = 220, b = 220 } } )

        end

    end

    if event.entity.type == 'car' then

        for name, count in pairs( event.entity.get_inventory( defines.inventory.car_ammo ).get_contents() ) do

            local earned_loot = { name = name, count = count }

            if player_cause_inventory and player_cause_inventory.can_insert( earned_loot ) then

                player_cause_inventory.insert( earned_loot )

            end

        end

        for name, count in pairs( event.entity.get_inventory( defines.inventory.car_trunk ).get_contents() ) do

            local earned_loot = { name = name, count = count }

            if player_cause_inventory and player_cause_inventory.can_insert( earned_loot ) then

                player_cause_inventory.insert( earned_loot )

            end

        end

    end

end

function Public.on_built_entity( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_stage ~= 'ongoing_game' then return end

    if event.entity.name == 'wooden-chest' or event.entity.name == 'iron-chest' or event.entity.name == 'steel-chest' then

        event.entity.destroy()

        player.print( 'It is not allowed to put chests.' )

    end

    if event.entity.name == 'gun-turret' then

        event.entity.minable = false

        event.entity.operable = false

        event.entity.get_inventory( defines.inventory.turret_ammo ).insert( { name = 'uranium-rounds-magazine', count = 10 } )

    end

    if event.entity.name == 'car' or event.entity.name == 'tank' then

        event.entity.force = player.force.name

        event.entity.minable = false

        event.entity.last_user = player.name

        event.entity.get_inventory( defines.inventory.fuel ).insert( { name = 'wood', count = 50 } )

        event.entity.get_inventory( defines.inventory.car_ammo ).insert( { name = 'cannon-shell', count = 200 } )

        event.entity.set_driver( player )

    end

end

function Public.on_player_joined_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    -- irgendein item scheint nicht mehr gültig zu sein
    -- loot_chest_wooden
    -- loot_chest_iron
    -- loot_chest_steel


    local global_memory = Memory.get_global_memory()

    if not global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = {} end

    if not global_memory.game_players_memory[ player.index ].boxes_looted then global_memory.game_players_memory[ player.index ].boxes_looted = 0 end

end

function Public.on_player_left_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = nil end

end

return Public