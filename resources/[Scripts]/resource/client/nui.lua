local uiOpen = false
local groupsData = {}
local function setNuiOpen(state)
    uiOpen = state
    SetNuiFocus(state, state)
    SendNUIMessage({ type = "ui:setOpen", value = state })

    if state then
        TriggerServerEvent("groups:requestAll")
        TriggerServerEvent("player:requestInfo")
        TriggerServerEvent("territories:requestCooldowns")
    end
end

function CheckCanOpenNui()
    local job2Player = ESX.GetPlayerData()[Config.SelectedJob]
    for k, v in pairs(Config.BlacklistJob2) do
        if job2Player.name == v then
            IllegalNotify("Erreur: Vous n’êtes rattaché à aucun groupe.")
            return false
        end
    end

    return true
end

RegisterCommand(Config.CommandeName or "gangui", function()
    if CheckCanOpenNui() then
        setNuiOpen(not uiOpen)
    end
end, false)

-- Raccourci clavier F7 : ouvre/ferme le menu, comme /illegal
RegisterKeyMapping(Config.CommandeName or "gangui", "Ouvrir le Menu Illégal", "keyboard", "F7")


RegisterNetEvent(Config.SetJobTrigger, function(a, b, c)
    ESX.PlayerData = ESX.GetPlayerData()
    TriggerServerEvent("ryze:testChangement", a, b, c)
end)

RegisterNetEvent("groups:receiveAll", function(groups, myGroupId)
    groupsData = groups
    SendNUIMessage({
        type = "groups:set",
        groups = groups,
        myGroupId = myGroupId
    })
end)

RegisterNetEvent("player:receiveInfo", function(info)
    SendNUIMessage({ type = "player:set", info = info })
end)

RegisterNetEvent("territories:receiveCooldowns", function(cooldowns)
    SendNUIMessage({ type = "territories:cooldowns", cooldowns = cooldowns })
end)

-- ===================== Statut des points de blanchiment (esx_labo) =====================
-- Ce script écoute directement l'event que esx_labo diffuse déjà à tous les
-- clients quand un point est démantelé (aucune modif nécessaire côté esx_labo
-- pour cette partie, les events FiveM sont partagés entre resources).
-- Mapping : l'ordre des points dans DrugsHandler.Blanchissement (esx_labo)
-- correspond à "blanchiment_1", "blanchiment_2", etc. dans ce menu.
RegisterNetEvent("ryze:blanchiment:setDismantled", function(pointIndex, durationSec)
    local hours = math.ceil((durationSec or 0) / 3600)
    SendNUIMessage({
        type = "blanchiment:dismantled",
        pointId = "blanchiment_" .. tostring(pointIndex),
        durationSec = durationSec
    })
    SendNUIMessage({
        type = "notification:show",
        message = ("⚠ Un point de blanchiment a été démantelé par les forces de l'ordre (indisponible %dh)"):format(hours),
        variant = "danger"
    })
end)

RegisterNuiCallback("ui:close", function(data, cb)
    setNuiOpen(false)
    cb({ success = true })
end)

RegisterNuiCallback("territories/assign", function(data, cb)
    setNuiOpen(false)

    if not data or not data.territoryId or not data.groupId then
        IllegalNotify("Erreur: données invalides")
        cb(false)
        return
    end

    if not ESX.PlayerData or not ESX.PlayerData[Config.SelectedJob] then
        ESX.PlayerData = ESX.GetPlayerData()
    end

    if ESX.PlayerData[Config.SelectedJob].grade_name ~= "boss" then
        IllegalNotify("Erreur: tu n'es pas le boss de ton groupe.")
        cb(false)
        return
    end

    TriggerServerEvent("territories:tryAssign", data)
    cb(true)
end)


RegisterNuiCallback("territories/drop", function(data, cb)
    setNuiOpen(false)
    local src = source
    if not data or not data.territoryId or not data.groupId then
        cb(false)
        return
    end

    local targetServerId = GetClosestPlayer(3.0) -- 3m max
    if not targetServerId then
        cb(false)
        return
    end

    local territoryId = tostring(data.territoryId or "")
    local groupId     = tonumber(data.groupId) -- optionnel côté serveur

    if territoryId == "" then
        cb(false)
        return
    end

    TriggerServerEvent("territories:transfer:request", {
        territoryId = territoryId,
        target = targetServerId
    })

    cb(true)
end)

RegisterNuiCallback("territories/waypoint", function(data, cb)
    local territoryId = data and data.territoryId
    if not territoryId then
        cb(false)
        return
    end

    for _, p in ipairs(Config.Points or {}) do
        if p.id == territoryId then
            SetNewWaypoint(p.coords.x, p.coords.y)
            IllegalNotify(("📍 GPS activé : ~b~%s"):format(p.name))
            cb(true)
            return
        end
    end

    IllegalNotify("Erreur: point introuvable.")
    cb(false)
end)

-- GPS pour l'onglet "Informations" : coordonnées brutes fournies directement
-- par le NUI (points venant d'autres scripts, ex: esx_labo pour le blanchiment).
RegisterNuiCallback("informations/waypoint", function(data, cb)
    local x, y = data and data.x, data and data.y
    if not x or not y then
        cb(false)
        return
    end

    SetNewWaypoint(x, y)
    IllegalNotify(("📍 GPS activé : ~b~%s"):format(data.label or "Point d'intérêt"))
    cb(true)
end)

-- =====================================================================
--  ParislifeRP : onglet « Mes missions » (gain, temps restant, bouton « Braquer »)
--  Les données viennent de PRLF_discordRPC (cooldowns de chaque script illégal)
-- =====================================================================
RegisterNuiCallback("missions:mine", function(_, cb)
    if GetResourceState("PRLF_discordRPC") ~= "started" then
        cb({ missions = {} })
        return
    end
    local ok, res = pcall(function() return lib.callback.await("prlf:missions:get", false) end)
    res = ok and type(res) == "table" and res or {}
    cb({ missions = res.list or {}, challenge = res.challenge })
end)

RegisterNuiCallback("missions:gps", function(data, cb)
    cb({ ok = true })
    if not data or type(data.gps) ~= "table" then return end
    setNuiOpen(false)
    TriggerEvent("prlf:missions:gps", data.label, data.gps)
end)
