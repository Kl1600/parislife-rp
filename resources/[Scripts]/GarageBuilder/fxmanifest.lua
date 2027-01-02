shared_script '@WaveShield/resource/include.lua'

fx_version "adamant"
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction
lua54 "on"
game "gta5"
author "InVek"
description "InVek Garage Builder"
version "1.11"

shared_script 'config.lua'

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
}

client_scripts {
    "client/*.lua",
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    "server/*.lua"
}

escrow_ignore {
    "config.lua",
    "server/OpenSource.lua"
}
dependency '/assetpacks'