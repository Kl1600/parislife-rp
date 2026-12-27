local _ENV = PRLF2_Env('prlfcontext') -- PRLF_Core2 : environnement isolé (PRLF_Context)
-- =====================================================================
--  PRLF_Context : mêmes actions qu'ox_target, dans le menu contextuel
--  Maintenir Alt + clic sur soi, un joueur ou un véhicule.
-- =====================================================================
-- le menu contextuel est dans PRLF_Core2 (app contextmenu)
local ECM = exports[GetCurrentResourceName()]
local ESX = exports['es_extended']:getSharedObject()
local isStaff, antiPunch = false, false

-- même notification Parislife que le reste du serveur (logo Parislife, sous-titre « Général »)
local function Notify(msg, subtitle)
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendBrandNotif(msg, 5000, subtitle or 'Général')
    else
        ESX.ShowNotification(msg)
    end
end

-- ------------------------------------------------------------------ qui utilise quoi
local function IsMigrated()
    if ContextCfg.EveryoneMigrated then return true end
    local pd = ESX.GetPlayerData() or {}
    return (pd.job and ContextCfg.MigratedJobs[pd.job.name]) or (pd.job2 and ContextCfg.MigratedJobs[pd.job2.name]) or false
end

local lastState = nil
local function ApplyMode()
    local migrated = IsMigrated() and true or false
    if migrated == lastState then return end
    lastState = migrated
    if GetResourceState('ox_target') == 'started' then
        pcall(function() exports.ox_target:disableTargeting(migrated) end)
    end
    pcall(function() ECM:ToggleDisabled(not migrated) end)
end

CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(500) end
    TriggerServerEvent('prlf_context:isStaff')
    while true do
        ApplyMode()
        Wait(1000)
    end
end)
RegisterNetEvent('esx:setJob', function() lastState = nil ApplyMode() end)
RegisterNetEvent('esx:setJob2', function() lastState = nil ApplyMode() end)
RegisterNetEvent('prlf_context:isStaff', function(v) isStaff = v and true or false end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if lastState and GetResourceState('ox_target') == 'started' then
        pcall(function() exports.ox_target:disableTargeting(false) end)
    end
end)

-- ------------------------------------------------------------------ outils
local function Cmd(c) ExecuteCommand(c) end

local function Item(menu, label, icon, fn, right)
    local id = ECM:AddItem(menu, label)
    if icon then ECM:LeftIcon(id, icon) end
    if right then ECM:RightText(id, right) end
    ECM:CloseOnActivate(id, true)
    ECM:OnActivate(id, function() CreateThread(fn) end)
    return id
end

local function Sub(menu, label, icon)
    local sub, item = ECM:AddSubmenu(menu, label)
    if icon then ECM:LeftIcon(item, icon) end
    return sub
end

local function Near(entity)
    return #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(entity)) <= ContextCfg.MaxDistance
end

-- anti-coups de poing
CreateThread(function()
    while true do
        if antiPunch then
            Wait(0)
            DisableControlAction(0, 140, true); DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true); DisableControlAction(0, 263, true)
            DisableControlAction(0, 264, true)
        else
            Wait(500)
        end
    end
end)

-- fouille : un joueur ne peut fouiller que quelqu'un qui a les mains levées.
-- La police (police, gn, municipale) peut aussi fouiller un joueur menotté ou à terre.
local POLICE_JOBS = { police = true, gn = true, municipale = true, pm = true }
local function IsHandsUp(ped)
    return IsEntityPlayingAnim(ped, 'missminuteman_1ig_2', 'handsup_base', 3)
        or IsEntityPlayingAnim(ped, 'missminuteman_1ig_2', 'handsup_enter', 3)
        or IsEntityPlayingAnim(ped, 'random@mugging3', 'handsup_standing_base', 3)
end
local function IsSubdued(ped)
    return IsPedCuffed(ped)
        or IsPedFatallyInjured(ped)
        or IsEntityPlayingAnim(ped, 'dead', 'dead_a', 3)
        or IsEntityPlayingAnim(ped, 'mp_arresting', 'idle', 3)
        or IsEntityPlayingAnim(ped, 'anim@move_m@prisoner_cuffed', 'idle', 3)
        or IsEntityPlayingAnim(ped, 'random@dealgonewrong', 'idle_a', 3)
end
local function IsFragile(ped)
    if IsHandsUp(ped) then return true end
    local job = (ESX.GetPlayerData() or {}).job
    -- police : seulement en service (prise de service de la police)
    return job and POLICE_JOBS[job.name] and LocalPlayer.state.prlfPoliceService and IsSubdued(ped) or false
end
local SEARCH_DISTANCE = 3.0

-- portières
local function ToggleDoorLocal(veh, door)
    if GetVehicleDoorLockStatus(veh) == 2 then return end
    if GetVehicleDoorAngleRatio(veh, door) > 0.0 then
        SetVehicleDoorShut(veh, door, false)
    else
        SetVehicleDoorOpen(veh, door, false, false)
    end
end

RegisterNetEvent('prlf_context:toggleDoor', function(netId, door)
    local veh = NetToVeh(netId)
    if veh ~= 0 and DoesEntityExist(veh) then ToggleDoorLocal(veh, door) end
end)

local function ToggleDoor(veh, door)
    if NetworkGetEntityOwner(veh) == PlayerId() then return ToggleDoorLocal(veh, door) end
    TriggerServerEvent('prlf_context:toggleDoor', VehToNet(veh), door)
end

-- ------------------------------------------------------------------ animations sur soi
local playingDirectAnim = nil -- { dict, anim } d'une animation lancée directement

function StopSelfAnim()
    local ped = PlayerPedId()
    if playingDirectAnim then
        StopAnimTask(ped, playingDirectAnim[1], playingDirectAnim[2], 1.0)
        playingDirectAnim = nil
    end
    Cmd(('%s c'):format(ContextCfg.Commands.emote or 'e')) -- arrête aussi une emote rpemotes
end

function PlaySelfAnim(e)
    if e.cmd then
        if playingDirectAnim then StopSelfAnim() end
        return Cmd(('%s %s'):format(ContextCfg.Commands.emote or 'e', e.cmd))
    end
    if not e.dict or not e.anim then return end
    local ped = PlayerPedId()
    -- même animation relancée : on l'arrête (comme un interrupteur)
    if playingDirectAnim and playingDirectAnim[1] == e.dict and playingDirectAnim[2] == e.anim then
        return StopSelfAnim()
    end
    Cmd(('%s c'):format(ContextCfg.Commands.emote or 'e'))
    RequestAnimDict(e.dict)
    local t = GetGameTimer()
    while not HasAnimDictLoaded(e.dict) and GetGameTimer() - t < 3000 do Wait(10) end
    -- animation introuvable sur ce jeu : on lance l'emote de secours
    if not HasAnimDictLoaded(e.dict) or GetAnimDuration(e.dict, e.anim) <= 0.0 then
        if e.fallback then return Cmd(('%s %s'):format(ContextCfg.Commands.emote or 'e', e.fallback)) end
        return Notify("~r~Animation indisponible.")
    end
    TaskPlayAnim(ped, e.dict, e.anim, 8.0, -8.0, -1, e.flag or 49, 0.0, false, false, false)
    RemoveAnimDict(e.dict)
    playingDirectAnim = { e.dict, e.anim }
end

-- l'animation directe s'arrête si le joueur monte en véhicule, tombe, se fait menotter...
CreateThread(function()
    while true do
        Wait(500)
        if playingDirectAnim then
            local ped = PlayerPedId()
            if not IsEntityPlayingAnim(ped, playingDirectAnim[1], playingDirectAnim[2], 3) then
                playingDirectAnim = nil
            end
        end
    end
end)

-- ------------------------------------------------------------------ kit de réparation
local REPAIR_KIT = 'kit_meca'

-- nombre de kits dans l'inventaire ox du joueur
function RepairKitCount()
    if GetResourceState('ox_inventory') ~= 'started' then return 0 end
    local ok, count = pcall(function() return exports.ox_inventory:Search('count', REPAIR_KIT) end)
    return ok and tonumber(count) or 0
end

-- utilise le kit comme depuis l'inventaire : mêmes règles que d'habitude
-- (refusé si des mécanos sont en service, kit retiré, animation du cric de PRLF_Core)
function UseRepairKit(veh)
    if not DoesEntityExist(veh) or not Near(veh) then
        return Notify("~r~Tu es trop loin du véhicule.")
    end
    local ok, slots = pcall(function() return exports.ox_inventory:Search('slots', REPAIR_KIT) end)
    local slot = ok and type(slots) == 'table' and slots[1] and slots[1].slot
    if not slot then return Notify("~r~Tu n'as pas de kit de réparation.") end

    -- le kit répare le véhicule qui est devant le joueur : on se tourne vers lui
    local ped = PlayerPedId()
    TaskTurnPedToFaceEntity(ped, veh, 1000)
    Wait(1000)
    exports.ox_inventory:useSlot(slot)
end

-- ------------------------------------------------------------------ menu
CreateThread(function()
    Wait(500) -- laisse l'app contextmenu s'initialiser

    ECM:Register(function(_, _, _, hitEntity)
        if not lastState then return end -- métier pas encore passé au menu contextuel
        if not hitEntity or hitEntity == 0 or not DoesEntityExist(hitEntity) then return end
        local me = PlayerPedId()

        -- ------------------------------------------------ sur soi-même
        if hitEntity == me then
            local myId = GetPlayerServerId(PlayerId())
            Item(0, 'Voir mon ID', 'fa-solid fa-id-card', function()
                Notify(('Ton ID : ~b~%s'):format(myId))
            end, tostring(myId))

            -- Animations > (liste ContextCfg.SelfAnims dans config.lua)
            local list = ContextCfg.SelfAnims or ContextCfg.SelfEmotes or {}
            if #list > 0 and not IsPedInAnyVehicle(me, false) then
                local anims = Sub(0, 'Animations', 'fa-solid fa-person-walking')
                for _, e in ipairs(list) do
                    Item(anims, e.label, e.icon, function() PlaySelfAnim(e) end)
                end
            end
            -- en dehors du sous-menu Animations
            Item(0, "Arrêter l'animation", 'fa-solid fa-xmark', StopSelfAnim)
            return
        end

        -- ------------------------------------------------ sur un autre joueur
        if IsEntityAPed(hitEntity) and IsPedAPlayer(hitEntity) then
            local player = NetworkGetPlayerIndexFromPed(hitEntity)
            local sid = player ~= -1 and GetPlayerServerId(player) or nil
            Item(0, "Voir l'ID du joueur", 'fa-solid fa-id-card', function()
                if sid then Notify(('ID du joueur : ~b~%s'):format(sid)) else Notify("~r~Impossible d'obtenir l'ID du joueur.") end
            end, sid and tostring(sid) or nil)

            -- Fouiller (pour tout le monde, comme ox_target)
            local ped = hitEntity
            if not IsPedInAnyVehicle(me, false)
                and #(GetEntityCoords(me) - GetEntityCoords(ped)) <= SEARCH_DISTANCE
                and IsFragile(ped) then
                Item(0, 'Fouiller', 'fa-solid fa-magnifying-glass', function()
                    if not DoesEntityExist(ped) or not IsFragile(ped)
                        or #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(ped)) > SEARCH_DISTANCE then
                        return Notify("~r~Tu ne peux plus fouiller cette personne.")
                    end
                    ExecuteCommand("me fouille l'individu")
                    -- on ouvre l'inventaire du joueur visé (pas forcément le plus proche)
                    if sid then exports.ox_inventory:openInventory('player', sid) else exports.ox_inventory:openNearbyInventory() end
                end)
            end
            return
        end

        -- ------------------------------------------------ sur un véhicule
        if IsEntityAVehicle(hitEntity) and Near(hitEntity) and not IsPedInAnyVehicle(me, false) then
            local veh = hitEntity
            local doors = Sub(0, 'Portières', 'fa-solid fa-door-open')
            local list = {
                { 0, 'Porte conducteur avant' }, { 1, 'Porte passager avant' },
                { 2, 'Porte conducteur arrière' }, { 3, 'Porte passager arrière' },
                { 4, 'Capot' }, { 5, 'Coffre' },
            }
            for _, d in ipairs(list) do
                if GetIsDoorValid(veh, d[1]) and not IsVehicleDoorDamaged(veh, d[1]) then
                    Item(doors, d[2], d[1] == 5 and 'fa-solid fa-car-rear' or (d[1] == 4 and 'fa-solid fa-car' or 'fa-solid fa-door-open'),
                        function() ToggleDoor(veh, d[1]) end)
                end
            end

            -- Kit de réparation > Réparer son véhicule (seulement si le joueur a un kit dans son inventaire ox)
            if RepairKitCount() > 0 then
                local kit = Sub(0, 'Kit de réparation', 'fa-solid fa-toolbox')
                Item(kit, 'Réparer son véhicule', 'fa-solid fa-wrench', function() UseRepairKit(veh) end)
            end
        end
    end)
end)

AddEventHandler('prlf2:ctxdebug', function()
    local pd = ESX.GetPlayerData() or {}
    print(('^5[PRLF_Context]^7 job: %s | job2: %s | métier migré: %s | ox_target: %s'):format(
        pd.job and pd.job.name or '?', pd.job2 and pd.job2.name or '-', tostring(IsMigrated() and true or false),
        GetResourceState('ox_target')))
end)

PRLF2_Done('prlfcontext') -- PRLF_Core2 : fichier chargé jusqu'au bout
