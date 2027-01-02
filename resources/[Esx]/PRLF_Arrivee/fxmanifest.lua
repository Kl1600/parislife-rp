shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ParislifeRP'
description "Arrivée des nouveaux joueurs : vidéo d'intro, quête de bienvenue (~30 min), cadeau et protection (pas de coups pendant 30 min)"
version '1.2.0'

-- Se déclenche à la fin de la création du personnage (PRLF_creator),
-- via l'événement client « sotekCharCreator:creationFinished ».

shared_scripts {
    'config.lua',
    'config_quete.lua',
    'config_jouer.lua',
}

client_scripts {
    'client.lua',
    'client_nofight.lua',
    'client_quete.lua',
    'client_jouer.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
    'server_quete.lua',
    'server_jouer.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/quete.css',
    'html/quete.js',
    'html/jouer.css',
    'html/jouer.js',
    'html/logo.png',
    'html/logo_jouer.png',
    'html/img/*.jpg',
    'html/sounds/*.mp3',
    'html/sounds/*.ogg',
    'html/video/*.webm',
    'html/video/*.mp4',
}
