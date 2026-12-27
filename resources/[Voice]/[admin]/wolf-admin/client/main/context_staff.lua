-- =====================================================================
--  ParislifeRP : menu contextuel (Alt + clic droit) > Staff
--  Les actions du menu staff directement sur le joueur ou le véhicule visé.
--  Visible : à partir de Modérateur, en mode STAFF uniquement.
--  Chaque action garde la permission du grade (comme dans le menu F10) et
--  passe par les mêmes événements sécurisés que le menu staff.
-- =====================================================================

-- Grades qui voient le sous-menu Staff (à partir de Modérateur)
local CTX_STAFF_GROUPS = {
    m      = true, -- Modérateur
    gm     = true, -- Gérant Modération
    gs     = true, -- Gérant Support
    cm     = true, -- C.M
    mtnoir = true, -- [MT] Noir
    f      = true, -- Fondateur
}

local function Wolf(event, ...)
    exports["wolf-admin"]:GetAllFunction(event, ...)
end

local function CanUseStaffContext()
    if not my_data or not my_data.group then return false end
    if not CTX_STAFF_GROUPS[my_data.group] then return false end
    return staff_mode == true
end

local function can(perm)
    local ok, res = pcall(function() return Cperm:can(perm) end)
    return ok and res
end

local function FindCtx()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
end

local registered = false
local function RegisterStaffContext()
    if registered then return end
    registered = true
    local res, tries = FindCtx(), 0
    while not res and tries < 60 do Wait(1000) tries = tries + 1 res = FindCtx() end
    if not res then registered = false return end
    Wait(1500)
    local ECM = exports[res]

    ECM:Register(function(_, _, _, hit)
        if not CanUseStaffContext() then return end
        if not hit or hit == 0 or not DoesEntityExist(hit) then return end

        local root = nil
        local function add(label, icon, fn, right)
            if not root then
                local item
                root, item = ECM:AddSubmenu(0, 'Staff')
                ECM:LeftIcon(item, 'fa-solid fa-user-shield')
            end
            local id = ECM:AddItem(root, label)
            ECM:LeftIcon(id, icon)
            if right then ECM:RightText(id, right) end
            ECM:CloseOnActivate(id, true)
            ECM:OnActivate(id, function() CreateThread(fn) end)
        end

        -- ------------------------------------------------ sur un joueur
        if IsEntityAPed(hit) and IsPedAPlayer(hit) and hit ~= PlayerPedId() then
            local sid = GetPlayerServerId(NetworkGetPlayerIndexFromPed(hit))
            if not sid or sid <= 0 then return end
            local idTxt = 'ID ' .. sid

            if can("open.gestion.player.revive") then
                add('Revive', 'fa-solid fa-heart-pulse', function() Wolf("WolfAdmin:revive", sid) end, idTxt)
                add('Revive (cheat / freekill)', 'fa-solid fa-heart-circle-check', function() Wolf("WolfAdmin:reviveNoCrutch", sid) end)
            end
            if can("open.gestion.player.heal") then
                add('Heal', 'fa-solid fa-kit-medical', function() Wolf("WolfAdmin:heal", sid) end)
            end
            if can("open.gestion.player.tp") then
                add('Se téléporter sur lui', 'fa-solid fa-person-walking-arrow-right', function() Wolf("WolfAdmin:tp", sid) end)
            end
            if can("open.gestion.player.bring") then
                add('Bring', 'fa-solid fa-person-walking-arrow-loop-left', function() Wolf("WolfAdmin:tp-to-me", sid) end)
            end
            if can("open.gestion.player.bringback") then
                add('Renvoyer à sa position', 'fa-solid fa-rotate-left', function() Wolf("WolfAdmin:tp-back", sid) end)
            end
            if can("open.gestion.player.spectate") then
                add('Spectate', 'fa-solid fa-eye', function()
                    if isSpectateEnabled then
                        return ShowNotification("~r~Vous êtes déjà entrain de surveiller une personne !")
                    end
                    Wolf("ryze:spectate", sid)
                end)
            end
            if can("open.gestion.player.freeze") then
                add('Freeze / Défreeze', 'fa-solid fa-snowflake', function() Wolf("ryze:freezePlayer", sid) end)
            end
            if can("open.gestion.player.see.inventory") then
                add("Ouvrir l'inventaire", 'fa-solid fa-box-open', function() Wolf("WolfAdmin:openStaffInventory", sid) end)
            end
            if can("open.gestion.player.message") then
                add('Envoyer un message', 'fa-solid fa-message', function()
                    local message = KeyboardInput("Message à envoyer", "", 100)
                    if message and message ~= '' then Wolf("WolfAdmin:message", sid, message) end
                end)
            end
            if can("open.gestion.player.jail") then
                add('Jail', 'fa-solid fa-lock', function() OpenJailMenu(sid) end)
            end
            if can("open.gestion.player.take.screen") then
                add("Capture d'écran", 'fa-solid fa-camera', function() Wolf("WolfAdmin:screenshot", sid) end)
            end
            return
        end

        -- ------------------------------------------------ sur un véhicule
        if IsEntityAVehicle(hit) then
            local veh = hit
            local netId = NetworkGetNetworkIdFromEntity(veh)
            if not netId or netId == 0 then return end
            if can("veh.repair.radius") then
                add('Réparer le véhicule', 'fa-solid fa-wrench', function() Wolf("Wolf-Shield-On-Top:staffToNetwork", netId, "repair_veh") end)
            end
            if can("veh.cleen") then
                add('Nettoyer le véhicule', 'fa-solid fa-soap', function() Wolf("Wolf-Shield-On-Top:staffToNetwork", netId, "clean_veh") end)
            end
            if can("veh.freeze") then
                add('Freeze le véhicule', 'fa-solid fa-snowflake', function() Wolf("Wolf-Shield-On-Top:staffToNetwork", netId, "freeze_veh") end)
                add('Défreeze le véhicule', 'fa-solid fa-fire', function() Wolf("Wolf-Shield-On-Top:staffToNetwork", netId, "unfreeze_veh") end)
            end
            if can("veh.delete.radius") then
                add('Supprimer le véhicule', 'fa-solid fa-trash', function() Wolf("Wolf-Shield-On-Top:staffToNetwork", netId, "del_veh") end)
                -- ParislifeRP : même résultat qu'un 3e accident (module « accidents » de PRLF_Core)
                if GetResourceState('PRLF_Core') == 'started' then
                    add('Casser le véhicule', 'fa-solid fa-car-burst', function()
                        TriggerServerEvent('prlf_accidents:adminBreak', netId)
                    end)
                end
            end
        end
    end)
end

CreateThread(RegisterStaffContext)
AddEventHandler('onClientResourceStop', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then registered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then CreateThread(RegisterStaffContext) end
end)
