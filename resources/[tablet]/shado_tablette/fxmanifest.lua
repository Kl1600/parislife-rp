fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shado_tablette'
author 'Shado'
description 'Tablette unique — police, justice et secours'
provide 'shado_tablette_secours'
version '1.0.0'

shared_scripts {
    'compat.lua',
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'config.lua',
    'config_secours.lua',
    'config_prefecture.lua',
    'pv_types.lua',
    'templates_override.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config_discord.lua',
    'server/logs.lua',
    'server/main.lua',
    'server/lbphone.lua',
    'server/ratelimit.lua',
    'server/access.lua',
    'server/discord.lua',
    'server/documents.lua',
    'server/billing.lua',
    'server/justice.lua',
    'server/gardevue.lua',
    'server/security.lua',
    'server/duty.lua',
    'server/tablette.lua',
    'server/siv.lua',
    'server/cabinet.lua',
    'server/cic.lua',
    'server/fiche.lua',
    'server/attach.lua',
    'server/fpr.lua',
    'server/training.lua',
    'server/stats.lua',
    'server/reminders.lua',
    'server/registry.lua',
    'server/rh.lua',
    'server/megaphone.lua',
    'server/photo.lua',
    'server/secours/core.lua',
    'server/secours/operations.lua',
    'server/secours/interventions.lua',
    'server/secours/incendie.lua',
    'server/secours/medical.lua',
    'server/secours/main.lua',
    'server/alertes.lua',
    'server/prefecture.lua',
    'server/prefecture_services.lua',
    'server/recouvrement.lua',
    'server/journal.lua',
    'server/suivi.lua',
}

client_scripts {
    'client/main.lua',
    'client/megaphone.lua',
    'client/secours.lua',
    'client/alertes.lua',
    'client/prefecture.lua',
}

ui_page 'ui.html'

files {
    'ui.html',
    'prefecture/index.html',
    'prefecture/prefecture.css',
    'prefecture/prefecture.js',
    'prefecture/plus.css',
    'prefecture/plus.js',
    'prefecture/services.js',
    'prefecture/civil.js',
    'secours/index.html',
    'secours/img/*.png',
    'secours/*.css',
    'secours/*.js',
    'secours/libs/*.js',
    'secours/libs/*.css',
    'secours/libs/images/*.png',
    'secours/libs/fa/css/*.css',
    'secours/libs/fa/webfonts/*.woff2',
    'secours/libs/fonts/*.css',
    'secours/libs/fonts/*.woff2',
    'secours/sounds/*.ogg',
    'secours/sounds/*.mp3',
    'web/index.html',
    'web/style.css',
    'web/tablette.css',
    'web/theme.css',
    'web/app.js',
    'web/justice.js',
    'web/tablette.js',
    'web/logo.png',
    'web/tiles/**/*.jpg',
    'web/notification.mp3',
}

dependencies {
    'es_extended',
    'oxmysql',
    'ox_inventory',
    'ox_lib',
}

escrow_ignore {
    'config_discord.lua',
    'config_prefecture.lua',
    'config.lua',
    'config_secours.lua',
    'pv_types.lua',
    'templates_override.lua',
}
