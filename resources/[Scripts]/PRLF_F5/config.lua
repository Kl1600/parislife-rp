RF5 = {

  title = "",
  color = "~b~",
  job2 = true, -- Re active ici 

  currency = "€",

  typeConduire = "driver",
  typePPA = "weapon",

  LimitProps = {
    ["secret"]= 80,
    ["secrett"]= 80,
    ["Default"] = 0,
    ["diamond"] = 40,
    ["gold"] = 20
  },
  Props = {

    ["POLICE/GN 👮"] = {
      job = {"police", "gn", "municipale", "douane"}, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      isCategory = true,
      data = {
        {nom = "1", prop = "prop_barrier_work01a", limit = 10, spawned = 0},
        {nom = "2", prop = "prop_barrier_work01b", limit = 10, spawned = 0},
        {nom = "3", prop = "prop_feeder1_cr", limit = 10, spawned = 0},
        {nom = "4", prop = "prop_grain_hopper", limit = 10, spawned = 0},
        {nom = "5", prop = "prop_mp_barrier_02", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_barrier_02b", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_num_0", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_num_1", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_num_2", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_num_3", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_num_4", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_num_5", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_num_6", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_num_7", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_mp_num_9aa", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_roadcone01a", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_scythemower", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_bush_02_a", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_bush_03", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_elecbox_16", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_fnclink_03crnr2", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_fnclink_03h", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_side_spreader_01", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_telegraph_02a", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_tree_03_h", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_wall_light_15a", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_snow_watertower01", limit = 10, spawned = 0},
        {nom = "6", prop = "prop_wreckedcart", limit = 10, spawned = 0},
        {nom = "Cone", prop = "prop_roadcone02a", limit = 10, spawned = 0},
        {nom = "Barrière", prop = "prop_barrier_work05", limit = 10, spawned = 0},
        {nom = "Barrière 2", prop = "Prop_MP_Arrow_Barrier_01", limit = 10, spawned = 0},
        {nom = "Halte Police", prop = "prop_snow_side_spreader_01", limit = 10, spawned = 0},
        {nom = "Herse", prop = "p_ld_stinger_s", limit = 10, spawned = 0},
        {nom = "Point de Controle", prop = "Prop_Air_SecHut_01", limit = 10, spawned = 0},
      }
    },
    ["Objets général"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        {nom = "Fauteil Roulant", prop = "prop_wheelchair_01", limit = 1, spawned = 0},
        {nom = "Chaise Camping", prop = "prop_skid_chair_01", limit = 1, spawned = 0},
        {nom = "Chaise de rue", prop = "v_ilev_chair02_ped", limit = 1, spawned = 0},
        {nom = "Canapé de rue", prop = "prop_rub_couch04", limit = 1, spawned = 0},
        {nom = "Lampe Led", prop = "prop_worklight_03a", limit = 1, spawned = 0},
        {nom = "Lampe Photo", prop = "prop_studio_light_03", limit = 1, spawned = 0},
        {nom = "Carton Drogue Blue", prop = "prop_mp_drug_pack_blue", limit = 1, spawned = 0},
        {nom = "Tabouret", prop = "prop_bar_stool_01", limit = 1, spawned = 0},
        {nom = "Chariot Lingot", prop = "prop_large_gold_alt_a", limit = 1, spawned = 0},
        {nom = "Transat", prop = "p_patio_lounger1_s", limit = 1, spawned = 0},
        {nom = "Chaise en Bois", prop = "prop_rock_chair_01", limit = 1, spawned = 0},
        {nom = "Sac Poubelle", prop = "prop_ld_rub_binbag_01", limit = 1, spawned = 0}, 
      }
    },

    ["Electronique"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        { limit = 1, spawned = 0, prop = 'prop_trailr_fridge',                 nom = 'Vieux Frigo' },
        { limit = 1, spawned = 0, prop = 'prop_cs_cctv',                       nom = 'Caméra CCTV' },
        { limit = 1, spawned = 0, prop = 'prop_ld_lap_top',                    nom = 'Ordinateur portable' },
        { limit = 1, spawned = 0, prop = 'prop_ld_monitor_01',                 nom = 'Écran' },
        { limit = 1, spawned = 0, prop = 'prop_speaker_05',                    nom = 'Haut-parleur monté' },
        { limit = 1, spawned = 0, prop = 'prop_laptop_01a',                    nom = 'Ordinateur portable ouvert' },
        { limit = 1, spawned = 0, prop = 'prop_dyn_pc',                        nom = 'PC' },
        { limit = 1, spawned = 0, prop = 'prop_keyboard_01b',                  nom = 'Clavier' },
        { limit = 1, spawned = 0, prop = 'prop_mouse_01b',                     nom = 'Souris d\'ordinateur' },
        { limit = 1, spawned = 0, prop = 'v_ret_gc_phone',                     nom = 'Téléphone de bureau' },
        { limit = 1, spawned = 0, prop = 'prop_arcade_01',                     nom = 'Jeu d\'arcade' },
        { limit = 1, spawned = 0, prop = 'v_res_tre_dvdplayer',                nom = 'Lecteur DVD' },
        { limit = 1, spawned = 0, prop = 'prop_speaker_08',                    nom = 'Haut-parleur en bois' },
        { limit = 1, spawned = 0, prop = 'prop_cctv_mon_02',                   nom = 'Moniteur CCTV' },
        { limit = 1, spawned = 0, prop = 'prop_cctv_cam_01a',                  nom = 'Caméra CCTV 2' },
        { limit = 1, spawned = 0, prop = 'prop_dest_cctv_02',                  nom = 'Moniteur CCTV 2' },
        { limit = 1, spawned = 0, prop = 'prop_cctv_cam_07a',                  nom = 'Caméra CCTV 3' },
        { limit = 1, spawned = 0, prop = 'v_club_vu_deckcase',                 nom = 'Set DJ' },
        { limit = 1, spawned = 0, prop = 'v_corp_servercln',                   nom = 'Serveur rack' },
        { limit = 1, spawned = 0, prop = 'v_res_printer',                      nom = 'Imprimante' },
        { limit = 1, spawned = 0, prop = 'apa_mp_h_acc_phone_01',              nom = 'Téléphone rétro' },
        { limit = 1, spawned = 0, prop = 'v_res_mousemat',                     nom = 'Tapis de souris' },
        { limit = 1, spawned = 0, prop = 'v_res_pcheadset',                    nom = 'Casque audio' },
        { limit = 1, spawned = 0, prop = 'v_res_pcspeaker',                    nom = 'Haut-parleur PC' },
        { limit = 1, spawned = 0, prop = 'ba_prop_battle_club_speaker_small',  nom = 'Petite enceinte' },
        { limit = 1, spawned = 0, prop = 'ba_prop_battle_club_speaker_med',    nom = 'Enceinte' },
        { limit = 1, spawned = 0, prop = 'ba_prop_battle_club_speaker_large',  nom = 'Grande enceinte' },
        { limit = 1, spawned = 0, prop = 'v_res_pcspeaker',                    nom = 'Haut-parleur PC' },
        { limit = 1, spawned = 0, prop = 'v_res_pcwoofer',                     nom = 'Caisson de basse PC' },
        { limit = 1, spawned = 0, prop = 'prop_controller_01',                 nom = 'Manette' },
        { limit = 1, spawned = 0, prop = 'prop_cs_remote_01',                  nom = 'Télécommande' },
        { limit = 1, spawned = 0, prop = 'prop_portable_hifi_01',              nom = 'Radio' },
        { limit = 1, spawned = 0, prop = 'prop_dj_deck_02',                    nom = 'Table DJ' },
        { limit = 1, spawned = 0, prop = 'prop_speaker_01',                    nom = 'Haut-parleur' }        
      }
    },

    ["Canapé"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        {limit = 2, spawned = 0, prop = 'miss_rub_couch_01',             nom = 'Vieux canapé' },
        {limit = 2, spawned = 0, prop = 'prop_fib_3b_bench',             nom = 'Canapé trois places' },
        {limit = 2, spawned = 0, prop = 'prop_ld_farm_chair01',          nom = 'Vieille chaise' },
        {limit = 2, spawned = 0, prop = 'prop_ld_farm_couch01',          nom = 'Vieux canapé trois places' },
        {limit = 2, spawned = 0, prop = 'prop_ld_farm_couch02',          nom = 'Vieux canapé rayé' },
        {limit = 2, spawned = 0, prop = 'prop_rub_couch02',              nom = 'Canapé 11' },
        {limit = 2, spawned = 0, prop = 'v_ilev_m_sofa',                 nom = 'Canapé blanc' },
        {limit = 2, spawned = 0, prop = 'bkr_prop_clubhouse_sofa_01a',   nom = 'Canapé noir' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofacorn_01',      nom = 'Canapé d’angle 3' },
        {limit = 2, spawned = 0, prop = 'prop_couch_lg_02',              nom = 'Canapé en bois' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofacorn_10',      nom = 'Canapé d’angle 4' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_sofa_02',        nom = 'Canapé marron' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_sofa_01',        nom = 'Long canapé blanc' },
        {limit = 2, spawned = 0, prop = 'prop_couch_01',                 nom = 'Coussins de canapé' },
        {limit = 2, spawned = 0, prop = 'prop_couch_03',                 nom = 'Canapé jaune' },
        {limit = 2, spawned = 0, prop = 'prop_couch_04',                 nom = 'Canapé en cuir avec coussins' },
        {limit = 2, spawned = 0, prop = 'prop_couch_lg_05',              nom = 'Canapé en velours côtelé' },
        {limit = 2, spawned = 0, prop = 'prop_couch_lg_06',              nom = 'Canapé en cuir marron 2' },
        {limit = 2, spawned = 0, prop = 'prop_couch_lg_07',              nom = 'Coussins de canapé 2' },
        {limit = 2, spawned = 0, prop = 'prop_couch_lg_08',              nom = 'Canapé en cuir marron 3' },
        {limit = 2, spawned = 0, prop = 'prop_couch_sm1_07',             nom = 'Canapé d’angle en cuir' },
        {limit = 2, spawned = 0, prop = 'prop_couch_sm2_07',             nom = 'Canapé droit en cuir' },
        {limit = 2, spawned = 0, prop = 'prop_couch_sm_06',              nom = 'Petit canapé en cuir' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofa2seat_02',     nom = 'Causeuse' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofacorn_05',      nom = 'Canapé d’angle 5' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofacorn_06',      nom = 'Canapé d’angle 6' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofacorn_07',      nom = 'Canapé d’angle 7' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofacorn_08',      nom = 'Canapé d’angle 8' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofacorn_09',      nom = 'Canapé d’angle 9' },
        {limit = 2, spawned = 0, prop = 'ex_mp_h_off_sofa_003',          nom = 'Canapé en tissu bleu' },
        {limit = 2, spawned = 0, prop = 'ex_mp_h_off_sofa_01',           nom = 'Canapé en cuir blanc' },
        {limit = 2, spawned = 0, prop = 'ex_mp_h_off_sofa_02',           nom = 'Canapé en cuir noir' },
        {limit = 2, spawned = 0, prop = 'hei_heist_stn_sofa2seat_03',    nom = 'Canapé moderne' },
        {limit = 2, spawned = 0, prop = 'hei_heist_stn_sofa2seat_06',    nom = 'Canapé marron' },
        {limit = 2, spawned = 0, prop = 'hei_heist_stn_sofa3seat_01',    nom = 'Chaise longue' },
        {limit = 2, spawned = 0, prop = 'hei_heist_stn_sofa3seat_02',    nom = 'Canapé moderne 2' },
        {limit = 2, spawned = 0, prop = 'hei_heist_stn_sofa3seat_06',    nom = 'Canapé moderne 3' },
        {limit = 2, spawned = 0, prop = 'imp_prop_impexp_sofabed_01a',   nom = 'Canapé-lit' },
        {limit = 2, spawned = 0, prop = 'prop_t_sofa_02',                nom = 'Canapé-lit 2' }        
      }
    },

    ["Lumière"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_floorlampnight_07',     nom = 'Lampe bleue' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_floorlamp_a',               nom = 'Lampe sur pied' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_floorlamp_b',               nom = 'Lampe sur pied 2' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_floorlamp_c',               nom = 'Lampe sur pied 3' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_floor_lamp_int_08',         nom = 'Lampe sur pied 4' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_floorlampnight_14',     nom = 'Lampe sur pied 6' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_floorlamp_03',          nom = 'Lampe sur pied 7' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_floorlamp_06',          nom = 'Lampe sur pied 8' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_floorlamp_10',          nom = 'Lampe sur pied 9' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_floorlamp_13',          nom = 'Lampe sur pied 10' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_floorlamp_17',          nom = 'Lampe sur pied 11' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_lamptablenight_16',     nom = 'Veilleuse' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_lamptablenight_24',     nom = 'Veilleuse 2' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_lamptable_005',         nom = 'Veilleuse 3' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_lamptable_04',          nom = 'Veilleuse 4' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_lamptable_09',          nom = 'Veilleuse 5' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_lamptable_14',          nom = 'Veilleuse 6' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_lit_lamptable_17',          nom = 'Veilleuse 7' },
        { limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_table_lamp_01',       nom = 'Veilleuse 8' }
      }
    },

    ["Tables"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        {limit = 2, spawned = 0, prop = 'prop_yacht_table_01',             nom = 'Table Yacht 1' },
        {limit = 2, spawned = 0, prop = 'prop_yacht_table_02',             nom = 'Table Yacht 2' },
        {limit = 2, spawned = 0, prop = 'prop_yacht_table_03',             nom = 'Table Yacht 3' },
        {limit = 2, spawned = 0, prop = 'v_ret_csr_table',                 nom = 'Table CSR' },
        {limit = 2, spawned = 0, prop = 'v_ilev_liconftable_sml',          nom = 'Table de bureau' },
        {limit = 2, spawned = 0, prop = 'v_ret_tablesml',                  nom = 'Table d\'appoint marillaux' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_coffee_table_02',  nom = 'Table basse marron' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_side_table_01',    nom = 'Table d\'appoint marron' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_side_table_02',    nom = 'Table d\'appoint ronde' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_tab_sidelrg_04',         nom = 'Table d\'appoint ronde 2' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_tab_sidelrg_07',         nom = 'Table basse en verre' },
        {limit = 2, spawned = 0, prop = 'bkr_prop_weed_table_01b',         nom = 'Table pliante' },
        {limit = 2, spawned = 0, prop = 'ba_prop_int_trad_table',          nom = 'Table de stand' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_str_sideboards_02',      nom = 'Table d\'appoint en verre' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_coffee_table_01',  nom = 'Table basse moderne' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_din_table_04',           nom = 'Table de dîner en verre' },
        {limit = 2, spawned = 0, prop = 'xm_prop_base_staff_desk_01',      nom = 'Bureau avec setup' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_tab_coffee_07',          nom = 'Table d\'appoint triangulaire' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_tab_coffee_08',          nom = 'Table d\'appoint blanche' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_tab_sidelrg_01',         nom = 'Table d\'appoint en verre' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_tab_sidelrg_02',         nom = 'Table d\'appoint en verre 2' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_tab_sidesml_01',         nom = 'Table pliante' },
        {limit = 2, spawned = 0, prop = 'ba_prop_int_edgy_table_01',       nom = 'Table en marbre' },
        {limit = 2, spawned = 0, prop = 'ba_prop_int_edgy_table_02',       nom = 'Table haute en marbre' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_tab_sidelrg_01',         nom = 'Table d\'appoint en verre' },
        {limit = 2, spawned = 0, prop = 'xm_prop_lab_desk_01',             nom = 'Table de laboratoire' }        
      }
    },

    ["Plantes"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        {limit = 2, spawned = 0, prop = 'prop_fib_plant_01',             nom = 'Plante Fib' },
        {limit = 2, spawned = 0, prop = 'v_ret_flowers',                 nom = 'Fleurs' },
        {limit = 2, spawned = 0, prop = 'v_ret_j_flowerdisp',            nom = 'Fleurs 1' },
        {limit = 2, spawned = 0, prop = 'v_ret_j_flowerdisp_white',      nom = 'Fleurs 2' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_6a',             nom = 'Plante suspendue' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_02a',            nom = 'Pot de fleurs' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_acc_plant_palm_01',    nom = 'Palmier' },
        {limit = 2, spawned = 0, prop = 'prop_plant_interior_05a',       nom = 'Bac à fleurs' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_01a',            nom = 'Plante' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_01b',            nom = 'Plante 2' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_02a',            nom = 'Plante 3' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_02b',            nom = 'Plante 4' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_03a',            nom = 'Plante 5' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_03b',            nom = 'Plante 6' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_03c',            nom = 'Plante 7' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_04a',            nom = 'Plante 8' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_04c',            nom = 'Plante 9' },
        {limit = 2, spawned = 0, prop = 'prop_plant_int_05b',            nom = 'Bac à fleurs 2' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_01a',            nom = 'Pot de plante 2' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_01b',            nom = 'Pot de plante 3' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_01c',            nom = 'Pot de plante 4' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_01d',            nom = 'Pot de plante 5' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_01e',            nom = 'Pot de plante 6' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_03b',            nom = 'Pot de plante 7' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_05a',            nom = 'Pot de plante 8' },
        {limit = 2, spawned = 0, prop = 'prop_pot_plant_05b',            nom = 'Pot de plante 9' },
        {limit = 2, spawned = 0, prop = 'p_int_jewel_plant_01',          nom = 'Pot de plante 10' },
        {limit = 2, spawned = 0, prop = 'p_int_jewel_plant_02',          nom = 'Pot de plante 11' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_acc_vase_flowers_01',  nom = 'Pot de plante 12' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_acc_vase_flowers_02',  nom = 'Pot de plante 13' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_acc_vase_flowers_03',  nom = 'Pot de plante 14' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_acc_vase_flowers_04',  nom = 'Pot de plante 15' }
      }
    },




    ["Chaise"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairstrip_03',    nom = 'Chaise assise 4' },
        {limit = 2, spawned = 0, prop = 'prop_direct_chair_01',           nom = 'Chaise de réalisateur' },
        {limit = 2, spawned = 0, prop = 'prop_direct_chair_02',           nom = 'Chaise de réalisateur 2' },
        {limit = 2, spawned = 0, prop = 'prop_yacht_lounger',             nom = 'Chaise de yacht 1' },
        {limit = 2, spawned = 0, prop = 'prop_yacht_seat_01',             nom = 'Chaise de yacht 2' },
        {limit = 2, spawned = 0, prop = 'prop_yacht_seat_02',             nom = 'Chaise de yacht 3' },
        {limit = 2, spawned = 0, prop = 'prop_yacht_seat_03',             nom = 'Chaise de yacht 4' },
        {limit = 2, spawned = 0, prop = 'v_ret_chair_white',              nom = 'Chaise blanche' },
        {limit = 2, spawned = 0, prop = 'v_ret_chair',                    nom = 'Chaise 7' },
        {limit = 2, spawned = 0, prop = 'v_ret_ta_stool',                 nom = 'Tabouret TA' },
        {limit = 2, spawned = 0, prop = 'prop_cs_office_chair',           nom = 'Chaise de bureau 2' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_armchair_01',     nom = 'Fauteuil blanc' },
        {limit = 2, spawned = 0, prop = 'v_club_barchair',                nom = 'Chaise 8' },
        {limit = 2, spawned = 0, prop = 'prop_off_chair_04',              nom = 'Chaise de bureau 2' },
        {limit = 2, spawned = 0, prop = 'v_club_officechair',             nom = 'Chaise de bureau 3' },
        {limit = 2, spawned = 0, prop = 'prop_armchair_01',               nom = 'Fauteuil' },
        {limit = 2, spawned = 0, prop = 'prop_bar_stool_01',              nom = 'Tabouret de bar' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_stool_01',        nom = 'Pouf blanc' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_12',       nom = 'Chaise assise 3' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairstool_12',     nom = 'Repose-pieds' },
        {limit = 2, spawned = 0, prop = 'prop_chair_03',                  nom = 'Chaise en bois' },
        {limit = 2, spawned = 0, prop = 'prop_couch_sm_05',               nom = 'Fauteuil en velours côtelé' },
        {limit = 2, spawned = 0, prop = 'prop_couch_sm_07',               nom = 'Fauteuil blanc 2' },
        {limit = 2, spawned = 0, prop = 'prop_couch_sm_02',               nom = 'Fauteuil orange' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofa_daybed_01',    nom = 'Chaise longue' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_sofa_daybed_02',    nom = 'Chaise longue 2' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_din_chair_04',          nom = 'Chaise moderne' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_din_chair_08',          nom = 'Chaise moderne 2' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_din_chair_09',          nom = 'Chaise moderne 3' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_din_chair_12',          nom = 'Chaise moderne 4' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_din_stool_04',          nom = 'Chaise moderne 5' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_01',       nom = 'Chaise moderne 6' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_02',       nom = 'Chaise moderne 7' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_03',       nom = 'Chaise moderne 8' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_09',       nom = 'Chaise moderne 9' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_11',       nom = 'Chaise moderne 10' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_13',       nom = 'Chaise moderne 11' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_24',       nom = 'Chaise moderne 12' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_25',       nom = 'Chaise moderne 13' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairarm_26',       nom = 'Chaise moderne 14' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairstrip_04',     nom = 'Chaise moderne 15' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairstrip_05',     nom = 'Chaise moderne 16' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_chairstrip_08',     nom = 'Chaise moderne 17' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_foot_stool_01',     nom = 'Pouf' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_stn_foot_stool_02',     nom = 'Pouf 2' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_barstool_01',     nom = 'Tabouret de bar 2' },
        {limit = 2, spawned = 0, prop = 'ba_prop_int_glam_stool',         nom = 'Tabouret de bar 3' },
        {limit = 2, spawned = 0, prop = 'ba_prop_battle_club_chair_01',   nom = 'Chaise de bureau' },
        {limit = 2, spawned = 0, prop = 'ba_prop_battle_club_chair_02',   nom = 'Chaise de bureau 2' },
        {limit = 2, spawned = 0, prop = 'ba_prop_battle_club_chair_03',   nom = 'Chaise de bureau 3' },
        {limit = 2, spawned = 0, prop = 'ba_prop_battle_control_seat',    nom = 'Chaise de gaming' }        
      }
    },

    ["Stockage"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        {limit = 2, spawned = 0, prop = "v_res_cabinet", ["price"] = 2500, nom =  "Grand Cabinet" },
        {limit = 2, spawned = 0, prop = "v_res_d_dressingtable", ["price"] = 2500, nom =  "Table de Toilette" },
        {limit = 2, spawned = 0, prop = "v_res_d_sideunit", ["price"] = 2500, nom =  "Meuble d'Appoint" },
        {limit = 2, spawned = 0, prop = "v_res_fh_sidebrddine", ["price"] = 2500, nom =  "Meuble d'Appoint" },
        {limit = 2, spawned = 0, prop = "v_res_fh_sidebrdlngb", ["price"] = 2500, nom =  "Meuble d'Appoint" },
        {limit = 2, spawned = 0, prop = "v_res_mbbedtable", ["price"] = 2500, nom =  "Table de Chevet" },
        {limit = 2, spawned = 0, prop = "v_res_j_tvstand", ["price"] = 2500, nom =  "Meuble TV" },
        {limit = 2, spawned = 0, prop = "v_res_mbdresser", ["price"] = 2500, nom =  "Commode" },
        {limit = 2, spawned = 0, prop = "v_res_mbottoman", ["price"] = 2500, nom =  "Tabouret" },
        {limit = 2, spawned = 0, prop = "v_res_mconsolemod", ["price"] = 2500, nom =  "Console" },
        {limit = 2, spawned = 0, prop = "v_res_mcupboard", ["price"] = 2500, nom =  "Placard" },
        {limit = 2, spawned = 0, prop = "v_res_mdchest", ["price"] = 2500, nom =  "Coffre" },
        {limit = 2, spawned = 0, prop = "v_res_msoncabinet", ["price"] = 2500, nom =  "Cabinet Maçon" },
        {limit = 2, spawned = 0, prop = "v_res_m_armoire", ["price"] = 2500, nom =  "Armoire" },
        {limit = 2, spawned = 0, prop = "v_res_m_sidetable", ["price"] = 2500, nom =  "Meuble d'Appoint" },
        {limit = 2, spawned = 0, prop = "v_res_son_desk", ["price"] = 2500, nom =  "Bureau" },
        {limit = 2, spawned = 0, prop = "v_res_tre_bedsidetable", ["price"] = 2500, nom =  "Table de Chevet" },
        {limit = 2, spawned = 0, prop = "v_res_tre_bedsidetableb", ["price"] = 2500, nom =  "Table de Chevet 2" },
        {limit = 2, spawned = 0, prop = "v_res_tre_smallbookshelf", ["price"] = 2500, nom =  "Petite Bibliothèque" },
        {limit = 2, spawned = 0, prop = "v_res_tre_storageunit", ["price"] = 2500, nom =  "Meuble de Rangement" },
        {limit = 2, spawned = 0, prop = "v_res_tre_wardrobe", ["price"] = 2500, nom =  "Garde-Robe" },
        {limit = 2, spawned = 0, prop = "v_res_tre_wdunitscuz", ["price"] = 2500, nom =  "Meuble en Bois" },
        {limit = 2, spawned = 0, prop = "prop_devin_box_closed", ["price"] = 100, nom =  "Pouf 1" },
        {limit = 2, spawned = 0, prop = "prop_mil_crate_01", ["price"] = 100, nom =  "Caisse Militaire 1" },
        {limit = 2, spawned = 0, prop = "prop_mil_crate_02", ["price"] = 100, nom =  "Caisse Militaire 2" },
        {limit = 2, spawned = 0, prop = "prop_toolchest_05", ["price"] = 5000, nom =  "Établi" },
        {limit = 2, spawned = 0, prop = "v_corp_filecablow", ["price"] = 500, nom =  "Classeur Bas" },
        {limit = 2, spawned = 0, prop = "v_corp_filecabtall", ["price"] = 500, nom =  "Classeur Haut" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_str_shelffloorm_02", ["price"] = 500, nom =  "Grand Placard Moderne" },
        {limit = 2, spawned = 0, prop = "v_ilev_frnkwarddr1", ["price"] = 500, nom =  "Placard Franklin" },
        {limit = 2, spawned = 0, prop = "prop_coathook_01", ["price"] = 100, nom =  "Porte-Manteau" },
        {limit = 2, spawned = 0, prop = "v_corp_lowcabdark01", ["price"] = 500, nom =  "Classeur Noir Bas" },
        {limit = 2, spawned = 0, prop = "v_corp_tallcabdark01", ["price"] = 500, nom =  "Classeur Noir Haut" },
        {limit = 2, spawned = 0, prop = "v_corp_cabshelves01", ["price"] = 1000, nom =  "Classeur Noir" },
        {limit = 2, spawned = 0, prop = "v_corp_offshelf", ["price"] = 1000, nom =  "Grand Classeur" },
        {limit = 2, spawned = 0, prop = "ba_wardrobe", ["price"] = 500, nom =  "Garde-Robe" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_str_sideboardl_06", ["price"] = 750, nom =  "Buffet Moderne" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_str_sideboardl_09", ["price"] = 750, nom =  "Buffet Moderne 2" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_str_shelfwallm_01", ["price"] = 750, nom =  "Bibliothèque 2" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_str_sideboardl_11", ["price"] = 750, nom =  "Buffet Moderne 3" },
        {limit = 2, spawned = 0, prop = "imp_prop_impexp_parts_rack_03a", ["price"] = 750, nom =  "Étagère Pièces de Voiture" },
        {limit = 2, spawned = 0, prop = "imp_prop_impexp_parts_rack_04a", ["price"] = 750, nom =  "Étagère Pièces de Voiture 2" },
        {limit = 2, spawned = 0, prop = "imp_prop_impexp_parts_rack_05a", ["price"] = 750, nom =  "Étagère Pièces de Voiture 3" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_bed_chestdrawer_02", ["price"] = 750, nom =  "Commode à Tiroirs" },
        {limit = 2, spawned = 0, prop = "hei_heist_bed_chestdrawer_04", ["price"] = 750, nom =  "Commode à Tiroirs 2" },
        {limit = 2, spawned = 0, prop = "prop_rub_cabinet", ["price"] = 50, nom =  "Classeur Rouillé" },
        {limit = 2, spawned = 0, prop = "prop_tv_cabinet_03", ["price"] = 750, nom =  "Petit Meuble TV" },
        {limit = 2, spawned = 0, prop = "prop_tv_cabinet_04", ["price"] = 750, nom =  "Petit Meuble TV 2" },
        {limit = 2, spawned = 0, prop = "prop_tv_cabinet_05", ["price"] = 750, nom =  "Petit Meuble TV 3" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_str_shelffreel_01", ["price"] = 750, nom =  "Placard IKEA" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_str_sideboardl_13", ["price"] = 750, nom =  "Buffet Moderne 4" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_str_sideboardl_14", ["price"] = 750, nom =  "Buffet Moderne 5" },
        {limit = 2, spawned = 0, prop = "apa_mp_h_str_sideboardm_02", ["price"] = 750, nom =  "Buffet Moderne 6" },
        {limit = 2, spawned = 0, prop = "bkr_prop_biker_garage_locker_01", ["price"] = 750, nom =  "Casiers de Motards" },
        {limit = 2, spawned = 0, prop = "gr_prop_gr_bench_04b", ["price"] = 750, nom =  "Banc de Motards" },
      }
    },

    ["Lits"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        {limit = 2, spawned = 0, prop = 'apa_mp_h_bed_with_table_02', nom = 'Lit chic' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_bed_wide_05',       nom = 'Lit rouge' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_bed_double_08',     nom = 'Lit carré' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_bed_double_09',     nom = 'Lit moderne' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_bed_01',      nom = 'Lit california king' },
        {limit = 2, spawned = 0, prop = 'apa_mp_h_yacht_bed_02',      nom = 'Lit de yacht' },
        {limit = 2, spawned = 0, prop = 'bkr_prop_biker_campbed_01',  nom = 'Lit de camp' },
        {limit = 2, spawned = 0, prop = 'ex_prop_exec_bed_01',        nom = 'Petit lit' },
        {limit = 2, spawned = 0, prop = 'gr_prop_bunker_bed_01',      nom = 'Klein lit 2' },
        {limit = 2, spawned = 0, prop = 'p_mbbed_s',                  nom = 'Lit de Anzor' }
        
      }
    },
    
    ["Jeux"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      data = {
        {nom = "Queue de Billard (~g~jouer~w~)", prop = "prop_pool_rack_01", limit = 1, spawned = 0},
        {nom = "Table de Billard (~g~jouer~w~)", prop = "prop_pooltable_3b", limit = 1, spawned = 0},
        {limit = 1, spawned = 0, prop = 'prop_table_tennis',               nom = 'Table de Ping-Pong (~g~jouer~w~)' },
        {limit = 1, spawned = 0, prop = 'prop_airhockey_01',               nom = 'Table de Hockey (~g~jouer~w~)' },
      }
    },
    
    ["EMS 👨‍🚒👩‍🏭"] = {
      job = {"ambulance", "pompier"}, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      isCategory = true,
      data = {
        {nom = "Cone", prop = "prop_roadcone01a", limit = 10, spawned = 0},
        {nom = "Balisage", prop = "prop_mp_num_0", limit = 10, spawned = 0},
        {nom = "Barrieres simple", prop = "prop_mp_barrier_02b", limit = 20, spawned = 0},
        {nom = "Tante", prop = "prop_gazebo_02", limit = 20, spawned = 0},
        {nom = "Sac Mortuaire", prop = "prop_skid_sleepbag_1", limit = 20, spawned = 0},
        {nom = "Cercueil", prop = "prop_coffin_01", limit = 20, spawned = 0},
      }
    },
    ["~r~VIP 🌟"] = {
      job = false, -- job = {"police", "ambulance"}
      job2 = false, -- job2 = {"ballas", "vagos"}
      isCategory = true,
      data = {
        {nom = "TV", prop = "prop_tv_flat_01", limit = 1, spawned = 0,
          Vip = {
            "diamond",
            "gold",
            "secret",
            "secrett",
          }
        },

        {nom = "Coffre", prop = "prop_ld_int_safe_01", limit = 1, spawned = 0,
          Vip = {
            "diamond",
            "gold",
            "secret",
            "secrett",
          }
        },

        {nom = "Boombox", prop = "boombox", limit = 1, spawned = 0, -- Limit daily
          Vip = {
            "diamond",
            "gold",
            "secret",
            "secrett",
          }
        },
      }
    },
  },

  InfosDivers = {
    "~p~🌐 Discord.gg/parislife 🌐",
  },

  Data = function()
    RageUI.Button("~p~→ Boutique", false, {RightLabel =RF5.color.."🎁"}, true, {
      onSelected = function()
        ExecuteCommand("boutique")
        open = false
        RageUI.CloseAll()
      end
    }) 
  end
}

RegisterNetEvent("Ryze:SetHud")
AddEventHandler("Ryze:SetHud", function(active)
  if active then
    -- Set HUD true
  else
    -- Set HUD false
  end
end)
