shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
games { 'gta5' }

lua54 'yes'

shared_scripts {
	"config.lua"
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'server/sv.lua'
}

client_scripts {
	'client/base.lua',
	'client/cl.lua'
}

dependencies {
	'es_extended'
}

dependency '/assetpacks'

dependency '/assetpacks'