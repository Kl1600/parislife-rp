fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'ParislifeRP : renomme une seule fois « Les Favelas » en « Pantin X » dans la base (à supprimer après usage)'

dependency 'oxmysql'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}
