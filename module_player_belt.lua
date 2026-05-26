-- module_player_belt.lua

local Public = {}

local Memory = require 'memory'

local filepath = 'player_belt'

local gui_name_top_button = filepath .. 'top_button'

local battle_belt = { 'raw-fish', 'repair-pack', 'construction-robot', 'defender-capsule', 'destroyer-capsule', 'distractor-capsule', 'land-mine', 'stone-wall', 'grenade', 'cluster-grenade', 'gun-turret', 'firearm-magazine', 'piercing-rounds-magazine', 'uranium-rounds-magazine', 'rocket', 'explosive-rocket', 'cannon-shell', 'explosive-cannon-shell', 'uranium-cannon-shell', 'explosive-uranium-cannon-shell' }

local construction_belt = { 'inserter', 'fast-inserter', 'long-handed-inserter', 'transport-belt', 'underground-belt', 'splitter', 'assembling-machine-1', 'assembling-machine-2', 'small-electric-pole', 'medium-electric-pole', 'electric-mining-drill', 'stone-furnace', 'steel-furnace', 'train-stop', 'rail-signal', 'rail-chain-signal', 'rail', 'boiler', 'steam-engine', 'offshore-pump' }

local function draw_top_button( player )

    for index, slot in pairs( battle_belt ) do player.set_quick_bar_slot( index, slot ) end

    if player.gui.top[ gui_name_top_button ] then player.gui.top[ gui_name_top_button ].destroy() end

    player.gui.top.add( { type = 'sprite-button', name = gui_name_top_button, sprite = 'item/repair-pack', tooltip = 'BELT' } )

end

function Public.on_player_joined_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if not global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = {} end

    if not global_memory.game_players_memory[ player.index ].belt then global_memory.game_players_memory[ player.index ].belt = 'battle' end

    draw_top_button( player )

end

function Public.on_gui_click( event )

    if not ( event and event.element and event.element.valid ) then return end

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if event.element.name == gui_name_top_button then

        if global_memory.game_players_memory[ player.index ].belt == 'battle' then

            global_memory.game_players_memory[ player.index ].belt = 'construction'

            for index, slot in pairs( construction_belt ) do player.set_quick_bar_slot( index, slot ) end

        else

            global_memory.game_players_memory[ player.index ].belt = 'battle'

            for index, slot in pairs( battle_belt ) do player.set_quick_bar_slot( index, slot ) end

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