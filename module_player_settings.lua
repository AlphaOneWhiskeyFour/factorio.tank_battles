-- module_player_settings.lua

local Public = {}

local Memory = require 'memory'

local filepath = 'player_settings'

local gui_name_top_button = filepath .. 'top_button'

local gui_name_center_frame = filepath .. 'center_frame'

local gui_name_center_button_close = filepath .. 'center_button_close'

local gui_name_center_button_submit = filepath .. 'center_button_submit'

local question_string = ''

local function draw_top_button( player )

    if player.gui.top[ gui_name_top_button ] then player.gui.top[ gui_name_top_button ].destroy() end

    local element_button = player.gui.top.add( { type = 'sprite-button', name = gui_name_top_button, caption = 'SETTINGS', tooltip = '' } )

    element_button.style.width = 150

    element_button.style.height = 40

    element_button.style.font_color = { r = 1, g = 1, b = 1 }

end

local function draw_center_frame( player )

    if player.gui.center[ gui_name_center_frame ] then player.gui.center[ gui_name_center_frame ].destroy() end

    local global_memory = Memory.get_global_memory()

    local element_frame = player.gui.center.add( { type = 'frame', name = gui_name_center_frame, caption = 'Settings', direction = 'vertical' } )

    if global_memory.game_players_memory[ player.index ].is_spectator then

        question_string = 'Join the battle again?'

    else

        question_string = 'Would like to be a spectator?'

    end

    local element_label_one = element_frame.add( { type = 'label', caption = question_string } )

    element_label_one.style.font = 'compi'

    element_label_one.style.top_padding = 5

    element_label_one.style.bottom_padding = 5

    element_label_one.style.horizontal_align = 'center'

    element_label_one.style.horizontally_stretchable = true

    element_label_one.style.font_color = { r = 1, g = 1, b = 1 }

    local element_flow = element_frame.add( { type = 'flow' } )

    element_flow.style.horizontal_align = 'center'

    element_flow.style.horizontally_stretchable = true

    local element_button_one = element_flow.add( { type = 'button', name = gui_name_center_button_submit, style = 'rounded_button', caption = 'SUBMIT' } )

    element_button_one.style.minimal_width = 150

    local element_label_two = element_flow.add( { type = 'label' } )

    element_label_two.style.minimal_width = 170

    local element_button_two = element_flow.add( { type = 'button', name = gui_name_center_button_close, style = 'rounded_button', caption = 'CLOSE' } )

    element_button_two.style.minimal_width = 150

end

function Public.on_gui_click( event )

    if not ( event and event.element and event.element.valid ) then return end

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if event.element.name == gui_name_top_button then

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

    if event.element.name == gui_name_center_button_submit then

        if global_memory.game_players_memory[ player.index ].is_spectator then

            global_memory.game_players_memory[ player.index ].is_spectator = false

            player.print( 'In the next round you will be part of the battle again.', player.chat_color )

        else

            global_memory.game_players_memory[ player.index ].is_spectator = true

            player.print( 'You are now spectating.', player.chat_color )

            event_on_click_lobby( player )

        end

        player.gui.center[ gui_name_center_frame ].visible = false

    end

    if event.element.name == gui_name_center_button_close then player.gui.center[ gui_name_center_frame ].visible = false end

end

function Public.on_player_joined_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if not global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = {} end

    if not global_memory.game_players_memory[ player.index ].is_spectator then global_memory.game_players_memory[ player.index ].is_spectator = false end

    draw_top_button( player )

end

function Public.on_player_left_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = nil end

end

return Public