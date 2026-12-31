# rsg-weather

> **For FiveM for GTA V Enhanced only.** Not tested on a live server.

Keeps the time of day and the weather the same for every player on the server.

- The server owns the clock and the weather. Players joining get the current state straight away.
- Time can run faster than real time (default: a full day in 48 minutes) or follow the real clock.
- The weather changes by itself every 10 minutes along a sensible chain (clear, clouds, overcast, rain, thunder, clearing). Changes fade in over 30 seconds.
- Admins can set the weather and time, freeze either one, or turn on a blackout.

## Admin commands
Need the ACE `rsg.admin` (or run them from the server console).

| Command | What it does |
|---|---|
| `/weather [type]` | Show the weather, or set it (EXTRASUNNY, CLEAR, CLOUDS, SMOG, FOGGY, OVERCAST, RAIN, THUNDER, CLEARING, NEUTRAL, SNOW, BLIZZARD, SNOWLIGHT, XMAS, HALLOWEEN) |
| `/time [hour] [minute]` | Show the time, or set it, for example `/time 18 30` |
| `/freezetime` | Stop or restart the clock |
| `/freezeweather` | Stop or restart automatic weather changes |
| `/blackout` | Turn the lights out everywhere or back on |

## Install
1. Requires rsg-core. Add `ensure rsg-weather` to server.cfg after it.
2. No database. Edit `shared/config.lua` for day length, real-time mode, weather chain and command names.
3. Do not run another weather or time sync script (vSync, cd_easytime, and so on) at the same time.

Language: `setr rsg_locale "en"` (en, de, el, es, fr, ja, nl, pl, pt-br, ro).

See DOCS.md for details.

## Discord log
Uses the shared webhook system of rsg-core, channel `weather`. Set `set rsg_webhook_weather "https://discord.com/api/webhooks/..."` (or the default `set rsg_webhook`) in server.cfg. Nothing is sent until a webhook is set.
Weather, time, freeze and blackout changes with the admin or calling resource, and optionally every automatic weather change (`Config.LogAutoWeather`). Turn all off with `Config.LogChanges = false`.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store

## License
Copyright (C) 2026 RexShack. Released under the [GNU General Public License v3.0](LICENSE) (GPLv3).
