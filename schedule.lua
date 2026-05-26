-- schedule.lua

local Public = {}

function Public.add( tick, func, args )

    if not storage.schedule then storage.schedule = {} end

    if not storage.schedule[ tick ] then storage.schedule[ tick ] = {} end

    table.insert( storage.schedule[ tick ], { func = func, args = args } )

end

function Public.on_init()

    if not storage.schedule then storage.schedule = {} end

end

function Public.on_tick()

    if not storage.schedule[ game.tick ] then return end

    for _, schedule in pairs( storage.schedule[ game.tick ] ) do

        if schedule and schedule.func and schedule.args then schedule.func( unpack( schedule.args ) ) end

    end

    storage.schedule[ game.tick ] = nil

end


return Public