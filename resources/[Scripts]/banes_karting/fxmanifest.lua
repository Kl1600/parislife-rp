shared_script '@WaveShield/resource/include.lua'

fx_version "adamant"
games {"gta5"}
lua54 'yes'

name "banes_karting"
description "Voici un mapping unique de karting accompagner d'un script complet pour les karting qui sont aussi addons"
author "Banes et Neroc"

this_is_a_map 'yes'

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

    "config.lua",
}
server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "@es_extended/locale.lua",

    "server/*.lua",

    "config.lua",
}
shared_scripts {
    "@es_extended/imports.lua",
	"config.lua",
}

files({
	'CarData/**/carcols.meta',
	'CarData/**/carvariations.meta',
	'CarData/**/contentunlocks.meta',
	'CarData/**/handling.meta',
	'CarData/**/vehiclelayouts.meta',
	'CarData/**/vehicles.meta'
})
data_file('CONTENT_UNLOCKING_META_FILE')('CarData/**/contentunlocks.meta')
data_file('HANDLING_FILE')('CarData/**/handling.meta')
data_file('VEHICLE_METADATA_FILE')('CarData/**/vehicles.meta')
data_file('CARCOLS_FILE')('CarData/**/carcols.meta')
data_file('VEHICLE_VARIATION_FILE')('CarData/**/carvariations.meta')
data_file('VEHICLE_LAYOUTS_FILE')('CarData/**/vehiclelayouts.meta')

escrow_ignore {
    "config.lua",
}
dependency '/assetpacks'