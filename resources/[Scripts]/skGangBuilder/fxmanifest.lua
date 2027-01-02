shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

fx_version 'adamant'
game 'gta5'
lua54 "yes"

-- Server
server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "server/server.lua",
}

-- Client
client_scripts {
    "client/utils.lua",
    "client/client.lua",
    "client/menu/*.lua"
}

-- Shared
shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    "shared/config.lua",
}

escrow_ignore {
    "shared/config.lua"
}
dependency '/assetpacks'