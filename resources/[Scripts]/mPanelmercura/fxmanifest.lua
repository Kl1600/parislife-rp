shared_script '@WaveShield/resource/include.lua'

fx_version 'adamant'

game 'gta5'
lua54 'yes'
server_scripts {
	'@es_extended/locale.lua',
	'@oxmysql/lib/MySQL.lua',
	'server/*.lua'

}

escrow_ignore {
	'config.lua'
}

client_scripts {
	'@es_extended/locale.lua',
	'config.lua',
	'client/main.lua'
}

ui_page 'html/indexgp.html'

files {
	'html/*.html',
	'html/*.js',
    'html/*.css',
    'html/*.ogg',
    'html/*.png',
    "dlc_wmsirens/sirenpack_one.awc",
	"data/wmsirens_sounds.dat54.nametable",
	"data/wmsirens_sounds.dat54.rel",
        "data/visualsettings.dat"
}

data_file "AUDIO_WAVEPACK" "dlc_wmsirens"
data_file "AUDIO_SOUNDDATA" "data/wmsirens_sounds.dat"
dependency '/assetpacks'