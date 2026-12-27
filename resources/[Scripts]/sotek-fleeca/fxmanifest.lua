shared_script '@WaveShield/resource/include.lua'

fx_version 'adamant'
game 'gta5'

lua54 'on'

escrow_ignore {
    "fleecaPosition.lua",
    "config.lua",
    "client/modules/handler/module_handler.lua",
    "client/modules/module/native_ui.lua",
    "client/modules/module/*.lua",
    "client/function/*.lua",
    "client/framework/*.lua",
    "client/event/*.lua",
    "server/**/*.lua",
}

client_scripts {
    "fleecaPosition.lua",

    "config.lua",
    "client/modules/handler/module_handler.lua",
    "client/modules/module/native_ui.lua",
    "client/modules/module/*.lua",
    "client/function/*.lua",
    "client/framework/*.lua",
    "client/event/*.lua",

}

server_scripts {
    "fleecaPosition.lua",
    "config.lua",
    "server/**/*.lua",
}

dependency '/assetpacks'