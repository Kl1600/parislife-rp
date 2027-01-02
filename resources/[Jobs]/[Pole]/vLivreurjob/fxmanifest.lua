shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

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