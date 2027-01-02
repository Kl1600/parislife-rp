shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

fx_version "adamant"
game "gta5"
lua54 "yes"

shared_scripts {
    "shared/config.lua"
}

client_scripts {
    "client/*.lua"
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "server/server.lua"
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/style.css",
    "html/script.js"
}