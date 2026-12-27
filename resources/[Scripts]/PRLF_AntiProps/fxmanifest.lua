shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name 'PRLF_AntiProps'
description 'ParislifeRP : bloque les objets interdits (tubes de stunt...) et le spam d objets'

shared_script 'config.lua'

server_scripts {
    'server.lua',
}

client_scripts {
    'client.lua',
}
