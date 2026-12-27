shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

author 'kilian0023'
description 'Système de tickets à gratter avec lots à gagner'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/client.lua'
}

escrow_ignore {
    "config.lua",
    "configs/*.lua",
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script_patterns.js',
    'html/script.js',
    'html/sounds/*.ogg'
}

dependency '/assetpacks'