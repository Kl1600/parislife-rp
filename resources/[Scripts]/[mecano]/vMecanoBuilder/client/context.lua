-- =====================================================================
--  Menu contextuel (ContextMenuV6) pour les mécanos : maintenir Alt + clic
--  Les actions communes (ID du joueur, emotes, portières...) sont dans PRLF_Context.
-- =====================================================================
-- le menu contextuel peut être seul (ContextMenuV6) ou dans PRLF_Core2
local function FindCtx()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end -- en premier : PRLF_Core2 « fournit » aussi le nom ContextMenuV6
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
    return nil
end
local MAX_DIST = 5.0

-- (ox_target est coupé / le menu contextuel activé par PRLF_Context, voir ContextCfg.MigratedJobs)

-- ---------------------------------------------------------------- options du menu
local function Near(entity)
    return #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(entity)) <= MAX_DIST
end

local function Run(fn, ...)
    local args = { ... }
    CreateThread(function() fn(table.unpack(args)) end)
end

local ctxRegistered = false
local function RegisterMecaContext()
    if ctxRegistered then return end
    ctxRegistered = true
    local CTX = FindCtx()
    while not CTX do Wait(1000) CTX = FindCtx() end
    Wait(1000) -- laisse le menu contextuel s'initialiser
    local ECM = exports[CTX]

    ECM:Register(function(_, _, _, hitEntity)
        if not ESX or not ESX.PlayerData or not GetMecanoSociety() then return end
        if not hitEntity or hitEntity == 0 or not DoesEntityExist(hitEntity) then return end

        local isVeh = IsEntityAVehicle(hitEntity)
        local isPlayer = IsEntityAPed(hitEntity) and IsPedAPlayer(hitEntity) and hitEntity ~= PlayerPedId()
        if not isVeh and not isPlayer then return end

        -- tout est rangé dans un sous-menu au nom de l'entreprise (ex. : Paris Meca > …)
        local soc = GetMecanoSociety()
        local root, rootItem = ECM:AddSubmenu(0, soc.label or 'Mécano')
        ECM:LeftIcon(rootItem, 'fa-solid fa-screwdriver-wrench')

        if not config.service then
            local t = ECM:AddTextItem(root, 'Prends ton service pour agir')
            ECM:LeftIcon(t, 'fa-solid fa-circle-exclamation')
            return
        end
        if not Near(hitEntity) then
            local t = ECM:AddTextItem(root, 'Trop loin (5 m maximum)')
            ECM:LeftIcon(t, 'fa-solid fa-person-walking')
            return
        end

        if isVeh then
            local veh = hitEntity
            local function add(label, icon, fn)
                local id = ECM:AddItem(root, label)
                ECM:LeftIcon(id, icon)
                ECM:CloseOnActivate(id, true)
                ECM:OnActivate(id, function() Run(fn, veh) end)
            end
            add('Réparer le véhicule', 'fa-solid fa-wrench', MecaActions.Repair)
            add('Nettoyer le véhicule', 'fa-solid fa-soap', MecaActions.Clean)
            add('Mettre en fourrière', 'fa-solid fa-ban', MecaActions.Impound)
            ECM:AddSeparator(root)
            local tow = ECM:AddItem(root, 'Attacher / détacher (dépanneuse)')
            ECM:LeftIcon(tow, 'fa-solid fa-truck-pickup')
            ECM:CloseOnActivate(tow, true)
            ECM:OnActivate(tow, function() Run(MecaActions.TowToggle) end)
        else
            local target = NetworkGetPlayerIndexFromPed(hitEntity)
            local sub, subItem = ECM:AddSubmenu(root, 'Facturer')
            ECM:LeftIcon(subItem, 'fa-solid fa-file-invoice-dollar')
            for i, f in ipairs(config.facture) do
                local id = ECM:AddItem(sub, f.label)
                ECM:RightText(id, f.price .. ' €')
                ECM:CloseOnActivate(id, true)
                ECM:OnActivate(id, function() Run(MecaActions.Bill, i, target) end)
            end
        end

        ECM:AddSeparator(root)
        local tab = ECM:AddItem(root, 'Ouvrir la tablette')
        ECM:LeftIcon(tab, 'fa-solid fa-tablet-screen-button')
        ECM:CloseOnActivate(tab, true)
        ECM:OnActivate(tab, function() Run(F6Menu) end)
    end)
end

CreateThread(RegisterMecaContext)

-- PRLF_Core2 (menu contextuel) redémarré : on remet nos options automatiquement
AddEventHandler('onClientResourceStop', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then ctxRegistered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then CreateThread(RegisterMecaContext) end
end)
