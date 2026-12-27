shared_script '@WaveShield/resource/include.lua'

resource_manifest_version '44febabe-d386-4d18-afbe-5e627f4af937'

description 'ESX Addon Account'

version '1.0.1'

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'server/classes/addonaccount.lua',
	'server/main.lua'
}

dependency 'es_extended'

server_scripts { '@oxmysql/lib/MySQL.lua' }