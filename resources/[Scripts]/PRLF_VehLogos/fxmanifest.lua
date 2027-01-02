fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'PRLF_VehLogos'
description 'ParislifeRP : outil TEMPORAIRE pour poser des logos sur les véhicules (/vehlogo)'

-- Pour supprimer l'outil : retirer « ensure PRLF_VehLogos » du server.cfg, supprimer ce dossier,
-- et si besoin la table SQL :  DROP TABLE prlf_vehlogos;

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}

client_scripts {
    'client.lua',
}

files {
    'logos/*.png',
}

dependencies {
    'ox_lib',
    'oxmysql',
}
