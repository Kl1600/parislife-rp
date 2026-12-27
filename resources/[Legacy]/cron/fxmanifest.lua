shared_script '@WaveShield/resource/include.lua'

fx_version 'adamant'

game 'gta5'

description 'cron'

version '1.0.0'

server_script 'server/main.lua'
server_scripts { '@oxmysql/lib/MySQL.lua' }