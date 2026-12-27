-- =====================================================================
--  LGCOUGAR : grenade lacrymogène à sous-munitions (NON MORTELLE)
--
--  1. le tireur suit SA grenade (objet w_ex_grenadesmoke) jusqu'à l'impact
--  2. à l'impact il envoie la position au serveur
--  3. le serveur envoie à tout le monde : nuage central + 2 à 3 cartouches
--  4. chaque client affiche la fumée et applique les effets s'il est dedans
--     (toux, vision trouble, pas de sprint, aucun dégât de gaz)
--
--  Ne dépend PAS de l'événement d'explosion (souvent bloqué par les anticheats).
-- =====================================================================

local DEBUG = false             -- true = messages console F8 + commande /testgaz (pour tester)

local WEAPON = GetHashKey('WEAPON_LGCOUGAR')
local PROJECTILE_MODEL = GetHashKey('w_ex_grenadesmoke')
local RADIUS = 6.0              -- rayon d'un nuage (m)
local LINGER = 3000             -- ms : effets qui restent un peu après être sorti
local COUGH_EVERY = { 2200, 4000 } -- ms entre deux quintes de toux
local COUGH_VOLUME = 0.6       -- volume de sa propre toux (0 à 1)
local COUGH_HEAR_RANGE = 15.0  -- m : distance à laquelle on entend les autres tousser

-- dégâts considérés comme « gaz » (annulés dans la zone)
local GAS_WEAPONS = {
    [WEAPON] = true,
    [GetHashKey('WEAPON_SMOKEGRENADE')] = true,
    [GetHashKey('WEAPON_BZGAS')] = true,
    [GetHashKey('WEAPON_EXPLOSION')] = true,
    [0] = true,
}

local function dbg(...) if DEBUG then print('[lgcougar]', ...) end end

local zones = {}
local affected = false
local lastInside = 0
local nextCough = 0
local lastHealth = nil
local otherHitAt = 0
local gasHitAt = -100000     -- dernier dégât reçu du gaz (déclenche aussi les effets)
local frameHealth = nil      -- vie mémorisée à chaque frame (pour annuler un dégât de gaz)
local prevFrameHealth = nil  -- vie de la frame d'avant (au cas où le dégât est déjà compté)
local GAS_HIT_LINGER = 2500  -- ms d'effets après le dernier dégât de gaz


-- ---------------------------------------------------------------------
--  1-2. Le tireur suit sa grenade jusqu'à l'impact
-- ---------------------------------------------------------------------
local tracked = {}
local LastHeld = 0

local BURST_AFTER = 1000   -- ms max entre le tir et l'éclatement des cartouches

local function TrackProjectile(proj)
    dbg('projectile suivi', proj)
    local lastPos = GetEntityCoords(proj)
    local start = GetGameTimer()
    local deadline = start + BURST_AFTER
    Wait(0)
    -- éclatement au plus tard 1 s après le tir (ou avant si la grenade touche quelque chose)
    while DoesEntityExist(proj) and GetGameTimer() < deadline do
        local pos = GetEntityCoords(proj)
        local settled = (GetGameTimer() - start) > 150 and #(pos - lastPos) < 0.02
        if HasEntityCollidedWithAnything(proj) or settled then
            lastPos = pos
            break
        end
        lastPos = pos
        Wait(0)
    end

    dbg('eclatement', lastPos)
    TriggerServerEvent('laxi_lgcougar:burst', lastPos.x, lastPos.y, lastPos.z)

    -- la grenade a éclaté : on la retire (pas de 2e fumée 5 s plus tard)
    if DoesEntityExist(proj) and (not NetworkGetEntityIsNetworked(proj) or NetworkHasControlOfEntity(proj)) then
        SetEntityAsMissionEntity(proj, true, true)
        DeleteEntity(proj)
    end
    SetTimeout(15000, function() tracked[proj] = nil end)
end

-- Tant que le joueur tient le cougar : on repère les grenades qui lui appartiennent
-- (ne dépend ni des munitions ni de l'inventaire)
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local holding = GetSelectedPedWeapon(ped) == WEAPON
        if holding or (GetGameTimer() - LastHeld) < 1500 then
            if holding then LastHeld = GetGameTimer() end
            local myId = PlayerId()
            local myCoords = GetEntityCoords(ped)
            for _, obj in ipairs(GetGamePool('CObject')) do
                if not tracked[obj] and GetEntityModel(obj) == PROJECTILE_MODEL
                    and #(GetEntityCoords(obj) - myCoords) < 60.0
                    and (not NetworkGetEntityIsNetworked(obj) or NetworkGetEntityOwner(obj) == myId) then
                    tracked[obj] = true
                    dbg('tir detecte')
                    CreateThread(function() TrackProjectile(obj) end)
                end
            end
            -- diagnostic : si le jeu voit un tir, on liste les objets proches
            if DEBUG and holding and IsPedShooting(ped) then
                SetTimeout(300, function()
                    local c = GetEntityCoords(PlayerPedId())
                    for _, obj in ipairs(GetGamePool('CObject')) do
                        if #(GetEntityCoords(obj) - c) < 25.0 then
                            dbg('objet proche apres tir : modele=' .. GetEntityModel(obj) .. ' proprio=' .. NetworkGetEntityOwner(obj))
                        end
                    end
                end)
            end
            Wait(50)
        else
            Wait(400)
        end
    end
end)

-- ---------------------------------------------------------------------
--  3. Nuages reçus du serveur : fumée + zone
-- ---------------------------------------------------------------------
local function LoadPtfx(asset)
    RequestNamedPtfxAsset(asset)
    local t = GetGameTimer() + 3000
    while not HasNamedPtfxAssetLoaded(asset) and GetGameTimer() < t do Wait(10) end
    return HasNamedPtfxAssetLoaded(asset)
end

local function GroundZ(x, y, z)
    local found, gz = GetGroundZFor_3dCoord(x, y, z + 3.0, false)
    if found and math.abs(gz - z) < 6.0 then return gz end
    return z
end

RegisterNetEvent('laxi_lgcougar:cloud', function(x, y, z, duration, delay)
    SetTimeout(delay or 0, function()
        local pos = vector3(x, y, GroundZ(x, y, z))
        local zone = { pos = pos, expires = GetGameTimer() + (duration or 25000) }
        zones[#zones + 1] = zone

        -- fumée affichée localement (pas d'explosion réseau)
        local myCoords = GetEntityCoords(PlayerPedId())
        if #(myCoords - pos) < 250.0 and LoadPtfx('core') then
            -- petit « pop » de la cartouche
            UseParticleFxAssetNextCall('core')
            StartParticleFxNonLoopedAtCoord('exp_grd_flare', pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 0.6, false, false, false)
            UseParticleFxAssetNextCall('core')
            local fx = StartParticleFxLoopedAtCoord('exp_grd_bzgas_smoke', pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 1.6, false, false, false, false)
            SetTimeout(duration or 25000, function()
                if fx then StopParticleFxLooped(fx, false) end
            end)
        end
        dbg('nuage', pos)
    end)
end)

-- ---------------------------------------------------------------------
--  4. Effets + protection
-- ---------------------------------------------------------------------
local function LoadDict(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local t = GetGameTimer() + 2000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(10) end
    return HasAnimDictLoaded(dict)
end

local function Cough(ped)
    if IsPedInAnyVehicle(ped, false) or IsPedRagdoll(ped) or IsEntityDead(ped) then return end
    if LoadDict('timetable@gardener@smoking_joint') then
        -- haut du corps seulement : le joueur peut continuer à marcher
        TaskPlayAnim(ped, 'timetable@gardener@smoking_joint', 'idle_cough', 8.0, -8.0, 2200, 48, 0.0, false, false, false)
    end
    -- son de toux : pour soi + envoyé aux joueurs proches
    SendNUIMessage({ action = 'lgcougar:cough', volume = COUGH_VOLUME })
    TriggerServerEvent('laxi_lgcougar:cough')
end

-- toux d'un autre joueur proche : plus il est loin, moins on l'entend
RegisterNetEvent('laxi_lgcougar:hearCough', function(x, y, z)
    local dist = #(GetEntityCoords(PlayerPedId()) - vector3(x, y, z))
    if dist > COUGH_HEAR_RANGE then return end
    local vol = COUGH_VOLUME * (1.0 - dist / COUGH_HEAR_RANGE)
    if vol > 0.03 then SendNUIMessage({ action = 'lgcougar:cough', volume = vol }) end
end)

local function StartEffects()
    affected = true
    lastHealth = GetEntityHealth(PlayerPedId())
    SetTimecycleModifier('hud_def_blur')
    SetTimecycleModifierStrength(1.0)
    TriggerScreenblurFadeIn(800)
    ShakeGameplayCam('DRUNK_SHAKE', 0.8)
    dbg('effets ON')
end

local function StopEffects()
    affected = false
    lastHealth = nil
    ClearTimecycleModifier()
    TriggerScreenblurFadeOut(2000)
    StopGameplayCamShaking(false)
    dbg('effets OFF')
end

-- Dégâts du cougar / du gaz annulés tout de suite (balles / coups restent actifs)
-- et ils déclenchent la toux + vision trouble, même sans zone connue
AddEventHandler('gameEventTriggered', function(name, args)
    if name ~= 'CEventNetworkEntityDamage' then return end
    local ped = PlayerPedId()
    if args[1] ~= ped then return end
    local weaponHash = args[7]
    if GAS_WEAPONS[weaponHash] and (weaponHash ~= 0 or affected) then
        gasHitAt = GetGameTimer()
        local before = math.max(frameHealth or 0, prevFrameHealth or 0, lastHealth or 0)
        if before <= 0 then before = nil end
        if before and GetEntityHealth(ped) < before then
            if IsEntityDead(ped) then
                -- ne devrait pas arriver, mais au cas où : on le relève
                local c = GetEntityCoords(ped)
                NetworkResurrectLocalPlayer(c.x, c.y, c.z, GetEntityHeading(ped), true, false)
                ped = PlayerPedId()
            end
            SetEntityHealth(ped, before)
        end
        dbg('degat gaz annule', weaponHash)
    else
        otherHitAt = GetGameTimer()
    end
end)

-- vie mémorisée à chaque frame (sert à annuler précisément un dégât de gaz)
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        if not IsEntityDead(ped) then prevFrameHealth = frameHealth; frameHealth = GetEntityHealth(ped) end
        Wait(0)
    end
end)

CreateThread(function()
    while true do
        local now = GetGameTimer()

        for i = #zones, 1, -1 do
            if zones[i].expires <= now then table.remove(zones, i) end
        end

        if #zones == 0 and not affected and (now - gasHitAt) > GAS_HIT_LINGER then
            Wait(100)
        else
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local inside = false
            for _, zone in ipairs(zones) do
                if #(coords - zone.pos) <= RADIUS then inside = true break end
            end
            if (now - gasHitAt) < GAS_HIT_LINGER then inside = true end
            if inside then lastInside = now end

            local shouldBeAffected = inside or (affected and (now - lastInside) < LINGER)

            if shouldBeAffected and not affected then
                StartEffects()
                nextCough = now + 500
            elseif not shouldBeAffected and affected then
                StopEffects()
            end

            if affected then
                -- filet de sécurité : toute perte de vie qui n'est pas une balle / un coup est annulée
                local hp = GetEntityHealth(ped)
                if lastHealth and hp < lastHealth and (now - otherHitAt) > 300 and not IsEntityDead(ped) then
                    SetEntityHealth(ped, lastHealth)
                    hp = lastHealth
                end
                lastHealth = hp

                DisableControlAction(0, 21, true) -- pas de sprint dans le gaz
                if now >= nextCough then
                    Cough(ped)
                    nextCough = now + math.random(COUGH_EVERY[1], COUGH_EVERY[2])
                end
                Wait(0)
            else
                Wait(250)
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and affected then StopEffects() end
end)

-- Test sans tirer : /testgaz crée un nuage à tes pieds (à retirer en prod si tu veux)
RegisterCommand('testgaz', function()
    if not DEBUG then return end
    local c = GetEntityCoords(PlayerPedId())
    TriggerEvent('laxi_lgcougar:cloud', c.x, c.y, c.z, 15000, 0)
end, false)
