-- module_support_request.lua

local Public = {}

local filepath = 'support'

local gui_name_top_button = filepath .. 'top_button'

local gui_name_center_frame = filepath .. 'center_frame'

local gui_name_center_textarea_content = filepath .. 'center_textarea_content'

local gui_name_center_button_submit = filepath .. 'center_button_submit'

local gui_name_center_label_counter = filepath .. 'center_label_counter'

local gui_name_center_button_close = filepath .. 'center_button_close'

local max_support_request_length = 1000

local function draw_top_button( player )

    if player.gui.top[ gui_name_top_button ] then player.gui.top[ gui_name_top_button ].destroy() end

    local element_button = player.gui.top.add( { type = 'sprite-button', name = gui_name_top_button, caption = 'SUPPORT', tooltip = '' } )

    element_button.style.width = 150

    element_button.style.height = 40

    element_button.style.font_color = { r = 1, g = 1, b = 1 }

end

local function draw_center_frame( player )

    if player.gui.center[ gui_name_center_frame ] then player.gui.center[ gui_name_center_frame ].destroy() end

    local element_frame = player.gui.center.add( { type = 'frame', name = gui_name_center_frame, direction = 'vertical' } )

    local element_flow = element_frame.add( { type = 'flow' } )

    element_flow.style.horizontal_align = 'center'

    element_flow.style.horizontally_stretchable = true

    local element_label = element_flow.add( { type = 'label', caption = 'SUPPORT • FEEDBACK • SUGGESTION • REPORT A BUG' } )

    element_label.style.font = 'compi'

    element_label.style.font_color = { r = 1, g = 1, b = 1 }

    local element_textarea = element_frame.add( { type = 'text-box', name = gui_name_center_textarea_content } )

    element_textarea.style.padding = 5

    element_textarea.style.width = 500

    element_textarea.style.height = 500

    element_textarea.style.font = 'compi'

    element_textarea.style.font_color = { r = 0, g = 0, b = 0 }

    element_textarea.focus()

    element_flow = element_frame.add( { type = 'flow' } )

    element_flow.style.top_padding = 5

    element_flow.style.horizontal_align = 'left'

    element_flow.style.horizontally_stretchable = true

    local element_button = element_flow.add( { type = 'button', name = gui_name_center_button_submit, style = 'rounded_button', caption = 'SUBMIT' } )

    element_button.style.minimal_width = 150

    element_label = element_flow.add( { type = 'label', name = gui_name_center_label_counter, caption = max_support_request_length } )

    element_label.style.top_padding = 3

    element_label.style.minimal_width = 190

    element_label.style.font = 'compi'

    element_label.style.font_color = { r = 1, g = 1, b = 1 }

    element_label.style.horizontal_align = 'center'

    element_button = element_flow.add( { type = 'button', name = gui_name_center_button_close, style = 'rounded_button', caption = 'CLOSE' } )

    element_button.style.minimal_width = 150

end

function Public.on_gui_click( event )

    if not ( event and event.element and event.element.valid ) then return end

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    if event.element.name == gui_name_top_button then

        if player.gui.center[ gui_name_center_frame ] then

            if player.gui.center[ gui_name_center_frame ].visible == true then

                player.gui.center[ gui_name_center_frame ].visible = false

            else

                player.gui.center[ gui_name_center_frame ].visible = true

                player.gui.center[ gui_name_center_frame ].children[ 2 ].focus()

            end

        else

            draw_center_frame( player )

        end

    end

    if event.element.name == gui_name_center_button_submit then

        local element_textarea_content = event.element.parent.parent.children[ 2 ]

        if element_textarea_content.text == '' then

            player.print( 'The emptiness devours us all.', { r = 1, g = 0, b = 0 } )

            element_textarea_content.focus()

            return

        end

        if string.len( element_textarea_content.text ) > max_support_request_length then

            player.print( 'The message is too long. ' .. max_support_request_length .. ' characters maximum.', { r = 1, g = 0, b = 0 } )

            element_textarea_content.focus()

            return

        end

        player.print( 'The message is transmitted to the collective, you will now be assimilated.', { r = 255, g = 165, b = 0 } )

        element_textarea_content.text = element_textarea_content.text:gsub( '\n', ' ' )

        log( { '', '[PRINT]', '[SUPPORT]' .. player.name .. '[REQUEST]' .. element_textarea_content.text } )

        element_textarea_content.text = ''

        player.gui.center[ gui_name_center_frame ].children[ 3 ].children[ 2 ].caption = max_support_request_length

        player.gui.center[ gui_name_center_frame ].visible = false

    end

    if event.element.name == gui_name_center_button_close then

        player.gui.center[ gui_name_center_frame ].visible = false

    end

end

function Public.on_gui_text_changed( event )

    if event.element.name == gui_name_center_textarea_content then

        local content_length = string.len( event.element.text );

        local element_counter = event.element.parent.children[ 3 ].children[ 2 ]

        if content_length <= max_support_request_length then element_counter.caption = max_support_request_length - content_length else element_counter.caption = 0 end

    end

end

function Public.on_player_joined_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    if player.admin then draw_top_button( player ) end

end

return Public