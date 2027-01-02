fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'PRLF_ZoneTools'
description 'ParislifeRP : outils staff du monde (zones safe en jeu, création de portes ox_doorlock)'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
    'doorlock.lua',
    'tpc.lua',
}

client_scripts {
    'client.lua',
    'tpc_client.lua',
}

dependencies {
    'oxmysql',
}
