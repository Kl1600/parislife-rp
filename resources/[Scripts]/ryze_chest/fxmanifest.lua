shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
games { 'gta5' }

client_scripts {
    '@ox_lib/init.lua',
    'client/client.lua'
}

server_script {
    '@ox_lib/init.lua',
    '@oxmysql/lib/MySQL.lua',
    'server/*.lua'
}

dependency 'ox_lib'

ui_page 'html/index.html'

files {
    'html/index.html',
}
