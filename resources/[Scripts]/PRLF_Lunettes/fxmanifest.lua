shared_script '@WaveShield/resource/include.lua'

fx_version 'bodacious'

game 'gta5'

author 'Maty#9999 - https://discord.gg/rAQmkwXKU7'
description 'Binocular Script'
version '3.2.5'

lua54 'yes'

shared_scripts {
    'config/locales.lua',
    'config/config.lua'
}

client_scripts {
    'client/client.lua'
}

server_scripts {
    'server/server.lua',
    'config/sv_custom.lua'
}

escrow_ignore {
    'config/config.lua',
    'config/locales.lua',
    'config/sv_custom.lua'
}

dependency '/assetpacks'