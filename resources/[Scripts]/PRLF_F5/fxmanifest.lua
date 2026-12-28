shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
games { 'gta5' }
author 'ParislifeRP'

lua54 'yes'

shared_scripts {
  '@ox_lib/init.lua',
  "config.lua",
  "freecam/config.lua"
}

client_scripts {
  "client/*.lua",          -- ParislifeRP : client/lib.lua = nouveau moteur du menu F5 (remplace RageUI)
  "freecam/client_functions.lua",
  "freecam/client.lua"
}

ui_page "html/index.html"

files {
  "html/index.html",
  "html/style.css",
  "html/script.js",
  "html/banner.jpg",
  "html/fa/css/*.css",          -- icônes Font Awesome (incluses, pas besoin d'internet)
  "html/fa/webfonts/*"
}

server_scripts {
  "@oxmysql/lib/MySQL.lua",
  "server/*.lua",
  "freecam/server.lua"
}

data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_prop_payment_terminal.ytyp'
