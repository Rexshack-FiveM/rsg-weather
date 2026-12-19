fx_version 'cerulean'
game 'gta5'
name 'rsg-weather'
author 'RexShack'
version '1.0.0'
repository 'https://github.com/Rexshack-FiveM/rsg-weather'
description 'RSG weather and time sync for FiveM for GTA V Enhanced: every player sees the same clock and weather'
shared_scripts { '@rsg-core/shared/locale.lua', 'shared/config.lua' }
client_script 'client/main.lua'
server_script 'server/main.lua'
files { 'locales/*.json' }
dependencies { 'rsg-core' }
