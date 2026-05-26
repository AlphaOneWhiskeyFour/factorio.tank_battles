-- memory.lua

local Public = {}

function Public.on_init()

    storage.memory = storage.memory or {}

    local m = storage.memory

    m.game_players_memory = {}

    m.game_players_camera = {}

    m.required_number_of_players = 1

    m.countdown_in_ticks = 54000

    m.battle_tick = 0

    m.wait_in_seconds = 15

    m.arena_size = 1000

    m.loot_box_chance = 1000

    m.surface_entry_point = ''

    m.distance_to_orbit = 0

    m.orbit_reduction_interval = 0

    m.game_stage = 'lobby'

    m.is_the_nauvis_lobby_drawn = false

    m.is_the_circle_drawn_of_colored_dots = false

end

function Public.get_global_memory()

    return storage.memory

end

return Public