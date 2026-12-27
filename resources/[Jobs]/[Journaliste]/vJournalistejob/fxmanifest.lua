shared_script '@WaveShield/resource/include.lua'
fx_version 'cerulean'
games { 'gta5' };

lua54 'yes'

this_is_a_map 'yes'

shared_scripts {
    'config.lua'
}

client_scripts {
    "RageUI_PL/RMenu.lua",
    "RageUI_PL/menu/RageUI.lua",
    "RageUI_PL/menu/Menu.lua",
    "RageUI_PL/menu/MenuController.lua",
    "RageUI_PL/components/*.lua",
    "RageUI_PL/menu/elements/*.lua",
    "RageUI_PL/menu/items/*.lua",
    "RageUI_PL/menu/panels/*.lua",
    "RageUI_PL/menu/windows/*.lua",
    '@es_extended/locale.lua',
    'client/*.lua',
}


server_script {
    'server/*.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
}

dependencies {
    'es_extended'
}

dependency '/assetpacks'
dependency '/assetpacks'
