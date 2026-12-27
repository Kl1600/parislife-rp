shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

ui_page 'WebApp/wNotif/dist/index.html'

files {
    'WebApp/wNotif/dist/index.html',
    'WebApp/wNotif/dist/assets/*.css',
    'WebApp/wNotif/dist/assets/*.js',
    'WebApp/wNotif/dist/*.png',
    'WebApp/wNotif/dist/*.jpg',
    'WebApp/wNotif/dist/brand.js',
    'WebApp/wNotif/dist/brand.css',
}

client_scripts {
    'client/*.lua',
}