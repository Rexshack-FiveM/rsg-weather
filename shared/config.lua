Config = {}

-- ACE permission needed for the admin commands (the server console is always allowed).
Config.Ace = 'rsg.admin'

-- Admin commands. Set one to false to turn it off.
Config.Commands = {
    weather = 'weather',             -- /weather [type]
    time = 'time',                   -- /time [hour] [minute]
    freezetime = 'freezetime',       -- toggle
    freezeweather = 'freezeweather', -- toggle
    blackout = 'blackout',           -- toggle
}

-- How often (ms) the server re-sends the clock and weather to everyone.
-- Players also get it the moment it changes and as soon as they join.
Config.SyncInterval = 5000

Config.Time = {
    -- 'scaled': game time runs faster than real time. 'real': game time follows the real clock.
    Mode = 'scaled',
    MinuteSeconds = 2,      -- scaled: real seconds per game minute (2 = a full day takes 48 minutes)
    StartHour = 8,          -- scaled: the hour the server starts at
    RealOffsetHours = 0,    -- real: hours added to UTC (for example 1 for UTC+1)
}

Config.Weather = {
    Default = 'CLEAR',          -- weather when the server starts
    Dynamic = true,             -- change the weather by itself
    ChangeMinutes = 10,         -- real minutes between automatic changes
    TransitionSeconds = 30,     -- how long a change takes to fade in
    -- Every type that /weather accepts.
    Types = { 'EXTRASUNNY', 'CLEAR', 'CLOUDS', 'SMOG', 'FOGGY', 'OVERCAST', 'RAIN', 'THUNDER', 'CLEARING', 'NEUTRAL', 'SNOW', 'BLIZZARD', 'SNOWLIGHT', 'XMAS', 'HALLOWEEN' },
    -- Which weather may follow which when changing by itself. Snow types are never picked
    -- automatically; add them here if you want a snowy server.
    Next = {
        EXTRASUNNY = { 'CLEAR', 'SMOG', 'CLOUDS' },
        CLEAR = { 'CLEAR', 'CLEARING', 'CLOUDS', 'EXTRASUNNY' },
        CLOUDS = { 'CLEAR', 'OVERCAST', 'CLEARING', 'SMOG' },
        SMOG = { 'CLEAR', 'CLEARING', 'OVERCAST', 'CLOUDS' },
        FOGGY = { 'CLEAR', 'CLOUDS', 'OVERCAST', 'SMOG' },
        OVERCAST = { 'CLEAR', 'CLOUDS', 'RAIN', 'FOGGY', 'CLEARING' },
        RAIN = { 'THUNDER', 'CLEARING', 'OVERCAST' },
        THUNDER = { 'RAIN', 'CLEARING' },
        CLEARING = { 'CLEAR', 'CLOUDS', 'OVERCAST', 'SMOG' },
    },
    Fallback = { 'CLEAR', 'CLOUDS', 'OVERCAST' }, -- used when the current weather has no Next entry
}

-- Discord log (rsg-core webhook channel "weather").
Config.LogChanges = true -- admin commands and export calls that set weather, time, freeze or blackout
Config.LogAutoWeather = false -- also log every automatic weather change (can be a lot)
