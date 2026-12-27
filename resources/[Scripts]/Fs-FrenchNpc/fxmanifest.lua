shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'

game 'gta5'
lua54 'yes'
version '1.0.0'

ui_page 'html_files/index.html'

shared_scripts { 
	'@es_extended/imports.lua',
	'@es_extended/locale.lua'
}

client_scripts {
	'cl_client.lua',
}

files {
    'html_files/index.html',
    'html_files/style.css',
    'html_files/script.js',
    'html_files/audios/*.mp3'
}
dependency '/assetpacks'