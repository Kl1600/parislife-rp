local _ENV = PRLF2_Env('mortier') -- PRLF_Core2 : environnement isolé (mortier)
-- ParislifeRP : noms affichés des armes addon du mortier
AddTextEntry('WT_MORTIER', 'Mortier 8 coups')
AddTextEntry('WT_MORTIER300', 'Mortier 300 coups')

-- ═══════════════════ By Sscript ═══════════════════
-- By Sscript
local ESX = exports['es_extended']:getSharedObject()

local active    = false
local ammo      = 0
local canFire   = true
local cooldownEnd = 0
local hudThread = false
local propObj      = nil
local propOnWeapon = false
local committed    = false
local barrageDone  = false

local profileByHash = {}
local profileByName = {}
for _, prof in ipairs(Config.Weapons) do
    profileByHash[GetHashKey(prof.name)] = prof
    profileByName[prof.name] = prof
end

-- By Sscript
local defaultWeaponHash = GetHashKey(Config.Weapons[1].name)
local activeProfile  = Config.Weapons[1]
local pendingProfile = nil
local weaponHash     = defaultWeaponHash

-- By Sscript
CreateThread(function()
    AddTextEntry('WT_MORTIER', 'Mortier')
end)

-- By Sscript
local function loadModel(model)
    local hash = type(model) == 'number' and model or GetHashKey(model)
    if not IsModelValid(hash) then return nil end
    RequestModel(hash)
    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(hash) and GetGameTimer() < timeout do Wait(10) end
    return HasModelLoaded(hash) and hash or nil
end

-- By Sscript
local function loadAnimDict(dict)
    if not DoesAnimDictExist(dict) then return false end
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do Wait(10) end
    return HasAnimDictLoaded(dict)
end

-- By Sscript
local function loadPtfxAsset(asset)
    if HasNamedPtfxAssetLoaded(asset) then return true end
    RequestNamedPtfxAsset(asset)
    local timeout = GetGameTimer() + 5000
    while not HasNamedPtfxAssetLoaded(asset) and GetGameTimer() < timeout do Wait(10) end
    return HasNamedPtfxAssetLoaded(asset)
end

-- By Sscript
local function notify(msg)
    if not Config.UseNotifications then return end
    -- ParislifeRP : notifications dNotif (codes couleur GTA retirés)
    msg = tostring(msg or ''):gsub('~%a~', '')
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendIconNotif(msg, 'Char_Parislife.png', 4000, 'BLEU')
    else
        ESX.ShowNotification(msg)
    end
end

-- By Sscript
local function startHUD()
    if not Config.ShowHUD then return end
    SendNUIMessage({ action = 'show', max = activeProfile.maxShots, ammo = ammo })
end

-- By Sscript
local function hideHUD()
    SendNUIMessage({ action = 'hide' })
end

-- By Sscript
local function hudSetAmmo(a)
    if Config.ShowHUD then SendNUIMessage({ action = 'ammo', ammo = a }) end
end

-- By Sscript
local function hudCooldown(ms)
    if Config.ShowHUD then SendNUIMessage({ action = 'cooldown', duration = ms }) end
end

-- By Sscript
local function deleteProp()
    if propObj and DoesEntityExist(propObj) then
        if IsEntityAttached(propObj) then DetachEntity(propObj, true, true) end
        SetEntityAsMissionEntity(propObj, true, true)
        DeleteObject(propObj)
        if DoesEntityExist(propObj) then DeleteEntity(propObj) end
    end
    propObj = nil
    propOnWeapon = false
end

-- By Sscript
local function attachMortarProp(ped)
    if propObj and DoesEntityExist(propObj) and IsEntityAttached(propObj) then return end
    deleteProp()

    local model = loadModel(activeProfile.prop)
    if not model then
        notify('~r~Prop introuvable : ~s~' .. tostring(activeProfile.prop))
        return
    end

    local coords = GetEntityCoords(ped)
    propObj = CreateObject(model, coords.x, coords.y, coords.z + 1.0, true, true, false)
    SetEntityCollision(propObj, false, false)
    SetEntityVisible(propObj, true, false)
    SetModelAsNoLongerNeeded(model)

    local bone = GetPedBoneIndex(ped, 57005)
    local p, r = activeProfile.propPos, activeProfile.propRot
    AttachEntityToEntity(propObj, ped, bone, p.x, p.y, p.z, r.x, r.y, r.z, true, true, false, true, 1, true)
end

-- By Sscript
local function activateMortar(currentAmmo)
    if active then return end
    local ped = PlayerPedId()
    if pendingProfile then activeProfile = pendingProfile end
    weaponHash = GetHashKey(activeProfile.name)
    ammo = currentAmmo or ammo

    SetPedAmmo(ped, weaponHash, 100)
    SetPedAmmo(ped, weaponHash, 250)
    SetAmmoInClip(ped, weaponHash, 250)
    SetWeaponsNoAutoswap(true)
    active = true
    canFire = true

    if Config.HideWeapon then
        SetPedCurrentWeaponVisible(ped, false, false, true, true)
        attachMortarProp(ped)
    end

    startHUD()
    TriggerServerEvent('mortier:setActive', activeProfile.name, true)
    notify(('~g~Mortier pret.~s~ [Clic droit] viser, [Clic gauche] tirer. Obus : ~b~%d~s~'):format(ammo))
end

-- By Sscript
local function deactivateMortar()
    deleteProp()
    if not active then return end
    active = false
    hideHUD()
    TriggerServerEvent('mortier:setActive', activeProfile.name, false)
end

-- By Sscript
local function removeMortarWeapon()
    local ped = PlayerPedId()
    committed = false
    if not barrageDone then
        SendNUIMessage({ action = 'stopBarrage' })
        TriggerServerEvent('mortier:barrageSound', false)
    end
    LocalPlayer.state:set('invBusy', false, false)
    deactivateMortar()
    RemoveWeaponFromPed(ped, weaponHash)
    SetCurrentPedWeapon(ped, GetHashKey('WEAPON_UNARMED'), true)
end

-- ParislifeRP : si le mortier n'est plus dans l'inventaire ox (supprimé par un staff,
-- jeté, vendu, retiré à la fin des obus...), on le retire aussi des mains.
-- Sans ça, l'arme restait en main, surtout pendant un barrage (invBusy bloque ox_inventory).
CreateThread(function()
    while true do
        Wait(1000)
        if GetResourceState('ox_inventory') == 'started' then
            local ped = PlayerPedId()
            local sel = GetSelectedPedWeapon(ped)
            for _, prof in ipairs(Config.Weapons) do
                if sel == GetHashKey(prof.name) then
                    local ok, count = pcall(function()
                        return exports.ox_inventory:GetItemCount(string.upper(prof.name))
                    end)
                    if ok and (tonumber(count) or 0) <= 0 then
                        removeMortarWeapon()
                    end
                    break
                end
            end
        end
    end
end)

-- By Sscript
local function getTargetCoords()
    local camRot = GetGameplayCamRot(2)
    local camCoord = GetGameplayCamCoord()
    local pitch = math.rad(camRot.x)
    local yaw   = math.rad(camRot.z)

    local dx = -math.sin(yaw) * math.cos(pitch)
    local dy =  math.cos(yaw) * math.cos(pitch)

    local range = 40.0

    local tx = camCoord.x + dx * range
    local ty = camCoord.y + dy * range
    local found, groundZ = GetGroundZFor_3dCoord(tx, ty, camCoord.z + 5.0, 0)
    local tz = found and groundZ or (camCoord.z - 5.0)

    return vector3(tx, ty, tz)
end

-- By Sscript
local function damageAtDistance(d)
    local H = Config.HitPed
    local full = H.fullRadius or 2.0
    if d <= full then return H.damage end
    local span = math.max(0.01, H.radius - full)
    local t = math.min(1.0, (d - full) / span)
    local minD = H.minDamage or 0
    return math.floor(H.damage + (minD - H.damage) * t + 0.5)
end

-- By Sscript
local function applyMortarHit(p, dist)
    local rt, canKill = Config.HitPed.ragdollTime, Config.HitPed.canKill
    local dmg = damageAtDistance(dist or 0.0)
    if p == PlayerPedId() then
        SetPedToRagdoll(p, rt, rt, 0, true, true, false)
        if dmg > 0 then
            local newHp = GetEntityHealth(p) - dmg
            -- dans GTA on meurt à 100 PV : on garde au moins 101 PV si canKill = false
            if not canKill then newHp = math.max(newHp, 101) end
            SetEntityHealth(p, newHp)
        end
    elseif IsPedAPlayer(p) then
        local pl = NetworkGetPlayerIndexFromPed(p)
        if pl ~= -1 then
            TriggerServerEvent('mortier:hitPlayer', GetPlayerServerId(pl), dmg)
        end
    else
        CreateThread(function()
            local timeout = GetGameTimer() + 600
            while not NetworkHasControlOfEntity(p) and GetGameTimer() < timeout do
                NetworkRequestControlOfEntity(p)
                Wait(0)
            end
            SetPedCanRagdoll(p, true)
            SetPedToRagdoll(p, rt, rt, 0, true, true, false)
            if dmg > 0 then
                local newHp = GetEntityHealth(p) - dmg
                if not canKill then newHp = math.max(newHp, 101) end
                SetEntityHealth(p, newHp)
            end
        end)
    end
end

-- By Sscript
local function knockdownArea(coords)
    if not Config.HitPed.enable then return end
    local me = PlayerPedId()
    for _, p in ipairs(GetGamePool('CPed')) do
        if DoesEntityExist(p) and not IsPedDeadOrDying(p, true) then
            if p ~= me or Config.HitPed.affectSelf then
                local d = #(GetEntityCoords(p) - coords)
                if d <= Config.HitPed.radius then
                    applyMortarHit(p, d)
                end
            end
        end
    end
end

-- By Sscript
local function knockVehicleArea(coords)
    if not Config.HitVehicle.enable then return end
    for _, v in ipairs(GetGamePool('CVehicle')) do
        if DoesEntityExist(v) then
            local vc = GetEntityCoords(v)
            local d = #(vc - coords)
            if d <= Config.HitVehicle.radius then
                local dir = vc - coords
                local len = #dir
                local nx, ny = 0.0, 0.0
                if len > 0.1 then nx, ny = dir.x / len, dir.y / len end
                local fce = Config.HitVehicle.force
                CreateThread(function()
                    local timeout = GetGameTimer() + 500
                    while not NetworkHasControlOfEntity(v) and GetGameTimer() < timeout do
                        NetworkRequestControlOfEntity(v)
                        Wait(0)
                    end

                    if Config.HitVehicle.alarm then
                        SetVehicleAlarm(v, true)
                        StartVehicleAlarm(v)
                    end

                    local dmg = Config.HitVehicle.damage
                    if dmg > 0 then
                        SetVehicleEngineHealth(v, GetVehicleEngineHealth(v) - dmg)
                        SetVehicleBodyHealth(v, GetVehicleBodyHealth(v) - dmg)
                        SetVehiclePetrolTankHealth(v, GetVehiclePetrolTankHealth(v) - dmg)
                        if Config.HitVehicle.dent then
                            SetVehicleDamage(v, nx * 1.0, ny * 1.0, 0.3, dmg * 2.0, 100.0, true)
                        end
                    end

                    for i = 1, 8 do
                        local s = (i % 2 == 0) and 1.0 or -1.0
                        SetEntityAngularVelocity(v, s * fce, s * fce * 0.6, 0.0)
                        Wait(40)
                    end
                    SetEntityAngularVelocity(v, 0.0, 0.0, 0.0)
                end)
            end
        end
    end
end

-- By Sscript
local activeFires = 0

-- By Sscript
local function spawnImpactFire(coords)
    local F = Config.ImpactFire
    if not F.enable then return end
    for i = 1, (F.count or 1) do
        if activeFires >= (F.max or 60) then break end
        local c = coords
        if i > 1 and (F.spread or 0) > 0 then
            local a = math.random() * math.pi * 2.0
            local r = math.sqrt(math.random()) * F.spread
            c = vector3(coords.x + math.cos(a) * r, coords.y + math.sin(a) * r, coords.z)
        end
        -- ParislifeRP : pas de foyer à côté d'un joueur (il ne pourrait pas s'échapper)
        local tooClose = false
        local safe = F.safeRadius or 0.0
        if safe > 0 then
            for _, pid in ipairs(GetActivePlayers()) do
                if #(GetEntityCoords(GetPlayerPed(pid)) - c) < safe then tooClose = true break end
            end
        end
        if tooClose then goto continue end

        activeFires = activeFires + 1
        local delay = (i - 1) * 40
        CreateThread(function()
            if delay > 0 then Wait(delay) end
            local endT = GetGameTimer() + F.duration
            local h = nil
            while GetGameTimer() < endT do
                local nh = StartScriptFire(c.x, c.y, c.z, F.size, false)
                if h then RemoveScriptFire(h) end
                h = (nh ~= -1) and nh or nil
                Wait(F.reignite)
            end
            if h then RemoveScriptFire(h) end
            activeFires = activeFires - 1
        end)
        ::continue::
    end
end

-- By Sscript
-- vol : nil = plein volume (tireur) ; sinon 0..1 selon la distance (spectateurs)
local function soundVolume(coords)
    local d = #(GetEntityCoords(PlayerPedId()) - coords)
    local range = Config.SoundRange or 180.0
    local v = 1.0 - (d / range)
    if v < 0.0 then return 0.0 end
    return v
end

-- By Sscript
local function renderFireworkVisual(coords, vol)
    SendNUIMessage({ action = 'explodeSound', vol = vol })
    SendNUIMessage({ action = 'oldBoom', vol = vol })
    if loadPtfxAsset(Config.FireworkAsset) then
        local effect = Config.FireworkEffects[1]
        if Config.RandomFirework then
            effect = Config.FireworkEffects[math.random(#Config.FireworkEffects)]
        end
        UseParticleFxAssetNextCall(Config.FireworkAsset)
        StartParticleFxNonLoopedAtCoord(effect, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, Config.FireworkScale, false, false, false)
    end

    if Config.Explosion.camShake then
        local dist = #(GetEntityCoords(PlayerPedId()) - coords)
        local f = 1.0 - math.min(dist / Config.Explosion.camShakeRange, 1.0)
        if f > 0.0 then
            ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', Config.Explosion.camShakeAmp * f)
        end
    end

    if Config.Explosion.light then
        CreateThread(function()
            local lc = Config.Explosion.lightColor
            local endT = GetGameTimer() + Config.Explosion.lightDuration
            while GetGameTimer() < endT do
                DrawLightWithRange(coords.x, coords.y, coords.z, lc.r, lc.g, lc.b,
                    Config.Explosion.lightRange, Config.Explosion.lightIntensity)
                Wait(0)
            end
        end)
    end
end

-- By Sscript
local function playFirework(coords)
    renderFireworkVisual(coords)
    knockdownArea(coords)
    knockVehicleArea(coords)
end

-- By Sscript
local function barrageBurst(coords, withSound)
    if loadPtfxAsset(Config.FireworkAsset) then
        local effect = Config.FireworkEffects[1]
        if Config.RandomFirework then effect = Config.FireworkEffects[math.random(#Config.FireworkEffects)] end
        UseParticleFxAssetNextCall(Config.FireworkAsset)
        SetParticleFxNonLoopedColour(1.0, 1.0, 1.0)
        StartParticleFxNonLoopedAtCoord(effect, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, Config.FireworkScale, false, false, false)
    end
    if Config.Explosion.light then
        CreateThread(function()
            local lc = Config.Explosion.lightColor
            local endT = GetGameTimer() + Config.Explosion.lightDuration
            while GetGameTimer() < endT do
                DrawLightWithRange(coords.x, coords.y, coords.z, lc.r, lc.g, lc.b,
                    Config.Explosion.lightRange, Config.Explosion.lightIntensity)
                Wait(0)
            end
        end)
    end
    if withSound then SendNUIMessage({ action = 'barrageSound' }) end
end

-- By Sscript
local function fireShell()
    local ped = PlayerPedId()
    local camCoord = GetGameplayCamCoord()
    local camRot   = GetGameplayCamRot(2)

    local pitch = math.rad(camRot.x)
    local yaw   = math.rad(camRot.z)
    local dir = vector3(
        -math.sin(yaw) * math.cos(pitch),
         math.cos(yaw) * math.cos(pitch),
         math.sin(pitch)
    )

    local base = GetEntityCoords(ped)
    local origin = vector3(base.x + dir.x * 1.0, base.y + dir.y * 1.0, base.z + 0.7)

    local sp = Config.Ballistics.launchSpeed
    local vel = vector3(dir.x * sp, dir.y * sp, dir.z * sp + Config.Ballistics.upBoost)
    local g   = Config.Ballistics.gravity

    TriggerServerEvent('mortier:shot', origin.x, origin.y, origin.z, dir.x, dir.y, dir.z, sp, g, Config.Ballistics.maxFlightTime, false)

    local shellModel = loadModel(Config.ShellProp)
    local shell = nil
    if shellModel then
        shell = CreateObject(shellModel, origin.x, origin.y, origin.z, false, false, false)
        SetEntityCollision(shell, false, false)
        FreezeEntityPosition(shell, true)
        SetModelAsNoLongerNeeded(shellModel)
    end

    SendNUIMessage({ action = 'fireSound' })
    local function stopWhistle() end

    local trailAsset = 'core'
    loadPtfxAsset(trailAsset)

    CreateThread(function()
        local pos = origin
        local startT = GetGameTimer()
        local frame = 0

        while true do
            Wait(0)
            frame = frame + 1
            local dt = GetFrameTime()

            vel = vector3(vel.x, vel.y, vel.z - g * dt)
            local newPos = vector3(pos.x + vel.x * dt, pos.y + vel.y * dt, pos.z + vel.z * dt)

            local ray = StartExpensiveSynchronousShapeTestLosProbe(
                pos.x, pos.y, pos.z, newPos.x, newPos.y, newPos.z, -1, ped, 4)
            local _, hit, hitCoords, _, entityHit = GetShapeTestResult(ray)

            if hit == 1 then
                stopWhistle()
                if shell and DoesEntityExist(shell) then DeleteObject(shell) end
                local impact = vector3(hitCoords.x, hitCoords.y, hitCoords.z)
                playFirework(impact)
                local isPed = entityHit and entityHit > 0 and IsEntityAPed(entityHit)
                if not isPed or Config.ImpactFire.onPeds then
                    spawnImpactFire(impact)
                end
                return
            end

            if GetGameTimer() - startT >= Config.Ballistics.maxFlightTime then
                stopWhistle()
                if shell and DoesEntityExist(shell) then DeleteObject(shell) end
                playFirework(newPos)
                return
            end

            pos = newPos
            if shell and DoesEntityExist(shell) then
                SetEntityCoordsNoOffset(shell, pos.x, pos.y, pos.z, false, false, false)
            end

            if frame % 2 == 0 then
                UseParticleFxAssetNextCall(trailAsset)
                StartParticleFxNonLoopedAtCoord('ent_dst_gen_gobstop', pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 0.3, false, false, false)
            end
        end
    end)
end

-- By Sscript
local function fireOneShell(withSound, withArea, withFire)
    local ped = PlayerPedId()
    local camRot = GetGameplayCamRot(2)
    local pitch = math.rad(camRot.x)
    local yaw   = math.rad(camRot.z)
    local dir = vector3(-math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch))
    local base = GetEntityCoords(ped)
    local origin = vector3(base.x + dir.x * 1.0, base.y + dir.y * 1.0, base.z + 0.7)

    local sp = Config.Barrage.speed or Config.Ballistics.launchSpeed
    local vel = vector3(dir.x * sp, dir.y * sp, dir.z * sp + Config.Ballistics.upBoost)
    local g   = Config.Ballistics.gravity

    TriggerServerEvent('mortier:shot', origin.x, origin.y, origin.z, dir.x, dir.y, dir.z, sp, g, Config.Barrage.maxFlight or 200, true)

    local trailAsset = 'core'
    loadPtfxAsset(trailAsset)

    CreateThread(function()
        local pos = origin
        local startT = GetGameTimer()
        local frame = 0
        while true do
            Wait(0)
            frame = frame + 1
            local dt = GetFrameTime()
            vel = vector3(vel.x, vel.y, vel.z - g * dt)
            local newPos = vector3(pos.x + vel.x * dt, pos.y + vel.y * dt, pos.z + vel.z * dt)
            local ray = StartExpensiveSynchronousShapeTestLosProbe(
                pos.x, pos.y, pos.z, newPos.x, newPos.y, newPos.z, -1, ped, 4)
            local _, hit, hitCoords, _, entityHit = GetShapeTestResult(ray)
            local impact = nil
            if hit == 1 then
                impact = vector3(hitCoords.x, hitCoords.y, hitCoords.z)
            elseif GetGameTimer() - startT >= (Config.Barrage.maxFlight or 450) then
                impact = newPos
            end
            if impact then
                barrageBurst(impact, withSound)
                if withArea then
                    knockdownArea(impact)
                    knockVehicleArea(impact)
                end
                if withFire then
                    local isPed = entityHit and entityHit > 0 and IsEntityAPed(entityHit)
                    if not isPed or Config.ImpactFire.onPeds then spawnImpactFire(impact) end
                end
                return
            end
            pos = newPos

            if frame % 2 == 0 then
                UseParticleFxAssetNextCall(trailAsset)
                StartParticleFxNonLoopedAtCoord('ent_dst_gen_gobstop', pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 0.3, false, false, false)
            end
        end
    end)
end

-- By Sscript
local function renderRemoteShell(origin, dir, sp, g, mf, isBarrage)
    local vel = vector3(dir.x * sp, dir.y * sp, dir.z * sp)
    local trailAsset = 'core'
    loadPtfxAsset(trailAsset)
    if not isBarrage then
        SendNUIMessage({ action = 'fireSound', vol = soundVolume(origin) })
    end
    CreateThread(function()
        local pos = origin
        local startT = GetGameTimer()
        local frame = 0
        while true do
            Wait(0)
            frame = frame + 1
            local dt = GetFrameTime()
            vel = vector3(vel.x, vel.y, vel.z - g * dt)
            local newPos = vector3(pos.x + vel.x * dt, pos.y + vel.y * dt, pos.z + vel.z * dt)
            local ray = StartExpensiveSynchronousShapeTestLosProbe(
                pos.x, pos.y, pos.z, newPos.x, newPos.y, newPos.z, -1, 0, 4)
            local _, hit, hitCoords = GetShapeTestResult(ray)
            local impact = nil
            if hit == 1 then
                impact = vector3(hitCoords.x, hitCoords.y, hitCoords.z)
            elseif GetGameTimer() - startT >= (mf or 200) then
                impact = newPos
            end
            if impact then
                if isBarrage then barrageBurst(impact, false)
                else renderFireworkVisual(impact, soundVolume(impact)) end
                return
            end
            pos = newPos
            if frame % 2 == 0 then
                UseParticleFxAssetNextCall(trailAsset)
                StartParticleFxNonLoopedAtCoord('ent_dst_gen_gobstop', pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 0.3, false, false, false)
            end
        end
    end)
end

-- By Sscript
local mySrv = nil
local function myServerId()
    if not mySrv then mySrv = GetPlayerServerId(PlayerId()) end
    return mySrv
end

-- By Sscript
local remoteActive = {}
local remoteProps  = {}

-- By Sscript
local function attachRemoteProp(serverId, prof)
    local plyr = GetPlayerFromServerId(serverId)
    if plyr == -1 then return end
    local ped = GetPlayerPed(plyr)
    if not ped or ped == 0 then return end
    local existing = remoteProps[serverId]
    if existing and DoesEntityExist(existing) and IsEntityAttached(existing) and GetEntityAttachedTo(existing) == ped then
        return
    end
    if existing and DoesEntityExist(existing) then
        DetachEntity(existing, true, true); DeleteEntity(existing)
    end
    remoteProps[serverId] = nil
    local model = loadModel(prof.prop)
    if not model then return end
    local c = GetEntityCoords(ped)
    local obj = CreateObject(model, c.x, c.y, c.z + 1.0, false, false, false)
    SetEntityCollision(obj, false, false)
    SetModelAsNoLongerNeeded(model)
    local bone = GetPedBoneIndex(ped, 57005)
    local p, r = prof.propPos, prof.propRot
    AttachEntityToEntity(obj, ped, bone, p.x, p.y, p.z, r.x, r.y, r.z, true, true, false, true, 1, true)
    remoteProps[serverId] = obj
end

-- By Sscript
local function removeRemoteProp(serverId)
    local o = remoteProps[serverId]
    if o and DoesEntityExist(o) then
        DetachEntity(o, true, true)
        SetEntityAsMissionEntity(o, true, true)
        DeleteObject(o)
        if DoesEntityExist(o) then DeleteEntity(o) end
    end
    remoteProps[serverId] = nil
end

-- By Sscript
RegisterNetEvent('mortier:remoteActive', function(serverId, profName, state)
    if serverId == myServerId() then return end
    if state and profName and profileByName[profName] then
        remoteActive[serverId] = profName
        attachRemoteProp(serverId, profileByName[profName])
    else
        remoteActive[serverId] = nil
        removeRemoteProp(serverId)
    end
end)

-- By Sscript
RegisterNetEvent('mortier:remoteShot', function(src, ox, oy, oz, dx, dy, dz, sp, g, mf, isBarrage)
    if src == myServerId() then return end
    renderRemoteShell(vector3(ox, oy, oz), vector3(dx, dy, dz), sp, g, mf, isBarrage)
end)

-- By Sscript
RegisterNetEvent('mortier:remoteBarrageSound', function(src, state, x, y, z)
    if src == myServerId() then return end
    if state then
        local vol = (x and y and z) and soundVolume(vector3(x, y, z)) or 1.0
        SendNUIMessage({ action = 'barrageSound', vol = vol })
    else
        SendNUIMessage({ action = 'stopBarrage' })
    end
end)

-- By Sscript
CreateThread(function()
    while true do
        Wait(1500)
        if next(remoteActive) then
            for serverId, profName in pairs(remoteActive) do
                local prof = profileByName[profName]
                if prof then attachRemoteProp(serverId, prof) end
            end
        end
    end
end)

-- By Sscript
CreateThread(function()
    Wait(1000)
    TriggerServerEvent('mortier:syncRequest')
end)

-- By Sscript
local barrageSoundLen = 0

-- By Sscript
RegisterNUICallback('barrageInfo', function(data, cb)
    barrageSoundLen = tonumber(data.len) or 0
    cb('ok')
end)

-- By Sscript
local barrageRunning = false

-- By Sscript
local function attemptFire()
    if not active or not canFire then return end
    if ammo <= 0 then
        notify('~r~Mortier vide.')
        return
    end

    committed = true
    LocalPlayer.state:set('invBusy', true, false)

    if activeProfile.auto then

        if barrageRunning then return end
        barrageRunning = true
        barrageDone = false
        canFire = false
        CreateThread(function()
            local B = Config.Barrage
            local total = activeProfile.maxShots
            local sync = B.syncToSound and barrageSoundLen > 0
            local step = B.interval or 100
            if sync then

                step = math.max(60, math.floor(barrageSoundLen / total))
                SendNUIMessage({ action = 'barrageSound' })
                TriggerServerEvent('mortier:barrageSound', true, GetEntityCoords(PlayerPedId()))
            end
            local t0 = GetGameTimer()
            local i = 0
            while active and i < total and not IsEntityDead(PlayerPedId()) do
                i = i + 1
                local withSound = (not sync) and B.soundEvery > 0 and i % B.soundEvery == 0
                local withArea  = (B.damageEvery and B.damageEvery > 0 and i % B.damageEvery == 0)
                local withFire  = (B.fireEvery and B.fireEvery > 0 and i % B.fireEvery == 0)
                if i >= total then barrageDone = true end
                fireOneShell(withSound, withArea, withFire)
                TriggerServerEvent('mortier:requestFire', activeProfile.name)

                local w = (t0 + i * step) - GetGameTimer()
                Wait(w > 0 and w or 0)
            end
            barrageRunning = false
            canFire = true
            if i >= total then
                barrageDone = true
            else
                Wait(1500)
                SendNUIMessage({ action = 'stopBarrage' })
                TriggerServerEvent('mortier:barrageSound', false)
            end
        end)
        return
    end

    canFire = false
    cooldownEnd = GetGameTimer() + Config.Cooldown
    hudCooldown(Config.Cooldown)
    TriggerServerEvent('mortier:requestFire', activeProfile.name)

    ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', 0.5)
    fireShell()

    CreateThread(function()
        Wait(Config.Cooldown)
        canFire = true
    end)
end

-- By Sscript
local wasBusy = false
local awaitingAmmo = false

-- By Sscript
CreateThread(function()
    local pid = PlayerId()
    local unarmed = GetHashKey('WEAPON_UNARMED')
    local nextHeavy = 0
    while true do
        local ped = PlayerPedId()
        local sel = GetSelectedPedWeapon(ped)
        local prof = profileByHash[sel]

        if prof then
            DisablePlayerFiring(pid, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 45, true)
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 12, true)
            DisableControlAction(0, 13, true)

            if IsDisabledControlJustPressed(0, 24) then
                attemptFire()
            end

            local t = GetGameTimer()
            if t >= nextHeavy then
                nextHeavy = t + 200

                if not active and not awaitingAmmo then
                    awaitingAmmo = true
                    pendingProfile = prof
                    weaponHash = sel
                    TriggerServerEvent('mortier:requestAmmo', prof.name)
                end

                if Config.HideWeapon then
                    SetPedCurrentWeaponVisible(ped, false, false, true, true)
                    if active then attachMortarProp(ped) end
                end

                if GetAmmoInPedWeapon(ped, weaponHash) < 50 then
                    SetPedAmmo(ped, weaponHash, 250)
                    SetAmmoInClip(ped, weaponHash, 250)
                end

                if active then
                    local busy = IsPedClimbing(ped) or IsPedVaulting(ped) or IsPedJumping(ped)
                        or IsPedFalling(ped) or IsPedRagdoll(ped)
                    if wasBusy and not busy then
                        -- ParislifeRP : avant, l'arme passait par « mains nues » puis revenait,
                        -- ce qui faisait désarmer le mortier par ox_inventory (Weapon.Disarm).
                        -- On se contente de remettre le prop dans la main.
                        if Config.HideWeapon then
                            SetPedCurrentWeaponVisible(ped, false, false, true, true)
                        end
                        deleteProp()
                        attachMortarProp(ped)
                    end
                    wasBusy = busy
                end
            end

            if Config.PropDebug then
                local p, r = activeProfile.propPos, activeProfile.propRot
                SetTextFont(4) SetTextScale(0.45, 0.45) SetTextColour(255,255,0,255) SetTextOutline()
                SetTextEntry('STRING')
                AddTextComponentString(('~y~/mpos~s~ %.2f %.2f %.2f   ~y~/mrot~s~ %.0f %.0f %.0f'):format(p.x,p.y,p.z, r.x,r.y,r.z))
                DrawText(0.25, 0.85)
            end
            if Config.AimMarker and IsPlayerFreeAiming(pid) then
                local tc = getTargetCoords()
                local c = Config.AimMarkerColor
                DrawMarker(1, tc.x, tc.y, tc.z - 0.9, 0,0,0, 0,0,0, 1.2,1.2,1.5,
                    c.r, c.g, c.b, 120, false, true, 2, false, nil, nil, false)
            end

            Wait(0)
        elseif (active or committed) and HasPedGotWeapon(ped, weaponHash, false) then
            SetCurrentPedWeapon(ped, weaponHash, true)
            Wait(200)
        else
            awaitingAmmo = false
            wasBusy = false
            if active or propObj then deactivateMortar() end
            Wait(300)
        end
    end
end)

-- By Sscript
RegisterNetEvent('mortier:setAmmo', function(value)
    ammo = value
    hudSetAmmo(value)
end)

-- By Sscript
RegisterNetEvent('mortier:takeHit', function(damage, ragdollTime, canKill)
    local ped = PlayerPedId()
    SetPedToRagdoll(ped, ragdollTime or 2500, ragdollTime or 2500, 0, true, true, false)
    -- ParislifeRP : degats a 0 -> on fait seulement tomber le joueur
    if (tonumber(damage) or 0) <= 0 then return end

    local hp = GetEntityHealth(ped)
    local newHp = hp - (damage or 15)
    if not canKill then
        -- ParislifeRP : dans GTA un joueur est MORT à 100 PV (pas à 0).
        -- L'ancien minimum (1 PV) tuait donc quand même : on garde au moins 101 PV.
        newHp = math.max(newHp, 101)
        -- protégé du feu de l'explosion le temps de se relever (sinon il brûle au sol)
        SetEntityProofs(ped, false, true, false, false, false, false, false, false)
        SetTimeout((ragdollTime or 2500) + 4000, function()
            SetEntityProofs(PlayerPedId(), false, false, false, false, false, false, false, false)
        end)
    end
    SetEntityHealth(ped, newHp)
end)

-- By Sscript
RegisterNetEvent('mortier:activate', function(currentAmmo)
    awaitingAmmo = false
    activateMortar(currentAmmo)
end)

-- By Sscript
RegisterNetEvent('mortier:onEmpty', function()
    ammo = 0
    notify('~r~Le mortier est vide.')
    if (activeProfile.onEmpty or 'remove') == 'remove' then
        removeMortarWeapon()
    end
end)

-- ParislifeRP : commandes /mortier, /mrot, /mpos, /mforce, /mspeed, /mbspeed, /mstop et /mfx
-- supprimées (réglages de développement : /mortier donnait l'arme à n'importe quel joueur).

-- By Sscript
local stopped = false

-- By Sscript
local function onStop(res)
    if res ~= GetCurrentResourceName() or stopped then return end
    stopped = true
    committed = false
    LocalPlayer.state:set('invBusy', false, false)
    local ped = PlayerPedId()
    SetCurrentPedWeapon(ped, GetHashKey('WEAPON_UNARMED'), true)
    for _, w in ipairs(Config.Weapons) do
        local h = GetHashKey(string.upper(w.name))
        if HasPedGotWeapon(ped, h, false) then
            SetPedAmmo(ped, h, 0)
            SetAmmoInClip(ped, h, 0)
            RemoveWeaponFromPed(ped, h)
        end
    end
    if active then deactivateMortar() end
    for serverId in pairs(remoteProps) do removeRemoteProp(serverId) end
end

-- By Sscript
AddEventHandler('onResourceStop', onStop)

-- By Sscript
AddEventHandler('onClientResourceStop', onStop)

-- By Sscript
AddEventHandler('esx:onPlayerDeath', function()
    committed = false
    LocalPlayer.state:set('invBusy', false, false)
    if active then deactivateMortar() end
end)
-- ═══════════════════ By Sscript ═══════════════════

PRLF2_Done('mortier') -- PRLF_Core2 : fichier chargé jusqu'au bout
