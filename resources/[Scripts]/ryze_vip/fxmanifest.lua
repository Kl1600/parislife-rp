shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
games { 'gta5' }


shared_configs {
  "config.lua"
}

client_scripts {
  "client/*.lua"
}

server_scripts {
  "config.lua",
  "@oxmysql/lib/MySQL.lua",
  "server/*.lua"
}

exports {
  "GetVip"
}
