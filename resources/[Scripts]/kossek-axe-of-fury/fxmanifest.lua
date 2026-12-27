shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'k0sseK'

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'config.lua',
	'object.lua',
	'server/framework/*.lua',
	'server/*.lua'
}

client_scripts {
	'config.lua',
	'object.lua',
	'client/*.lua'
}

ui_page 'html/index.html'

files {
	'html/index.html',
    'html/score.html',
    'html/style.css'
}

escrow_ignore {
	'config.lua',
    'object.lua',

	'server/framework/esx.lua',
    'server/framework/qbcore.lua',

	'client/editable.lua',
	'client/target.lua'
}
dependency '/assetpacks'