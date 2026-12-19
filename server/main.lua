math.randomseed(os.time())

local W, T = Config.Weather, Config.Time
local valid = {}
for _, name in ipairs(W.Types) do valid[name] = true end

local S = {
    minutes = (T.StartHour % 24) * 60, stamp = GetGameTimer(), timeFrozen = false,
    weather = valid[W.Default] and W.Default or 'CLEAR', weatherFrozen = false, nextChange = 0,
    blackout = false,
}

local function nowMinutes()
    if S.timeFrozen then return S.minutes end
    if T.Mode == 'real' then
        return ((os.time() + math.floor(T.RealOffsetHours * 3600)) % 86400) / 60
    end
    return (S.minutes + (GetGameTimer() - S.stamp) / 1000 / T.MinuteSeconds) % 1440
end

-- Game minutes that pass per real second (what the clients use to keep the clock moving).
local function rate()
    if S.timeFrozen then return 0 end
    if T.Mode == 'real' then return 1 / 60 end
    return 1 / T.MinuteSeconds
end

local function payload(transition)
    return { m = nowMinutes(), r = rate(), w = S.weather, t = transition and W.TransitionSeconds or 0, b = S.blackout }
end

local function broadcast(transition) TriggerClientEvent('rsg-weather:sync', -1, payload(transition)) end

local function schedule() S.nextChange = GetGameTimer() + math.max(1, W.ChangeMinutes) * 60000 end
schedule()

local function setWeather(name, instant)
    name = type(name) == 'string' and name:upper() or ''
    if not valid[name] then return false end
    S.weather = name
    schedule()
    broadcast(not instant)
    return true
end

local function setTime(h, m)
    h, m = math.floor(tonumber(h) or -1), math.floor(tonumber(m) or 0)
    if h < 0 or h > 23 or m < 0 or m > 59 then return false end
    if T.Mode == 'real' and not S.timeFrozen then return false, 'err_real_mode' end
    S.minutes = h * 60 + m
    S.stamp = GetGameTimer()
    broadcast(false)
    return true
end

local function freezeTime(on)
    on = on == true
    if on == S.timeFrozen then return on end
    if on then S.minutes = nowMinutes() end
    S.timeFrozen = on
    S.stamp = GetGameTimer()
    broadcast(false)
    return on
end

local function freezeWeather(on)
    S.weatherFrozen = on == true
    if not S.weatherFrozen then schedule() end
    return S.weatherFrozen
end

local function setBlackout(on)
    S.blackout = on == true
    broadcast(false)
    return S.blackout
end

-- Automatic weather changes.
CreateThread(function()
    while true do
        Wait(1000)
        if W.Dynamic and not S.weatherFrozen and GetGameTimer() >= S.nextChange then
            local list = W.Next[S.weather]
            if not list or #list == 0 then list = W.Fallback end
            S.weather = list[math.random(#list)]
            schedule()
            broadcast(true)
            if Config.LogAutoWeather then
                exports['rsg-core']:Log('weather', 'auto', { title = 'Weather changed by itself', level = 'info', fields = { { name = 'Weather', value = S.weather } } })
            end
        end
    end
end)

-- Regular re-sync keeps everyone on the same clock.
CreateThread(function()
    while true do
        Wait(math.max(1000, Config.SyncInterval))
        broadcast(false)
    end
end)

-- Players ask for the state when they join (or when the resource restarts).
local asked = {} -- src -> last request time (cleared on drop: Enhanced reuses server IDs)
RegisterNetEvent('rsg-weather:request', function()
    local src = source
    local now = GetGameTimer()
    if asked[src] and now - asked[src] < 2000 then return end
    asked[src] = now
    TriggerClientEvent('rsg-weather:sync', src, payload(false))
end)
AddEventHandler('playerDropped', function() asked[source] = nil end)

-- Discord log. src is the admin who used a command; for exports it is nil and the calling resource is named instead.
local function note(src, event, title, fields, level)
    if not Config.LogChanges then return end
    local by = not src and GetInvokingResource() or nil
    exports['rsg-core']:Log('weather', event, { src = src and src > 0 and src or nil, title = title, level = level or 'admin',
        text = src == 0 and 'Run from the server console.' or (by and ('Called by resource `%s`.'):format(by)) or nil, fields = fields })
end

-- Admin commands.
local function reply(src, key, ...)
    if src == 0 then print(('[rsg-weather] %s'):format(L(key, ...))) else TriggerClientEvent('rsg-weather:msg', src, key, ...) end
end

local function allowed(src)
    if src == 0 or IsPlayerAceAllowed(src, Config.Ace) then return true end
    reply(src, 'err_no_perm')
    return false
end

local function clock(minutes) return ('%02d:%02d'):format(math.floor(minutes / 60) % 24, math.floor(minutes % 60)) end

local function command(name, fn)
    if not name then return end
    RegisterCommand(name, function(src, args) if allowed(src) then fn(src, args) end end, false)
end

command(Config.Commands.weather, function(src, args)
    if not args[1] then return reply(src, 'weather_current', S.weather, table.concat(W.Types, ', ')) end
    if setWeather(args[1]) then
        note(src, 'weather', 'Weather changed', { { name = 'Weather', value = S.weather } })
        reply(src, 'weather_set', S.weather)
    else reply(src, 'err_weather', table.concat(W.Types, ', ')) end
end)

command(Config.Commands.time, function(src, args)
    if not args[1] then return reply(src, 'time_current', clock(nowMinutes())) end
    local ok, err = setTime(args[1], args[2])
    if ok then
        note(src, 'time', 'Time changed', { { name = 'Time', value = clock(nowMinutes()) } })
        reply(src, 'time_set', clock(nowMinutes()))
    else reply(src, err or 'err_time', Config.Commands.time) end
end)

command(Config.Commands.freezetime, function(src)
    local on = freezeTime(not S.timeFrozen)
    note(src, 'freezetime', on and 'Time frozen' or 'Time running again', { { name = 'Time', value = clock(nowMinutes()) } })
    reply(src, on and 'time_frozen_on' or 'time_frozen_off')
end)
command(Config.Commands.freezeweather, function(src)
    local on = freezeWeather(not S.weatherFrozen)
    note(src, 'freezeweather', on and 'Weather frozen' or 'Weather changes again', { { name = 'Weather', value = S.weather } })
    reply(src, on and 'weather_frozen_on' or 'weather_frozen_off')
end)
command(Config.Commands.blackout, function(src)
    local on = setBlackout(not S.blackout)
    note(src, 'blackout', on and 'Blackout on' or 'Blackout off', {}, on and 'warn' or 'admin')
    reply(src, on and 'blackout_on' or 'blackout_off')
end)

-- Exports for other resources.
exports('GetWeather', function() return S.weather end)
exports('GetTime', function() local m = nowMinutes() return math.floor(m / 60) % 24, math.floor(m % 60) end)
exports('SetWeather', function(name, instant)  -- (type, instant)
    local ok = setWeather(name, instant)
    if ok then note(nil, 'weather', 'Weather changed', { { name = 'Weather', value = S.weather } }) end
    return ok
end)
exports('SetTime', function(h, m)              -- (hour, minute)
    local ok, err = setTime(h, m)
    if ok then note(nil, 'time', 'Time changed', { { name = 'Time', value = clock(nowMinutes()) } }) end
    return ok, err
end)
exports('FreezeTime', function(on)             -- (bool)
    on = freezeTime(on)
    note(nil, 'freezetime', on and 'Time frozen' or 'Time running again', { { name = 'Time', value = clock(nowMinutes()) } })
    return on
end)
exports('FreezeWeather', function(on)          -- (bool)
    on = freezeWeather(on)
    note(nil, 'freezeweather', on and 'Weather frozen' or 'Weather changes again', { { name = 'Weather', value = S.weather } })
    return on
end)
exports('SetBlackout', function(on)            -- (bool)
    on = setBlackout(on)
    note(nil, 'blackout', on and 'Blackout on' or 'Blackout off', {}, on and 'warn' or 'admin')
    return on
end)
