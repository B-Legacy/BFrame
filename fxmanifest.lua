fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'bfr_core'
author 'BFR'
description 'BFR Core framework for FiveM'
version '0.1.0'

provide 'bfr_core'
dependency 'oxmysql'

shared_scripts {
    'config.lua',
    'shared/locale.lua',
    'shared/locales/*.lua',
    'shared/items.lua',
    'shared/jobs.lua',
    'shared/gangs.lua',
    'shared/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/database.lua',
    'server/functions.lua',
    'server/player.lua',
    'server/callbacks.lua',
    'server/permissions.lua',
    'server/commands.lua',
    'server/usableitems.lua',
    'server/events.lua',
    'server/main.lua'
}

client_scripts {
    'client/functions.lua',
    'client/callbacks.lua',
    'client/events.lua',
    'client/commands.lua',
    'client/main.lua'
}
