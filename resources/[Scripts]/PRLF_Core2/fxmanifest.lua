shared_script '@WaveShield/resource/include.lua'
client_script '@PRLF_Markers/marker.lua' -- ParislifeRP : style unique des points d'interaction

-- =====================================================================
--  PRLF_Core2 : regroupe 16 ressources en une seule
--  Chaque ancienne ressource tourne dans son propre environnement (apps/<nom>/),
--  ses variables ne se mélangent pas avec celles des autres (ex. RageUI, Config).
--  Les anciens noms restent utilisables (provide) : exports['ryze_police']..., dépendances.
-- =====================================================================
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'ParislifeRP'
description 'PRLF_Core2 : menu contextuel (Alt + clic), guetteur, agence, bouclier, déban Discord, drogues, justice, police, props, radars, CHH, mortier, population, marché noir, anti-spam armes'
version '1.0.0'

provide 'Noxis_Guetteur'
provide 'PRLF_Agence'
provide 'PRLF_Bouclier'
provide 'PRLF_DiscordUnban'
provide 'PRLF_Drugs'
provide 'PRLF_Justice'
provide 'PRLF_Police2'
provide 'PRLF_Props'
provide 'PRLF_Radar'
provide 'chh'
provide 'mortier'
provide 'prlf_population'
provide 'ryze_blackmarket'
provide 'ryze_drugs'
provide 'ryze_police'
provide 'weapon_event_ratelimit'
provide 'ContextMenuV6'
provide 'PRLF_Context'

shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'core/env.lua',      -- environnements isolés (doit rester avant les apps)
    'core/expected.lua', -- fichiers attendus par app (récapitulatif)

    -- Guetteur (Noxis_Guetteur)
    'apps/guetteur/config.lua',
    -- Drogues (PRLF_Drugs)
    'apps/drugs/shared/*.lua',
    -- Justice (PRLF_Justice)
    'apps/justice/config.lua',
    -- Interactions police (menottes, herse...) (PRLF_Police2)
    'apps/police2/config.lua',
    -- Props (PRLF_Props)
    'apps/props/config.lua',
    -- Mortier (mortier)
    'apps/mortier/config/config.lua',
    -- Police (ryze_police)
    'apps/police/config.lua',
    'apps/police/codepenal.lua',
    -- Actions du menu contextuel (PRLF_Context)
    'apps/prlfcontext/config.lua',
}

client_scripts {
    -- Fenêtres de saisie (PRLF_Input) : avant les autres apps
    'apps/prlfinput/client.lua',
    -- Guetteur (Noxis_Guetteur)
    'apps/guetteur/client.lua',
    -- Agence immobilière (PRLF_Agence)
    'apps/agence/RageUI/RMenu.lua',
    'apps/agence/RageUI/menu/RageUI.lua',
    'apps/agence/RageUI/menu/Menu.lua',
    'apps/agence/RageUI/menu/MenuController.lua',
    'apps/agence/RageUI/components/*.lua',
    'apps/agence/RageUI/menu/elements/*.lua',
    'apps/agence/RageUI/menu/items/*.lua',
    'apps/agence/RageUI/menu/panels/*.lua',
    'apps/agence/RageUI/menu/windows/*.lua',
    'apps/agence/main_config.lua',
    'apps/agence/client/*.lua',
    -- Bouclier (PRLF_Bouclier)
    'apps/bouclier/client.lua',
    -- Drogues (PRLF_Drugs)
    'apps/drugs/client/*.lua',
    'apps/drugs/services/RageUI/client/RMenu.lua',
    'apps/drugs/services/RageUI/client/menu/RageUI.lua',
    'apps/drugs/services/RageUI/client/menu/Menu.lua',
    'apps/drugs/services/RageUI/client/menu/MenuController.lua',
    'apps/drugs/services/RageUI/client/components/*.lua',
    'apps/drugs/services/RageUI/client/menu/elements/*.lua',
    'apps/drugs/services/RageUI/client/menu/items/*.lua',
    'apps/drugs/services/RageUI/client/menu/panels/*.lua',
    'apps/drugs/services/RageUI/client/menu/windows/*.lua',
    -- Justice (PRLF_Justice)
    'apps/justice/src/RMenu.lua',
    'apps/justice/src/menu/RageUI.lua',
    'apps/justice/src/menu/Menu.lua',
    'apps/justice/src/menu/MenuController.lua',
    'apps/justice/src/components/Audio.lua',
    'apps/justice/src/components/Keys.lua',
    'apps/justice/src/components/Rectangle.lua',
    'apps/justice/src/components/Screen.lua',
    'apps/justice/src/components/Sprite.lua',
    'apps/justice/src/components/Text.lua',
    'apps/justice/src/components/Visual.lua',
    'apps/justice/src/menu/elements/ItemsBadge.lua',
    'apps/justice/src/menu/elements/ItemsColour.lua',
    'apps/justice/src/menu/elements/PanelColour.lua',
    'apps/justice/src/menu/items/UIButton.lua',
    'apps/justice/src/menu/items/UICheckBox.lua',
    'apps/justice/src/menu/items/UIProgress.lua',
    'apps/justice/src/menu/items/UISeparator.lua',
    'apps/justice/src/menu/items/UIList.lua',
    'apps/justice/src/menu/items/UISlider.lua',
    'apps/justice/src/menu/items/UISliderHeritage.lua',
    'apps/justice/src/menu/items/UISliderProgress.lua',
    'apps/justice/src/menu/panels/UIBoutonPanel.lua',
    'apps/justice/src/menu/panels/UIColourPanel.lua',
    'apps/justice/src/menu/panels/UIGridPanel.lua',
    'apps/justice/src/menu/panels/UIGridPanelHorizontal.lua',
    'apps/justice/src/menu/panels/UIGridPanelVertical.lua',
    'apps/justice/src/menu/panels/UIPercentagePanel.lua',
    'apps/justice/src/menu/panels/UIStatisticsPanel.lua',
    'apps/justice/src/menu/windows/UIHeritage.lua',
    'apps/justice/client/*.lua',
    -- Interactions police (menottes, herse...) (PRLF_Police2)
    'apps/police2/client/functions/utils.lua',
    'apps/police2/client/client.lua',
    'apps/police2/client/bridge/esx.lua',
    'apps/police2/client/interaction/interaction.lua',
    'apps/police2/client/interaction/drag.lua',
    'apps/police2/client/interaction/handcuffs.lua',
    'apps/police2/client/interaction/fine.lua',
    'apps/police2/client/interaction/spikes.lua',
    'apps/police2/client/interaction/in_out_vehicle.lua',
    -- Props (PRLF_Props)
    'apps/props/client.lua',
    -- Radars (PRLF_Radar)
    'apps/radar/shared-files/*.lua',
    'apps/radar/client-files/*.lua',
    -- Mortier (mortier)
    'apps/mortier/client/client.lua',
    -- Circulation PNJ (prlf_population)
    'apps/population/client.lua',
    -- Marché noir (ryze_blackmarket)
    'apps/blackmarket/config.lua',
    'apps/blackmarket/client/main.lua',
    'apps/blackmarket/client/client_hook.lua',
    -- Drogues Ryze (ryze_drugs)
    'apps/ryzedrugs/RageUI/RMenu.lua',
    'apps/ryzedrugs/RageUI/menu/RageUI.lua',
    'apps/ryzedrugs/RageUI/menu/Menu.lua',
    'apps/ryzedrugs/RageUI/menu/MenuController.lua',
    'apps/ryzedrugs/RageUI/components/*.lua',
    'apps/ryzedrugs/RageUI/menu/elements/*.lua',
    'apps/ryzedrugs/RageUI/menu/items/*.lua',
    'apps/ryzedrugs/RageUI/menu/panels/*.lua',
    'apps/ryzedrugs/RageUI/menu/windows/*.lua',
    'apps/ryzedrugs/client/*.lua',
    -- Police (ryze_police)
    'apps/police/src/RMenu.lua',
    'apps/police/src/menu/RageUI.lua',
    'apps/police/src/menu/Menu.lua',
    'apps/police/src/menu/MenuController.lua',
    'apps/police/src/components/*.lua',
    'apps/police/src/menu/elements/*.lua',
    'apps/police/src/menu/items/*.lua',
    'apps/police/src/menu/panels/*.lua',
    'apps/police/src/menu/windows/*.lua',
    'apps/police/config.lua',
    'apps/police/client/*.lua',

    -- Menu contextuel Alt + clic (ContextMenuV6)
    'apps/contextmenu/Utils/screenToWorld.lua',
    'apps/contextmenu/Utils/TextAlignment.lua',
    'apps/contextmenu/Utils/TextFont.lua',
    'apps/contextmenu/Utils/Log.lua',
    'apps/contextmenu/Utils/Color.lua',
    'apps/contextmenu/DefaultValues.lua',
    'apps/contextmenu/Graphics2D/Object2D.lua',
    'apps/contextmenu/Graphics2D/Rect.lua',
    'apps/contextmenu/Graphics2D/Text.lua',
    'apps/contextmenu/Graphics2D/Sprite.lua',
    'apps/contextmenu/Graphics2D/SpriteUV.lua',
    'apps/contextmenu/Graphics2D/Container.lua',
    'apps/contextmenu/Graphics2D/Border.lua',
    'apps/contextmenu/Items/BaseItem.lua',
    'apps/contextmenu/Items/SeparatorItem.lua',
    'apps/contextmenu/Items/ScrollItem.lua',
    'apps/contextmenu/Items/PageItem.lua',
    'apps/contextmenu/Items/TextItem.lua',
    'apps/contextmenu/Items/Item.lua',
    'apps/contextmenu/Items/SpriteItem.lua',
    'apps/contextmenu/Items/SubmenuItem.lua',
    'apps/contextmenu/Items/CheckboxItem.lua',
    'apps/contextmenu/Menu/Menu.lua',
    'apps/contextmenu/Menu/ScrollMenu.lua',
    'apps/contextmenu/Menu/PageMenu.lua',
    'apps/contextmenu/Menu/MenuPool.lua',
    'apps/contextmenu/Menu/ExportMenu.lua',
    -- Actions du menu contextuel (PRLF_Context)
    'apps/prlfcontext/client/main.lua',
    'core/report.lua', -- récapitulatif (F8), doit rester en dernier
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    '@es_extended/locale.lua',

    -- Guetteur (Noxis_Guetteur)
    'apps/guetteur/server.lua',
    -- Agence immobilière (PRLF_Agence)
    'apps/agence/main_config.lua',
    'apps/agence/server/*.lua',
    -- Bouclier (PRLF_Bouclier)
    'apps/bouclier/server.lua',
    -- Déban WaveShield depuis Discord (PRLF_DiscordUnban)
    'apps/discordunban/config.lua',
    'apps/discordunban/server.lua',
    -- Drogues (PRLF_Drugs)
    'apps/drugs/server/*.lua',
    -- Justice (PRLF_Justice)
    'apps/justice/config.lua',
    'apps/justice/server/*.lua',
    -- Interactions police (menottes, herse...) (PRLF_Police2)
    'apps/police2/server/interaction/*.lua',
    'apps/police2/server/bridge/esx.lua',
    -- Props (PRLF_Props)
    'apps/props/server.lua',
    -- Radars (PRLF_Radar)
    'apps/radar/shared-files/*.lua',
    'apps/radar/server-files/*.lua',
    -- CHH (chh)
    'apps/chh/server/server.lua',
    -- Mortier (mortier)
    'apps/mortier/server/server.lua',
    -- Marché noir (ryze_blackmarket)
    'apps/blackmarket/config.lua',
    'apps/blackmarket/server/server_hook.lua',
    'apps/blackmarket/server/main.lua',
    -- Drogues Ryze (ryze_drugs)
    'apps/ryzedrugs/server/*.lua',
    -- Police (ryze_police)
    'apps/police/server/*.lua',
    -- Anti-spam weaponDamageEvent (weapon_event_ratelimit)
    'apps/ratelimit/server.lua',
    -- Actions du menu contextuel (PRLF_Context)
    'apps/prlfcontext/server/main.lua',

    'core/report.lua', -- récapitulatif dans la console, doit rester en dernier
}

-- une seule interface pour toutes les apps : html/index.html les affiche dans des cadres
ui_page 'html/index.html'

files {
    'html/index.html',
    'apps/prlfinput/html/index.html',
    'apps/contextmenu/html/index.html',
    'apps/contextmenu/html/style.css',
    'apps/contextmenu/html/script.js',
    'apps/contextmenu/html/cursor.png',
    'apps/police2/locales/en.json',
    'apps/radar/html/demo.ogg',
    'apps/radar/html/index.html',
    'apps/mortier/html/index.html',
    'apps/mortier/html/style.css',
    'apps/mortier/html/app.js',
    'apps/mortier/html/mortar.mp3',
    'apps/mortier/html/barrage.mp3',
    'apps/mortier/html/barrage.mp4',
    'apps/mortier/data/weapons_mortier.meta',
    'apps/mortier/data/weaponanimations_mortier.meta',
    'apps/blackmarket/html/ui.html',
    'apps/blackmarket/html/app.css',
    'apps/blackmarket/html/app.js',
    'apps/blackmarket/html/*.png',
    'apps/blackmarket/html/*.otf',
    'stream/mortier/props mortier 8/mortier.ytyp',
    'stream/mortier/props mortier 300/mortier300.ytyp',
    'stream/police_fonts/*.gfx',
}

data_file 'WEAPONINFO_FILE' 'apps/mortier/data/weapons_mortier.meta'
data_file 'WEAPON_ANIMATIONS_FILE' 'apps/mortier/data/weaponanimations_mortier.meta'
data_file 'DLC_ITYP_REQUEST' 'stream/mortier/props mortier 8/mortier.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/mortier/props mortier 300/mortier300.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/radar/vs_radar_ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bouclier/shield.ytyp'

dependencies {
    'es_extended',
    'oxmysql',
    'ox_lib',
    'ox_target',
    'ox_inventory',
}

dependency '/assetpacks'
