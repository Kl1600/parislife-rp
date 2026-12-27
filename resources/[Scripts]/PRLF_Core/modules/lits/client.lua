local _ENV = PRLF_Core.Env("lits") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("lits") then return end

-- =====================================================================
--  LITS — client : cible ox_target « S'allonger » sur chaque lit enregistré
-- =====================================================================
local zones = {}
local lying = nil -- { back = position avant de s'allonger }

local function Notify(msg)
    PRLF_Core.Notify(msg)
end

RegisterNetEvent('prlf_beds:notify', Notify)

local function IsOccupied(pos)
    local me = PlayerId()
    for _, p in ipairs(GetActivePlayers()) do
        if p ~= me and #(GetEntityCoords(GetPlayerPed(p)) - pos) < 0.8 then
            return true
        end
    end
    return false
end

local function GetUp()
    if not lying then return end
    local ped = PlayerPedId()
    lib.hideTextUI()
    LocalPlayer.state:set('lyingBed', false, true)
    ClearPedTasks(ped)
    FreezeEntityPosition(ped, false)
    SetEntityCoords(ped, lying.back.x, lying.back.y, lying.back.z - 1.0, false, false, false, false)
    lying = nil
end

local function LieDown(bed)
    if lying then return end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) then return end

    local pos = vector3(bed.x, bed.y, bed.z + (bed.offset or BedConfig.DefaultHeightOffset))
    if IsOccupied(pos) then return Notify("Ce lit est déjà occupé.") end

    local a = BedConfig.Anim
    lib.requestAnimDict(a.dict)

    lying = { back = GetEntityCoords(ped) }
    SetEntityCoordsNoOffset(ped, pos.x, pos.y, pos.z, false, false, false)
    SetEntityHeading(ped, bed.h)
    FreezeEntityPosition(ped, true)
    TaskPlayAnim(ped, a.dict, a.name, 8.0, 8.0, -1, 1, 0, false, false, false)
    lib.showTextUI(BedConfig.GetUpLabel)

    -- Partagé avec les autres scripts (ex : retrait des béquilles en salle A1)
    LocalPlayer.state:set('lyingBed', { x = pos.x, y = pos.y, z = pos.z, model = bed.model }, true)

    CreateThread(function()
        while lying do
            local p = PlayerPedId()
            if IsControlJustPressed(0, BedConfig.GetUpKey) or IsEntityDead(p) then
                GetUp()
                break
            end
            if not IsEntityPlayingAnim(p, a.dict, a.name, 3) then
                TaskPlayAnim(p, a.dict, a.name, 8.0, 8.0, -1, 1, 0, false, false, false)
            end
            Wait(0)
        end
    end)
end

local function ClearZones()
    if GetResourceState('ox_target') ~= 'started' then zones = {} return end
    for _, id in ipairs(zones) do
        exports.ox_target:removeZone(id)
    end
    zones = {}
end

local zoneBeds = {} -- lits posés à la main (/ajoutlit) : aussi utilisés par le menu contextuel

local function BuildZones(beds)
    zoneBeds = beds or {}
    ClearZones()
    if GetResourceState('ox_target') ~= 'started' then return end
    for _, bed in ipairs(beds or {}) do
        zones[#zones + 1] = exports.ox_target:addSphereZone({
            coords = vector3(bed.x, bed.y, bed.z - 0.5),
            radius = BedConfig.TargetRadius,
            debug = false,
            options = {
                {
                    label = BedConfig.Label,
                    icon = BedConfig.Icon,
                    distance = 2.0,
                    canInteract = function() return not lying end,
                    onSelect = function() LieDown(bed) end,
                },
            },
        })
    end
end

RegisterNetEvent('prlf_beds:sync', BuildZones)

-- ---------------------------------------------------------------------
--  Lits reconnus par leur modèle (tous les exemplaires de la map)
--  Enregistrés en jeu avec /ajoutmodele (voir config.lua)
-- ---------------------------------------------------------------------
local modelBeds = {}      -- [hash] = { {ox, oy, oz, h}, ... }
local targetedModels = {}

-- Position du lit le plus proche du joueur sur cet objet
local function ClosestModelBed(ent)
    local list = modelBeds[GetEntityModel(ent)]
    if not list then return end
    local me = GetEntityCoords(PlayerPedId())
    local best, bestDist
    for _, b in ipairs(list) do
        local c = GetOffsetFromEntityInWorldCoords(ent, b.ox, b.oy, b.oz)
        local d = #(me - c)
        if not bestDist or d < bestDist then
            best, bestDist = { x = c.x, y = c.y, z = c.z, offset = 0.0, h = (GetEntityHeading(ent) + b.h) % 360.0, index = b.index, model = GetEntityModel(ent) }, d
        end
    end
    return best, bestDist
end

local function SetupModels(list)
    if #targetedModels > 0 and GetResourceState('ox_target') == 'started' then
        exports.ox_target:removeModel(targetedModels, 'prlf_lits_model')
    end
    modelBeds, targetedModels = {}, {}

    for i, m in ipairs(list or {}) do
        m.index = i
        if not modelBeds[m.model] then
            modelBeds[m.model] = {}
            targetedModels[#targetedModels + 1] = m.model
        end
        table.insert(modelBeds[m.model], m)
    end
    if #targetedModels == 0 or GetResourceState('ox_target') ~= 'started' then return end

    exports.ox_target:addModel(targetedModels, {
        {
            name = 'prlf_lits_model',
            label = BedConfig.Label,
            icon = BedConfig.Icon,
            distance = 3.0,
            -- l'objet peut être tout le décor d'une pièce : on n'affiche l'option que près du lit
            canInteract = function(entity)
                if lying then return false end
                local _, d = ClosestModelBed(entity)
                return d and d < 2.2
            end,
            onSelect = function(data)
                local bed = ClosestModelBed(data.entity)
                if bed then LieDown(bed) end
            end,
        },
    })
end

RegisterNetEvent('prlf_beds:syncModels', SetupModels)

-- Objet directement sous les pieds du joueur
local function EntityBelow()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local ray = StartShapeTestLosProbe(c.x, c.y, c.z, c.x, c.y, c.z - 3.0, 16 + 1, ped, 7)
    local result, hit, _, _, entity
    repeat
        result, hit, _, _, entity = GetShapeTestResult(ray)
        Wait(0)
    until result ~= 1
    if hit == 1 and entity and entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 3 then
        return entity
    end
end

-- Lit « par modèle » le plus proche du joueur (dans un rayon de 5 m)
local function AimedEntity()
    local cam = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local dir = vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
    local dest = cam + dir * 10.0
    local ray = StartShapeTestLosProbe(cam.x, cam.y, cam.z, dest.x, dest.y, dest.z, 16 + 1, PlayerPedId(), 7)
    local result, hit, _, _, entity
    repeat
        result, hit, _, _, entity = GetShapeTestResult(ray)
        Wait(0)
    until result ~= 1
    if hit == 1 and entity and entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 3 then
        return entity
    end
end

local function NearestModelBed()
    local me = GetEntityCoords(PlayerPedId())
    local best, bestDist
    -- les objets des maps (MLO) ne sont pas toujours dans la liste des objets :
    -- on teste aussi l'objet visé et celui sous les pieds
    local candidates = GetGamePool('CObject')
    local aimed, below = AimedEntity(), EntityBelow()
    if aimed then table.insert(candidates, 1, aimed) end
    if below then table.insert(candidates, 1, below) end
    for _, obj in ipairs(candidates) do
        if modelBeds[GetEntityModel(obj)] then
            local bed, d = ClosestModelBed(obj)
            if bed and d < 5.0 and (not bestDist or d < bestDist) then
                best, bestDist = bed, d
            end
        end
    end
    return best
end

-- /hauteurmodele [-] : monte (ou descend avec -) le corps de 5 cm sur ce modèle de lit
RegisterCommand('hauteurmodele', function(_, args)
    local bed = NearestModelBed()
    if not bed then return Notify("Aucun lit par modèle à moins de 5 m.") end
    local step = (args[1] == '-' or args[1] == 'bas') and -0.05 or 0.05
    TriggerServerEvent('prlf_beds:adjustModel', bed.index, 'height', step)
end, false)

-- /tournermodele [angle] : tourne le corps sur ce modèle de lit (180° par défaut)
RegisterCommand('tournermodele', function(_, args)
    local bed = NearestModelBed()
    if not bed then return Notify("Aucun lit par modèle à moins de 5 m.") end
    -- /tournermodele = 180° ; /tournermodele 90 (ou -90, 15...) pour un angle précis
    TriggerServerEvent('prlf_beds:adjustModel', bed.index, 'rotate', tonumber(args[1]) or 180.0)
end, false)

-- /ajoutmodele : debout au milieu du lit, regard vers la tête
RegisterCommand('ajoutmodele', function()
    local ent = EntityBelow()
    if not ent then
        return Notify("Aucun objet sous tes pieds : utilise /ajoutlit pour ce lit.")
    end
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local stand = vector3(pos.x, pos.y, pos.z + BedConfig.DefaultHeightOffset)
    local off = GetOffsetFromEntityGivenWorldCoords(ent, stand.x, stand.y, stand.z)
    TriggerServerEvent('prlf_beds:addModel', {
        model = GetEntityModel(ent),
        ox = off.x, oy = off.y, oz = off.z,
        h = (GetEntityHeading(ped) - GetEntityHeading(ent)) % 360.0,
    })
end, false)

-- ---------------------------------------------------------------------
--  /quelobjet : indique ce que le joueur vise (pour savoir si un lit
--  est un objet reconnaissable partout ou un morceau de la map)
-- ---------------------------------------------------------------------
RegisterCommand('quelobjet', function()
    local cam = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local dir = vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
    local dest = cam + dir * 10.0
    local ray = StartShapeTestLosProbe(cam.x, cam.y, cam.z, dest.x, dest.y, dest.z, 16 + 1, PlayerPedId(), 7)

    local result, hit, _, _, entity
    repeat
        result, hit, _, _, entity = GetShapeTestResult(ray)
        Wait(0)
    until result ~= 1

    if hit == 1 and entity and entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 3 then
        local model = GetEntityModel(entity)
        print(('[PRLF_Lits] Objet visé : modèle %d'):format(model))
        Notify(("C'est un OBJET (modèle %d) : monte sur le lit et tape /ajoutmodele pour qu'il marche partout."):format(model))
    else
        Notify("Ce n'est pas un objet : c'est un morceau de la map. Il faut ajouter chaque lit avec /ajoutlit.")
    end
end, false)

-- ---------------------------------------------------------------------
--  Menu contextuel (Alt + clic droit) : « S'allonger » directement sur le lit
-- ---------------------------------------------------------------------
local function BedAt(hit, worldPos)
    local me = GetEntityCoords(PlayerPedId())
    -- lit reconnu par son modèle
    if hit and hit ~= 0 and DoesEntityExist(hit) and modelBeds[GetEntityModel(hit)] then
        local bed, d = ClosestModelBed(hit)
        if bed and d < 2.5 then return bed end
    end
    -- lit posé à la main : on regarde l'endroit cliqué
    if worldPos then
        for _, bed in ipairs(zoneBeds) do
            local c = vector3(bed.x, bed.y, bed.z - 0.5)
            if #(worldPos - c) <= (BedConfig.TargetRadius or 1.2) + 0.6 and #(me - c) <= 3.0 then return bed end
        end
    end
end

local function FindCtx()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
end

local ctxRegistered = false
local function RegisterBedContext()
    if ctxRegistered then return end
    ctxRegistered = true
    local res, tries = FindCtx(), 0
    while not res and tries < 60 do Wait(1000) tries = tries + 1 res = FindCtx() end
    if not res then ctxRegistered = false return end
    Wait(1500)
    local ECM = exports[res]
    ECM:Register(function(_, _, worldPos, hit)
        if lying then return end
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) then return end
        local bed = BedAt(hit, worldPos)
        if not bed then return end
        local id = ECM:AddItem(0, BedConfig.Label or "S'allonger")
        ECM:LeftIcon(id, BedConfig.Icon or 'fa-solid fa-bed')
        ECM:CloseOnActivate(id, true)
        ECM:OnActivate(id, function() CreateThread(function() LieDown(bed) end) end)
    end)
end
CreateThread(RegisterBedContext)
AddEventHandler('onClientResourceStop', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then ctxRegistered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then CreateThread(RegisterBedContext) end
end)

-- lits chargés même sans ox_target (pour le menu contextuel)
CreateThread(function()
    Wait(1500)
    if GetResourceState('ox_target') == 'started' then return end
    BuildZones(lib.callback.await('prlf_beds:get', false))
    SetupModels(lib.callback.await('prlf_beds:getModels', false))
end)

CreateThread(function()
    while GetResourceState('ox_target') ~= 'started' do Wait(500) end
    Wait(1000)
    BuildZones(lib.callback.await('prlf_beds:get', false))
    SetupModels(lib.callback.await('prlf_beds:getModels', false))
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if lying then GetUp() end
    ClearZones()
end)
