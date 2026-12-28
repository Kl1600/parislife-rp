fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'ParislifeRP : renomme le gang Favela en Pantin X (label seulement, à supprimer après usage)'

dependency 'oxmysql'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}
