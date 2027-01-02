shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ParislifeRP'
description 'ParisLife RP - Core'
version '2.1.0'

ui_page 'web/index.html'

data_file 'AUDIO_GAMEDATA' 'addons/fingerprint/sounds/dlcheist3_game.dat'
data_file 'AUDIO_SOUNDDATA' 'addons/fingerprint/sounds/dlcheist3_sounds.dat'
data_file 'AUDIO_WAVEPACK' 'addons/fingerprint/sounds/dlcheist3'

files {
    'web/index.html',
    -- sons du jeu d'empreinte (ancien utk_hackdependency)
    'addons/fingerprint/sounds/dlcheist3_game.dat151.rel',
    'addons/fingerprint/sounds/dlcheist3_game.dat151.nametable',
    'addons/fingerprint/sounds/dlcheist3_sounds.dat54.rel',
    'addons/fingerprint/sounds/dlcheist3_sounds.dat54.nametable',
    'addons/fingerprint/sounds/dlcheist3/door_hacking.awc',
    'addons/fingerprint/sounds/dlcheist3/fingerprint_match.awc',
    'web/shared/*',
    'web/apps/**/*',
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/init.lua',
    'config/shared.lua',
    'config/sit.lua',

    'modules/_shared/*.lua',
    'locales/*.lua',

    'addons/**/shared/*.lua',
}

client_scripts {
    'config/client.lua',
    'dependencies/menu/*.lua',
    'modules/_shared/client/*.lua',

    'modules/**/client/*.lua',

    'addons/**/client/*.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config/server.lua',

    'modules/**/server/*.lua',
    'addons/**/server/*.lua',
}
