shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

fx_version 'adamant'
games { 'gta5' }

dependency 'dNotif'

author 'ParislifeRP'
description 'Système de magasin de vêtements'
version '1.0.0'

client_scripts {
  'RageUI/RMenu.lua',
  'RageUI/menu/RageUI.lua',
  'RageUI/menu/Menu.lua',
  'RageUI/menu/MenuController.lua',
  'RageUI/components/*.lua',
  'RageUI/menu/elements/*.lua',
  'RageUI/menu/items/*.lua',
  'RageUI/menu/panels/*.lua',
  'RageUI/menu/windows/*.lua',
  'config.lua',
  'client/*.lua',
}

ui_page 'web/index.html'

files {
  'RageUI/stream/*.gfx',
  'web/index.html',
  'web/style.css',
  'web/extra.css',
  'web/script.js',
  'web/icons/*.png',
  'web/icons/*.svg',
}

server_scripts {
  '@oxmysql/lib/MySQL.lua',
  'config.lua',
  'server/*.lua',
}
