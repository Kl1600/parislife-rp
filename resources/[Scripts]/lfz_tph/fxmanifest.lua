shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'LoFuZi'

shared_scripts {
  'config.lua',
}

server_scripts {
  'server/sv_functions.lua', -- ParislifeRP : chargé en premier (sauvegarde du nom radio)
  'server/server.lua',
  'server/players.lua'
}

client_scripts {
  'client/utils.lua',
  'client/client.lua'
}

ui_page 'html/index.html'

files {
  'locales/*.lua',
  'html/index.html',
  'html/style.css',
  'html/script.js',
  'html/assets/technology.ttf',
  'html/assets/radio.png',
  'html/assets/police.png', -- ParislifeRP : icône police de la liste radio
  'html/assets/samu.png',   -- ParislifeRP : icône SAMU / CHU de la liste radio
  'html/assets/pompier.png', -- ParislifeRP : icône pompiers de la liste radio
  'html/assets/municipale.png', -- ParislifeRP : icône police municipale de la liste radio
  'html/assets/gruppe6.png', -- ParislifeRP : icône Gruppe 6 de la liste radio
  'html/assets/gendarmerie.png', -- ParislifeRP : icône gendarmerie de la liste radio
  'html/assets/douane.png', -- ParislifeRP : icône douane de la liste radio
  'html/connect.ogg',
  'html/touche.ogg',
}
escrow_ignore {
  'config.lua',
  'client/utils.lua',
  'locales/*.lua',
  'server/sv_functions.lua'
}
dependency 'pma-voice'

dependency '/assetpacks'