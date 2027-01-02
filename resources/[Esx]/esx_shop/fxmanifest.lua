shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

fx_version 'adamant'
game 'gta5'
author "malsko"
description 'LTD Shop System'
version '1.0.0'

lua54 'yes'

client_script 'client/main.lua'
server_script {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

files {
    'dist/index.html',
    'dist/tr4vis.css',
    'dist/scripts.js',
    'dist/img/*.png',
    'dist/fonts/*.ttf',
    'dist/fonts/*.woff',
    'dist/fonts/*.woff2'
}

ui_page 'dist/index.html'

shared_script 'shared/config.lua'

exports {
    'OpenShop'
}