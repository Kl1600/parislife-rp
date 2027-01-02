shared_script '@WaveShield/resource/include.lua'

fx_version "cerulean"
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction
game "gta5"
author "Malizniak - 17Movement"
lua54 "yes"
version "4.0.7"

this_is_a_map "yes"

files {
    "web/**/*.**",
    "web/*.**",
}

ui_page "web/driver.html"

server_scripts {
    "server/functions.lua",
    "server/server.lua",
}

client_scripts {
    "client/target.lua",
    "client/functions.lua",
    "client/client.lua",
}

shared_script "Config.lua"

escrow_ignore {
    "Config.lua",
    "client/target.lua",
    "client/functions.lua",
    "server/functions.lua",
    "stream/*.**",
}
dependency '/assetpacks'