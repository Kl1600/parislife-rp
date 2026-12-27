shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'London Studio'
description 'Realistic dynamic fire & smoke system (QBCore)'
version '2.0.0'

shared_scripts {
    'config.lua',
    'data.lua',
}

client_scripts {
    'client/cl_notify.lua',
    'client/cl_dispatch.lua',
    'client/cl_main.lua',
    'client/cl_exports.lua',
}

server_scripts {
    'server/sv_framework.lua',
    'server/sv_main.lua',
    'server/sv_exports.lua',
}
