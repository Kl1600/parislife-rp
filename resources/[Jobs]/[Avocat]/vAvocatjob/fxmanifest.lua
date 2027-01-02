shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

escrow_ignore {
    'server/server.lua',
    'client/cl_garage.lua',
    'client/cl_vestiaire.lua',
    'client/cl_accueil.lua',
    'client/cl_boss.lua',
    'client/cl_menu.lua',
}

fx_version 'cerulean'
games { 'gta5' };

lua54 'yes'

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
}

client_scripts {
    '@es_extended/locale.lua',
    'client/cl_boss.lua',
    'client/cl_garage.lua',
    'client/cl_menu.lua',
    'client/cl_accueil.lua',
}

server_script {
    'server/server.lua',
}

dependencies {
	'es_extended'
}

dependency '/assetpacks'
dependency '/assetpacks'