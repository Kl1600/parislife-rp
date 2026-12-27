local ESX = exports.es_extended:getSharedObject()

Fires = {}
Smoke = {}

local ped = nil
local coords = nil
local blips = {}
local automaticFiresEnabled = false
local startFireOnCooldown = false
local playerOnFire = false
local usingHose = false
local hoseActive = false
local hoseDecalCoords = nil
local hosePressure = nil
local usingSmartHose = false

local function loadPtfx(dict)
    RequestNamedPtfxAsset(dict)
    while not HasNamedPtfxAssetLoaded(dict) do Wait(0) end
end

local function requestAnim(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do Wait(0) end
end

local function toBoolean(v)
    return v == 'true'
end

function GetCurrentStreetName()
    if not coords then return '' end
    local hash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    return tostring(GetStreetNameFromHashKey(hash))
end

local function getNumberOfActiveFires()
    local count = 0
    for _, data in pairs(Fires) do
        if data.active then count = count + 1 end
    end
    return count
end

local function createFireFx(fireId)
    local data = Fires[fireId]
    if not data then return end
    data.active = true

    local cfg = FireTypes[data.type]
    loadPtfx(cfg.dict)
    UseParticleFxAssetNextCall(cfg.dict)

    local x = data.coords.x + cfg.offset.x
    local y = data.coords.y + cfg.offset.y
    local z = data.coords.z + cfg.offset.z

    data.handle = StartParticleFxLoopedAtCoord(cfg.name, x, y, z, 0.0, 0.0, 0.0, data.size, false, false, false, false)

    if cfg.smoke.enabled then
        local smokeCfg = SmokeTypes[cfg.smoke.type]
        loadPtfx(smokeCfg.dict)
        UseParticleFxAssetNextCall(smokeCfg.dict)
        local smokeSize = data.size * cfg.smoke.sizeMultiplier
        data.smokeHandle = StartParticleFxLoopedAtCoord(smokeCfg.name, x, y, z, 0.0, 0.0, 0.0, smokeSize, false, false, false, false)
    end
end

local function updateFireFx(fireId)
    local data = Fires[fireId]
    if not data then return end
    if data.handle and DoesParticleFxLoopedExist(data.handle) then
        SetParticleFxLoopedScale(data.handle, data.size)
    end
    local cfg = FireTypes[data.type]
    if cfg.smoke.enabled and data.smokeHandle and DoesParticleFxLoopedExist(data.smokeHandle) then
        SetParticleFxLoopedScale(data.smokeHandle, data.size * cfg.smoke.sizeMultiplier)
    end
end

local function destroyFireFx(fireId)
    local data = Fires[fireId]
    if not data then return end
    if data.handle then
        SetParticleFxLoopedScale(data.handle, 0.0)
        StopParticleFxLooped(data.handle, false)
    end
    if data.smokeHandle then
        StopParticleFxLooped(data.smokeHandle, false)
    end
    data.active = false
end

local function createSmokeFx(smokeId)
    local data = Smoke[smokeId]
    if not data then return end
    data.active = true

    local cfg = SmokeTypes[data.type]
    loadPtfx(cfg.dict)
    UseParticleFxAssetNextCall(cfg.dict)

    local x = data.coords.x + cfg.offset.x
    local y = data.coords.y + cfg.offset.y
    local z = data.coords.z + cfg.offset.z

    data.handle = StartParticleFxLoopedAtCoord(cfg.name, x, y, z, 0.0, 0.0, 0.0, data.size, false, false, false, false)
end

local function updateSmokeFx(smokeId)
    local data = Smoke[smokeId]
    if data and data.handle and DoesParticleFxLoopedExist(data.handle) then
        SetParticleFxLoopedScale(data.handle, data.size)
    end
end

local function destroySmokeFx(smokeId)
    local data = Smoke[smokeId]
    if not data then return end
    if data.handle then
        StopParticleFxLooped(data.handle, false)
    end
    data.active = false
end

local function removeRemovingFires()
    local toRemove = {}
    for fireId, data in pairs(Fires) do
        if data.removing then
            toRemove[#toRemove + 1] = fireId
            if data.active then destroyFireFx(fireId) end
        end
    end
    for _, fireId in ipairs(toRemove) do
        if blips[fireId] then
            RemoveBlip(blips[fireId])
            blips[fireId] = nil
        end
        Fires[fireId] = nil
    end
end

local function removeRemovingSmoke()
    local toRemove = {}
    for smokeId, data in pairs(Smoke) do
        if data.removing then
            toRemove[#toRemove + 1] = smokeId
            if data.active then destroySmokeFx(smokeId) end
        end
    end
    for _, smokeId in ipairs(toRemove) do
        Smoke[smokeId] = nil
    end
end

local function spawnFires()
    local nearFire = false
    for fireId, data in pairs(Fires) do
        local dist = #(coords - data.coords)
        if dist < Config.Distances.fireSpawn then
            if not data.active and not data.removing then
                createFireFx(fireId)
            end
            if data.active and dist < FireTypes[data.type].damageDistance then
                nearFire = true
            end
        elseif data.active then
            destroyFireFx(fireId)
        end
    end

    if nearFire and not playerOnFire then
        StartEntityFire(ped)
        playerOnFire = true
    elseif not nearFire and playerOnFire then
        StopEntityFire(ped)
        playerOnFire = false
    end
end

local function spawnSmoke()
    for smokeId, data in pairs(Smoke) do
        local dist = #(coords - data.coords)
        if dist < Config.Distances.smokeSpawn then
            if not data.active and not data.removing then
                createSmokeFx(smokeId)
            end
        elseif data.active then
            destroySmokeFx(smokeId)
        end
    end
end

local function putOutFires(weapon)
    local playerPed = PlayerPedId()
    for fireId, data in pairs(Fires) do
        if data.active then
            local extDist = (weapon == Weapons.deckGun) and 20.0 or Config.Distances.extinguish
            local distToFire = #(coords - data.coords)

            if weapon ~= Weapons.deckGun and usingSmartHose then
                if hoseDecalCoords == nil then hoseDecalCoords = coords end
                distToFire = #(hoseDecalCoords - data.coords)
            end

            if extDist > distToFire then
                local waterOrigin
                local effectiveDist = Config.Distances.extinguish

                if weapon == Weapons.deckGun then
                    waterOrigin = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, 1.5, 0.5)
                    effectiveDist = 20.0
                elseif usingSmartHose then
                    waterOrigin = hoseDecalCoords
                else
                    waterOrigin = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, 5.0, 0.5)
                end

                local cfg = FireTypes[data.type]
                local difficulty = math.min(cfg.difficulty, 50)

                if effectiveDist > #(waterOrigin - data.coords) then
                    local newSize = data.size

                    if TableHas(cfg.toPutOut, weapon) then
                        if weapon == Weapons.water or weapon == Weapons.foam then
                            if hosePressure then
                                newSize = data.size * (1 - hosePressure / 2)
                            else
                                newSize = data.size * 0.55
                            end
                        end
                    elseif TableHas(cfg.toIncrease, weapon) then
                        local increased = data.size * 1.3
                        if increased <= cfg.maxSizeWhenExtinguishing then
                            newSize = increased
                        end
                    end

                    if newSize < Config.Distances.minSizeToExtinguish then
                        TriggerServerEvent('smartfires:server:updateFire', fireId, nil, true)
                        Wait(5000)
                    else
                        data.size = newSize
                        TriggerServerEvent('smartfires:server:updateFire', fireId, newSize, false)
                        Wait(difficulty * Config.FireDifficulty)
                    end
                else
                    Wait(500)
                end
            end
        end
    end
end

CreateThread(function()
    Wait(2500)
    TriggerServerEvent('smartfires:server:requestState')
end)

RegisterNetEvent('smartfires:client:setState', function(fireTable, smokeTable, autoState)
    Fires = fireTable or {}
    Smoke = smokeTable or {}
    automaticFiresEnabled = autoState
end)

RegisterNetEvent('smartfires:client:syncFire', function(fireId, fireData, removing, updating)
    if removing then
        if Fires[fireId] then Fires[fireId].removing = true end
        if blips[fireId] then
            ClearAllBlipRoutes()
            RemoveBlip(blips[fireId])
            blips[fireId] = nil
        end
        return
    end
    if updating then
        if Fires[fireId] then
            if fireData.size ~= nil then Fires[fireId].size = fireData.size end
            if Fires[fireId].active then updateFireFx(fireId) end
        end
    else
        Fires[fireId] = fireData
    end
end)

RegisterNetEvent('smartfires:client:syncSmoke', function(smokeId, smokeData, removing, updating)
    if removing then
        if Smoke[smokeId] then Smoke[smokeId].removing = true end
        return
    end
    if updating then
        if Smoke[smokeId] then
            if smokeData.size ~= nil then Smoke[smokeId].size = smokeData.size end
            if Smoke[smokeId].active then updateSmokeFx(smokeId) end
        end
    else
        Smoke[smokeId] = smokeData
    end
end)

RegisterNetEvent('smartfires:client:clearAll', function(isSmoke)
    if isSmoke then
        for smokeId, data in pairs(Smoke) do
            if data.active then destroySmokeFx(smokeId) end
        end
        Smoke = {}
    else
        for fireId, data in pairs(Fires) do
            if blips[fireId] then
                ClearAllBlipRoutes()
                RemoveBlip(blips[fireId])
                blips[fireId] = nil
            end
            if data.active then destroyFireFx(fireId) end
        end
        Fires = {}
    end
end)

RegisterNetEvent('smartfires:client:toggleAuto', function(state)
    automaticFiresEnabled = state
end)

RegisterNetEvent('smartfires:client:fireAlert', function(fireId)
    Wait(2000)
    local data = Fires[fireId]
    if not data then return end

    local label = data.type
    if data.automatic and data.automatic.created then label = data.automatic.type end
    local alertMsg = Locale.fireAlert .. ' ' .. label .. ' ' .. Locale.fireDescription

    if Config.Alerts.blips.enabled then
        local blip = AddBlipForCoord(data.coords.x, data.coords.y, data.coords.z)
        SetBlipSprite(blip, Config.Alerts.blips.sprite)
        SetBlipColour(blip, Config.Alerts.blips.colour)
        SetBlipScale(blip, Config.Alerts.blips.scale)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(StripColourCodes(alertMsg))
        EndTextCommandSetBlipName(blip)
        SetBlipAsShortRange(blip, Config.Alerts.blips.shortRange)
        if Config.Alerts.blips.route then
            SetBlipRoute(blip, true)
            SetBlipRouteColour(blip, Config.Alerts.blips.routeColour)
        end
        blips[fireId] = blip
    end

    if Config.Alerts.inGame.notification then
        ShowNotification(StripColourCodes(alertMsg))
    end
    if Config.Alerts.inGame.sound.enabled then
        PlaySoundFrontend(-1, Config.Alerts.inGame.sound.name, Config.Alerts.inGame.sound.set, true)
    end
end)

CreateThread(function()
    while true do
        ped = PlayerPedId()
        coords = GetEntityCoords(ped)

        local fireCount = TableLength(Fires)
        local smokeCount = TableLength(Smoke)

        if smokeCount > 0 then
            removeRemovingSmoke()
            spawnSmoke()
        end

        if fireCount > 0 then
            removeRemovingFires()
            spawnFires()
        end

        if fireCount > 0 and getNumberOfActiveFires() > 0 and ESX.GetPlayerData() and ESX.GetPlayerData().job and ESX.GetPlayerData().job.name == 'pompier' then
            if GetVehiclePedIsIn(ped, false) == 0 then
                if hoseActive then
                    putOutFires(usingHose and Weapons.foam or Weapons.water)
                else
                    local weapon = GetSelectedPedWeapon(ped)
                    local shooting = IsPedShooting(ped)
                    if shooting then
                        if weapon == Weapons.extinguisher.model then
                            putOutFires(Weapons.extinguisher)
                        elseif weapon == Weapons.water.model then
                            putOutFires(Weapons.water)
                        elseif Weapons.foam.foam and weapon == Weapons.foam.foam then
                            putOutFires(Weapons.foam)
                        end
                    end
                end
            else
                local hasWeapon, vehWeapon = GetCurrentPedVehicleWeapon(ped)
                if hasWeapon and vehWeapon == Weapons.deckGun.vehicleWeapon and IsControlPressed(0, 347) then
                    putOutFires(Weapons.deckGun)
                end
            end
            Wait(300)
        else
            Wait(1000)
        end
    end
end)

if Config.Commands.startFire.enabled then
    RegisterNetEvent('smartfires:client:doStartFire', function(args)
        if Config.Commands.startFire.cooldown.enabled then
            if startFireOnCooldown then
                ShowNotification(Locale.commandOnCooldown)
                return
            end
            startFireOnCooldown = true
            SetTimeout(Config.Commands.startFire.cooldown.duration, function() startFireOnCooldown = false end)
        end

        local fireType = string.lower(tostring(args[1]))
        local cfg = FireTypes[fireType]

        if not args[1] or not cfg then
            ShowNotification(args[2] == nil and Locale.invalidFireTypeAndSize or Locale.invalidFireType)
            return
        end
        if not args[2] then
            ShowNotification(Locale.invalidFireSize)
            return
        end

        local size = tonumber(args[2])
        if not size then ShowNotification(Locale.invalidFireSize) return end
        if size > cfg.maxSizeManual then ShowNotification(Locale.fireSizeAboveMaximum) return end
        if size < cfg.minSizeManual then ShowNotification(Locale.fireSizeBelowMinimum) return end

        local spreadable = false
        local numFlames = 1

        if Config.Commands.startFire.multipleFlames then
            if args[3] then numFlames = tonumber(args[3]) or 1 end
            if Config.Spread.manualFires and args[4] then spreadable = toBoolean(args[4]) end

            if not cfg.multiFlamesAllowed and numFlames > 1 then
                ShowNotification(Locale.multiFlamesNotAllowed)
                return
            end
            if numFlames > cfg.maxMultipleFlames then
                ShowNotification(Locale.numberOfFlamesTooLarge)
                return
            end
        else
            if Config.Spread.manualFires and args[3] then spreadable = toBoolean(args[3]) end
        end

        local front = Config.Distances.spawnInFront

        if numFlames <= 1 then
            local spawn = GetOffsetFromEntityInWorldCoords(ped, 0.0, front + 0.0, 0.0)
            TriggerServerEvent('smartfires:server:addFire', {
                coords = vector3(spawn.x, spawn.y, spawn.z),
                size = size, type = fireType, spreadable = spreadable, isFirst = true, action = 'command',
            })
        else
            local width = math.min(math.floor(numFlames * Config.MultiFlame.widthMultiplier + 0.5), Config.MultiFlame.maxFinalWidth)
            for i = 1, numFlames do
                local rx, ry = 0.0, front + 0.0
                if i > 1 then
                    rx = math.random(0, width * 10) / 10
                    if i % 2 == 0 then rx = -rx end
                    ry = front + math.random(0, width * 10) / 10
                end
                local spawn = GetOffsetFromEntityInWorldCoords(ped, rx, ry, 0.0)
                TriggerServerEvent('smartfires:server:addFire', {
                    coords = vector3(spawn.x, spawn.y, spawn.z),
                    size = size, type = fireType, spreadable = spreadable, isFirst = (i == 1), action = 'command',
                })
            end
        end
    end)
end

if Config.Commands.startSmoke.enabled then
    local list = ''
    for name in pairs(SmokeTypes) do
        list = list == '' and name or (list .. Locale.typeSeparator .. name)
    end
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.startSmoke.name, Locale.startSmokeHelp, {
        { name = Locale.startSmokeParamType, help = list },
        { name = Locale.startSmokeParamSize, help = '' },
    })
end

if Config.Commands.startFire.enabled then
    local list = ''
    for name in pairs(FireTypes) do
        list = list == '' and name or (list .. Locale.typeSeparator .. name)
    end
    local params = {
        { name = Locale.startFireParamType, help = list },
        { name = Locale.startFireParamSize, help = '' },
    }
    if Config.Commands.startFire.multipleFlames then
        params[#params + 1] = { name = Locale.startFireParamFlames, help = '' }
    end
    if Config.Spread.manualFires then
        params[#params + 1] = { name = Locale.startFireParamSpreadable, help = '' }
    end
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.startFire.name, Locale.startFireHelp, params)
end

if Config.Commands.stopFire.enabled then
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.stopFire.name, Locale.stopFireHelp, {
        { name = Locale.stopFireParamRadius, help = '' },
    })
end
if Config.Commands.stopAllFires.enabled then
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.stopAllFires.name, Locale.stopAllFiresHelp)
end
if Config.Commands.stopSmoke.enabled then
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.stopSmoke.name, Locale.stopSmokeHelp, {
        { name = Locale.stopSmokeParamRadius, help = '' },
    })
end
if Config.Commands.stopAllSmoke.enabled then
    TriggerEvent('chat:addSuggestion', '/' .. Config.Commands.stopAllSmoke.name, Locale.stopAllSmokeHelp)
end
if Config.AutomaticFires.toggleCommand.enabled then
    TriggerEvent('chat:addSuggestion', '/' .. Config.AutomaticFires.toggleCommand.name, Locale.toggleAutoHelp)
end
if Config.AutomaticFires.triggerCommand.enabled then
    TriggerEvent('chat:addSuggestion', '/' .. Config.AutomaticFires.triggerCommand.name, Locale.triggerAutoHelp)
end
if Config.AutomaticFires.areaOfPatrol.enabled then
    if Config.AutomaticFires.areaOfPatrol.setCommand.enabled then
        TriggerEvent('chat:addSuggestion', '/' .. Config.AutomaticFires.areaOfPatrol.setCommand.name, Locale.setAopHelp, {
            { name = Locale.setAopParam, help = '' },
        })
    end
    if Config.AutomaticFires.areaOfPatrol.toggleAllCommand.enabled then
        TriggerEvent('chat:addSuggestion', '/' .. Config.AutomaticFires.areaOfPatrol.toggleAllCommand.name, Locale.toggleAllAopHelp)
    end
end
if Config.AutomaticFires.clockOnSystem.enabled then
    if Config.AutomaticFires.clockOnSystem.clockOnCommand.enabled then
        TriggerEvent('chat:addSuggestion', '/' .. Config.AutomaticFires.clockOnSystem.clockOnCommand.name, Locale.clockOnHelp)
    end
    if Config.AutomaticFires.clockOnSystem.clockOffCommand.enabled then
        TriggerEvent('chat:addSuggestion', '/' .. Config.AutomaticFires.clockOnSystem.clockOffCommand.name, Locale.clockOffHelp)
    end
end

if Config.AutomaticFires.locationCommand.enabled then
    RegisterCommand(Config.AutomaticFires.locationCommand.name, function()
        local c = GetEntityCoords(PlayerPedId())
        ShowNotification(('%svector3(%s, %s, %s)'):format(
            Config.AutomaticFires.locationCommand.colour,
            RoundNumber(c.x, 2), RoundNumber(c.y, 2), RoundNumber(c.z, 2)))
    end, false)
end

CreateThread(function()
    Wait(5000)

    RegisterNetEvent('Client:HoseActivated', function() hoseActive = true end)
    RegisterNetEvent('Client:HoseDeactivated', function() hoseActive = false end)

    if GetConvar('UsingNewSmartHose', '') == 'true' then
        usingSmartHose = true
        while true do
            if exports.SmartHose:IsFireHoseEnabled() then
                hoseActive = exports.SmartHose:IsFireHoseShooting()
                if hoseActive then
                    usingHose = not exports.SmartHose:IsFireHoseShootingWater()
                    hoseDecalCoords = exports.SmartHose:GetCurrentDecalCoords()
                    hosePressure = math.min(exports.SmartHose:GetCurrentHosePressure(), 0.8)
                    Wait(1500)
                else
                    Wait(1000)
                end
            else
                Wait(3000)
            end
            Wait(0)
        end
    elseif GetConvar('UsingHoseV2', '') == 'true' then
        usingSmartHose = true
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for _, blip in pairs(blips) do RemoveBlip(blip) end
    for fireId, data in pairs(Fires) do
        if data.active then destroyFireFx(fireId) end
    end
    for smokeId, data in pairs(Smoke) do
        if data.active then destroySmokeFx(smokeId) end
    end
end)
