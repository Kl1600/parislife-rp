local _ENV = PRLF_Core.Env("accidents") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("accidents") then return end

-- =====================================================================
--  PRLF_Core : accidents de la route (client)
-- =====================================================================
local Cfg = ConfigAccidents
local inAccident = false
local blockControls = false
local lastAccidentAt = 0

local ignored = {}
for _, c in ipairs(Cfg.IgnoredClasses or {}) do ignored[c] = true end

local function Notify(msg)
    if Cfg.Notifications == false then return end -- notifs désactivées dans config/accidents.lua
    if not msg or msg == '' then return end
    PRLF_Core.Notify(msg, Cfg.NotifSubtitle or 'Accident', 6000)
end

local function LevelFromPoints(points)
    for i = 1, #Cfg.Levels do
        if points < Cfg.Levels[i].maxPoints then return i end
    end
    return #Cfg.Levels
end

-- ---------------------------------------------------------------------
--  Effets à l'écran (conducteur et passagers)
-- ---------------------------------------------------------------------
local OLD_BLUR = { 'MinigameTransitionIn', 'MinigameEndTrevor', 'ChopVision', 'PeyoteEndIn', 'DeathFailMPDark' }

local function PlayEffects(level)
    local L = Cfg.Levels[level]
    if not L or inAccident then return end
    inAccident = true
    blockControls = L.blockControls

    CreateThread(function()
        local blur = Cfg.ScreenBlur
        if blur then AnimpostfxPlay('MinigameTransitionIn', 0, true) end
        if blur and L.screenEffect then AnimpostfxPlay(L.screenEffect, 0, true) end

        if Cfg.CameraShake then
            for _ = 1, (L.shakes or 0) do
                ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', L.shakeIntensity or 1.0)
                Wait(500)
            end
        end
        StopGameplayCamShaking(true) -- coupe aussi les secousses d'un autre script (ancien sab_Accidents)

        -- coma (chaque joueur fait son propre tirage)
        if (L.deathChance or 0) > 0 and math.random(100) <= L.deathChance then
            Notify(Cfg.Messages.coma)
            SetEntityHealth(PlayerPedId(), 0)
        end

        local remaining = (L.duration or 0) - (Cfg.CameraShake and (L.shakes or 0) * 500 or 0)
        if remaining > 0 then Wait(remaining) end

        -- correction de l'ancien script : on arrête bien le filtre utilisé
        if blur then
            if L.screenEffect then AnimpostfxStop(L.screenEffect) end
            AnimpostfxStop('MinigameTransitionIn')
        end
        StopGameplayCamShaking(true)

        -- au cas où l'ancien sab_Accidents tourne encore : on coupe ses filtres flous
        for _, fx in ipairs(OLD_BLUR) do AnimpostfxStop(fx) end

        blockControls = false
        inAccident = false
    end)
end

-- volant / pédales bloqués et impossible de sortir pendant l'accident
CreateThread(function()
    while true do
        if blockControls then
            DisableControlAction(0, 75, true) -- sortir du véhicule
            DisableControlAction(0, 71, true) -- accélérer
            DisableControlAction(0, 72, true) -- freiner / reculer
            DisableControlAction(0, 59, true) -- gauche / droite
            DisableControlAction(0, 63, true)
            DisableControlAction(0, 64, true)
            Wait(0)
        else
            Wait(300)
        end
    end
end)

-- ---------------------------------------------------------------------
--  Dégâts sur le véhicule (fait par le conducteur, qui contrôle le véhicule)
-- ---------------------------------------------------------------------
local TYRES = { 0, 1, 2, 3, 4, 5, 45, 47 }

local function DestroyTyres(veh)
    -- pneus pare-balles (option de tuning) : sans ça, GTA refuse de les éclater
    SetVehicleTyresCanBurst(veh, true)
    for _, t in ipairs(TYRES) do
        SetVehicleTyreBurst(veh, t, true, 1000.0) -- éclaté, directement sur la jante
    end
    -- plus de caoutchouc du tout : il ne reste que les jantes
    for w = 0, GetVehicleNumberOfWheels(veh) - 1 do
        pcall(SetTyreHealth, veh, w, 0.0)
        pcall(SetVehicleWheelHealth, veh, w, 0.0)
    end
end

-- Sans roues, la plupart des modèles n'ont pas de collision sous la carrosserie :
-- le véhicule passe à travers le sol. On le pose donc à plat, « ventre au sol », et on le fige.
local function WheelRadius(veh)
    local ok, r = pcall(GetVehicleWheelTireColliderSize, veh, 0)
    r = ok and tonumber(r) or nil
    if not r or r < 0.15 or r > 1.0 then r = 0.35 end
    return r
end

local function HoldOnGround(veh, restZ)
    local p = GetEntityCoords(veh)
    SetEntityCoordsNoOffset(veh, p.x, p.y, restZ, false, false, false)
    SetEntityRotation(veh, 0.0, 0.0, GetEntityHeading(veh), 2, true)
    SetEntityVelocity(veh, 0.0, 0.0, 0.0)
    FreezeEntityPosition(veh, true)
    -- sans roues, il ne doit plus pouvoir rouler (sinon il « pompe » quand on accélère)
    SetVehicleUndriveable(veh, true)
    SetVehicleEngineOn(veh, false, true, true)
end

-- réparation en cours (kit, mécano) : on arrête de tenir le véhicule au sol pendant ce temps
local holdPausedUntil = {} -- [veh] = GetGameTimer() de fin de pause
local function HoldPaused(veh)
    local t = holdPausedUntil[veh]
    if t and GetGameTimer() < t then return true end
    holdPausedUntil[veh] = nil
    return false
end
exports('PauseHold', function(veh, ms)
    if veh and veh ~= 0 then holdPausedUntil[veh] = GetGameTimer() + (tonumber(ms) or 30000) end
end)

-- à appeler juste après SetVehicleFixed : remet le compteur à zéro tout de suite (le serveur vérifie l'état)
local function NotifyRepaired(veh)
    if not veh or veh == 0 or not DoesEntityExist(veh) then return end
    holdPausedUntil[veh] = nil
    SetTimeout(600, function()
        if DoesEntityExist(veh) then TriggerServerEvent('prlf_accidents:repaired', VehToNet(veh)) end
    end)
end
exports('NotifyRepaired', NotifyRepaired)

-- accessible directement par les autres modules de PRLF_Core (ex. kit de réparation du LTD)
PRLF_Core.Accidents = PRLF_Core.Accidents or {}
PRLF_Core.Accidents.PauseHold = function(veh, ms)
    if veh and veh ~= 0 then holdPausedUntil[veh] = GetGameTimer() + (tonumber(ms) or 30000) end
end
PRLF_Core.Accidents.NotifyRepaired = function(veh) NotifyRepaired(veh) end

local function ReleaseFromGround(veh)
    FreezeEntityPosition(veh, false)
    SetVehicleUndriveable(veh, false)
    SetVehicleOnGroundProperly(veh)
end

local function TakeControl(veh)
    if not DoesEntityExist(veh) then return false end
    if NetworkHasControlOfEntity(veh) then return true end
    NetworkRequestControlOfEntity(veh)
    local t = GetGameTimer()
    while not NetworkHasControlOfEntity(veh) and GetGameTimer() - t < 1000 do Wait(50) end
    return NetworkHasControlOfEntity(veh)
end

-- roues qui lâchent une par une (delay = ms entre deux roues), puis véhicule posé au sol
local function BreakOffWheels(veh, netId, delay)
    DestroyTyres(veh) -- au cas où une roue ne peut pas être arrachée sur ce modèle

    -- hauteur « posé sur ses roues », mesurée AVANT de les enlever
    SetEntityVelocity(veh, 0.0, 0.0, 0.0)
    SetVehicleOnGroundProperly(veh)
    Wait(0)
    local onWheelsZ = GetEntityCoords(veh).z
    local sink = WheelRadius(veh) * (Cfg.Strikes.SinkFactor or 0.6)
    local restZ = onWheelsZ - sink

    local flyOff = Cfg.Strikes.WheelsFlyOff ~= false
    for w = 0, GetVehicleNumberOfWheels(veh) - 1 do
        -- (véhicule, roue, traînée de débris, SUPPRIMER la roue, ?, en feu)
        pcall(BreakOffVehicleWheel, veh, w, flyOff, not flyOff, true, false)
        if (delay or 0) > 0 then Wait(delay) end
    end
    Wait(0)
    HoldOnGround(veh, restZ)
    TriggerServerEvent('prlf_accidents:wheelsOff', netId, restZ)
end

-- pneus dans l'ordre où ils vont éclater (ordre mélangé, comme un vrai accident)
local TYRES_BY_WHEELS = { [2] = { 0, 4 }, [3] = { 0, 4, 5 }, [4] = { 0, 1, 4, 5 }, [6] = { 0, 1, 2, 3, 4, 5 } }
local function ShuffledTyres(veh)
    local list = {}
    for _, t in ipairs(TYRES_BY_WHEELS[GetVehicleNumberOfWheels(veh)] or TYRES_BY_WHEELS[4]) do list[#list + 1] = t end
    for i = #list, 2, -1 do
        local j = math.random(i)
        list[i], list[j] = list[j], list[i]
    end
    return list
end

-- ---------------------------------------------------------------------
--  3e accident : le véhicule lâche PETIT À PETIT (voir Strikes.Sequence dans config.lua)
-- ---------------------------------------------------------------------
local dying = {} -- [veh] = true pendant que le véhicule rend l'âme

local function ProgressiveBreak(veh, netId)
    if dying[veh] then return end
    dying[veh] = true
    local S = Cfg.Strikes
    local tyres = ShuffledTyres(veh)
    local engineDead = false
    local started = GetGameTimer()

    local function at(seconds)
        local target = started + seconds * 1000
        while GetGameTimer() < target do Wait(100) end
    end

    -- moteur qui tousse : il cale et redémarre par à-coups, de plus en plus souvent
    local function Sputter()
        CreateThread(function()
            local gap = 1800
            while dying[veh] and not engineDead and DoesEntityExist(veh) do
                if NetworkHasControlOfEntity(veh) then
                    SetVehicleEngineOn(veh, false, true, true)
                    Wait(math.random(200, 450))
                    if engineDead then break end
                    SetVehicleEngineOn(veh, true, true, false)
                end
                Wait(math.random(math.floor(gap * 0.6), gap))
                gap = math.max(500, gap - 150)
            end
        end)
    end

    for _, step in ipairs(S.Sequence or {}) do
        at(step.at or 0)
        if not DoesEntityExist(veh) then break end
        if TakeControl(veh) then
            if step.action == 'smoke' then
                if GetVehicleEngineHealth(veh) > (step.engine or 390.0) then
                    SetVehicleEngineHealth(veh, (step.engine or 390.0) + 0.0) -- sous 400 : le moteur fume
                end
                if step.message then Notify(step.message) end
            elseif step.action == 'tyre' then
                local t = table.remove(tyres, 1)
                if t and S.BurstTyres then
                    SetVehicleTyresCanBurst(veh, true) -- pneus pare-balles (tuning) autorisés à éclater
                    SetVehicleTyreBurst(veh, t, true, 1000.0)
                end
            elseif step.action == 'sputter' then
                Sputter()
            elseif step.action == 'engine' then
                engineDead = true
                SetVehicleEngineHealth(veh, (S.EngineHealth or 250.0) + 0.0) -- il fume, sans prendre feu
                SetVehicleEngineOn(veh, false, true, true)
                SetVehicleUndriveable(veh, true)
                if step.message then Notify(step.message) end
            elseif step.action == 'wheels' then
                if S.BurstTyres and S.TyreMode == "roues" then
                    BreakOffWheels(veh, netId, step.delay or 450)
                elseif S.BurstTyres then
                    DestroyTyres(veh)
                end
            end
        end
    end

    -- sécurité : quoi qu'il arrive, le moteur finit mort
    engineDead = true
    if DoesEntityExist(veh) and TakeControl(veh) and GetVehicleEngineHealth(veh) > (S.EngineHealth or 250.0) then
        SetVehicleEngineHealth(veh, (S.EngineHealth or 250.0) + 0.0)
    end
    dying[veh] = nil
    Notify(Cfg.Messages.broken)
end

-- ---------------------------------------------------------------------
--  3e accident en roulant : pneus qui pètent, glissade sur les jantes, puis tout lâche
-- ---------------------------------------------------------------------
local function SlideThenBreak(veh, netId)
    local S = Cfg.Strikes
    local G = S.Slide or {}
    dying[veh] = true

    -- moteur mort et plus de contrôle
    SetVehicleEngineHealth(veh, (S.EngineHealth or 250.0) + 0.0)
    SetVehicleEngineOn(veh, false, true, true)
    SetVehicleUndriveable(veh, true)

    -- les pneus pètent l'un après l'autre
    SetVehicleTyresCanBurst(veh, true)
    for _, t in ipairs(ShuffledTyres(veh)) do
        SetVehicleTyreBurst(veh, t, true, 1000.0)
        Wait(G.tyreDelay or 120)
    end

    -- glissade : plus d'adhérence, la voiture part un peu de travers
    pcall(SetVehicleReduceGrip, veh, true)
    local kick = (G.kick or 1.0) * math.min(GetEntitySpeed(veh), 25.0) * 0.35
    if kick > 0 then
        local side = (math.random(2) == 1) and -1.0 or 1.0
        -- poussée sur le côté, à l'avant du véhicule : il pivote légèrement
        ApplyForceToEntity(veh, 1, side * kick, 0.0, 0.0, 0.0, 1.6, 0.0, 0, true, true, true, false, true)
    end

    -- on attend qu'elle ait (presque) fini de glisser
    local t0 = GetGameTimer()
    while DoesEntityExist(veh) and GetEntitySpeed(veh) > (G.stopSpeed or 1.5)
        and GetGameTimer() - t0 < (G.maxTime or 4000) do
        Wait(100)
    end
    if not DoesEntityExist(veh) then dying[veh] = nil return end
    pcall(SetVehicleReduceGrip, veh, false)

    -- puis tout lâche : les roues sautent l'une après l'autre et la voiture se pose
    if S.BurstTyres and S.TyreMode == "roues" then
        BreakOffWheels(veh, netId, G.wheelDelay or 120)
    else
        DestroyTyres(veh)
    end
    dying[veh] = nil
    Notify(Cfg.Messages.broken)
end

local function BreakVehicle(veh, netId)
    local S = Cfg.Strikes
    if dying[veh] then return end
    if S.Progressive ~= false and S.Sequence then
        CreateThread(function() ProgressiveBreak(veh, netId) end)
        return
    end
    -- en train de rouler : glissade réaliste avant que tout lâche
    local G = S.Slide or {}
    if G.Enabled ~= false and GetEntitySpeed(veh) >= (G.minSpeed or 4.0) then
        CreateThread(function() SlideThenBreak(veh, netId) end)
        return
    end
    -- à l'arrêt : d'un coup
    if S.BurstTyres then
        if S.TyreMode == "roues" then
            BreakOffWheels(veh, netId, 0)
        else
            DestroyTyres(veh)
        end
    end
    if S.EngineHealth and GetVehicleEngineHealth(veh) > S.EngineHealth then
        SetVehicleEngineHealth(veh, S.EngineHealth + 0.0)
    end
    Notify(Cfg.Messages.broken)
end

-- ---------------------------------------------------------------------
--  Vitres, portières, airbag
-- ---------------------------------------------------------------------
local WINDOWS = { front = { 6 }, all = { 0, 1, 2, 3, 6, 7 } } -- 6 = pare-brise, 7 = lunette arrière

local function SmashWindows(veh, mode)
    for _, w in ipairs(WINDOWS[mode] or {}) do
        SmashVehicleWindow(veh, w)
    end
end

local function OpenDoors(veh, openChance, breakChance)
    if (openChance or 0) <= 0 then return end
    for d = 0, 3 do -- portières avant / arrière
        if GetIsDoorValid(veh, d) and math.random(100) <= openChance then
            SetVehicleDoorOpen(veh, d, false, false)
            if (breakChance or 0) > 0 and math.random(100) <= breakChance then
                SetVehicleDoorBroken(veh, d, false) -- arrachée, elle tombe au sol
            end
        end
    end
end

local AIRBAG_SEATS = { -1, 0 } -- conducteur, passager avant
local SEAT_BONES = { [-1] = 'seat_dside_f', [0] = 'seat_pside_f' }

local noAirbag = {}
for _, c in ipairs((Cfg.Airbag or {}).NoAirbagClasses or {}) do noAirbag[c] = true end

local function HasAirbags(veh)
    return not noAirbag[GetVehicleClass(veh)]
end

-- position devant un siège avant (là où l'airbag sort)
local function AirbagPos(veh, seat)
    local bone = GetEntityBoneIndexByName(veh, SEAT_BONES[seat])
    if bone == -1 then return nil end
    local p = GetWorldPositionOfEntityBone(veh, bone)
    local fwd = GetEntityForwardVector(veh)
    return vector3(p.x + fwd.x * 0.45, p.y + fwd.y * 0.45, p.z + 0.45)
end

-- prop d'airbag (seulement si un modèle est configuré et streamé)
local function SpawnAirbagProps(veh)
    local A = Cfg.Airbag or {}
    if not A.Model then return end
    local model = GetHashKey(A.Model)
    if not IsModelInCdimage(model) then return end
    RequestModel(model)
    local t = GetGameTimer()
    while not HasModelLoaded(model) and GetGameTimer() - t < 2000 do Wait(20) end
    if not HasModelLoaded(model) then return end
    local props = {}
    for _, seat in ipairs(AIRBAG_SEATS) do
        if seat == -1 or not IsVehicleSeatFree(veh, seat) then
            local bone = GetEntityBoneIndexByName(veh, SEAT_BONES[seat])
            if bone ~= -1 then
                local obj = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
                AttachEntityToEntity(obj, veh, bone, 0.0, 0.45, 0.45, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
                props[#props + 1] = obj
            end
        end
    end
    SetModelAsNoLongerNeeded(model)
    SetTimeout((A.ModelDuration or 20) * 1000, function()
        for _, o in ipairs(props) do
            if DoesEntityExist(o) then DeleteEntity(o) end
        end
    end)
end

-- son (NUI) avec un volume qui baisse avec la distance
local function PlaySound(snd, dist)
    local S = Cfg.Sounds or {}
    if not S.Enabled or not snd then return end
    local maxDist = S.Distance or 30.0
    local k = math.max(0.0, 1.0 - (dist or 0.0) / maxDist)
    local vol = (snd.volume or 1.0) * k ^ 1.3
    if vol < 0.03 then return end
    SendNUIMessage({ action = 'accidentSound', file = snd.file, volume = vol })
end

-- poudre blanche qui sort de l'airbag
local function AirbagPowder(veh)
    RequestNamedPtfxAsset('core')
    local t = GetGameTimer()
    while not HasNamedPtfxAssetLoaded('core') and GetGameTimer() - t < 1500 do Wait(10) end
    if not HasNamedPtfxAssetLoaded('core') then return end
    local handles = {}
    for _, seat in ipairs(AIRBAG_SEATS) do
        local p = AirbagPos(veh, seat)
        if p then
            UseParticleFxAssetNextCall('core')
            handles[#handles + 1] = StartParticleFxLoopedAtCoord('ent_sht_steam', p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.9, false, false, false, false)
        end
    end
    SetTimeout(1400, function()
        for _, h in ipairs(handles) do StopParticleFxLooped(h, false) end
    end)
end

-- reçu par tous les joueurs proches : son + poudre
RegisterNetEvent('prlf_accidents:fx', function(netId, level, dist, airbagNow)
    local L = Cfg.Levels[level]
    if not L then return end
    local veh = NetworkDoesEntityExistWithNetworkId(netId) and NetworkGetEntityFromNetworkId(netId) or 0
    local S = Cfg.Sounds or {}
    if L.windows then PlaySound(S.Glass, dist) end
    if airbagNow and (veh == 0 or HasAirbags(veh)) then
        SetTimeout(60, function() PlaySound(S.Airbag, dist) end)
        -- poudre blanche : visible de l'extérieur, et aussi par les occupants si PowderInside = true
        local A = Cfg.Airbag or {}
        local inside = veh ~= 0 and GetVehiclePedIsIn(PlayerPedId(), false) == veh
        if veh ~= 0 and DoesEntityExist(veh) and A.Powder ~= false and (not inside or A.PowderInside ~= false) then
            CreateThread(function() AirbagPowder(veh) end)
        end
    end
end)

RegisterNetEvent('prlf_accidents:result', function(netId, level, count)
    local L = Cfg.Levels[level]
    local veh = NetworkGetEntityFromNetworkId(netId)
    if not L or veh == 0 or not DoesEntityExist(veh) then return end

    -- s'assure qu'on contrôle bien le véhicule (sinon les dégâts ne s'appliquent pas)
    if not NetworkHasControlOfEntity(veh) then
        NetworkRequestControlOfEntity(veh)
        local t = GetGameTimer()
        while not NetworkHasControlOfEntity(veh) and GetGameTimer() - t < 1000 do Wait(50) end
    end

    -- vitres, portières et airbag (visibles par tout le monde : c'est l'état du véhicule)
    if L.windows then SmashWindows(veh, L.windows) end
    -- portières : jamais au 1er accident (à partir de DoorsFromAccident)
    if count == 0 or count >= (Cfg.DoorsFromAccident or 2) then
        OpenDoors(veh, L.doorsOpen, L.doorsBreak)
    end
    -- 3e accident : le capot s'ouvre
    if Cfg.Strikes.Enabled and count >= Cfg.Strikes.Limit and Cfg.Strikes.OpenHood ~= false and GetIsDoorValid(veh, 4) then
        SetVehicleDoorOpen(veh, 4, false, false)
    end
    -- airbag : seulement au 3e accident (OnlyOnStrike), sinon selon le niveau
    local A = Cfg.Airbag or {}
    local airbagNow
    if A.OnlyOnStrike ~= false then
        airbagNow = Cfg.Strikes.Enabled and count >= Cfg.Strikes.Limit
    else
        airbagNow = L.airbag == true
    end
    if airbagNow and HasAirbags(veh) then CreateThread(function() SpawnAirbagProps(veh) end) end

    -- dégâts moteur d'un accident seul : jamais sous 450 (pas de fumée avant le 3e accident)
    local FLOOR = 450.0
    if (L.engineDamage or 0) > 0 then
        local current = GetVehicleEngineHealth(veh)
        if current > FLOOR then
            SetVehicleEngineHealth(veh, math.max(current - L.engineDamage, FLOOR) + 0.0)
        end
    end

    local S = Cfg.Strikes
    if S.Enabled and count > 0 then
        if count >= S.Limit then
            -- déjà mort (4e accident sans réparation) : rien de plus à casser
            if count == S.Limit or not Entity(veh).state.prlfNoWheels then
                BreakVehicle(veh, netId)
            end
        else
            Notify(Cfg.Messages.accident:format(L.label, count))
            if S.WarnBeforeLimit and count == S.Limit - 1 then
                SetTimeout(2500, function() Notify(Cfg.Messages.warning) end)
            end
        end
    end
end)

RegisterNetEvent('prlf_accidents:passenger', function(level)
    if IsPedInAnyVehicle(PlayerPedId(), false) then PlayEffects(level) end
end)

-- ---------------------------------------------------------------------
--  Détection (conducteur uniquement)
-- ---------------------------------------------------------------------
CreateThread(function()
    local lastSpeed, lastHealth, lastVeh = 0.0, 0.0, 0
    local repairCheck = 0
    while true do
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)

        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped and not ignored[GetVehicleClass(veh)] then
            local speed = GetEntitySpeed(veh)
            local health = GetVehicleBodyHealth(veh) + GetVehicleEngineHealth(veh)

            if veh ~= lastVeh then
                lastVeh, lastSpeed, lastHealth = veh, speed, health
            end

            local speedDrop = lastSpeed - speed
            local damage = lastHealth - health
            local now = GetGameTimer()

            if not inAccident
                and speedDrop >= Cfg.Detection.MinSpeedDrop
                and damage >= Cfg.Detection.MinDamage
                and now - lastAccidentAt > (Cfg.Detection.Cooldown or 8) * 1000 then
                lastAccidentAt = now
                local level = LevelFromPoints(speedDrop + damage)
                PlayEffects(level)
                TriggerServerEvent('prlf_accidents:crash', VehToNet(veh), level)
            end

            -- véhicule réparé ? (toutes les 5 s) -> on demande au serveur de remettre le compteur à zéro
            repairCheck = repairCheck + 1
            if repairCheck >= 25 then
                repairCheck = 0
                local count = tonumber(Entity(veh).state.prlfAccidents) or 0
                if count > 0 and GetVehicleEngineHealth(veh) >= 990.0 and GetVehicleBodyHealth(veh) >= 990.0 then
                    TriggerServerEvent('prlf_accidents:repaired', VehToNet(veh))
                end
            end

            lastSpeed, lastHealth = speed, health
            Wait(200)
        else
            lastVeh, lastSpeed, lastHealth = 0, 0.0, 0.0
            Wait(1000)
        end
    end
end)

-- ---------------------------------------------------------------------
--  Véhicules sans roues : restent posés au sol, quel que soit le joueur qui les contrôle
--  (si un autre joueur récupère le contrôle du véhicule, il le fige lui aussi)
--  + libération automatique quand le mécano a réparé
-- ---------------------------------------------------------------------
AddStateBagChangeHandler('prlfNoWheels', nil, function(bagName, _, value)
    if value then return end
    local veh = GetEntityFromStateBagName(bagName)
    if veh ~= 0 and NetworkHasControlOfEntity(veh) then
        ReleaseFromGround(veh)
    end
end)

CreateThread(function()
    while true do
        Wait(1500)
        local myPos = GetEntityCoords(PlayerPedId())
        for _, veh in ipairs(GetGamePool('CVehicle')) do
            local st = Entity(veh).state
            local damaged = st.prlfNoWheels or (tonumber(st.prlfAccidents) or 0) > 0
            if damaged and #(GetEntityCoords(veh) - myPos) < 80.0 then
                local healthy = GetVehicleEngineHealth(veh) >= 990.0 and GetVehicleBodyHealth(veh) >= 990.0
                if healthy then
                    -- réparé (mécano / kit) : on prévient le serveur, qui remet le compteur à zéro,
                    -- coupe la fumée et libère le véhicule
                    if #(GetEntityCoords(veh) - myPos) < 10.0 then
                        TriggerServerEvent('prlf_accidents:repaired', VehToNet(veh))
                    end
                elseif st.prlfNoWheels and st.prlfRestZ and NetworkHasControlOfEntity(veh) and not HoldPaused(veh) then
                    if not IsEntityPositionFrozen(veh) or math.abs(GetEntityCoords(veh).z - st.prlfRestZ) > 0.15 then
                        HoldOnGround(veh, st.prlfRestZ + 0.0)
                    end
                end
            end
        end
    end
end)

-- dans un véhicule sans roues : pas d'accélérateur / frein, et hauteur tenue à chaque image
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        local st = veh ~= 0 and Entity(veh).state or nil
        if st and st.prlfNoWheels and st.prlfRestZ then
            DisableControlAction(0, 71, true) -- accélérer (Z / W)
            DisableControlAction(0, 72, true) -- freiner / reculer (S)
            DisableControlAction(0, 76, true) -- frein à main
            local healthy = GetVehicleEngineHealth(veh) >= 990.0 and GetVehicleBodyHealth(veh) >= 990.0
            if not healthy and not HoldPaused(veh) and NetworkHasControlOfEntity(veh)
                and math.abs(GetEntityCoords(veh).z - st.prlfRestZ) > 0.03 then
                HoldOnGround(veh, st.prlfRestZ + 0.0)
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

-- ---------------------------------------------------------------------
--  Fumée du 3e accident : affichée par CHAQUE joueur proche (visible par tout le monde)
-- ---------------------------------------------------------------------
local smokeFx = {} -- [veh] = { handles }
local SMOKE_BONES = { 'engine', 'bonnet', 'overheat' }

local function StopSmoke(veh)
    for _, h in ipairs((smokeFx[veh] or {}).handles or {}) do
        StopParticleFxLooped(h, false)
    end
    smokeFx[veh] = nil
end

local function StartSmoke(veh, level)
    local cfg = Cfg.Smoke or {}
    local list = (level == 1) and (cfg.Light or {}) or (cfg.Particles or {})
    local bone = -1
    for _, b in ipairs(SMOKE_BONES) do
        bone = GetEntityBoneIndexByName(veh, b)
        if bone ~= -1 then break end
    end
    local handles = {}
    for _, fx in ipairs(list) do
        RequestNamedPtfxAsset(fx.asset)
        local t = GetGameTimer()
        while not HasNamedPtfxAssetLoaded(fx.asset) and GetGameTimer() - t < 1500 do Wait(10) end
        if HasNamedPtfxAssetLoaded(fx.asset) then
            UseParticleFxAssetNextCall(fx.asset)
            local h
            local o = fx.offset or vector3(0.0, 0.0, 0.0)
            if bone ~= -1 then
                h = StartParticleFxLoopedOnEntityBone(fx.name, veh, o.x, o.y, o.z, 0.0, 0.0, 0.0, bone, fx.scale or 0.5, false, false, false)
            else
                h = StartParticleFxLoopedOnEntity(fx.name, veh, o.x, o.y + 1.5, o.z + 0.3, 0.0, 0.0, 0.0, fx.scale or 0.5, false, false, false)
            end
            if h and h ~= 0 then handles[#handles + 1] = h end
        end
    end
    smokeFx[veh] = { level = level, handles = handles }
end

CreateThread(function()
    while true do
        local cfg = Cfg.Smoke or {}
        if cfg.Enabled ~= false then
            local myPos = GetEntityCoords(PlayerPedId())
            local maxDist = cfg.Distance or 150.0
            local seen = {}
            for _, veh in ipairs(GetGamePool('CVehicle')) do
                local lvl = Entity(veh).state.prlfSmoking
                if lvl == true then lvl = 2 end
                if lvl and lvl ~= 0 and #(GetEntityCoords(veh) - myPos) < maxDist then
                    seen[veh] = true
                    -- pas encore de fumée, ou passage de « un peu » à « beaucoup »
                    if not smokeFx[veh] or smokeFx[veh].level ~= lvl then
                        StopSmoke(veh)
                        StartSmoke(veh, lvl)
                    end
                end
            end
            -- réparé, trop loin ou disparu : on coupe la fumée
            for veh in pairs(smokeFx) do
                if not seen[veh] then StopSmoke(veh) end
            end
        end
        Wait(1000)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for veh in pairs(smokeFx) do StopSmoke(veh) end
    AnimpostfxStopAll()
    StopGameplayCamShaking(true)
end)
