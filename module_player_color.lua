-- module_player_color.lua

local Public = {}

local Memory = require 'memory'

local table_insert = table.insert

local Math = require 'math'

local schedule = require 'schedule'

local table_of_colored_tiles = {}

table_of_colored_tiles[ 1 ] = { color_name = 'acid', tile_name = 'acid-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.559, g = 0.761, b = 0.157, a = 0.5 }, chat_color = { r = 0.708, g = 0.996, b = 0.134 } }
table_of_colored_tiles[ 2 ] = { color_name = 'green', tile_name = 'green-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.093, g = 0.768, b = 0.172, a = 0.5 }, chat_color = { r = 0.173, g = 0.824, b = 0.250 } }
table_of_colored_tiles[ 3 ] = { color_name = 'cyan', tile_name = 'cyan-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.275, g = 0.755, b = 0.712, a = 0.5 }, chat_color = { r = 0.335, g = 0.918, b = 0.866 } }
table_of_colored_tiles[ 4 ] = { color_name = 'blue', tile_name = 'blue-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.155, g = 0.540, b = 0.898, a = 0.5 }, chat_color = { r = 0.343, g = 0.683, b = 1 } }
table_of_colored_tiles[ 5 ] = { color_name = 'pink', tile_name = 'pink-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.929, g = 0.386, b = 0.514, a = 0.5 }, chat_color = { r = 1, g = 0.720, b = 0.833 } }
table_of_colored_tiles[ 6 ] = { color_name = 'purple', tile_name = 'purple-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.485, g = 0.111, b = 0.659, a = 0.5 }, chat_color = { r = 0.821, g = 0.440, b = 0.998 } }
table_of_colored_tiles[ 7 ] = { color_name = 'brown', tile_name = 'brown-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.300, g = 0.117, b = 0, a = 0.5 }, chat_color = { r = 0.757, g = 0.522, b = 0.371 } }
table_of_colored_tiles[ 8 ] = { color_name = 'black', tile_name = 'black-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.1, g = 0.1, b = 0.1, a = 0.5 }, chat_color = { r = 0.5, g = 0.5, b = 0.5 } }
table_of_colored_tiles[ 9 ] = { color_name = 'white', tile_name = 'refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 1, g = 1, b = 1, a = 0.5 }, chat_color = { r = 1, g = 1, b = 1 }  }
table_of_colored_tiles[ 10 ] = { color_name = 'yellow', tile_name = 'yellow-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.835, g = 0.666, b = 0.077, a = 0.5 }, chat_color = { r = 1, g = 0.828, b = 0.231 } }
table_of_colored_tiles[ 11 ] = { color_name = 'orange', tile_name = 'orange-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.869, g = 0.5, b = 0.130, a = 0.5 }, chat_color = { r = 1, g = 0.630, b = 0.259 } }
table_of_colored_tiles[ 12 ] = { color_name = 'red', tile_name = 'red-refined-concrete', position = { x = 1, y = 1 }, player_color = { r = 0.815, g = 0.024, b = 0, a = 0.5 }, chat_color = { r = 1, g = 0.266, b = 0.241 } }

local function draw_a_circle_of_colored_dots()

    local circle_position = { x = 0.5, y = 0.5 }

    local distance = 6.5

    local angle = 0

    local sides = #table_of_colored_tiles

    local factor = Math.pi / sides

    local table_of_positions = {}

    for index = 1, sides do

        local x = circle_position.x + Math.cos( angle + ( index + index - 1 ) * factor ) * distance

        local y = circle_position.y + Math.sin( angle + ( index + index - 1 ) * factor ) * distance

        table_insert( table_of_positions, { x = Math.floor( x ), y = Math.floor( y ) } )

    end

    local table_of_tiles = {}

    for index, position in pairs( table_of_positions ) do

        table_of_colored_tiles[ index ].position = position

        table_insert( table_of_tiles, { name = table_of_colored_tiles[ index ].tile_name, position = position } )

    end

    game.surfaces.nauvis.set_tiles( table_of_tiles, true )

end

function Public.on_player_joined_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    local index = 1

    player.color = table_of_colored_tiles[ index ].player_color

    player.chat_color = table_of_colored_tiles[ index ].chat_color

    if not global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = {} end

    if not global_memory.game_players_memory[ player.index ].selected_color then global_memory.game_players_memory[ player.index ].selected_color = table_of_colored_tiles[ index ].color_name end

    if global_memory.is_the_circle_drawn_of_colored_dots == false then

        schedule.add( game.tick + 60, draw_a_circle_of_colored_dots, { x = 0, y = 0 } )

        global_memory.is_the_circle_drawn_of_colored_dots = true

    end

end

function Public.on_player_changed_position( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    if player.surface.name ~= 'nauvis' then return end

    local global_memory = Memory.get_global_memory()

    local player_memory = global_memory.game_players_memory[ player.index ]

    if not player_memory then return end

    for index, item in pairs( table_of_colored_tiles ) do

        if player_memory.selected_color ~= item.color_name then

            if Math.floor( player.position.x ) == item.position.x and Math.floor( player.position.y ) == item.position.y then

                player.color = item.player_color

                player.chat_color = item.chat_color

                player_memory.selected_color = item.color_name

                return

            end

        end

    end

end

function Public.on_player_left_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = nil end

end

return Public