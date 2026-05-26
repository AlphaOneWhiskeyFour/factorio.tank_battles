-- control.lua

local memory = require 'memory'
local schedule = require 'schedule'
local module_player_color = require 'module_player_color'
local module_loot_boxes = require 'module_loot_boxes'
local module_player_damage = require 'module_player_damage'
local module_scenario_introduction = require 'module_scenario_introduction'
local module_support_request = require 'module_support_request'
local module_player_belt = require 'module_player_belt'
local module_player_settings = require 'module_player_settings'
local module_player_scoreboard = require 'module_player_scoreboard'
local tank_battles = require 'tank_battles'

script.on_init( function( event )
memory.on_init( event )
schedule.on_init( event )
tank_battles.on_init( event )
end )

script.on_event( defines.events.on_tick, function( event )
schedule.on_tick( event )
module_player_scoreboard.on_tick( event )
end )

script.on_event( defines.events.on_player_died, function( event )
tank_battles.on_player_died( event )
module_loot_boxes.on_player_died( event )
end )

script.on_event( defines.events.on_gui_click, function( event )
module_player_belt.on_gui_click( event )
module_support_request.on_gui_click( event )
module_scenario_introduction.on_gui_click( event )
module_player_settings.on_gui_click( event )
module_player_scoreboard.on_gui_click( event )
end )

script.on_event( defines.events.on_chunk_generated, function( event )
tank_battles.on_chunk_generated( event )
module_loot_boxes.on_chunk_generated( event )
end )

script.on_event( defines.events.on_player_joined_game, function( event )
tank_battles.on_player_joined_game( event )
module_scenario_introduction.on_player_joined_game( event )
module_player_scoreboard.on_player_joined_game( event )
module_player_settings.on_player_joined_game( event )
module_support_request.on_player_joined_game( event )
module_player_color.on_player_joined_game( event )
module_player_belt.on_player_joined_game( event )
module_loot_boxes.on_player_joined_game( event )
module_player_damage.on_player_joined_game( event )
end )

script.on_event( defines.events.on_player_left_game, function( event )
tank_battles.on_player_left_game( event )
module_loot_boxes.on_player_left_game( event )
module_player_belt.on_player_left_game( event )
module_player_color.on_player_left_game( event )
module_player_settings.on_player_left_game( event )
module_player_scoreboard.on_player_left_game( event )
module_player_damage.on_player_left_game( event )
end )

script.on_configuration_changed( memory.on_init )
script.on_event( defines.events.on_entity_damaged, module_player_damage.on_entity_damaged )
script.on_event( defines.events.on_chunk_charted, tank_battles.on_chunk_charted )
script.on_event( defines.events.on_marked_for_deconstruction, tank_battles.on_marked_for_deconstruction )
script.on_event( defines.events.on_console_chat, tank_battles.on_console_chat )
script.on_event( defines.events.on_player_mined_entity, tank_battles.on_player_mined_entity )
script.on_event( defines.events.on_player_respawned, tank_battles.on_player_respawned )
script.on_event( defines.events.on_entity_died, module_loot_boxes.on_entity_died )
script.on_event( defines.events.on_built_entity, module_loot_boxes.on_built_entity )
script.on_event( defines.events.on_player_changed_position, module_player_color.on_player_changed_position )
script.on_event( defines.events.on_gui_text_changed, module_support_request.on_gui_text_changed )

script.on_nth_tick( 5, tank_battles.on_5th_tick )
script.on_nth_tick( 30, module_player_damage.on_30th_tick )
