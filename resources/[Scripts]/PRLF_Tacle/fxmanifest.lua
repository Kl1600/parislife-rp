shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

author 'Retrace'

description 'Enables a better tackling script for police'

version '1.0.0'

server_scripts {
    'config.lua',
    'server/main.lua'
}

client_scripts {
    'config.lua',
    'client/main.lua'
}

shared_scripts  {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua'
}

lua54 'yes'

escrow_ignore {
    "config.lua",
    "client/main.lua"
    }

dependency '/assetpacks'