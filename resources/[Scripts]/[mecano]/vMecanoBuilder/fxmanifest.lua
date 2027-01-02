shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

fx_version 'cerulean'
games { 'gta5' };

-- Interface (même design que la location Parislife) : plus de RageUI
ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/logo.png',
    'html/logos/*.png',
    'html/icons/*.png',
    'html/icons/*.svg',
}

client_scripts {
    "client/towing/client.lua",
    "client/*.lua"
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/*.lua'
}

shared_scripts {
    "shared/*.lua"
}
