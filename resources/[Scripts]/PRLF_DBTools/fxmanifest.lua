fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ParislifeRP'
description 'ParisLife RP - outils base de données (commandes console serveur uniquement)'
version '1.0.0'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
    'check.lua',
}
