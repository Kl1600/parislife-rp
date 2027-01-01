function createSubMenu(parent, title, subtitle)
    return RageUI.CreateSubMenu(parent, title, subtitle, WolfAdmin.MenuPosition, 0, "commonmenu", "interaction_bgd", 1, 0,
        0, 0, 0)
end

main_menu = RageUI.CreateMenu(Lang['server_name'], Lang['sous_titre_wolfadmin'], WolfAdmin.MenuPosition, 1, "commonmenu",
    "interaction_bgd", 1, 0, 0, 0, 0)

menu_gestion_player = createSubMenu(main_menu, Lang['title_player_gestion'], Lang['sous_titre_player_gestion'])
menu_gestion_player.PaginationAdd = 0
menu_gestion_rank = createSubMenu(main_menu, Lang['main_title_dev_option'], Lang['sous_main_title_dev_option'])
menu_gestion_player_search = createSubMenu(menu_gestion_player, Lang['main_title_advanced_search'],
    Lang['sous_title_advanced_search'])
menu_gestion_rank_edit = createSubMenu(menu_gestion_rank, Lang['main_title_dev_option'],
    Lang['sous_main_title_dev_option'])
menu_gestion_player_advenced = createSubMenu(menu_gestion_player, Lang['main_title_onlienpayer'],
    Lang['sous_main_title_onlienpayer'])
menu_staff_tools = createSubMenu(main_menu, Lang['main_title_staff_tools'], Lang['sous_title_staff_tools'])
menu_staff_ped = createSubMenu(menu_staff_tools, Lang['main_title_staff_ped'], Lang['sous_title_staff_ped'])
menu_staff_offline = createSubMenu(menu_staff_tools, Lang['main_title_staff_offline'], Lang['sous_title_staff_offline'])
menu_staff_offline_detail = createSubMenu(menu_staff_offline, Lang['main_title_staff_offline_detail'],
    Lang['sous_title_staff_offline_detail'])
menu_world_tools = createSubMenu(main_menu, Lang['main_title_world_tools'], Lang['sous_title_world_tools'])
menu_world_blips = createSubMenu(menu_world_tools, Lang['main_title_world_blips'], Lang['sous_title_world_blips'])
menu_world_blip_detail = createSubMenu(menu_world_blips, Lang['main_title_world_blip_detail'],
    Lang['sous_title_world_blip_detail'])
menu_world_teleport = createSubMenu(menu_world_tools, Lang['main_title_world_tp'], Lang['sous_title_world_tp'])
menu_world_teleport_detail = createSubMenu(menu_world_teleport, Lang['main_title_world_tp_detail'],
    Lang['sous_title_world_tp_detail'])
menu_player_identity = createSubMenu(menu_gestion_player_advenced, Lang['main_title_player_identity'],
    Lang['sous_title_player_identity'])
menu_gestion_player_screenshot = createSubMenu(menu_gestion_player_advenced, Lang['main_title_screen'],
    Lang['sous_main_title_screen'])
menu_gestion_player_note = createSubMenu(menu_gestion_player_advenced, Lang['main_title_note'],
    Lang['sous_main_title_note'])
menu_gestion_player_jail = createSubMenu(menu_gestion_player_advenced, Lang['main_title_jail'],
    Lang['main_title_jail_note'])
menu_gestion_player_kick = createSubMenu(menu_gestion_player_advenced, Lang['main_title_kick'],
    Lang['sous_main_title_kick'])
menu_gestion_player_warn = createSubMenu(menu_gestion_player_advenced, Lang['main_title_warn'],
    Lang['sous_main_title_warn'])
menu_gestion_player_ban = createSubMenu(menu_gestion_player_advenced, Lang['main_title_ban'], Lang
    ['ban_main_title_warn'])
menu_my_option = createSubMenu(main_menu, Lang['main_title_personal_option'], Lang['sous_title_personal_option'])
menu_gestion_player_veh = createSubMenu(menu_gestion_player_advenced, Lang['main_title_vehicle'],
    Lang['sous_main_title_vehicle'])

menu_gestion_jobs = createSubMenu(main_menu, "Gestion métier", "Liste des métiers")
menu_gestion_jobs_players = createSubMenu(menu_gestion_jobs, "Employés", "Gestion des employés")
-- ParislifeRP : coffres d'entreprise
menu_gestion_jobs_coffres = createSubMenu(menu_gestion_jobs, "Coffres", "Coffres de l'entreprise")
menu_gestion_jobs_coffre = createSubMenu(menu_gestion_jobs_coffres, "Coffre", "Actions sur le coffre")
menu_gestion_groups = createSubMenu(main_menu, "Gestion Groupe/Cité", "Liste des groupes")
menu_gestion_groups_players = createSubMenu(menu_gestion_groups, "Membres", "Gestion des membres")
menu_staff_leaderboard = createSubMenu(main_menu, "Classement Staff", "Performance du staff")
menu_founder_events = createSubMenu(main_menu, "Événements", "Lancer un événement (Fondateur)")
menu_founder_events_loc = createSubMenu(menu_founder_events, "Emplacement", "Où lancer l'événement ?")
menu_gestion_veh = createSubMenu(main_menu, Lang['main_title_vehicle_option'], Lang['sous_title_vehicle_option'])
menu_gestion_veh_custom = createSubMenu(menu_gestion_veh, Lang['main_title_vehicle_custom'],
    Lang['sous_title_vehicle_custom'])
menu_gestion_veh_troll = createSubMenu(main_menu, Lang['main_title_vehicle_subtroll_option'],
    Lang['sous_title_vehicle_option'])
menu_gestion_grade = createSubMenu(main_menu, Lang['main_title_create_rank'], Lang['sous_main_title_create_rank'])
Menu_report = createSubMenu(main_menu, Lang['main_title_report'], Lang['sous_title_report'])
Menu_report2 = createSubMenu(Menu_report, Lang['main_title_report'], Lang['sous_title_report'])
menu_staff_objects = createSubMenu(menu_staff_tools, "Objets", "Liste des objets")
-- ParislifeRP : zones safe (PRLF_ZoneTools)
menu_staff_zonesafe = createSubMenu(menu_staff_tools, "Zones safe", "Création et liste des zones safe")
menu_staff_zonesafe_detail = createSubMenu(menu_staff_zonesafe, "Zone safe", "Détail de la zone")
menu_give_items = createSubMenu(main_menu, "Give Items", "Se donner des items")
menu_gestion_player_sort = createSubMenu(menu_gestion_player, "Filtres & Tri", "Options de tri et filtres")
menu_vehicle_catalogue = createSubMenu(main_menu, Lang['main_title_vehicle_catalogue'] or "Catalogue Véhicules", "Catégories")
menu_vehicle_catalogue_list = createSubMenu(menu_vehicle_catalogue, Lang['main_title_vehicle_catalogue'] or "Catalogue Véhicules", "Veuillez choisir un véhicule")

StaffTools.setup({
    tools = menu_staff_tools,
    peds = menu_staff_ped,
    offline = menu_staff_offline,
    objects = menu_staff_objects,
    offlineDetail = menu_staff_offline_detail,
    zonesafe = menu_staff_zonesafe,
    zonesafeDetail = menu_staff_zonesafe_detail,
})

WorldTools.setup({
    tools = menu_world_tools,
    blips = menu_world_blips,
    blipDetail = menu_world_blip_detail,
    teleport = menu_world_teleport,
    teleportDetail = menu_world_teleport_detail,
}, {
    syncTeleports = setDynamicTeleports
})

PlayerIdentity.setup(menu_player_identity)

RegisterCommand("adminmenu_pos", function(source, args)
    local x = tonumber(args[1])
    local y = tonumber(args[2])
    
    if x then
        SetResourceKvpInt("wolfadmin_menupos_x", x)
        WolfAdmin.MenuPosition = x
        
        y = y or 1
        
        local allMenus = {
            main_menu, menu_gestion_player, menu_gestion_rank, menu_gestion_player_search,
            menu_gestion_rank_edit, menu_gestion_player_advenced, menu_staff_tools,
            menu_staff_ped, menu_staff_offline, menu_staff_offline_detail, menu_world_tools,
            menu_world_blips, menu_world_blip_detail, menu_world_teleport, menu_world_teleport_detail,
            menu_player_identity, menu_gestion_player_screenshot, menu_gestion_player_note,
            menu_gestion_player_jail, menu_gestion_player_kick, menu_gestion_player_warn,
            menu_gestion_player_ban, menu_my_option, menu_gestion_player_veh, menu_gestion_jobs,
            menu_gestion_jobs_players, menu_gestion_jobs_coffres, menu_gestion_jobs_coffre,
            menu_gestion_groups, menu_gestion_groups_players,
            menu_staff_leaderboard, menu_gestion_veh, menu_gestion_veh_custom, menu_gestion_veh_troll,
            menu_gestion_grade, Menu_report, Menu_report2, menu_staff_objects, menu_give_items, menu_gestion_player_sort,
            menu_staff_zonesafe, menu_staff_zonesafe_detail,
            menu_vehicle_catalogue, menu_vehicle_catalogue_list
        }
        for _, menu in pairs(allMenus) do
            if menu and menu.SetPosition then
                menu:SetPosition(x, y)
            end
        end
        ShowNotification("~g~Position du menu mise à jour : X=" .. x .. " Y=" .. y)
    else
        ShowNotification("~r~Utilisation : /adminmenu_pos [X] ([Y])")
    end
end, false)
