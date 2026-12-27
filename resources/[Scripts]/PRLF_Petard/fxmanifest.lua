shared_script '@WaveShield/resource/include.lua'

fx_version 'adamant'

game 'gta5'

description 'RTX FIREWORKS'

version '2.0'

server_scripts {
	'config.lua',
	'language/main.lua',
	'server/main.lua',
	'server/other.lua'
}

client_scripts {
	'config.lua',
	'language/main.lua',
	'client/main.lua'
}

files {
	'html/ui.html',
	'html/styles.css',
	'html/scripts.js',
	'html/howler.core.js',
	'html/debounce.min.js',
	'html/BebasNeueBold.ttf',
	'html/img/*.png',
	'html/sounds/*.mp3'
}

ui_page 'html/ui.html'

data_file 'DLC_ITYP_REQUEST' 'rtx_new_years_firecrackers.ytyp'

lua54 'yes'

escrow_ignore {
  'config.lua',
  'language/main.lua',
  'server/other.lua'
}
dependency '/assetpacks'