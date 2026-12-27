shared_script '@WaveShield/resource/include.lua'

lua54 'yes'

fx_version 'adamant'

game 'gta5'

description 'ESX Basic Needs'

version 'legacy'

shared_script '@es_extended/imports.lua'

server_scripts {
    '@es_extended/locale.lua',
    'locales/fr.lua',
    'config.lua',
    'server/main.lua'
}

client_scripts {
    '@es_extended/locale.lua',
    'locales/fr.lua',
    'config.lua',
    'client/main.lua'
}

dependencies {
    'es_extended',
    'esx_status'
}
server_scripts { '@oxmysql/lib/MySQL.lua' }server_scripts { '@oxmysql/lib/MySQL.lua' }server_scripts { '@oxmysql/lib/MySQL.lua' }server_scripts { '@mysql-async/lib/MySQL.lua' }