shared_script '@WaveShield/resource/include.lua'

fx_version 'adamant'
game 'gta5'
lua54 'yes'

name 		'highqez_AFKzone'
author 		'HighQez'
version     '1.1.9'
description 'Advanced zone script with safezone and AFK zone highly customizable'


ui_page 'html/ui.html'

files {
	'html/afkzone.png',
	'html/safezone.png',
	'html/script.js',
	'html/style.css',
	'html/ui.html'
}

shared_scripts {
    'Unlocked/config.lua',
    'Unlocked/zones_custom.lua', -- ParislifeRP : zones créées avec /zonesafe (PRLF_ZoneTools)
    'Unlocked/locale/strings.lua',
    'Locked/custom.lua',
}

server_scripts {
    'Unlocked/framework/**/server.lua',
    'Locked/server.lua',
    'Locked/version.lua'
}

client_scripts {
    '@PolyZone/client.lua',
    '@PolyZone/ComboZone.lua',
    'Unlocked/framework/**/client.lua',
    'Unlocked/misc/cl_function.lua',
    'Locked/client.lua',
}

dependencies {
    'PolyZone'
}

escrow_ignore {
	'Unlocked/config.lua',
	'Unlocked/**/*.lua',
    'Unlocked/framework/**/*.lua',
}
dependency '/assetpacks'