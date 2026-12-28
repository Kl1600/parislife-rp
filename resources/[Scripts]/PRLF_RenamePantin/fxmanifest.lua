fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'ParislifeRP : détecteur « Favelas » en lecture seule (à supprimer après usage)'

dependency 'oxmysql'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}
