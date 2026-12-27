local _ENV = PRLF_Core.Env("ltd") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ltd") then return end

-- =====================================================================
--  Menu contextuel (Alt + clic sur un joueur) pour les LTD :
--  « LTD Centre 24/7 » > Facturer / Ouvrir la tablette
-- =====================================================================
local function FindCtx()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end -- PRLF_Core2 « fournit » aussi ContextMenuV6
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
    return nil
end

local MAX_DIST = 3.0

local ctxRegistered = false
local function RegisterLtdContext()
    if ctxRegistered then return end
    ctxRegistered = true
    local CTX = FindCtx()
    while not CTX do Wait(1000) CTX = FindCtx() end
    Wait(1000) -- laisse le menu contextuel s'initialiser
    local ECM = exports[CTX]

    ECM:Register(function(_, _, _, hitEntity)
        local id = LtdMyShop()
        if not id then return end
        if not hitEntity or hitEntity == 0 or not DoesEntityExist(hitEntity) then return end
        if not (IsEntityAPed(hitEntity) and IsPedAPlayer(hitEntity)) or hitEntity == PlayerPedId() then return end
        local target = NetworkGetPlayerIndexFromPed(hitEntity)
        if target == -1 then return end

        -- sous-menu au nom du magasin (ex. : LTD Centre 24/7 > …)
        local rlang = Config.rLTD[id].lang
        local root, rootItem = ECM:AddSubmenu(0, rlang.title_f6 or 'LTD')
        ECM:LeftIcon(rootItem, 'fa-solid fa-store')

        if not LtdIsInService() then
            local t = ECM:AddTextItem(root, 'Prends ton service pour agir')
            ECM:LeftIcon(t, 'fa-solid fa-circle-exclamation')
        elseif #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(hitEntity)) > MAX_DIST then
            local t = ECM:AddTextItem(root, 'Trop loin (3 m maximum)')
            ECM:LeftIcon(t, 'fa-solid fa-person-walking')
        else
            local bill = ECM:AddItem(root, 'Facturer')
            ECM:LeftIcon(bill, 'fa-solid fa-file-invoice-dollar')
            ECM:CloseOnActivate(bill, true)
            ECM:OnActivate(bill, function() CreateThread(function() LtdOpenBill(target) end) end)
        end

        ECM:AddSeparator(root)
        local tab = ECM:AddItem(root, 'Ouvrir la tablette')
        ECM:LeftIcon(tab, 'fa-solid fa-tablet-screen-button')
        ECM:CloseOnActivate(tab, true)
        ECM:OnActivate(tab, function() CreateThread(function() OpenMenuF6ltd(id) end) end)
    end)
end

CreateThread(RegisterLtdContext)

-- menu contextuel redémarré : on remet nos options automatiquement
AddEventHandler('onClientResourceStop', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then ctxRegistered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then CreateThread(RegisterLtdContext) end
end)
