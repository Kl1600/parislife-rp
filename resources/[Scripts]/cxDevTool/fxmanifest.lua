shared_script '@WaveShield/resource/include.lua'

lua54 'yes'

fx_version 'adamant'
game 'gta5'

ui_page 'html/index.html'
files {
	'html/index.html',
	'html/jquery.js',
	'html/init.js',
}
shared_script '@es_extended/imports.lua'
shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua'
}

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
    'client/*.lua',
    'shared/function.lua',
    'shared/props.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/*.lua',
}