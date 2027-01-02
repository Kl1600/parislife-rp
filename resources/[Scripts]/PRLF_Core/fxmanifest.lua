shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction
shared_script '@WaveShield/resource/waveshield.js'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ParislifeRP'
description 'PRLF_Core : garage, location, evenements, peage, LTD, ammunation, farm, boutique, pole emploi, coiffeur, tatouage, banque, lits, accidents'
version '1.5.0'

-- La banque remplace ryze_banking : exports.ryze_banking:… continue de fonctionner
provide 'ryze_banking'

-- ============================================================
--  SHARED : configs (modules activables dans config/_core.lua)
-- ============================================================
shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',

    'config/_core.lua',
    'config/_notify.lua',
    'config/garage.lua',
    'config/location.lua',
    'config/event.lua',
    'config/peage.lua',
    'config/ltd.lua',
    'config/ammu.lua',
    'config/farm.lua',
    'config/boutique.lua',
    'config/pole.lua',
    'config/barber.lua',
    'config/tattoo.lua',
    'config/bank.lua',
    'config/lits.lua',
    'config/jump.lua',
    'config/matraque.lua',
    'config/speedzones.lua',
    'config/staffdash.lua',
    'config/retour.lua',
    'config/nouveaux.lua',
    'config/parrainage.lua',
    'config/accidents.lua',

    'modules/ammu/locale.lua',
    'modules/ammu/locales/*.lua',
}

-- ============================================================
--  CLIENT
-- ============================================================
client_scripts {
    'libs/pill.lua', -- bulle « E … » dessinée par le jeu (location, etc.)
    -- RageUI V2 (garage, LTD, ammunation, farm)
    'libs/RageUI/RMenu.lua',
    'libs/RageUI/menu/RageUI.lua',
    'libs/RageUI/menu/Menu.lua',
    'libs/RageUI/menu/MenuController.lua',
    'libs/RageUI/components/*.lua',
    'libs/RageUI/menu/elements/*.lua',
    'libs/RageUI/menu/items/*.lua',
    'libs/RageUI/menu/panels/*.lua',
    'libs/RageUI/menu/windows/*.lua',

    'modules/garage/client.lua',
    'modules/location/client.lua',
    'modules/event/client_manager.lua', -- doit rester avant brinks/truck/halloween
    'modules/event/client_brinks.lua',
    'modules/event/client_truck.lua',
    'modules/event/client_halloween.lua',
    'modules/peage/client.lua',

    'modules/ltd/cl_ui.lua',
    'modules/ltd/cl_menu.lua',
    'modules/ltd/cl_stock.lua',
    'modules/ltd/cl_item.lua',
    'modules/ltd/cl_historique.lua',
    'modules/ltd/cl_context.lua',

    'modules/ammu/client_functions.lua',
    'modules/ammu/client_menu.lua',

    'modules/farm/client_init.lua',
    'modules/farm/client_blips.lua',
    'modules/farm/client_markers.lua',
    'modules/farm/client_menu.lua',
    'modules/farm/client_mission.lua',
    'modules/farm/client_ryze.lua',

    'modules/boutique/client_main.lua',
    'modules/boutique/client_functions.lua',

    'modules/pole/client.lua',

    'modules/barber/client.lua',
    'modules/barber/client_blips.lua',
    'modules/tattoo/client.lua',
    'modules/bank/client.lua',

    'modules/lits/client.lua',

    'modules/jump/client.lua',
    'modules/matraque/client.lua',
    'modules/speedzones/client.lua',
    'modules/staffdash/client.lua',
    'modules/nouveaux/client.lua',
    'modules/accidents/client.lua',
    'modules/vehusage/client.lua',
}

-- ============================================================
--  SERVER
-- ============================================================
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'core/server.lua',
    'core/online.lua', -- cache léger des joueurs connectés (optimisation)

    'modules/garage/server.lua',
    'modules/location/server.lua',
    'modules/event/server.lua',
    'modules/peage/server.lua',
    'modules/ltd/server.lua',

    'modules/ammu/server_database.lua',
    'modules/ammu/server_journaliere.lua',
    'modules/ammu/server_server.lua',

    'modules/farm/server_duty.lua',
    'modules/farm/server_action.lua',
    'modules/farm/server_menu.lua',
    'modules/farm/server_ryze.lua',
    'modules/farm/server_society.lua',
    'modules/farm/server_employees.lua',
    'modules/farm/server_points.lua',

    'config/boutique_logs.lua', -- webhooks : côté serveur uniquement
    'modules/boutique/server_main.lua',
    'modules/boutique/server_functions.lua',
    'modules/boutique/server_daily.lua',

    'modules/speedzones/server.lua',
    'config/server/staffdash.lua',
    'config/server/illegal_discord.lua', -- webhooks des Discord des organisations illégales (secret)
    'config/server/job_discord.lua',     -- webhooks des Discord des métiers (secret)
    'modules/staffdash/server.lua',
    'modules/retour/server.lua',
    'modules/nouveaux/server.lua',
    'modules/parrainage/server.lua',

    'modules/pole/server.lua',

    'modules/barber/server.lua',
    'modules/tattoo/server.lua',
    'modules/bank/server.lua',

    'modules/lits/server.lua',

    'modules/accidents/server.lua',

    -- suivi des véhicules (JavaScript : lit les dossiers de PRLF_CoreVehicules)
    'config/server/vehusage.js',
    'modules/vehusage/server.js',
    'modules/event/webhook.js',   -- message Discord des événements avec l'image en pièce jointe
}

-- ============================================================
--  INTERFACE (prompts, menu de location, boutique)
-- ============================================================
ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/img/*',

    'html/boutique/index.html',
    'html/boutique/main.js',
    'html/boutique/main.css',
    'html/boutique/font/**',
    'html/boutique/img/**',
    'html/boutique/sounds/*.mp3',

    'html/barber/*',
    'html/barber/img/*',
    'html/tattoo/*',
    'html/tattoo/img/*',
    'html/bank/*',
    'html/bank/img/*',
    'html/farm/*',
    'html/garage/*',
    'html/garage/assets/*',
    'html/garage/assets/vehicules/*',
    'html/staffdash/*',
    'html/ltd/*',
    'html/accidents/*.ogg',
    'data/tattoos.json',
    'data/tattoo_images.json',
}

dependencies {
    'es_extended',
    'oxmysql',
    'ox_lib',
    'dNotif',
}
