shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

fx_version 'adamant'
game 'gta5'
lua54 "yes"

-- Shared
shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    "shared/config.lua",
    "locales/*.lua"
}

-- Server
server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "shared/config.log.lua",
    "server/initServer.lua",
    "server/manageHouse.lua",
    "server/policeClassement.lua",
}

-- Client
client_scripts {
    "client/prlf_ui.lua", -- ParislifeRP : design Parislife (chargé avant le code chiffré)
    "client/initClient.lua",
    "client/script/*.lua",
    "client/client.lua"
}

-- ParislifeRP : image du mini-jeu
files {
    "prlf/*.png"
}

-- Escrow
escrow_ignore {
    "shared/config.lua",
    "shared/config.log.lua",
    "locales/*.lua"
}

dependency '/assetpacks'