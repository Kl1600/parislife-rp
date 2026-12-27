shared_script '@WaveShield/resource/include.lua'
shared_script '@WaveShield/resource/waveshield.js'

fx_version 'adamant'
lua54 'yes'
game 'gta5'

server_scripts {
  "@oxmysql/lib/MySQL.lua",
  "translation/language.lua",
  'shared/server.lua',
  "callback.lua",
  "utils/server/**",
  "server/server.lua",
  "server/***"
}

client_scripts {
  "translation/language.lua",
  'shared/client.lua',
  "callback.lua",
  "RageUI/RMenu.lua",
  "RageUI/menu/RageUI.lua",
  "RageUI/menu/Menu.lua",
  "RageUI/menu/MenuController.lua",
  "RageUI/components/*.lua",
  "RageUI/menu/elements/*.lua",
  "RageUI/menu/items/*.lua",
  "RageUI/menu/panels/*.lua",
  "RageUI/menu/windows/*.lua",
  "utils/client/**",
  "client/**/modules/*.lua",
  "client/perm/perm.lua",
  "client/**/*.lua"

}

ui_page "ui/index.html"

files {
    'ui/index.html',
    'ui/style.css',
    'ui/script.js',
    'ui/logo.png',
    'ui/*.js',
    'ui/fonts/*.ttf',
    'RageUI/stream/*.gfx',
}

escrow_ignore {
  "shared/client.lua",              -- config file
  "shared/server.lua",              -- config file
  "server/builder/debug/debug.lua", --debug
  "translation/language.lua",
}
