RegisterCommand("staff", function()
    -- Filet de sécurité : si menu_IsOpen_bool dit "ouvert" mais que RageUI
    -- lui-même ne considère plus main_menu comme le menu actif (par exemple
    -- après une action jail qui bascule vers un autre menu RageUI), le flag
    -- restait bloqué à true pour toujours et F9 affichait "menu déjà ouvert"
    -- indéfiniment. On corrige l'incohérence avant de décider quoi faire.
    if menu_IsOpen_bool and RageUI.CurrentMenu ~= main_menu then
        menu_IsOpen_bool = false
    end

    if not menu_IsOpen_bool then
        if Cperm:can("open.menu") then
            exports["wolf-admin"]:GetAllFunction("getwolftable")
            RunStaffMenu()
        else
            ShowNotification(Lang['no_allow_to_open_menu'])
        end
    else
        ShowNotification(Lang['menu_already_open'])
    end
end, false)
