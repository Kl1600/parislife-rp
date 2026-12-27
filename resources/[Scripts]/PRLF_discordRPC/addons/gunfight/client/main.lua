Core.RegisterAddon("Gunfight", "client")
local inZoneGF = false

-- ParislifeRP : indique aux autres scripts (ambulance, béquilles) que le joueur est en zone gunfight
local function SetGunfightState(state)
    LocalPlayer.state:set('inGunfight', state == true, true)
    -- Convalescence de l'ambulance (armes bloquées après une mort) : suspendue dans la zone,
    -- elle reprend à la sortie tant que ses 20 minutes ne sont pas écoulées.
    if LocalPlayer.state.removeActions then
        LocalPlayer.state:set('canUseWeapons', state == true, true)
    end
end
local askedServerSide = false
local cantShoot = false
local lastNotif = nil
local lastNotifTime = 0

local zoneGF = {
    open = false,
    infos = {},
    joueurs = 0,
}

local CFG = RyzeConfigGF
local ZONE = CFG.zoneGF
local CENTRE = ZONE.centre
local RAYON = ZONE.rayon
local RAYON_INNER = RAYON / 2 + 2.0
local HAUTEUR = ZONE.hauteur or 15.0
local DIST_OUTER = RAYON * 1.2
local WEAPON_HASH = GetHashKey(ZONE.weapon)
local UNARMED_HASH = GetHashKey("WEAPON_UNARMED")
local ENTER_POS = ZONE.enter
local EXIT_POS = ZONE.exit
local EXIT_HEADING = ZONE.exitHeading
local INVINCIBLE_TIME = ZONE.invincibleTime
local ANTI_SPAM = ZONE.antiSpamGunfight
local RESPAWN_TIME = ZONE.respawnTime
local SPAWN_POINTS = CFG.SpawnPos
local SPAWN_COUNT = #SPAWN_POINTS

-- Distance pré-calculées pour éviter les racines carrées inutiles
local ENTER_POS_XY = vector2(ENTER_POS.x, ENTER_POS.y)
local CENTRE_XY = vector2(CENTRE.x, CENTRE.y)

RegisterCommand(L("gunfight.command"), function()
    if not inZoneGF then
        ESX.ShowNotification("~r~Cette commande permet seulement de quitter la zone gunfight, pas d'y entrer")
        return
    end
    if askedServerSide then
        ESX.ShowNotification(L("gunfight.inZoneMessage"))
        return
    end
    askedServerSide = true
    TriggerServerEvent("Ryze:ZoneGunfight", false)
    TriggerServerEvent("Ryze:removeGunfightWeapon")
end)

-- =====================================================================
--  ParislifeRP : bulle « E » dessinée par le jeu (même design que la zone AFK, accrochée au monde)
-- =====================================================================
local function pillTextWidth(text, scale)
    BeginTextCommandGetWidth('STRING')
    AddTextComponentSubstringPlayerName(text)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    return EndTextCommandGetWidth(true)
end

local function pillText(text, x, y, scale, center)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    SetTextColour(233, 233, 234, 255)
    SetTextCentre(center == true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

-- taille FIXE à l'écran, identique à la bulle de la zone AFK
function DrawPill(x, y, z, key, label)
    local k = 1.0
    local scale, h, padX, keyW, gap = 0.36 * k, 0.034 * k, 0.007 * k, 0.018 * k, 0.006 * k
    local w = padX + keyW + gap + pillTextWidth(label, scale) + padX
    local left = -w / 2
    SetDrawOrigin(x, y, z, 0)
    DrawRect(0.0, 0.0, w, h, 18, 18, 20, 190)
    DrawRect(left + padX + keyW / 2, 0.0, keyW, h - 0.008 * k, 15, 36, 99, 255)
    pillText(key, left + padX + keyW / 2, -0.0125 * k, scale, true)
    pillText(label, left + padX + keyW + gap, -0.0125 * k, scale, false)
    ClearDrawOrigin()
end

-- =====================================================================
--  ParislifeRP : PNJ d'accueil de la zone gunfight
-- =====================================================================
local gfPed

local function SpawnGunfightPed()
    local P = RyzeConfigGF.ped
    if not P or not P.enabled or (gfPed and DoesEntityExist(gfPed)) then return end
    local model = GetHashKey(P.model)
    RequestModel(model)
    local t = GetGameTimer() + 10000
    while not HasModelLoaded(model) and GetGameTimer() < t do Wait(50) end
    if not HasModelLoaded(model) then return end
    local c = P.coords
    gfPed = CreatePed(4, model, c.x, c.y, c.z - 1.0, c.w, false, true)
    SetModelAsNoLongerNeeded(model)
    SetEntityHeading(gfPed, c.w)
    FreezeEntityPosition(gfPed, true)
    SetEntityInvincible(gfPed, true)
    SetBlockingOfNonTemporaryEvents(gfPed, true)
    SetPedCanRagdoll(gfPed, false)
    SetPedFleeAttributes(gfPed, 0, false)
    SetPedCanBeTargetted(gfPed, false)
    -- arme dans les mains
    if P.weapon then
        local w = GetHashKey(P.weapon)
        GiveWeaponToPed(gfPed, w, 0, false, true)
        SetCurrentPedWeapon(gfPed, w, true)
        SetPedCanSwitchWeapon(gfPed, false)
        SetPedDropsWeaponsWhenDead(gfPed, false)
    end
    if P.anim and P.anim.dict then
        RequestAnimDict(P.anim.dict)
        local ta = GetGameTimer() + 5000
        while not HasAnimDictLoaded(P.anim.dict) and GetGameTimer() < ta do Wait(50) end
        if HasAnimDictLoaded(P.anim.dict) then
            TaskPlayAnim(gfPed, P.anim.dict, P.anim.name, 8.0, -8.0, -1, 1, 0.0, false, false, false)
        end
    end
end

CreateThread(function()
    local P = RyzeConfigGF.ped
    if not P or not P.enabled then return end
    while true do
        local near = #(GetEntityCoords(PlayerPedId()) - vector3(P.coords.x, P.coords.y, P.coords.z)) < 120.0
        if near then
            if not gfPed or not DoesEntityExist(gfPed) then SpawnGunfightPed() end
        elseif gfPed and DoesEntityExist(gfPed) then
            DeleteEntity(gfPed); gfPed = nil
        end
        Wait(2000)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and gfPed and DoesEntityExist(gfPed) then DeleteEntity(gfPed) end
end)

function DrawText3D(coords, text, size, font)
    local vector = type(coords) == "vector3" and coords or vec(coords.x, coords.y, coords.z)

    local camCoords = GetFinalRenderedCamCoord()
    local distance = #(vector - camCoords)

    size = size or 1
    font = font or 0

    local scale = (size / distance) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    scale = scale * fov

    SetTextScale(0.0, 0.55 * scale)
    SetTextFont(font)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    BeginTextCommandDisplayText("STRING")
    SetTextCentre(true)
    AddTextComponentSubstringPlayerName(text)
    SetDrawOrigin(vector.xyz, 0)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local posXY = vector2(pos.x, pos.y)

        local distToEnter = #(posXY - ENTER_POS_XY)
        local distToZone = #(posXY - CENTRE_XY)
        local inHeight = math.abs(pos.z - CENTRE.z) <= HAUTEUR
        local nearZone = distToZone <= DIST_OUTER and inHeight

        if distToEnter < 20.0 then
            -- ParislifeRP : bulle « E Zone Gunfight » au-dessus de la PNJ (dessinée par le jeu : ne bouge pas)
            local P = RyzeConfigGF.ped
            DrawPill(ENTER_POS.x, ENTER_POS.y, ENTER_POS.z + ((P and P.promptHeight) or 1.15), 'E', 'Zone Gunfight')

            if distToEnter < 2.0 then
                if IsDisabledControlJustPressed(0, 38) then
                    TriggerServerEvent("Ryze:ZoneGunfight", true)
                end
            end
        end

        if nearZone then
            DrawMarker(1, CENTRE, 0, 0, 0, 0, 0, 0, RAYON, RAYON, RAYON, 255, 0, 0, 100, false, false, false, false, false, false, false)

            local insideZone = distToZone <= RAYON_INNER and inHeight

            if insideZone and not inZoneGF then
                inZoneGF = true
                SetGunfightState(true)
                print("^3Joueur entre dans la zone GF^0")
                if not askedServerSide then
                    TriggerServerEvent("Ryze:ZoneGunfight", true)
                end
                TriggerServerEvent("Ryze:giveGunfightWeapon")
                Wait(500)
                ped = PlayerPedId()
                GiveWeaponToPed(ped, WEAPON_HASH, 250, false, true)
                SetCurrentPedWeapon(ped, WEAPON_HASH, true)
                if IsPedSittingInAnyVehicle(ped) then
                    DeleteVehicle(GetVehiclePedIsIn(ped))
                    ESX.ShowNotification(L("gunfight.vehicleDelete"))
                end
            elseif not insideZone and inZoneGF then
                inZoneGF = false
                SetGunfightState(false)
                print("^3Joueur sort de la zone GF^0")
                if not askedServerSide then
                    TriggerServerEvent("Ryze:ZoneGunfight", false)
                end
                TriggerServerEvent("Ryze:removeGunfightWeapon")
                RemoveWeaponFromPed(ped, WEAPON_HASH)
                SetCurrentPedWeapon(ped, UNARMED_HASH, true)
                SetPedInfiniteAmmoClip(ped, false)
            end

            Wait(1)
        else
            if inZoneGF then
                inZoneGF = false
                SetGunfightState(false)
                print("^3Joueur sort de la zone GF (hors portee)^0")
                if not askedServerSide then
                    TriggerServerEvent("Ryze:ZoneGunfight", false)
                end
                TriggerServerEvent("Ryze:removeGunfightWeapon")
                RemoveWeaponFromPed(ped, WEAPON_HASH)
                SetCurrentPedWeapon(ped, UNARMED_HASH, true)
                SetPedInfiniteAmmoClip(ped, false)
            end

            if distToEnter < 20.0 then
                Wait(1)
            elseif distToZone < 50.0 or distToEnter < 50.0 then
                Wait(100)
            elseif distToZone < 200.0 or distToEnter < 200.0 then
                Wait(500)
            else
                Wait(3000)
            end
        end
    end
end)

-- ============ SPAWN / RESPAWN ============
local function GetRandomSpawnPoint()
    local sp = SPAWN_POINTS[math.random(1, SPAWN_COUNT)]
    return sp.pos, sp.heading
end

local function ResetAntiSpam()
    CreateThread(function()
        Wait(ANTI_SPAM)
        askedServerSide = false
    end)
end

local function BlockShooting()
    CreateThread(function()
        while cantShoot do
            local ped = PlayerPedId()
            SetEntityAlpha(ped, 150, false)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 257, true)
            DisableControlAction(0, 263, true)
            DisableControlAction(0, 264, true)
            Wait(0)
        end
        ResetEntityAlpha(PlayerPedId())
    end)
end

local function SpawnInGF()
    local ped = PlayerPedId()
    SetPedInfiniteAmmoClip(ped, true)
    cantShoot = true
    BlockShooting()

    local pos, heading = GetRandomSpawnPoint()
    SetEntityCoords(ped, pos, heading)
    SetEntityInvincible(ped, true)
    SetEntityAlpha(ped, 150, false)

    Wait(INVINCIBLE_TIME)
    cantShoot = false
    ResetEntityAlpha(ped)
    SetEntityInvincible(ped, false)
end

local function RespawnPed(ped, coords)
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false, true)
    NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, coords.heading or 0.0, true, false)
    ClearPedBloodDamage(ped)
    SetEntityHealth(ped, 200)
    SetPlayerInvincible(ped, false)

    SpawnInGF()

    CreateThread(function()
        local timeout = GetGameTimer() + 800
        while (not IsPedHuman(ped) or not DoesEntityExist(ped) or IsPedFatallyInjured(ped)) and GetGameTimer() < timeout do
            Wait(0)
        end
        if not inZoneGF then return end
        GiveWeaponToPed(ped, WEAPON_HASH, 250, false, true)
        SetPedInfiniteAmmoClip(ped, true)
        SetCurrentPedWeapon(ped, WEAPON_HASH, true)
        Wait(50)
        SetCurrentPedWeapon(ped, WEAPON_HASH, true)
    end)
end

-- ============ EVENTS ============
RegisterNetEvent("Ryze:enterexitGFZone")
AddEventHandler("Ryze:enterexitGFZone", function(state)
    local ped = PlayerPedId()
    ResetAntiSpam()
    if state then
        print("^2Entree en zone GF confirmee par le serveur^0")
        SpawnInGF()
    else
        print("^1Sortie de zone GF confirmee par le serveur^0")
        SetPedInfiniteAmmoClip(ped, false)
        SetCurrentPedWeapon(ped, UNARMED_HASH, true)
        SetEntityCoords(ped, EXIT_POS, EXIT_HEADING)
    end
end)

RegisterNetEvent("Ryze:revivePlayerGF")
AddEventHandler("Ryze:revivePlayerGF", function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)

    CreateThread(function()
        TriggerEvent("wasabi_ambulance:revivePlayer")
        ESX.SetPlayerData("lastPosition", { x = coords.x, y = coords.y, z = coords.z })
        TriggerServerEvent("esx:updateLastPosition", { x = coords.x, y = coords.y, z = coords.z })
        RespawnPed(ped, { x = coords.x, y = coords.y, z = coords.z })
    end)
end)

RegisterNetEvent("Ryze:showGFNotif")
AddEventHandler("Ryze:showGFNotif", function(msg)
    local now = GetGameTimer()
    if lastNotif == msg and (now - lastNotifTime) < 1000 then return end
    lastNotif = msg
    lastNotifTime = now
    ESX.ShowNotification(msg)
end)

RegisterNetEvent("Ryze:ShowBigMessage")
AddEventHandler("Ryze:ShowBigMessage", function(title, subtitle)
    ClearPrints()
    ClearBrief()
    ClearAllHelpMessages()

    local COLOR_MAP = {
        ["~g~"] = { 50, 255, 50 },
        ["~r~"] = { 255, 50, 50 },
        ["~b~"] = { 50, 150, 255 },
    }

    local subtitleClean = subtitle
    local r, g, b = 255, 255, 255

    for tag, color in pairs(COLOR_MAP) do
        if subtitle:find(tag, 1, true) then
            subtitleClean = subtitle:gsub(tag, "")
            r, g, b = color[1], color[2], color[3]
            break
        end
    end

    local endTime = GetGameTimer() + 3500
    while GetGameTimer() < endTime do
        DrawRect(0.5, 0.45, 1.0, 0.14, 0, 0, 0, 180)

        SetTextFont(7)
        SetTextProportional(1)
        SetTextScale(1.6, 1.6)
        SetTextColour(255, 255, 255, 255)
        SetTextCentre(true)
        SetTextEntry("STRING")
        AddTextComponentString(string.lower(title))
        DrawText(0.5, 0.4)

        SetTextFont(4)
        SetTextScale(0.7, 0.7)
        SetTextColour(r, g, b, 255)
        SetTextCentre(true)
        SetTextEntry("STRING")
        AddTextComponentString(subtitleClean)
        DrawText(0.5, 0.47)

        Wait(0)
    end
end)

RegisterNetEvent("Ryze:healPlayer")
AddEventHandler("Ryze:healPlayer", function()
    SetEntityHealth(PlayerPedId(), 200)
end)