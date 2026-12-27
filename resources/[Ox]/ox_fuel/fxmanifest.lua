shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
use_experimental_fxv2_oal 'yes'
lua54 'yes'
game 'gta5'

name 'ox_fuel'
author 'Overextended'
version '1.5.1'
repository 'https://github.com/overextended/ox_fuel'
description 'Fuel management system with ox_inventory support'

dependencies {
	'ox_lib',
	'ox_inventory',
}

shared_scripts {
	'@ox_lib/init.lua',
	'config.lua'
}

server_scripts {
	'server.lua'
}

client_script 'client/init.lua'

files {
	'locales/*.json',
	'data/stations.lua',
	'client/*.lua',
	'html/index.html',
	'html/style.css',
	'html/script.js',
	-- écran 3D sur la pompe (repris du lpFuel de la base)
	'html/pump.html',
	'html/pump.css',
	'html/pump.js',
}

ui_page 'html/index.html'

ox_libs {
	'math',
	'locale',
}
