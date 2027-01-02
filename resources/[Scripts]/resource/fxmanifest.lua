shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

files {
    "ui/dist/*.*",
    "ui/dist/assets/*.js",
    "ui/dist/assets/*.css",
    "ui/dist/assets/missions/*.jpg", -- images des cartes « Mes missions »
    "ui/dist/assets/zones/*.png",    -- logos des zones « Revendications »
    "ui/dist/assets/*.jpg",          -- fond de l'Accueil
    "ui/dist/assets/*.png",          -- logo du titre (arme)
}

ui_page "ui/dist/index.html"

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
