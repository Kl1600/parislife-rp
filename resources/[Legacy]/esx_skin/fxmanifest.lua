shared_script '@WaveShield/resource/include.lua'

lua54 'yes'

fx_version 'adamant'

game 'gta5'

description 'ESX Skin'

version 'legacy'

shared_script '@es_extended/imports.lua'

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'@es_extended/locale.lua',
	'locales/fr.lua',
	'config.lua',
	'server/main.lua'
}

client_scripts {
	'@es_extended/locale.lua',
	'locales/fr.lua',
	'config.lua',
	'client/main.lua'
}

dependencies {
	'es_extended',
	'skinchanger'
}
server_scripts { '@oxmysql/lib/MySQL.lua' }server_scripts { '@oxmysql/lib/MySQL.lua' }server_scripts { '@oxmysql/lib/MySQL.lua' }server_scripts { '@oxmysql/lib/MySQL.lua' }