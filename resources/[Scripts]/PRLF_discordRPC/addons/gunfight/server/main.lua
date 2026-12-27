Core.RegisterAddon("Gunfight", "server")

local PREFIX = "^5[Gunfight]^0"
local function Log(msg)
    print(("%s %s"):format(PREFIX, msg))
end

ZoneGF = {}
local lastKill = {}
local KILL_COOLDOWN = 1500

local CFG = RyzeConfigGF
local ZONE = CFG.zoneGF
local WEAPON = ZONE.weapon or "weapon_pistol_mk2"
local REWARD = ZONE.reward
local RESPAWN_TIME = ZONE.respawnTime

Log("^2Addon charge avec succes^0")

local function safeRPName(xPlayer)
    local first, last = "", ""
    if xPlayer.get then
        first = xPlayer.get("firstName") or xPlayer.get("firstname") or ""
        last = xPlayer.get("lastName") or xPlayer.get("lastname") or ""
    elseif xPlayer.getFirstName and xPlayer.getLastName then
        first = xPlayer.getFirstName() or ""
        last = xPlayer.getLastName() or ""
    elseif xPlayer.variables then
        first = xPlayer.variables.firstName or xPlayer.variables.firstname or ""
        last = xPlayer.variables.lastName or xPlayer.variables.lastname or ""
    end
    if type(first) ~= "string" then first = tostring(first) end
    if type(last) ~= "string" then last = tostring(last) end
    local rp = (first .. " " .. last):gsub("^%s*(.-)%s*$", "%1")
    if rp == "" then rp = xPlayer.getName() end
    return rp
end

local function buildPlayerEntry(xPlayer, dbResult)
    local rpName = safeRPName(xPlayer)
    return {
        inZone = false,
        kill = dbResult and dbResult.kills or 0,
        mort = dbResult and dbResult.deaths or 0,
        sessionKill = 0,
        name = xPlayer.getName(),
        rpName = rpName,
        kd = dbResult and dbResult.kd or 0.0,
    }
end

local function savePlayerStats(identifier, data)
    if not data then return end
    MySQL.update("UPDATE ryze_zone_gf_stats SET kills = ?, deaths = ?, kd = ? WHERE identifier = ?", {
        data.kill or 0,
        data.mort or 0,
        data.kd or 0.0,
        identifier,
    })
end

local function calcKD(kills, deaths)
    return kills / math.max(1, deaths)
end

local function cleanupKillCache()
    local now = GetGameTimer()
    local threshold = 30000
    for key, time in pairs(lastKill) do
        if (now - time) > threshold then
            lastKill[key] = nil
        end
    end
end

CreateThread(function()
    while true do
        Wait(60000)
        cleanupKillCache()
    end
end)

AddEventHandler("playerDropped", function()
    local src = source

    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local id = xPlayer.getIdentifier()
    if ZoneGF[id] then
        savePlayerStats(id, ZoneGF[id])
        Log(("^3Stats sauvegardees pour %s (ID %d) a la deconnexion^0"):format(ZoneGF[id].name or "?", src))
        ZoneGF[id] = nil
    end
end)

AddEventHandler("esx:playerLoaded", function(playerId, xPlayer)
    local identifier = xPlayer.getIdentifier()

    MySQL.single("SELECT * FROM ryze_zone_gf_stats WHERE identifier = ?", { identifier }, function(result)
        ZoneGF[identifier] = buildPlayerEntry(xPlayer, result)

        if not result then
            MySQL.insert(
                "INSERT INTO ryze_zone_gf_stats (identifier, name, rpName, kills, deaths, kd) VALUES (?, ?, ?, 0, 0, 0.0)",
                { identifier, xPlayer.getName(), safeRPName(xPlayer) }
            )
            Log(("^2Nouveau joueur enregistre : %s^0"):format(xPlayer.getName()))
        else
            Log(("^2Stats chargees pour %s (K:%d D:%d)^0"):format(xPlayer.getName(), result.kills or 0, result.deaths or 0))
        end
    end)
end)

RegisterNetEvent("Ryze:ZoneGunfight")
AddEventHandler("Ryze:ZoneGunfight", function(state)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    if state then
        local ped = GetPlayerPed(src)
        local pos = GetEntityCoords(ped)
        local distance = #(pos - RyzeConfigGF.zoneGF.enter)

        print(pos, distance)
        if distance > 20.0 then
            Log(("^1[AntiCheat] %s (ID %d) a tente d'entrer en zone GF de trop loin !^0"):format(xPlayer.getName(), src))
            return
        end
    end

    local id = xPlayer.getIdentifier()
    local rpName = safeRPName(xPlayer)

    if state then
        if not ZoneGF[id] then
            ZoneGF[id] = {
                inZone = true,
                kill = 0,
                mort = 0,
                sessionKill = 0,
                name = xPlayer.getName(),
                rpName = rpName,
                kd = 0.0,
                id = src,
            }
        else
            ZoneGF[id].inZone = true
            ZoneGF[id].sessionKill = 0
            ZoneGF[id].rpName = rpName
            ZoneGF[id].id = src
        end

        TriggerClientEvent("Ryze:enterexitGFZone", src, true)
        TriggerClientEvent("Ryze:ShowBigMessage", src, "ZONE GUNFIGHT", "~g~Vous êtes entré en zone GF")
        Log(("^2%s (ID %d) entre en zone GF^0"):format(rpName, src))
    else
        if ZoneGF[id] then
            ZoneGF[id].inZone = false
            if (ZoneGF[id].sessionKill or 0) >= 15 then
                TriggerClientEvent("Ryze:healPlayer", src)
            end
            MySQL.update(
                "UPDATE ryze_zone_gf_stats SET kills = ?, deaths = ?, kd = ?, rpName = ?, name = ? WHERE identifier = ?",
                {
                    ZoneGF[id].kill or 0,
                    ZoneGF[id].mort or 0,
                    ZoneGF[id].kd or 0.0,
                    ZoneGF[id].rpName or "",
                    xPlayer.getName(),
                    id,
                }
            )
        end
        TriggerClientEvent("Ryze:enterexitGFZone", src, false)
        TriggerClientEvent("Ryze:ShowBigMessage", src, "ZONE GUNFIGHT", "~r~Vous êtes sorti de la zone GF")
        Log(("^1%s (ID %d) sort de la zone GF^0"):format(rpName, src))
    end
end)

ESX.RegisterServerCallback("Ryze:getZoneGFInfos", function(source, cb)
    cb(ZoneGF)
end)

RegisterNetEvent("Ryze:giveGunfightWeapon")
AddEventHandler("Ryze:giveGunfightWeapon", function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local id = xPlayer.getIdentifier()
    if not ZoneGF[id] or not ZoneGF[id].inZone then
        Log(("^1[AntiCheat] %s (ID %d) a tente de se give une arme GF hors zone !^0"):format(xPlayer.getName(), src))
        return
    end

    if not xPlayer.hasWeapon(WEAPON) then
        xPlayer.addWeapon(WEAPON, 250)
    else
        xPlayer.addWeaponAmmo(WEAPON, 250)
    end
    TriggerClientEvent('prlf_discordrpc:notify', xPlayer.source, "Bienvenue dans la zone GF.")
end)

RegisterNetEvent("Ryze:removeGunfightWeapon")
AddEventHandler("Ryze:removeGunfightWeapon", function()
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    if xPlayer.hasWeapon(WEAPON) then
        xPlayer.removeWeapon(WEAPON)
        TriggerClientEvent('prlf_discordrpc:notify', xPlayer.source, "A bientot.")
    end
end)

RegisterServerEvent("esx:onPlayerDeath")
AddEventHandler("esx:onPlayerDeath", function(data)
    local src = source
    data.victim = src
    if not data.killedByPlayer then data.killedByPlayer = src end

    local xVictim = ESX.GetPlayerFromId(data.victim)
    local xKiller = ESX.GetPlayerFromId(data.killerServerId)
    if not xVictim or not xKiller then return end

    local now = GetGameTimer()
    local key = ("%d_%d"):format(data.killerServerId, data.victim)
    if lastKill[key] and (now - lastKill[key]) < KILL_COOLDOWN then return end
    lastKill[key] = now

    local vId = xVictim.getIdentifier()
    local kId = xKiller.getIdentifier()

    if not ZoneGF[vId] or not ZoneGF[vId].inZone then return end
    if not ZoneGF[kId] or not ZoneGF[kId].inZone then return end

    local isSelfKill = data.victim == data.killedByPlayer

    if not isSelfKill then
        local vData = ZoneGF[vId]
        local kData = ZoneGF[kId]

        vData.mort = (vData.mort or 0) + 1
        vData.kd = calcKD(vData.kill or 0, vData.mort)

        kData.kill = (kData.kill or 0) + 1
        kData.sessionKill = (kData.sessionKill or 0) + 1
        kData.kd = calcKD(kData.kill, kData.mort or 0)

        TriggerClientEvent("Ryze:showGFNotif", data.victim, L("gunfight.deathNotification"):format(xKiller.getName()))
        TriggerClientEvent("Ryze:showGFNotif", data.killerServerId, L("gunfight.killNotification"):format(xVictim.getName()))

        xKiller.addMoney(REWARD)

        savePlayerStats(kId, kData)
        savePlayerStats(vId, vData)

        Log(("^6Kill: %s -> %s (K:%d D:%d | K:%d D:%d)^0"):format(
            kData.name or "?", vData.name or "?",
            kData.kill, kData.mort or 0,
            vData.kill or 0, vData.mort
        ))
    end

    Wait(RESPAWN_TIME)
    TriggerClientEvent("Ryze:revivePlayerGF", data.victim)
    Wait(500)
    TriggerClientEvent("esx_ambulancejob:revive", data.victim)
end)
