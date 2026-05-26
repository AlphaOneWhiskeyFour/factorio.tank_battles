-- module_player_scoreboard.lua

local Public = {}

local Memory = require 'memory'

local Math = require 'math'

local filepath = 'scoreboard'

local gui_name_top_button = filepath .. 'top_button'

local gui_name_center_frame = filepath .. 'center_frame'

local gui_name_center_button_close = filepath .. 'center_button_close'

local gui_name_center_camera_frame = filepath .. 'center_camera_frame'

local gui_name_center_camera_observation = filepath .. 'center_camera_observation'

local gui_name_center_camera_button_close = filepath .. 'center_camera_button_close'

local function draw_top_button( player )

    if player.gui.top[ gui_name_top_button ] then player.gui.top[ gui_name_top_button ].destroy() end

    local element_button = player.gui.top.add( { type = 'sprite-button', name = gui_name_top_button, caption = 'SCOREBOARD', tooltip = '' } )

    element_button.style.width = 150

    element_button.style.height = 40

    element_button.style.font_color = { r = 1, g = 1, b = 1 }

end

local function draw_center_frame( player )

    if player.gui.center[ gui_name_center_frame ] then player.gui.center[ gui_name_center_frame ].destroy() end

    local global_memory = Memory.get_global_memory()

    local element_frame = player.gui.center.add( { type = 'frame', name = gui_name_center_frame, caption = 'Scoreboard', direction = 'vertical' } )

    local element_table = element_frame.add( { type = 'table', column_count = 9, draw_horizontal_lines = true } )

    element_table.style.padding = 0

    element_table.style.margin = 0

    element_table.style.top_margin = 10

    element_table.style.vertical_align = 'center'

    element_table.style.horizontal_align = 'center'

    element_table.add( { type = 'label', caption = '#' } )

    element_table.add( { type = 'label', caption = '[entity=character][item=car][item=tank]', tooltip = 'NAME' } )

    element_table.add( { type = 'label', caption = '' } )

    element_table.add( { type = 'label', caption = '[item=tank][item=explosive-uranium-cannon-shell]', tooltip = 'WON ROUNDS' } )

    element_table.add( { type = 'label', caption = '[entity=character][img=utility/shoot_cursor_red]', tooltip = 'PLAYER KILLED' } )

    element_table.add( { type = 'label', caption = '[entity=character]☠', tooltip = 'PLAYER DEATHS' } )

    element_table.add( { type = 'label', caption = '[entity=wooden-chest-remnants][entity=iron-chest-remnants][entity=steel-chest-remnants]', tooltip = 'CHESTS LOOTED' } )

    element_table.add( { type = 'label', caption = '[item=tank][item=cannon-shell]', tooltip = 'DAMAGE CAUSED' } )

    element_table.add( { type = 'label', caption = '' } )

    local table_of_scores = {}

    for _, player_item in pairs( game.connected_players ) do

        local player_memory = global_memory.game_players_memory[ player_item.index ]

        local color = game.players[ player_item.index ].color

        color = { r = color.r * 0.6 + 0.4, g = color.g * 0.6 + 0.4, b = color.b * 0.6 + 0.4, a = 1 }

        table.insert( table_of_scores, { index = player_item.index, color = color, name = player_item.name, in_battle = player_memory.in_battle, is_spectator = player_memory.is_spectator, won_rounds = player_memory.won_rounds, player_killed = player_memory.player_killed, player_deaths = player_memory.player_deaths, boxes_looted = player_memory.boxes_looted, damage_caused = player_memory.damage_caused } )

    end

    local number_of_scores = #table_of_scores

    for index = 1, number_of_scores do

        if not table_of_scores[ index + 1 ] then break end

        if table_of_scores[ index ].won_rounds < table_of_scores[ index + 1 ].won_rounds then

            local key = table_of_scores[ index ]

            table_of_scores[ index ] = table_of_scores[ index + 1 ]

            table_of_scores[ index + 1 ] = key

        end

    end

    for index = 1, number_of_scores do

        element_table.add( { type = 'label', caption = index } )

        local element_label = element_table.add( { type = 'label', caption = table_of_scores[ index ].name } )

        element_label.style.font_color = table_of_scores[ index ].color

        local label_caption = '☠'

        local label_tooltip = 'IS DEAD'

        if table_of_scores[ index ].in_battle then label_caption = '[item=submachine-gun]' end

        if table_of_scores[ index ].in_battle then label_tooltip = 'IN BATTLE' end

        if table_of_scores[ index ].is_spectator then label_caption = '[item=night-vision-equipment]' end

        if table_of_scores[ index ].is_spectator then label_tooltip = 'IS SPECTATOR' end

        element_table.add( { type = 'label', caption = label_caption, tooltip = label_tooltip } )

        element_table.add( { type = 'label', caption = table_of_scores[ index ].won_rounds } )

        element_table.add( { type = 'label', caption = table_of_scores[ index ].player_killed } )

        element_table.add( { type = 'label', caption = table_of_scores[ index ].player_deaths } )

        element_table.add( { type = 'label', caption = table_of_scores[ index ].boxes_looted } )

        element_table.add( { type = 'label', caption = '[color=1,0,1]' ..  Math.ceil( table_of_scores[ index ].damage_caused ) .. '[/color]' } )

        local element_button = element_table.add( { type = 'button', name = 'observe_player_' .. table_of_scores[ index ].index, caption = 'OBSERVE' } )

        element_button.style.height = 18

    end

    for _, element_item in pairs( element_table.children ) do

        element_item.style.minimal_width = 80

        element_item.style.padding = 0

        element_item.style.margin = 0

        element_item.style.vertical_align = 'center'

        element_item.style.horizontal_align = 'center'

        element_item.style.font = 'default-tiny-bold'

    end

    local element_flow = element_frame.add( { type = 'flow' } )

    element_flow.style.top_margin = 15

    element_flow.style.horizontal_align = 'right'

    element_flow.style.horizontally_stretchable = true

    element_flow.add( { type = 'button', name = gui_name_center_button_close, style = 'rounded_button', caption = 'CLOSE' } )

end

local function draw_camera_observation_frame( supervisor_index, player_index )

    local supervisor = game.players[ supervisor_index ]

    local player = game.players[ player_index ]

    if not ( supervisor and supervisor.valid ) then return end

    if not ( player and player.valid ) then return end

    if supervisor.gui.center[ gui_name_center_camera_frame ] then supervisor.gui.center[ gui_name_center_camera_frame ].destroy() end

    local global_memory = Memory.get_global_memory()

    local element_frame = supervisor.gui.center.add( { type = 'frame', name = gui_name_center_camera_frame, direction = 'vertical' } )

    element_frame.style.padding = 0

    local element_camera = element_frame.add( { type = 'camera', name = gui_name_center_camera_observation, position = player.position, zoom = 0.3 } )

    element_camera.style.width = 832

    element_camera.style.height = 624

    local element_flow = element_frame.add( { type = 'flow' } )

    element_flow.style.horizontal_align = 'right'

    element_flow.style.horizontally_stretchable = true

    element_flow.add( { type = 'button', name = gui_name_center_camera_button_close, style = 'rounded_button', caption = 'CLOSE' } )

    if not global_memory.game_players_camera[ supervisor_index ] then global_memory.game_players_camera[ supervisor_index ] = player_index end

end

function show_gui_player_scoreboard( player )

    draw_center_frame( player )

end

function hide_gui_player_scoreboard( player )

    if player.gui.center[ gui_name_center_frame ] then player.gui.center[ gui_name_center_frame ].destroy() end

end

function hide_gui_player_camera( player )

    if player.gui.center[ gui_name_center_camera_frame ] then player.gui.center[ gui_name_center_camera_frame ].visible = false end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_players_camera[ player.index ] then global_memory.game_players_camera[ player.index ] = nil end

end

function Public.on_tick()

    local global_memory = Memory.get_global_memory()

    if global_memory.game_stage ~= 'ongoing_game' then return end

    for supervisor_index, player_index in pairs( global_memory.game_players_camera ) do

        local supervisor = game.players[ supervisor_index ]

        local player = game.players[ player_index ]

        if supervisor.gui.center[ gui_name_center_camera_frame ] then supervisor.gui.center[ gui_name_center_camera_frame ].children[ 1 ].position = player.position end

    end

end

function Public.on_gui_click( event )

    if not ( event and event.element and event.element.valid ) then return end

    local element_name = event.element.name

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if element_name == gui_name_top_button then

        if player.gui.center[ gui_name_center_frame ] then

            -- if player.gui.center[ gui_name_center_frame ].visible == true then

            --     player.gui.center[ gui_name_center_frame ].visible = false

            -- else

            --     player.gui.center[ gui_name_center_frame ].visible = true

            -- end

            player.gui.center[ gui_name_center_frame ].destroy()

        else

            draw_center_frame( player )

        end

    end

    if element_name == gui_name_center_button_close then player.gui.center[ gui_name_center_frame ].visible = false end

    if string.sub( element_name, 1, 14 ) == 'observe_player' then

        local observe_player_index = tonumber( string.sub( element_name, 16, string.len( element_name ) ) )

        if player.admin then

            draw_camera_observation_frame( player.index, observe_player_index )

        elseif global_memory.game_stage == 'ongoing_game' then

            if player.force.name == 'force_spectator' then

                if player.index ~= observe_player_index then

                    hide_gui_player_scoreboard( player )

                    draw_camera_observation_frame( player.index, observe_player_index )

                else

                    player.print( 'Wanting to watch yourself sounds nice, but it does not make sense.' )

                end

            else

                player.print( 'It borders on cheating while you are still in battle to want to watch someone else.' )

            end

        else

            player.print( 'If you want to watch, nothing is going on right now.' )

        end

    end

    if element_name == gui_name_center_camera_button_close then

        hide_gui_player_camera( player )

        show_gui_player_scoreboard( player )

    end

end

function Public.on_player_joined_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if not global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = {} end

    if not global_memory.game_players_memory[ player.index ].in_battle then global_memory.game_players_memory[ player.index ].in_battle = false end

    if not global_memory.game_players_memory[ player.index ].is_spectator then global_memory.game_players_memory[ player.index ].is_spectator = false end

    if not global_memory.game_players_memory[ player.index ].won_rounds then global_memory.game_players_memory[ player.index ].won_rounds = 0 end

    if not global_memory.game_players_memory[ player.index ].player_killed then global_memory.game_players_memory[ player.index ].player_killed = 0 end

    if not global_memory.game_players_memory[ player.index ].player_deaths then global_memory.game_players_memory[ player.index ].player_deaths = 0 end

    draw_top_button( player )

end

function Public.on_player_left_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = nil end

    if global_memory.game_players_camera[ player.index ] then global_memory.game_players_camera[ player.index ] = nil end

end

return Public