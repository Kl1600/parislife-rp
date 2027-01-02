shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

escrow_ignore {
    'config.lua',
    'client/client.lua',
}

fx_version 'adamant'

game 'gta5'

lua54 'yes'

shared_script "config.lua"

client_scripts {
    "src/RMenu.lua",
    "src/menu/RageUI.lua",
    "src/menu/Menu.lua",
    "src/menu/MenuController.lua",
    "src/components/*.lua",
    "src/menu/elements/*.lua",
    "src/menu/items/*.lua",
    "src/menu/panels/*.lua",
    "src/menu/windows/*.lua",
    "client/*.lua",
    'config.lua',
}

files {
    "src/stream/*.gfx",
}

server_scripts {
    '@es_extended/locale.lua',
    '@oxmysql/lib/MySQL.lua',
    "server/*.lua",
}

export 'GeneratePlate'

dependency '/assetpacks'
dependency '/assetpacks'
dependency 'dNotif'