fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ParislifeRP'
description 'ParisLife RP - envoi centralisé des logs Discord (serveur de logs staff)'
version '1.0.0'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
    'protect.lua',
}
