if not PRLF_Core.IsEnabled("event") then return end

-- =====================================================================
--  ÉVÉNEMENT HALLOWEEN — Chasse aux citrouilles
--  Le serveur fait apparaître les citrouilles (un seul exemplaire pour
--  tout le monde) dans la zone. Les joueurs les cherchent et les
--  ramassent avec E. Ramasser une citrouille peut réveiller des zombies.
--  Celui qui en a ramassé le plus est annoncé à la fin.
-- =====================================================================
local PICKUP_DISTANCE = 2.0
local LIGHT_DISTANCE  = 30.0
local ZOMBIE_WALK     = "move_m@drunk@verydrunk"

local function EntityFromNet(net)
    if net and NetworkDoesEntityExistWithNetworkId(net) then
        local ent = NetworkGetEntityFromNetworkId(net)
        if ent and ent ~= 0 and DoesEntityExist(ent) then return ent end
    end
end

local function LoadModel(model)
    RequestModel(model)
    local limit = GetGameTimer() + 5000
    while not HasModelLoaded(model) and GetGameTimer() < limit do Wait(10) end
    return HasModelLoaded(model)
end

local function LoadAnimDict(dict)
    RequestAnimDict(dict)
    local limit = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < limit do Wait(0) end
end

local function LoadAnimSet(set)
    RequestAnimSet(set)
    local limit = GetGameTimer() + 3000
    while not HasAnimSetLoaded(set) and GetGameTimer() < limit do Wait(0) end
end

local function GroundZ(x, y, z)
    for _, up in ipairs({ 15.0, 60.0 }) do
        local found, gz = GetGroundZFor_3dCoord(x, y, z + up, false)
        if found then return gz end
    end
end

local H = {}

function H:Start(data)
    self.id        = data.id
    self.running   = true
    self.looted    = false
    self.zone      = vector3(data.zoneCoords.x, data.zoneCoords.y, data.zoneCoords.z)
    self.radius    = tonumber(data.radius) or 60.0
    self.ambiance  = data.ambiance ~= false
    self.zombieModel = joaat(data.zombieModel or "u_m_y_zombie_01")
    self.pumpkins  = {}   -- [net] = { x, y, z, placed, tries, pending }
    self.total     = 0
    self.mine      = 0
    self.weatherOn = false

    for _, p in ipairs(data.pumpkins or {}) do
        self.pumpkins[p.net] = { x = p.x, y = p.y, z = p.z, tries = 0 }
        self.total = self.total + 1
    end
    self.left = self.total

    self.blip = AddBlipForRadius(self.zone.x, self.zone.y, self.zone.z, self.radius + 10.0)
    SetBlipColour(self.blip, 17) -- orange
    SetBlipAlpha(self.blip, 110)

    self.markerBlip = AddBlipForCoord(self.zone.x, self.zone.y, self.zone.z)
    SetBlipSprite(self.markerBlip, 266)
    SetBlipScale(self.markerBlip, 0.9)
    SetBlipColour(self.markerBlip, 17)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Halloween — Chasse aux citrouilles")
    EndTextCommandSetBlipName(self.markerBlip)

    CreateThread(function() self:_loop() end)
    CreateThread(function() self:_zombieSoundLoop() end)
end

-- Sons des zombies (interact-sound).
-- Chaque joueur signale au serveur les zombies qui arrivent à moins de
-- "distance" mètres de lui. Le serveur ne garde qu'UN son par zombie toutes
-- les "cooldown" ms (pas de doublon si plusieurs joueurs sont autour), puis
-- l'envoie à tout le monde : chacun l'entend selon sa distance au zombie.
function H:_zombieSoundLoop()
    local cfg = ConfigEvent.ZombieSounds
    if not cfg or not cfg.enabled or not cfg.files or #cfg.files == 0 then return end

    local near, lastReq = {}, {}
    local cooldown = cfg.cooldown or 10000
    while self.running and not self.looted do
        local sleep = 1000
        local pc = GetEntityCoords(PlayerPedId())
        local now = GetGameTimer()
        for _, ped in ipairs(GetGamePool("CPed")) do
            if GetEntityModel(ped) == self.zombieModel and not IsPedDeadOrDying(ped, true)
                and NetworkGetEntityIsNetworked(ped) then
                sleep = 300
                local isNear = #(pc - GetEntityCoords(ped)) <= (cfg.distance or 12.0)
                -- 1 fois quand il arrive, puis toutes les 10 s s'il reste près
                if isNear and (not near[ped] or now - (lastReq[ped] or 0) >= cooldown) then
                    self:_report("zombieSound", { net = NetworkGetNetworkIdFromEntity(ped) })
                    lastReq[ped] = now
                end
                near[ped] = isNear
            end
        end
        for ped in pairs(near) do
            if not DoesEntityExist(ped) then near[ped], lastReq[ped] = nil, nil end
        end
        Wait(sleep)
    end
end

-- Joue le son validé par le serveur, plus ou moins fort selon la distance
function H:_playZombieSound(data)
    local cfg = ConfigEvent.ZombieSounds
    if not cfg or not data.file then return end
    if GetResourceState("interact-sound") ~= "started" then return end
    local hear = cfg.hearDistance or 30.0
    local dist = #(GetEntityCoords(PlayerPedId()) - vector3(data.x + 0.0, data.y + 0.0, data.z + 0.0))
    if dist > hear then return end
    local vol = (cfg.volume or 0.6) * math.max(0.15, 1.0 - dist / hear)
    -- interact-sound ajoute lui-même ".ogg" : on l'enlève du nom
    TriggerEvent("InteractSound_CL:PlayOnOne", (tostring(data.file):gsub("%.ogg$", "")), vol)
end

function H:_report(action, payload)
    payload = payload or {}
    payload.id = self.id
    TriggerServerEvent("ryze_event:action", "halloween", action, payload)
end

-- Pose la citrouille au sol (le serveur ne connaît pas la hauteur du sol).
-- Seul le joueur qui « possède » l'objet peut le déplacer ; la position est
-- ensuite synchronisée pour tout le monde.
function H:_place(obj, p)
    local oc = GetEntityCoords(obj)
    RequestCollisionAtCoord(oc.x, oc.y, oc.z)
    local gz = GroundZ(oc.x, oc.y, self.zone.z)
    if gz then
        SetEntityCoordsNoOffset(obj, oc.x, oc.y, gz, false, false, false)
        PlaceObjectOnGroundProperly(obj)
        FreezeEntityPosition(obj, true)
        p.placed = true
    else
        p.tries = p.tries + 1
        if p.tries > 40 then p.placed = true end -- abandon : on la laisse où elle est
    end
end

function H:_setAmbiance(on)
    if not self.ambiance or self.weatherOn == on then return end
    self.weatherOn = on
    if on then
        SetOverrideWeather("HALLOWEEN")
    else
        ClearOverrideWeather()
    end
end

function H:_pickup(net, p)
    p.pending = true
    LoadAnimDict("pickup_object")
    TaskPlayAnim(PlayerPedId(), "pickup_object", "pickup_low", 8.0, -8.0, 800, 49, 0.0, false, false, false)
    PlaySoundFrontend(-1, "PICK_UP", "HUD_FRONTEND_DEFAULT_SOUNDSET", 1)
    self:_report("pickup", { net = net })
    SetTimeout(3000, function()
        if self.pumpkins[net] then self.pumpkins[net].pending = false end
    end)
end

function H:_loop()
    local me = PlayerId()
    while self.running and not self.looted do
        local sleep = 1000
        local pc = GetEntityCoords(PlayerPedId())
        local distZone = #(pc - self.zone)

        if distZone < self.radius + 40.0 then
            sleep = 0
            self:_setAmbiance(true)

            local nearestNet, nearestP, nearestObj, nearestDist
            for net, p in pairs(self.pumpkins) do
                local obj = EntityFromNet(net)
                if obj then
                    if not p.placed and NetworkGetEntityOwner(obj) == me then
                        self:_place(obj, p)
                    end
                    local oc = GetEntityCoords(obj)
                    local d = #(pc - oc)
                    if d < LIGHT_DISTANCE then
                        -- petite lueur orange autour de chaque citrouille
                        DrawLightWithRange(oc.x, oc.y, oc.z + 0.6, 255, 110, 0, 2.5, 6.0)
                    end
                    if d < PICKUP_DISTANCE and (not nearestDist or d < nearestDist) then
                        nearestNet, nearestP, nearestObj, nearestDist = net, p, obj, d
                    end
                end
            end

            if nearestNet then
                ShowEventPrompt(GetEntityCoords(nearestObj), "Ramasser la citrouille")
                if not nearestP.pending and IsControlJustPressed(0, 38) and not IsPedInAnyVehicle(PlayerPedId(), false) then
                    self:_pickup(nearestNet, nearestP)
                end
            else
                HideEventPrompt()
            end
        else
            self:_setAmbiance(false)
            HideEventPrompt()
            if distZone < self.radius + 150.0 then sleep = 250 end
        end
        Wait(sleep)
    end
    self:_setAmbiance(false)
    HideEventPrompt()
end

function H:_spawnZombies(count)
    if not LoadModel(self.zombieModel) then return end
    LoadAnimSet(ZOMBIE_WALK)

    local ped = PlayerPedId()
    local pc = GetEntityCoords(ped)
    local nets = {}
    for _ = 1, count do
        local angle = math.random() * math.pi * 2
        local dist = math.random(12, 18)
        local x, y = pc.x + math.cos(angle) * dist, pc.y + math.sin(angle) * dist
        local z = GroundZ(x, y, pc.z) or pc.z
        local zombie = CreatePed(4, self.zombieModel, x, y, z, 0.0, true, true)
        if zombie and zombie ~= 0 then
            SetEntityAsMissionEntity(zombie, true, true)
            SetPedRelationshipGroupHash(zombie, EVENT_GUARD_GROUP)
            SetEntityMaxHealth(zombie, 250)
            SetEntityHealth(zombie, 250)
            SetPedMovementClipset(zombie, ZOMBIE_WALK, 1.0)
            SetPedCombatAttributes(zombie, 46, true)
            SetPedCombatAttributes(zombie, 5, true)
            SetPedCombatAbility(zombie, 1)
            SetPedCombatMovement(zombie, 3)
            SetPedFleeAttributes(zombie, 0, false)
            SetPedCanRagdollFromPlayerImpact(zombie, false)
            SetBlockingOfNonTemporaryEvents(zombie, true)
            DisablePedPainAudio(zombie, true)
            StopPedSpeaking(zombie, true)
            TaskCombatPed(zombie, ped, 0, 16)
            nets[#nets + 1] = NetworkGetNetworkIdFromEntity(zombie)
        end
    end
    SetModelAsNoLongerNeeded(self.zombieModel)

    if #nets > 0 then
        PlaySoundFrontend(-1, "Bed", "WastedSounds", 1)
        PRLF_Core.Notify("~r~Des zombies se réveillent autour de toi !", "Halloween", 4000)
        self:_report("zombies", { nets = nets })
    end
end

function H:OnStep(step, data)
    data = data or {}
    if data.id and data.id ~= self.id then return end

    if step == "bag_taken" then
        self.pumpkins[data.net] = nil
    elseif step == "progress" then
        self.left = tonumber(data.left) or self.left
    elseif step == "reward" then
        self.mine = tonumber(data.pumpkins) or (self.mine + 1)
        local line = ("Citrouille ramassée ! (~o~%d~s~ au total)"):format(self.mine)
        if (tonumber(data.qty) or 0) > 0 then
            line = line .. ("\n~g~+%d€~s~"):format(data.qty)
        end
        PRLF_Core.Notify(line, "Halloween", 4000)
    elseif step == "zombie_sound" then
        self:_playZombieSound(data)
    elseif step == "zombies" then
        CreateThread(function() self:_spawnZombies(tonumber(data.count) or 1) end)
    elseif step == "looted" then
        self.looted = true
    end
end

function H:OnTimer(remaining, timerBar)
    if not timerBar then return end
    -- la barre ne s'affiche que dans la zone de l'événement
    local inZone = #(GetEntityCoords(PlayerPedId()) - self.zone) <= self.radius + 40.0
    timerBar:set("hidden", not inZone)
    timerBar:set("title", ("CITROUILLES %d/%d"):format(self.total - self.left, self.total))
    timerBar:set("titleColor", "orange")
    timerBar:set("value", string.format("%02d:%02d", math.floor(remaining / 60), remaining % 60))
end

function H:Stop()
    self.running = false
    self:_setAmbiance(false)
    HideEventPrompt()
    if self.blip then RemoveBlip(self.blip) end
    if self.markerBlip then RemoveBlip(self.markerBlip) end
    self.blip, self.markerBlip = nil, nil
    self.pumpkins = {}
    -- Les citrouilles et les zombies sont supprimés par le serveur.
    PRLF_Core.Notify("L'événement Halloween est terminé.", "Halloween")
end

RegisterEventHandler("halloween", H)
