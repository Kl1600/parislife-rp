shared_script '@WaveShield/resource/include.lua'

fx_version 'adamant'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction
game 'gta5'
lua54 'yes'
author "InVek"
description "InVek Fourriere Builder"
version "1.0"

shared_scripts {
    "config.lua"
}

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

    "client/*.lua"
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    "server/*.lua"
}

escrow_ignore {
    "config.lua",
    "server/OpenSource.lua"
}
dependency '/assetpacks'