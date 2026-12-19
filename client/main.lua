local st = { m = (Config.Time.StartHour % 24) * 60, r = 0, at = GetGameTimer(), w = nil, b = false, ready = false }
local SNOW = { XMAS = true, SNOW = true, BLIZZARD = true, SNOWLIGHT = true }

local function applyWeather(w, seconds)
    ClearOverrideWeather()
    ClearWeatherTypePersist()
    if seconds and seconds > 0 then
        SetWeatherTypeOvertimePersist(w, seconds + 0.0)
    else
        SetWeatherTypePersist(w)
        SetWeatherTypeNow(w)
        SetWeatherTypeNowPersist(w)
    end
    local snow = SNOW[w] == true
    SetForceVehicleTrails(snow)
    SetForcePedFootstepsTracks(snow)
end

RegisterNetEvent('rsg-weather:sync', function(p)
    if type(p) ~= 'table' or type(p.m) ~= 'number' or type(p.w) ~= 'string' then return end
    st.m, st.r, st.at, st.ready = p.m, tonumber(p.r) or 0, GetGameTimer(), true
    if p.w ~= st.w then
        st.w = p.w
        applyWeather(p.w, tonumber(p.t))
    end
    if (p.b == true) ~= st.b then
        st.b = p.b == true
        SetArtificialLightsState(st.b)
        SetArtificialLightsStateAffectsVehicles(false)
    end
end)

RegisterNetEvent('rsg-weather:msg', function(key, ...)
    if type(key) == 'string' then exports['rsg-core']:Notify(L(key, ...)) end
end)

-- The clock is advanced locally between syncs so it stays smooth.
CreateThread(function()
    while true do
        if st.ready then
            local m = (st.m + (GetGameTimer() - st.at) / 1000 * st.r) % 1440
            NetworkOverrideClockTime(math.floor(m / 60), math.floor(m % 60), math.floor((m * 60) % 60))
        end
        Wait(100)
    end
end)

CreateThread(function()
    Wait(1000)
    TriggerServerEvent('rsg-weather:request')
end)

exports('GetWeather', function() return st.w end)
exports('GetTime', function()
    local m = (st.m + (GetGameTimer() - st.at) / 1000 * st.r) % 1440
    return math.floor(m / 60), math.floor(m % 60)
end)
