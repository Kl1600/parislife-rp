shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
use_experimental_fxv2_oal 'yes'
lua54 'yes'
games { 'gta5' }
name 'gs_propplace'

version '0.2'
description 'Place a given prop at a selected location'
author 'Gamma Scripts'

client_scripts {
    'client/main.lua',
    'client/client_editable.lua'
}
server_scripts {
    'server/main.lua',
    '@oxmysql/lib/MySQL.lua',
}
shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

escrow_ignore {
    'config.lua',
    'client/client_editable.lua'
}

dependencies {
    'oxmysql', -- Required for proper operation of tablet queries. Also supported "mysql-async".
    '/server:4752', -- ⚠️PLEASE READ⚠️ This requires at least server build 4700 or higher
    'ox_lib',
}
dependency '/assetpacks'