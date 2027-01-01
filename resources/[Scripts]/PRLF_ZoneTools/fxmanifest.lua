fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'PRLF_ZoneTools'
description 'ParislifeRP : création de zones safe en jeu (/zonesafe), enregistrées en base'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}

client_scripts {
    'client.lua',
}

dependencies {
    'oxmysql',
}
