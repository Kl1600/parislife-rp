shared_script '@WaveShield/resource/include.lua'

fx_version "adamant"
game "gta5"
use_fxv2_oal "yes"
lua54 "yes"

name "PRLF_creator"
author "ParislifeRP"
version "1.0.0"

ui_page "web/dist/index.html"

files {
    "web/dist/index.html",
    "web/dist/**/*",
}
shared_scripts { "Config.lua" }
client_scripts { "cl/*.lua", "client.lua" }
server_scripts { "@oxmysql/lib/MySQL.lua", "server.lua" }

escrow_ignore {
    "Config.lua",
}