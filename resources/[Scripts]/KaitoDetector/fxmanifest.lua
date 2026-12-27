shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    '@ox_lib/init.lua',
    'client.lua'
}

server_script {
    'server.lua'
}

ui_page('html/index.html')

files {
    'html/index.html',
    'html/sounds/bipbip.ogg'
}

escrow_ignore {
    'config.lua',
}

dependency '/assetpacks'