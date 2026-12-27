shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

author 'Danzo'
description 'Auto Vehicle Deleter - Made by Danzo - Discord: https://discord.gg/8nFqCR4xVC'
version '1.0.5'

shared_script 'config.lua'
client_script 'client/client.lua'

server_scripts {
	'server/server.lua',
	'server/commands.lua',
}

escrow_ignore {
	'config.lua',
	'server/commands.lua'
}

lua54 'yes'
dependency '/assetpacks'