shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

files {
    "uiii/dist/*.*",
    "uiii/dist/assets/*.js",
    "uiii/dist/assets/*.css",
    "uiii/dist/assets/missions/*.jpg", -- images des cartes « Mes missions »
    "uiii/dist/assets/zones/*.png",    -- logos des zones « Revendications »
    "uiii/dist/assets/*.jpg",          -- fond de l'Accueil
    "uiii/dist/assets/*.png",          -- logo du titre (arme)
}

ui_page "uiii/dist/index.html"

shared_scripts {
    "i8n.lua",
    "@ox_lib/init.lua",
    "config.lua"
}

client_scripts {
    "i8n.lua",
    "client/*.lua"
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "i8n.lua",
    "config.lua",
    "server/*.lua"
}

server_export 'IsPlayerInGF'
