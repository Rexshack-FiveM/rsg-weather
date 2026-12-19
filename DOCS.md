# rsg-weather documentation

## Overview
Server-authoritative weather and time sync. Every client applies the same clock and weather, including players who join late.

## Requirements
- rsg-core (locale and notifications). No database.

## How it works
- The server keeps one game clock and one weather. It sends `rsg-weather:sync` to everyone every `Config.SyncInterval` ms, straight after any change, and to a player when they ask on join.
- The payload holds the current game minute, the clock speed, the weather, the fade time and the blackout flag. Clients move the clock on by themselves between syncs, so it stays smooth.
- Time modes: `scaled` (`MinuteSeconds` real seconds per game minute, starting at `StartHour`) and `real` (real clock plus `RealOffsetHours`). `/time` only works in scaled mode, or while the time is frozen.
- Automatic weather picks the next type from `Config.Weather.Next` every `ChangeMinutes`. Snow types are only used when set by `/weather` or added to the chain. `/weather` resets the change timer.
- Snow weather also turns on vehicle and footstep tracks on the client.

## Configuration (`shared/config.lua`)
- `Ace`: permission for the commands. `Commands`: names (set one to `false` to remove it).
- `SyncInterval`: ms between re-syncs.
- `Time`: `Mode`, `MinuteSeconds`, `StartHour`, `RealOffsetHours`.
- `Weather`: `Default`, `Dynamic`, `ChangeMinutes`, `TransitionSeconds`, `Types`, `Next`, `Fallback`.

## Exports
Server: `GetWeather()`, `GetTime()` (hour, minute), `SetWeather(type, instant)`, `SetTime(hour, minute)`, `FreezeTime(bool)`, `FreezeWeather(bool)`, `SetBlackout(bool)`.
Client: `GetWeather()`, `GetTime()` (hour, minute), for example for a HUD clock.

## Language
Set `setr rsg_locale "en"`. Supported: en, de, el, es, fr, ja, nl, pl, pt-br, ro.

## Security
- Only the server changes the state. Commands check the ACE on the server and the arguments are validated.
- The join request is rate limited per player. Clients cannot set weather or time.
- Other weather or time sync scripts will fight with this one, so run only one.

## Discord log
Uses the shared webhook system of rsg-core, channel `weather`. Set `set rsg_webhook_weather "https://discord.com/api/webhooks/..."` (or the default `set rsg_webhook`) in server.cfg. Nothing is sent until a webhook is set.
Weather, time, freeze and blackout changes with the admin or calling resource, and optionally every automatic weather change (`Config.LogAutoWeather`). Turn all off with `Config.LogChanges = false`.
Entries are embeds with the player, character, job, Discord mention, license and position. Use `/webhooktest weather` to check it. See the rsg-core DOCS.md for every option.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store
