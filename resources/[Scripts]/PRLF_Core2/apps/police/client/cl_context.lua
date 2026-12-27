local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
-- =====================================================================
--  ParislifeRP : menu contextuel (Alt + clic droit) pour la police
--  (police, gn, municipale, douane), EN SERVICE uniquement : mêmes actions que le
--  menu F6 / ox_target, dans un sous-menu au nom du métier (Police > …).
-- =====================================================================
local MAX_PLAYER = 3.0   -- distance max pour agir sur un joueur
local MAX_VEHICLE = 5.0  -- distance max pour agir sur un véhicule
local BOSS_GRADES = { boss = true, commandant = true, commandantd = true, commandantdd = true, commandantddd = true }

local function IsCop()
    local job = ESX.PlayerData and ESX.PlayerData.job
    return job and Config.Jobs[job.name] ~= nil
end

-- en service (prise de service au marqueur ou /service) : obligatoire pour les actions de police
local function OnDuty()
    return IsCop() and Config.Service == true
end

-- partagé avec la fouille (menu contextuel) : la police ne fouille un menotté / un joueur à terre qu'en service
CreateThread(function()
    local last = nil
    while true do
        local v = OnDuty() and true or false
        if v ~= last then last = v LocalPlayer.state:set('prlfPoliceService', v, false) end
        Wait(1000)
    end
end)

local function Dist(entity)
    return #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(entity))
end

local function FindContextMenu()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
    return nil
end

-- ------------------------------------------------------------------ actions
local function AskAmount(title, label)
    local input = PRLF_InputDialog(title, {
        { type = 'number', label = label, icon = 'euro-sign', required = true, min = 1, max = 299999 },
    })
    local amount = input and tonumber(input[1])
    if not amount or amount <= 0 or amount >= 300000 then
        if input then PoliceNotify("Montant invalide ou vous devez mettre un montant inférieur à 300'000€ !") end
        return nil
    end
    return math.floor(amount)
end

local function CheckIdentity(sid, ped)
    PoliceNotify("Recherche en cours...")
    local prop = startTabletAnimation()
    Citizen.Wait(2000)
    ESX.TriggerServerCallback('ryze:getOtherPlayerData', function(data)
        carteidentite(NetworkGetPlayerIndexFromPed(ped), data) -- reste ouvert jusqu'à fermeture
        stopTabletAnimation(prop)
    end, sid)
end

local function Cuff(sid)
    TriggerServerEvent('ryze_police:startArrest', sid)
    Wait(3100)
    TriggerServerEvent('ryze:handcuff', sid)
end

local function SearchPlate(plate)
    ESX.TriggerServerCallback('ryze_police:getVehicleInfos', function(info)
        local owner = (info and info.owner) or 'Inconnu'
        exports.ox_lib:registerContext({
            id = 'ryze_police_plate_search',
            title = 'Recherche de plaque',
            options = {
                { title = "Plaque d'immatriculation : " .. ((info and info.plate) or plate), icon = 'hand' },
                { title = 'Propriétaire du véhicule : ' .. owner, icon = 'user' },
            },
        })
        exports.ox_lib:showContext('ryze_police_plate_search')
    end, plate)
end

local function Lockpick(vehicle)
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_WELDING', 0, true)
    Citizen.Wait(5000)
    ClearPedTasksImmediately(ped)
    if not DoesEntityExist(vehicle) then return end
    SetVehicleDoorsLocked(vehicle, 1)
    SetVehicleDoorsLockedForAllPlayers(vehicle, false)
    PoliceNotify("~g~Véhicule crocheté !")
end

local function Impound(vehicle)
    if not lib.progressBar({
        duration = 5000,
        label = 'Mise en fourrière',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'missheistdockssetup1clipboard@base', clip = 'base', flags = 1 },
    }) then return ClearPedTasks(PlayerPedId()) end
    ClearPedTasks(PlayerPedId())
    if not DoesEntityExist(vehicle) then return PoliceNotify('Aucun véhicule à proximité.') end
    SetEntityAsMissionEntity(vehicle, true, true)
    ESX.Game.DeleteVehicle(vehicle)
    PoliceNotify('~g~Le véhicule a été mis en fourrière.')
end

-- ------------------------------------------------------------------ menu
local registered = false
local function Register()
    if registered then return end
    registered = true
    local res, tries = FindContextMenu(), 0
    while not res and tries < 60 do Wait(1000) tries = tries + 1 res = FindContextMenu() end
    if not res then registered = false return end
    Wait(1500) -- laisse le menu contextuel s'initialiser
    local ECM = exports[res]

    local function add(menu, label, icon, fn, right)
        local id = ECM:AddItem(menu, label)
        ECM:LeftIcon(id, icon)
        if right then ECM:RightText(id, right) end
        ECM:CloseOnActivate(id, true)
        ECM:OnActivate(id, function() CreateThread(fn) end)
        return id
    end
    local function sub(parent, label, icon)
        local s, item = ECM:AddSubmenu(parent, label)
        ECM:LeftIcon(item, icon)
        return s
    end

    ECM:Register(function(_, _, _, hit)
        if not hit or hit == 0 or not DoesEntityExist(hit) then return end
        local me = PlayerPedId()
        if hit == me or IsPedInAnyVehicle(me, false) or IsEntityDead(me) then return end

        -- herse posée : tout le monde peut la ramasser (comme avant avec ox_target)
        if IsEntityAnObject(hit) and GetEntityModel(hit) == GetHashKey('p_ld_stinger_s') and Dist(hit) <= 2.5 then
            add(0, 'Ramasser la herse', 'fa-solid fa-road-barrier', function()
                if lib.progressBar({
                    duration = 1500, label = 'Ramassage de la herse...', useWhileDead = false, canCancel = true,
                    disable = { car = true, move = true },
                    anim = { dict = 'amb@prop_human_bum_bin@idle_b', clip = 'idle_d' },
                }) then
                    TriggerServerEvent('Ryze_Police:retrieveSpikestrip', ObjToNet(hit))
                end
            end)
            return
        end

        if not OnDuty() then return end
        local job = ESX.PlayerData.job
        -- tout est rangé dans un sous-menu au nom du métier : Police, Gendarmerie, Brigade Municipale, Douane
        local jobLabel = (Config.Jobs[job.name] and Config.Jobs[job.name].LabelJob) or job.label or 'Police'

        -- ------------------------------------------------ sur un joueur
        if IsEntityAPed(hit) and IsPedAPlayer(hit) then
            if Dist(hit) > MAX_PLAYER then return end
            local ped = hit
            local sid = GetPlayerServerId(NetworkGetPlayerIndexFromPed(ped))
            if not sid or sid <= 0 then return end
            local root = sub(0, jobLabel, 'fa-solid fa-shield-halved')

            add(root, "Vérifier l'identité", 'fa-solid fa-id-card', function() CheckIdentity(sid, ped) end)
            add(root, 'Menotter / démenotter', 'fa-solid fa-handcuffs', function() Cuff(sid) end)
            add(root, 'Escorter', 'fa-solid fa-people-arrows', function() ExecuteCommand('grab2') end)
            add(root, 'Mettre dans le véhicule', 'fa-solid fa-car-side', function()
                TriggerServerEvent('ryze_police:putInVehicle', sid)
            end)
            add(root, 'Mettre une amende', 'fa-solid fa-file-invoice', function()
                local amount = AskAmount("Mettre une amende", "Montant de l'amende (€)")
                if amount then TriggerServerEvent('esx_policejob:giveFineFromBank', sid, amount) end
            end)
            if job.name == 'douane' then
                add(root, 'Envoyer une facture', 'fa-solid fa-receipt', function()
                    local amount = AskAmount("Envoyer une facture", "Montant (50% reversé à l'entreprise)")
                    if amount then TriggerServerEvent('ryze_police:giveFacture', sid, amount) end
                end)
            end

            local lic = sub(root, 'Permis et licences', 'fa-solid fa-address-card')
            local function license(label, kind, msg)
                add(lic, label, 'fa-solid fa-ban', function()
                    TriggerServerEvent('esx_license:removeLicense', sid, kind)
                    PoliceNotify(msg)
                end)
            end
            license('Retirer le code de la route', 'dmv', 'Vous avez retiré le code de la route')
            license('Saisir le permis voiture', 'drive', 'Vous avez retiré le permis de conduire')
            license('Saisir le permis moto', 'drive_bike', 'Vous avez retiré le permis moto')
            license('Saisir le permis camion', 'drive_truck', 'Vous avez retiré le permis camion')
            license('Saisir le permis bateau', 'boat', 'Vous avez retiré le permis bateau')
            if BOSS_GRADES[job.grade_name] then
                add(lic, 'Donner le PPA', 'fa-solid fa-gun', function()
                    TriggerServerEvent('esx_license:addLicense', sid, 'weapon')
                    PoliceNotify('Vous avez donné le PPA')
                end)
                add(lic, 'Retirer le PPA', 'fa-solid fa-ban', function()
                    TriggerServerEvent('esx_license:removeLicense', sid, 'weapon')
                    PoliceNotify('Vous avez retiré le PPA')
                end)
            end
            return
        end

        -- ------------------------------------------------ sur un véhicule
        if IsEntityAVehicle(hit) then
            if Dist(hit) > MAX_VEHICLE then return end
            local veh = hit
            local root = sub(0, jobLabel, 'fa-solid fa-shield-halved')
            local plate = (GetVehicleNumberPlateText(veh) or ''):gsub('^%s+', ''):gsub('%s+$', '')

            -- quelqu'un à sortir du véhicule ?
            for seat = -1, GetVehicleMaxNumberOfPassengers(veh) - 1 do
                local p = GetPedInVehicleSeat(veh, seat)
                if p ~= 0 and IsPedAPlayer(p) then
                    local psid = GetPlayerServerId(NetworkGetPlayerIndexFromPed(p))
                    add(root, 'Sortir ' .. (seat == -1 and 'le conducteur' or 'le passager'), 'fa-solid fa-person-walking-arrow-right', function()
                        TriggerServerEvent('ryze_police:OutVehicle', psid)
                    end)
                    break
                end
            end
            if plate ~= '' then
                add(root, 'Rechercher la plaque', 'fa-solid fa-magnifying-glass', function() SearchPlate(plate) end, plate)
            end
            add(root, 'Crocheter le véhicule', 'fa-solid fa-unlock', function() Lockpick(veh) end)
            add(root, 'Mettre en fourrière', 'fa-solid fa-truck-pickup', function() Impound(veh) end)
        end
    end)
end

CreateThread(function()
    while not ESX or not ESX.PlayerData or not ESX.PlayerData.job do Wait(500) end
    Register()
end)
AddEventHandler('onClientResourceStop', function(name)
    if name == 'ContextMenuV6' then registered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'ContextMenuV6' then CreateThread(Register) end
end)

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
