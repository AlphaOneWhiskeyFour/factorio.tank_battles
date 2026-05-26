-- tank_battles.lua

local Public = {}

local pcall = pcall

local schedule = require 'schedule'

local Memory = require 'memory'

local Math = require 'math'

local function initialize_permissions()

    local permission_spectator = game.permissions.create_group( 'permission_spectator' )

    for key, _ in pairs( defines.input_action ) do permission_spectator.set_allows_action( defines.input_action[ key ], false ) end

    local table_of_allowed_actions = { defines.input_action.admin_action, defines.input_action.gui_checked_state_changed, defines.input_action.gui_click, defines.input_action.gui_confirmed, defines.input_action.gui_elem_changed, defines.input_action.gui_location_changed, defines.input_action.gui_selected_tab_changed, defines.input_action.gui_selection_state_changed, defines.input_action.gui_switch_state_changed, defines.input_action.gui_text_changed, defines.input_action.gui_value_changed, defines.input_action.open_gui, defines.input_action.open_kills_gui, defines.input_action.start_walking, defines.input_action.toggle_show_entity_info, defines.input_action.write_to_console, defines.input_action.edit_permission_group, defines.input_action.edit_custom_tag }

    for _, action in pairs( table_of_allowed_actions ) do permission_spectator.set_allows_action( action, true ) end

    game.permissions.get_group( 'Default' ).set_allows_action( defines.input_action.grab_blueprint_record, false )

    game.permissions.get_group( 'Default' ).set_allows_action( defines.input_action.import_blueprint_string, false )

    game.permissions.get_group( 'Default' ).set_allows_action( defines.input_action.import_blueprint, false )

end

local function initialize_forces()

    game.create_force( 'force_spectator' )

    local force = game.forces.force_spectator

    force.set_cease_fire( 'enemy', true )

    force.friendly_fire = false

    force.share_chart = true

    force = game.forces.enemy

    force.set_cease_fire( 'force_spectator', true )

end

local function initialize_surface_standard()

    local global_memory = Memory.get_global_memory()

    game.map_settings.enemy_expansion.enabled = false

    game.map_settings.enemy_evolution.time_factor = 0

    game.map_settings.enemy_evolution.destroy_factor = 0

    game.map_settings.enemy_evolution.pollution_factor = 0

    game.map_settings.pollution.enabled = false

    local mgs = {}

    mgs.width = global_memory.arena_size

    mgs.height = global_memory.arena_size

    mgs.seed = Math.random( 1, 2097152 )

    mgs.water = 'none'

    mgs.starting_area = 'none'

    -- mgs.cliff_settings = { cliff_elevation_interval = 8, cliff_elevation_0 = 0.1 }

    -- mgs.autoplace_controls = { [ 'trees' ] = { frequency = 'normal', size = 'normal', richness = 'normal' }, [ 'coal' ] = { frequency = 'none', size = 'none', richness = 'none' }, [ 'stone' ] = { frequency = 'none', size = 'none', richness = 'none' }, [ 'copper-ore' ] = { frequency = 'none', size = 'none', richness = 'none' }, [ 'uranium-ore' ] = { frequency = 'none', size = 'none', richness = 'none' }, [ 'iron-ore' ] = { frequency = 'none', size = 'none', richness = 'none' }, [ 'crude-oil' ] = { frequency = 'none', size = 'none', richness = 'none' }, [ 'enemy-base' ] = { frequency = 'none', size = 'none', richness = 'none' } }

    -- mgs.autoplace_settings = { entity = { treat_missing_as_default = true, settings = { frequency = 'very-high', size = 'very-high', richness = 'very-high' } }, decorative = { treat_missing_as_default = true, settings = { frequency = 'very-high', size = 'very-high', richness = 'very-high' } } }

    mgs.default_enable_all_autoplace_controls = false

    pcall( function()

        if not game.surfaces.battlefield then

            game.create_surface( 'battlefield', mgs )

        else

            rendering.clear()

            game.surfaces.battlefield.clear()

            game.surfaces.battlefield.map_gen_settings = mgs

        end

    end )

    game.surfaces.battlefield.force_generate_chunk_requests()

end

local function angle_to_position( position, angle, distance )

    local deg_to_rad_factor = Math.pi / 180

    angle = angle * deg_to_rad_factor

    return { x = position.x + Math.cos( angle ) * distance, y = position.y + Math.sin( angle ) * distance }

end

local function get_valid_random_spawn_position()

    local global_memory = Memory.get_global_memory()

    local distance_to_orbit = global_memory.distance_to_orbit - 25

    if distance_to_orbit <= 16 then return { x = 16, y = 0 } end

    return angle_to_position( { x = 0, y = 0 }, Math.random( 0, 360 ), Math.random( 16, distance_to_orbit ) )

end

local function draw_circle_lobby( surface, spawn_diameter, spawn_position )

    for x = - spawn_diameter, spawn_diameter do

        for y = - spawn_diameter, spawn_diameter do

            local tile_position = { x = spawn_position.x + x, y = spawn_position.y + y }

            local distance_to_center = Math.sqrt( tile_position.x ^ 2 + tile_position.y ^ 2 )

            local tile_name = false

            if distance_to_center < spawn_diameter then tile_name = 'water' end

            if distance_to_center < 9.5 then tile_name = 'refined-concrete' end

            if distance_to_center < 9 then tile_name = 'concrete' end

            if distance_to_center < 3.5 then tile_name = 'refined-concrete' end

            if tile_name then

                local table_of_entities = surface.find_entities_filtered( { position = tile_position, radius = 0.8 } )

                for _, entity in pairs( table_of_entities ) do entity.destroy() end

                surface.destroy_decoratives( { position = tile_position } )

                surface.set_tiles( { { name = tile_name, position = tile_position } } )

                if Math.random( 1, 32 ) == 1 and tile_name == 'water' then surface.create_entity( { name = 'fish', position = tile_position } ) end

            end

        end

    end

end

local function create_atomic_rocket( player, position_of_launch, position_of_impact )

    local entity = player.surface.create_entity( { name = 'atomic-rocket', force = 'enemy', speed = 0, max_range = 1750, position = position_of_launch, target = position_of_impact } )

    player.print( 'ATTENTION: NUCLEAR LAUNCH DETECTED', { r = 0.9, g = 0, b = 0 } )

    player.add_custom_alert( entity, { type = 'item', name = 'atomic-bomb' }, 'NUCLEAR LAUNCH DETECTED', false )

    player.play_sound( { path = 'utility/alert_destroyed', position = position_of_impact, volume_modifier = 1 }  )

end

local function launch_atomic_rocket( player )

    local position_of_impact = player.position

    local angle = Math.random( 0, 360 )

    local distance = 1750

    local position_of_launch = angle_to_position( position_of_impact, angle, distance )

    local moment_of_launch = 1

    local moment_of_impact = 840

    rendering.draw_sprite( { surface = player.surface, target = position_of_impact, time_to_live = moment_of_launch + moment_of_impact, sprite = 'utility/shoot_cursor_red', draw_on_ground = true } )

    schedule.add( game.tick + moment_of_launch, create_atomic_rocket, { player, position_of_launch, position_of_impact } )

end

local function do_shrink_circle()

    local global_memory = Memory.get_global_memory()

    local distance_to_orbit = global_memory.distance_to_orbit

    if distance_to_orbit <= 0 then return end

    local position_of_center = { x = 0, y = 0 }

    local table_of_new_tiles = {}

    local allowed_tiles = { [ 'water' ] = true, [ 'deepwater' ] = true, [ 'concrete' ] = true, [ 'refined-concrete' ] = true, [ 'out-of-map' ] = true }

    for angle = 0, 360, 0.35 do

        local tile_position = angle_to_position( position_of_center, angle, distance_to_orbit )

        if game.surfaces.battlefield.is_chunk_generated( { x = tile_position.x / 32, y = tile_position.y / 32 } ) then

            for x = -1, 1, 1 do

                for y = -1, 1, 1 do

                    local tile = game.surfaces.battlefield.get_tile( { x = tile_position.x + x, y = tile_position.y + y } )

                    if tile.valid and not allowed_tiles[ tile.name ] then

                        table.insert( table_of_new_tiles, { name = 'water', position = tile.position } )

                        local table_of_entities = game.surfaces.battlefield.find_entities_filtered( { position = tile.position, radius = 1.5 } )

                        for _, entity in pairs( table_of_entities ) do

                            if entity.name == 'character' then entity.die( 'enemy' ) else entity.destroy() end

                        end

                    end

                end

            end

        end

    end

    game.surfaces.battlefield.set_tiles( table_of_new_tiles, true, false, true )

    global_memory.distance_to_orbit = distance_to_orbit - 1

end

local function create_a_tank( player )

    local global_memory = Memory.get_global_memory()

    if not global_memory.game_players_memory[ player.index ] then return end

    if not global_memory.game_players_memory[ player.index ].in_battle then return end

    local position = player.surface.find_non_colliding_position( 'tank', player.position, 32, 4 )

    if not position then return { x = 16, y = 0 } end

    local entity = player.surface.create_entity( { name = 'tank', position = position, force = player.force.name, direction = Math.random( 0, 7 ) } )

    if not entity then return end

    entity.minable = false

    entity.last_user = player.name

    entity.insert( { name = 'wood', count = 50 } )

    entity.insert( { name = 'cannon-shell', count = 200 } )

    entity.set_driver( player )

    global_memory.game_players_memory[ player.index ].tank = entity

end

local function destroy_a_tank( player )

    local global_memory = Memory.get_global_memory()

    if not global_memory.game_players_memory[ player.index ] then return end

    if not global_memory.game_players_memory[ player.index ].tank then return end

    if not global_memory.game_players_memory[ player.index ].tank.valid then return end

    global_memory.game_players_memory[ player.index ].tank.clear_items_inside()

    global_memory.game_players_memory[ player.index ].tank.destroy()

    global_memory.game_players_memory[ player.index ].tank = nil

end

function event_on_click_battle( player )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ].in_battle = true end

    game.permissions.get_group( 'Default' ).add_player( player )

    player.force = game.forces[ 'force_player_' .. player.index ]

    if player.character and player.character.valid then

        player.character.clear_items_inside()

        player.character.destroy()

        player.character = nil

    end

    player.spectator = false

    player.set_controller( { type = defines.controllers.god } )

    if not player.create_character() then

        local entity = player.surface.create_entity( { name = 'character', force = player.force, position = player.position } )

        player.set_controller( { type = defines.controllers.character, character = entity } )

    end

    if player.character then player.character.destructible = true end

    if player.character then player.character.disable_flashlight() end

    player.insert( { name = 'raw-fish', count = 10 } )

    player.insert( { name = 'modular-armor', count = 1 } )

    player.insert( { name = 'submachine-gun', count = 1 } )

    player.insert( { name = 'rocket-launcher', count = 1 } )

    player.insert( { name = 'combat-shotgun', count = 1 } )

    local surface = game.surfaces.battlefield

    local position = get_valid_random_spawn_position( surface )

    player.teleport( position, surface )

    schedule.add( game.tick + 120, create_a_tank, { player } )

end

function event_on_click_lobby( player )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ].in_battle = false end

    game.permissions.get_group( 'permission_spectator' ).add_player( player )

    player.force = game.forces.force_spectator

    destroy_a_tank( player )

    if player.character and player.character.valid then

        player.character.clear_items_inside()

        player.character.destroy()

        player.character = nil

    end

    player.spectator = true

    player.set_controller( { type = defines.controllers.god } )

    player.create_character()

    if player.character then player.character.destructible = false end

    if player.character then player.character.disable_flashlight() end

    local surface = global_memory.surface_entry_point

    local position = { x = 0, y = 0 }

    if surface.is_chunk_generated( position ) then

        position = surface.find_non_colliding_position( 'character', position, 9, 0.5 );

        if not position then position = { x = 0, y = 0 } end

        player.teleport( position, surface )

    end

end

function Public.on_init()

    game.surfaces.nauvis.clear()

    -- tile:water does not work
    game.surfaces.nauvis.map_gen_settings = { width = 64, height = 64, property_expression_names = { [ 'tile:water:probability' ] = 100 } }

    -- game.surfaces.nauvis.map_gen_settings = { width = 64, height = 64, default_enable_all_autoplace_controls = false }

    game.surfaces.nauvis.always_day = true

    game.create_surface( 'battlefield', { width = 1, height = 1 } )

    initialize_permissions()

    initialize_forces()

    local global_memory = Memory.get_global_memory()

    global_memory.surface_entry_point = game.surfaces.nauvis

    global_memory.distance_to_orbit = global_memory.arena_size / 2

    global_memory.orbit_reduction_interval = Math.ceil( global_memory.countdown_in_ticks / global_memory.distance_to_orbit )

    -- global_memory.game_stage = 'do_nothing'

end

function Public.on_5th_tick()

    local global_memory = Memory.get_global_memory()

    if global_memory.game_stage == 'ongoing_game' then

        local battle_tick = game.tick - global_memory.battle_tick

        if battle_tick > 0 and battle_tick % 10800 == 0 then

            for _, player in pairs( game.connected_players ) do

                if global_memory.game_players_memory[ player.index ].in_battle then launch_atomic_rocket( player ) end

            end

        end

        if game.tick % global_memory.orbit_reduction_interval == 0 then

            local number_of_players = 0

            for _, player in pairs( global_memory.game_players_memory ) do

                if player.in_battle then number_of_players = number_of_players + 1 end

            end

            if number_of_players >= 1 then do_shrink_circle() end

            if global_memory.distance_to_orbit == 150 then

                game.print( 'Resuscitation is now disabled, the last survivor wins the round.' )

                global_memory.orbit_reduction_interval = global_memory.orbit_reduction_interval * 3

            end

            if global_memory.distance_to_orbit == 13 then

                game.print( 'It seems like players went swimming. The round is now restarted without scoring.' )

                global_memory.game_stage = 'round_is_over'

            end

        end

    end

    if game.tick % 60 ~= 0 then return end

    if global_memory.game_stage == 'round_is_over' then

        -- local version = game.active_mods[ 'base' ]

        game.reset_time_played() -- 0.18

        global_memory.distance_to_orbit = global_memory.arena_size / 2

        global_memory.orbit_reduction_interval = Math.ceil( global_memory.countdown_in_ticks / global_memory.distance_to_orbit )

        global_memory.surface_entry_point = game.surfaces.nauvis

        global_memory.wait_in_seconds = 15

        global_memory.game_stage = 'lobby'

        for _, player in pairs( game.connected_players ) do

            event_on_click_lobby( player )

            show_gui_player_scoreboard( player )

            hide_gui_player_camera( player )

        end

    end

    if global_memory.game_stage == 'ongoing_game' then

        local number_of_survivors = 0

        local number_of_fighters = 0

        for _, player in pairs( global_memory.game_players_memory ) do

            if player.in_battle then number_of_survivors = number_of_survivors + 1 end

            if not player.is_spectator then number_of_fighters = number_of_fighters + 1 end

        end

        if number_of_survivors <= 1 and number_of_fighters >= 2 then

            if number_of_survivors == 1 then

                local player_index = nil

                for index, player in pairs( global_memory.game_players_memory ) do

                    if player.in_battle then player_index = index end

                end

                global_memory.game_players_memory[ player_index ].won_rounds = global_memory.game_players_memory[ player_index ].won_rounds + 1

                global_memory.game_players_memory[ player_index ].in_battle = false

                game.print( game.players[ player_index ].name .. ' has won the round!' )

            end

            if number_of_survivors == 0 then game.print( 'No alive players! Round ends in a draw!' ) end

            global_memory.game_stage = 'round_is_over'

        end

    end

    if global_memory.game_stage == 'teleport_the_players' then

        for _, player in pairs( game.connected_players ) do

            if global_memory.game_players_memory[ player.index ].is_spectator then

                event_on_click_lobby( player )

            else

                event_on_click_battle( player )

            end

            hide_gui_player_scoreboard( player )

        end

        game.surfaces.battlefield.daytime = 0.15

        game.surfaces.battlefield.always_day = false

        game.surfaces.battlefield.freeze_daytime = false

        global_memory.battle_tick = game.tick

        global_memory.game_stage = 'ongoing_game'

    end

    if global_memory.game_stage == 'check_the_number_of_players_who_want_to_fight' then

        local number_of_players = 0

        for _, player in pairs( global_memory.game_players_memory ) do

            if not player.is_spectator then number_of_players = number_of_players + 1 end

        end

        if number_of_players >= global_memory.required_number_of_players then

            global_memory.game_stage = 'teleport_the_players'

        end

    end

    if global_memory.game_stage == 'preparing_spawn_positions' then

        schedule.add( game.tick + 1, draw_circle_lobby, { game.surfaces.battlefield, 14, { x = 0, y = 0 } } )

        global_memory.surface_entry_point = game.surfaces.battlefield

        global_memory.game_stage = 'check_the_number_of_players_who_want_to_fight'

    end

    if global_memory.game_stage == 'check_the_process_of_creating_the_surface' then

        if game.surfaces.battlefield.is_chunk_generated( { x = 0, y = 0 } ) then

            global_memory.game_stage = 'preparing_spawn_positions'

        else

            game.surfaces.battlefield.request_to_generate_chunks( { x = 0, y = 0 }, 1 )

        end

    end

    if global_memory.game_stage == 'regenerate_the_customize_surface' then

        initialize_surface_standard()

        global_memory.game_stage = 'check_the_process_of_creating_the_surface'

    end

    if global_memory.game_stage == 'lobby' then

        local number_of_players = 0

        for _, player in pairs( global_memory.game_players_memory ) do

            if not player.is_spectator then number_of_players = number_of_players + 1 end

        end

        if number_of_players >= global_memory.required_number_of_players and global_memory.wait_in_seconds > 0 then

            if global_memory.wait_in_seconds % 10 == 0 then game.print( 'The round starts in ' .. global_memory.wait_in_seconds .. ' seconds.' ) end

            global_memory.wait_in_seconds = global_memory.wait_in_seconds - 1

        end

        if global_memory.wait_in_seconds == 0 then global_memory.game_stage = 'regenerate_the_customize_surface' end

    end

end

function Public.on_player_respawned( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if global_memory.distance_to_orbit <= 150 then

        event_on_click_lobby( player )

    else

        event_on_click_battle( player )

    end

end

function Public.on_console_chat( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local pattern = '%[gps=%-?%d+,%-?%d+,?[%w_]*%]'

    if player.force.name == 'force_spectator' and event.message:find( pattern ) then

        event.message = event.message:gsub( pattern, '' )

        player.print( 'You cannot send location information.' )

    end

end

function Public.on_chunk_generated( event )

    if event.surface.name == 'nauvis' then return end

    local chunk_position = { x = event.area.left_top.x, y = event.area.left_top.y }

    for x = 0, 31 do

        for y = 0, 31 do

            local tile = event.surface.get_tile( { x = chunk_position.x + x, y = chunk_position.y + y } )

            if tile.name ~= 'water' or tile.name ~= 'deepwater' or tile.name ~= 'out-of-map' then

                if Math.random( 1, 256 ) == 1 then

                    if Math.random( 1, 8 ) == 1 and event.surface.can_place_entity( { name = 'land-mine', position = tile.position, force = 'enemy' } ) then

                        event.surface.create_entity( { name = 'land-mine', position = tile.position, force = 'enemy' } )

                    end

                    if Math.random( 1, 32 ) == 1 and event.surface.can_place_entity( { name = 'medium-worm-turret', position = tile.position, force = 'enemy' } ) then

                        event.surface.create_entity( { name = 'medium-worm-turret', position = tile.position, force = 'enemy' } )

                    end

                    if Math.random( 1, 64 ) == 1 and event.surface.can_place_entity( { name = 'big-worm-turret', position = tile.position, force = 'enemy' } ) then

                        event.surface.create_entity( { name = 'big-worm-turret', position = tile.position, force = 'enemy' } )

                    end

                    if Math.random( 1, 64 ) == 1 and event.surface.can_place_entity( { name = 'big-biter', position = tile.position, force = 'enemy' } ) then

                        event.surface.create_entity( { name = 'big-biter', position = tile.position, force = 'enemy' } )

                    end

                    if Math.random( 1, 64 ) == 1 and event.surface.can_place_entity( { name = 'gun-turret', position = tile.position, force = 'enemy' } ) then

                        local turret = event.surface.create_entity( { name = 'gun-turret', position = tile.position, force = 'enemy' } )

                        turret.insert( { name = 'uranium-rounds-magazine', count = 200 } )

                    end

                    if Math.random( 1, 512 ) == 1 and event.surface.can_place_entity( { name = 'behemoth-biter', position = tile.position, force = 'enemy' } ) then

                        event.surface.create_entity( { name = 'behemoth-biter', position = tile.position, force = 'enemy' } )

                    end

                end

            end

        end

    end

end

function Public.on_marked_for_deconstruction( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    event.entity.cancel_deconstruction( player.force.name )

end

function Public.on_chunk_charted( event )

    if event.force.name == 'force_spectator' then return end

    event.force.clear_chart()

end

function Public.on_player_mined_entity( event )

    if not ( event.entity and event.entity.valid ) then return end

    local valid_rocks = { [ 'rock-big' ] = true, [ 'rock-huge' ] = true, [ 'sand-rock-big' ] = true }

    if valid_rocks[ event.entity.name ] then event.buffer.clear() end

end

function Public.on_player_died( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    global_memory.game_players_memory[ player.index ].player_deaths = global_memory.game_players_memory[ player.index ].player_deaths + 1

    destroy_a_tank( player )

    if global_memory.distance_to_orbit <= 150 then

        player.ticks_to_respawn = 0

    else

        player.ticks_to_respawn = 960

    end

    local player_name_of_the_causer = nil

    local player_death_message = player.name .. ' was killed.'

    if event.cause and event.cause.valid then

        if event.cause.name == 'character' then

            global_memory.game_players_memory[ event.cause.player.index ].player_killed = global_memory.game_players_memory[ event.cause.player.index ].player_killed + 1

            player_name_of_the_causer = event.cause.player.name

            player_death_message = player.name .. ' was killed by the player ' .. event.cause.player.name .. '.'

        elseif event.cause.name == 'car' or event.cause.name == 'tank' or event.cause.name == 'train' then

            local driver = event.cause.get_driver()

            if driver and driver.player and driver.player.index then

                global_memory.game_players_memory[ driver.player.index ].player_killed = global_memory.game_players_memory[ driver.player.index ].player_killed + 1

                player_name_of_the_causer = driver.player.name

                player_death_message = player.name .. ' was killed by a ' .. event.cause.name .. ' by the driver ' .. driver.player.name .. '.'

            else

                player_death_message = player.name .. ' was killed by a ' .. event.cause.name .. '.'

            end

        elseif event.cause.name then

            player_death_message = player.name .. ' was killed by a ' .. event.cause.name .. '.'

        end

    end

    for _, p in pairs( game.connected_players ) do

        if p.force.name ~= player.force.name and p.name ~= player_name_of_the_causer then

            p.print( player_death_message, { r = 1, g = 0, b = 1 } )

        end

    end

end

function Public.on_player_joined_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    if not global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = {} end

    if not global_memory.game_players_memory[ player.index ].tank then global_memory.game_players_memory[ player.index ].tank = nil end

    if not global_memory.game_players_memory[ player.index ].spawn then global_memory.game_players_memory[ player.index ].spawn = nil end

    player.minimap_enabled = false

    player.game_view_settings = { show_controller_gui = true, show_minimap = false, show_research_info = false, show_entity_info = true, show_alert_gui = true, update_entity_selection = true, show_rail_block_visualisation = false, show_side_menu = false, show_map_view_options = false, show_quickbar = true, show_shortcut_bar = false }

    if not game.forces[ 'force_player_' .. player.index ] then

        game.create_force( 'force_player_' .. player.index )

        local force = game.forces[ 'force_player_' .. player.index ]

        force.set_friend( 'force_spectator', true )

        force.set_ammo_damage_modifier( 'capsule', - 0.5 )

        force.set_ammo_damage_modifier( 'laser', - 0.7 )

        force.set_ammo_damage_modifier( 'beam', - 0.9 )

        -- force.set_ammo_damage_modifier( 'rocket', 2.0 )

        -- force.set_ammo_damage_modifier( 'laser-turret', - 0.7 )

        -- force.set_ammo_damage_modifier( 'combat-robot-beam', - 0.9 )

        -- force.set_ammo_damage_modifier( 'combat-robot-laser', - 0.9 )

        force.technologies[ 'follower-robot-count-1' ].researched = true

        force.technologies[ 'follower-robot-count-2' ].researched = true

        force.technologies[ 'toolbelt' ].researched = true

        -- LuaForce doesn't contain key
        -- force.research_queue_enabled = true

        force.friendly_fire = false

        force.share_chart = true

    end

    if player.online_time == 0 and global_memory.game_stage == 'ongoing_game' then

        event_on_click_battle( player )

    else

        event_on_click_lobby( player )

    end

    if global_memory.is_the_nauvis_lobby_drawn == false then

        schedule.add( game.tick + 59, draw_circle_lobby, { game.surfaces.nauvis, 14, { x = 0, y = 0 } } )

        global_memory.is_the_nauvis_lobby_drawn = true

    end

end

function Public.on_player_left_game( event )

    local player = game.get_player( event.player_index )

    if not ( player and player.valid ) then return end

    local global_memory = Memory.get_global_memory()

    destroy_a_tank( player )

    game.merge_forces( 'force_player_' .. player.index, 'neutral' )

    if global_memory.game_players_memory[ player.index ] then global_memory.game_players_memory[ player.index ] = nil end

end

return Public