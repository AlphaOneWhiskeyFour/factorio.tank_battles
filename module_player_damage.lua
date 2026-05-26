-- module_player_damage.lua

local Public = {}

local Memory = require 'memory'

local Math = require 'math'

function Public.on_entity_damaged( event )

    if not ( event.entity and event.entity.valid and event.entity.unit_number ) then return end

    if not ( event.cause and event.cause.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if event.final_damage_amount < 1 then return end

    if event.entity.type == 'container' then return end

    if event.cause.name == 'character' then

        -- damage_caused' (a nil value)
        global_memory.game_players_memory[ event.cause.player.index ].damage_caused = global_memory.game_players_memory[ event.cause.player.index ].damage_caused + event.final_damage_amount

    elseif event.cause.type == 'car' then

        local driver = event.cause.get_driver()

        if driver and driver.player and driver.player.index then

            global_memory.game_players_memory[ driver.player.index ].damage_caused = global_memory.game_players_memory[ driver.player.index ].damage_caused + event.final_damage_amount

        end

    end

    if not damages_to_draw then damages_to_draw = {} end

    if not damages_to_draw[ event.entity.unit_number ] then damages_to_draw[ event.entity.unit_number ] = { surface = event.entity.surface, position = event.entity.position, damage_caused = 0 } end

    damages_to_draw[ event.entity.unit_number ].damage_caused = damages_to_draw[ event.entity.unit_number ].damage_caused + event.final_damage_amount

end

function Public.on_30th_tick()

    if damages_to_draw == nil then return end

    for _, player in pairs( game.connected_players ) do

        for _, item in pairs( damages_to_draw ) do player.create_local_flying_text( { position = item.position, text = Math.ceil( item.damage_caused ), color = { r = 1, g = 0, b = 1 } } ) end

    end

    damages_to_draw = nil

end

function Public.on_player_joined_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if not global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = {} end

    if not global_memory.game_players_memory[ player.index ].damage_caused then global_memory.game_players_memory[ player.index ].damage_caused = 0 end

end

function Public.on_player_left_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = nil end

end

return Public