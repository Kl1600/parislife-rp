Config = {}

--  ┏┓┏┓┳┓┏┓┳┏┓
--  ┃ ┃┃┃┃┣ ┃┃┓
--  ┗┛┗┛┛┗┻ ┻┗┛
--   
-- COMMAND TO OPEN THE MENU:   /gpp    group.admin needed for security purpose
-- COMMAND TO OPEN THE MENU IF ENABLE COST ENABLED:   /pp  

Config.lib = 'default' --values can be ox (default)
Config.printCoords = false -- true/false:  if you want to print in the F8 the coords of the prop you just placed and also saved into clipboard (if needed)
Config.Framework = "ESX" -- Can be "ESX"/"QB-Core"/"QBX"

-- These props while be shown in the UI, if you change it, you'll have to restart the ressource, if you don't want to restart, take the hash and spawn it by hash in the menu.
Config.props = {
    'prop_dart_bd_cab_01',
    'prop_pooltable_3b',
    'prop_pool_rack_01',
    'prop_pool_rack_02',
    'prop_arm_wrestle_01',
    'bkr_prop_clubhouse_arm_wrestle_02a',
    'bkr_prop_clubhouse_arm_wrestle_01a',
    'prop_rub_carwreck_9',
    'prop_rub_carwreck_12',
    'prop_rub_carwreck_11',
    'prop_consign_01a',
    'prop_sign_road_09b',
    'prop_barrier_work01a',
    'prop_roadpole_01b',
    'prop_barier_conc_03a',
    'prop_barrier_work04a',
    'prop_barrier_work06a',
    'prop_barrier_work02a',
    'prop_atm_01', 
    'xs_prop_track_slowdown_t1',
    'stt_prop_track_slowdown',
    'prop_bush_neat_02',
    'prop_flag_france_s',
    'apa_mp_h_stn_sofacorn_07',
    'prop_skid_chair_01',
    'apa_mp_h_tab_coffee_07',
    'prop_flag_russia_s',
    'prop_mp_barrier_01',
    'prop_table_tennis',
    'vw_prop_vw_barrier_rope_01b',
    'ba_prop_battle_barrier_02a',
    'sm_hanger_office_moden_01',
    'ch_prop_ch_metal_detector_01a',
    'prop_vend_soda_01'
}

-- COST SYSTEM IS CURRENTLY ONLY AVAILABLE ON QB-CORE
Config.enableCost = false       -- enable the place to cost system
Config.craftCommand = "craft"   -- change the string for the player to type in chat 
Config.itemCost = { 
    ["Tier1"] =  {
        Price = {
            lighter = 2,
            rolling_paper = 1
        }, 
        ItemList = {
            'prop_dart_bd_cab_01',
            'prop_pooltable_3b',
            'prop_pool_rack_01',
            'prop_pool_rack_02',
            'prop_arm_wrestle_01'
        }  
    }, 
    ["Tier2"] = {
        Price = {
            wood = 4, 
            scrap_metal = 4
        },
        ItemList = {
            'prop_rub_carwreck_9',
            'prop_rub_carwreck_12',
            'prop_rub_carwreck_11'
        }  
    },   
    ["Tier3"] = {
        Price =  {
            wood = 10, 
            scrap_metal = 10
        },
        ItemList = {
            'prop_barier_conc_03a',
            'prop_barrier_work04a',
            'prop_barrier_work06a',
            'prop_barrier_work02a'
        }  
    }
}
--  ┏┓┏┓┓ 
--  ┗┓┃┃┃ 
--  ┗┛┗┻┗┛
-- _________________________________________________

-- Change the name if you want for the table here and in the CREATE TABLE down below
Config.tableName = "gs_props"

-- CREATE TABLE `gs_props` (
-- 	`id` INT(11) NOT NULL AUTO_INCREMENT,
-- 	`model` VARCHAR(50) NOT NULL COLLATE 'utf8mb4_unicode_ci',
-- 	`x` DECIMAL(20,10) NOT NULL DEFAULT '0.0000000000',
-- 	`y` DECIMAL(20,10) NOT NULL DEFAULT '0.0000000000',
-- 	`z` DECIMAL(20,10) NOT NULL DEFAULT '0.0000000000',
-- 	`heading` FLOAT NOT NULL,
-- 	`placed_by` VARCHAR(50) NOT NULL COLLATE 'utf8mb4_unicode_ci',
-- 	PRIMARY KEY (`id`) USING BTREE
-- )
-- COLLATE='utf8mb4_unicode_ci'
-- ENGINE=InnoDB
-- AUTO_INCREMENT=1
-- ;














--  ┏┓┏┓┳┳┓┳┳┓┏┓
--  ┃┓┣┫┃┃┃┃┃┃┣┫
--  ┗┛┛┗┛ ┗┛ ┗┛┗ 