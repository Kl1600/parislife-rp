if not PRLF_Core.IsEnabled("event") then return end

ESX = exports['es_extended']:getSharedObject()

local INSTANCE_ID = math.random(1000, 9999)
local SERVER_NAME = (GetConvar("sv_hostname", "?"):gsub("%^%d", ""):gsub("~[%a_]~", "")):sub(1, 40)

print(("[Event][DEBUG] Resource '%s' démarrée à %s (instance #%d, serveur : %s)")
    :format(GetCurrentResourceName(), os.date("%H:%M:%S"), INSTANCE_ID, SERVER_NAME))

local Event        = {}
local playerEvents = {}
local EventTimers  = {}

-- ===================== Webhook Discord (serveur uniquement) =====================
-- ⚠️ Remets ici ta vraie URL de webhook (elle ne doit JAMAIS être dans
-- shared/config.lua, qui est aussi envoyé aux clients).
local DISCORD_WEBHOOK_URL   = "https://discord.com/api/webhooks/1551845574838587412/FA62aHVMNQKS-ZCV-tn03mB7Vo8rOqouu4B0_Bh4kO5cQt0mUOiLas00mL0kaBLH-5o9"
-- ID à ping à la fin du message. Par défaut un rôle (<@&ID>) ; si c'est en
-- fait un utilisateur, passe DISCORD_PING_IS_ROLE à false.
local DISCORD_PING_ID       = "1185678498552107121"
local DISCORD_PING_IS_ROLE  = true

local VALID_ACTIONS = {
    brinks   = { pickup = true, updateDoors = true, guards = true, guardsDead = true },
    truck    = { pickup = true, updateDoors = true, guards = true, guardsDead = true },
    halloween = { pickup = true, zombies = true, zombieSound = true },
}

-- =====================================================================
--  ENTITÉS CRÉÉES PAR LE SERVEUR
--  Avant, chaque client qui se croyait « hôte » créait son propre camion,
--  ses gardes et ses sacs : avec OneSync plusieurs joueurs pouvaient l'être
--  en même temps => plusieurs camions et des dizaines de sacs au sol.
--  Maintenant le serveur crée UN seul véhicule, UNE seule série de sacs,
--  et supprime tout lui-même à la fin de l'événement.
-- =====================================================================
local LOOT_MODELS = { money = `prop_money_bag_01`, other = `v_serv_abox_02` }

local function WaitEntity(ent, timeout)
    local limit = GetGameTimer() + (timeout or 5000)
    while not DoesEntityExist(ent) and GetGameTimer() < limit do Wait(50) end
    return DoesEntityExist(ent)
end

local function EntityFromNet(netId)
    if not netId then return 0 end
    local ent = NetworkGetEntityFromNetworkId(netId)
    return (ent and ent ~= 0 and DoesEntityExist(ent)) and ent or 0
end

local function DeleteNet(netId)
    local ent = EntityFromNet(netId)
    if ent ~= 0 then DeleteEntity(ent) end
end

local function SpawnEventVehicle(ev)
    local zc = ev.zoneCoords
    local veh = CreateVehicleServerSetter(joaat(ev.vehicleModel), 'automobile', zc.x, zc.y, zc.z, ev.heading or 0.0)
    if not WaitEntity(veh) then
        print(("[Event] Impossible de créer le véhicule %s"):format(ev.vehicleModel))
        return
    end
    FreezeEntityPosition(veh, true)
    SetEntityOrphanMode(veh, 2) -- ne jamais être supprimé automatiquement pendant l'événement
    ev.vehicleNet = NetworkGetNetworkIdFromEntity(veh)
end

local function SpawnEventLoot(ev)
    local veh = EntityFromNet(ev.vehicleNet)
    if veh == 0 then return end
    local vc = GetEntityCoords(veh)
    local heading = GetEntityHeading(veh)
    local count = ev.maxPickups or 5
    local minR, maxR = 6, 10
    if ev.eventType == "brinks" then minR, maxR = 8, 14 end

    ev.loot = {}
    local bags = {}
    for i = 1, count do
        local angle = (i / count) * (math.pi * 2)
        local radius = minR + math.random(0, maxR - minR)
        local x, y = vc.x + math.cos(angle) * radius, vc.y + math.sin(angle) * radius
        local model = LOOT_MODELS.money
        if ev.eventType == "brinks" and ev.rewards and ev.rewards[1] and ev.rewards[1].name ~= "money" then
            model = LOOT_MODELS.other
        end
        local obj = CreateObjectNoOffset(model, x, y, vc.z - 0.9, true, true, false)
        if WaitEntity(obj, 3000) then
            FreezeEntityPosition(obj, true)
            SetEntityOrphanMode(obj, 2)
            local net = NetworkGetNetworkIdFromEntity(obj)
            ev.loot[net] = true
            bags[#bags + 1] = { net = net, x = x, y = y, z = vc.z - 0.9 }
        end
    end

    -- Lingot d'or à l'arrière du fourgon (brinks)
    local gold
    if ev.eventType == "brinks" then
        local rad = math.rad(heading)
        local gx, gy = vc.x + math.sin(rad) * 2.5, vc.y - math.cos(rad) * 2.5
        local obj = CreateObjectNoOffset(`prop_large_gold`, gx, gy, vc.z + 0.2, true, true, false)
        if WaitEntity(obj, 3000) then
            FreezeEntityPosition(obj, true)
            SetEntityHeading(obj, heading + 90.0)
            SetEntityOrphanMode(obj, 2)
            ev.goldNet = NetworkGetNetworkIdFromEntity(obj)
            gold = ev.goldNet
        end
    end

    return bags, gold
end

-- Halloween : les citrouilles sont réparties au hasard dans un cercle autour
-- de la zone. Le client propriétaire de chaque citrouille la pose au sol.
local function SpawnHalloweenPumpkins(ev)
    local zc = ev.zoneCoords
    local model = joaat(ev.pumpkinModel)
    ev.loot, ev.pumpkins = {}, {}
    for i = 1, ev.pumpkinCount do
        local angle = math.random() * math.pi * 2
        local radius = 5.0 + math.random() * (ev.radius - 5.0)
        local x, y = zc.x + math.cos(angle) * radius, zc.y + math.sin(angle) * radius
        local obj = CreateObjectNoOffset(model, x, y, zc.z, true, true, false)
        if WaitEntity(obj, 3000) then
            FreezeEntityPosition(obj, true)
            SetEntityOrphanMode(obj, 2)
            local net = NetworkGetNetworkIdFromEntity(obj)
            ev.loot[net] = true
            ev.pumpkins[#ev.pumpkins + 1] = { net = net, x = x, y = y, z = zc.z }
        elseif i == 1 then
            print(("[Event] Impossible de créer la citrouille (modèle %s ?)"):format(ev.pumpkinModel))
            break
        end
    end
    return #ev.pumpkins > 0
end

local function CleanupEventEntities(ev)
    for _, net in ipairs(ev.zombieNets or {}) do DeleteNet(net) end
    DeleteNet(ev.vehicleNet)
    DeleteNet(ev.goldNet)
    for _, net in ipairs(ev.guardNets or {}) do DeleteNet(net) end
    for net in pairs(ev.loot or {}) do DeleteNet(net) end
end

local function GuardsAllDead(ev)
    if not ev.guardNets or #ev.guardNets == 0 then return true end
    for _, net in ipairs(ev.guardNets) do
        local ped = EntityFromNet(net)
        -- un ped est mort à 100 PV ou moins (ou s'il a disparu)
        if ped ~= 0 and GetEntityHealth(ped) > 100 then return false end
    end
    return true
end

local function isStaff(xPlayer)
    return ConfigEvent.StaffGroups[xPlayer.group] == true
end

-- Envoie un webhook Discord annonçant le début d'un événement (aucun envoi à
-- la fin). Le ping (rôle ou utilisateur, voir config) est ajouté à la fin
-- du contenu du message.
local EVENT_WEBHOOK_LABELS = {
    brinks = { title = "👀 Évènements en cours", desc = "🚨 Fourgon blindé en approche ! \n\n Un fourgon blindé transportant un gros butin vient d'être repéré. Premier arrivé, premier servi ! \n\n Une bonne récompense est estimée !" },
    truck  = { title = "👀 Évènements en cours",        desc = "🚨 Camion blindé repéré ! \n\n Un camion blindé chargé de butin traverse la ville. À vos armes. \n\n Une bonne récompense est estimée !" },
    halloween = { title = "🎃 Évènement Halloween",     desc = "🎃 La chasse aux citrouilles est ouverte ! \n\n Des citrouilles ont été cachées en ville : ramassez-en un maximum... mais attention, certaines réveillent les zombies ! \n\n Une bonne récompense est à gagner !" },
}

local lastWebhookSentAt = 0
local lastWebhookEventType = nil

local function SendEventStartWebhook(eventType)
    print(("[Event][DEBUG] SendEventStartWebhook appelé — resource=%s eventType=%s heure_serveur=%s instance=#%d")
        :format(GetCurrentResourceName(), eventType, os.date("%H:%M:%S"), INSTANCE_ID))

    -- Verrou anti-doublon : si un envoi identique (même type d'event) vient
    -- de partir il y a moins de 10 secondes, on bloque celui-ci. Ça protège
    -- contre un éventuel doublon côté moteur FiveM (PerformHttpRequest),
    -- même si le code Lua lui-même ne s'exécute qu'une fois.
    local now = GetGameTimer()
    if lastWebhookEventType == eventType and (now - lastWebhookSentAt) < 10000 then
        print("[Event][DEBUG] Webhook identique envoyé il y a moins de 10s — bloqué (anti-doublon).")
        return
    end
    lastWebhookSentAt = now
    lastWebhookEventType = eventType

    local url = DISCORD_WEBHOOK_URL
    if not url or url == "" or url:find("REMPLACE_MOI") then return end

    local label = EVENT_WEBHOOK_LABELS[eventType]
    if not label then return end

    local mention = DISCORD_PING_IS_ROLE
        and ("<@&%s>"):format(DISCORD_PING_ID)
        or  ("<@%s>"):format(DISCORD_PING_ID)

    local imageUrl = ((ConfigEvent.WebhookImages or {})[eventType] or "") ~= "" and ConfigEvent.WebhookImages[eventType]
        or "https://i.ibb.co/0y7pp2hP/parislife-event.png"
    local payload = json.encode({
        username   = "Parislife RP - Évènements",
        avatar_url = "https://i.ibb.co/chPC3rRm/image.png",
        embeds = {
            {
                title       = label.title,
                description = label.desc,
                color       = 991568, -- bleu marine (#0F1E50)
                image       = { url = imageUrl },
                -- Identifie quel serveur a envoyé le message (utile pour repérer un doublon)
                footer      = { text = ("Parislife RP • Un évènement est en cours • %s #%d"):format(SERVER_NAME, INSTANCE_ID) },
                timestamp   = os.date("!%Y-%m-%dT%H:%M:%SZ"),
            }
        },
        content = mention,
    })
    -- envoi par modules/event/webhook.js : l'image de data/event_images/<type>.png part en pièce jointe
    local ok = pcall(function() exports[GetCurrentResourceName()]:SendEventWebhook(url, payload, eventType, imageUrl) end)
    if not ok then
        PerformHttpRequest(url, function() end, "POST", payload, { ["Content-Type"] = "application/json" })
    end
end

local function stopEvent(id)
    if not Event[id] then return end
    EventTimers[id] = false
    for identifier in pairs(Event[id].players) do
        playerEvents[identifier] = nil
    end
    TriggerClientEvent("ryze_event:stop", -1, Event[id].eventType)
    CleanupEventEntities(Event[id])
    Event[id] = nil
end

-- Annonce à tout le serveur la réussite d'un événement par un joueur.
local function AnnounceEventCompletion(xPlayer, amount)
    local name = (xPlayer.getName and xPlayer.getName()) or xPlayer.identifier
    local badge   = ("%s remporte %d€ !"):format(name, amount or 0)
    local message = "On lui souhaite bon jeu sur Parislife RP et à bientôt pour un nouvel évènement !"
    TriggerClientEvent("ryze_event:completed", -1, badge, message)
end

local function CreateEvent(data)
    if type(data) ~= "table" then return end

    local eventType = data.eventType
    if eventType ~= "brinks" and eventType ~= "truck" and eventType ~= "halloween" then return end

    -- Si le preset fournit plusieurs positions possibles ("locations"), on en
    -- tire une au sort et on la place dans zoneCoords/heading (comme si une
    -- seule position avait été donnée), pour que le reste du code n'ait rien
    -- à savoir de ce système. On copie la table pour ne pas modifier le
    -- preset d'origine (utilisé à chaque déclenchement).
    if type(data.locations) == "table" and #data.locations > 0 then
        local picked = data.locations[math.random(1, #data.locations)]
        if picked and picked.coords then
            local copy = {}
            for k, v in pairs(data) do copy[k] = v end
            copy.zoneCoords = picked.coords
            copy.heading    = picked.heading or data.heading
            data = copy
        end
    end

    local duration = tonumber(data.duration)
    if not duration then return end
    duration = math.max(ConfigEvent.MinDuration, math.min(ConfigEvent.MaxDuration, duration)) * 60

    local id = math.random(1, 999999)
    while Event[id] do id = math.random(1, 999999) end

    local players = {}
    for _, playerId in ipairs(GetPlayers()) do
        local xP = ESX.GetPlayerFromId(tonumber(playerId))
        if xP then
            players[xP.identifier] = {}
            playerEvents[xP.identifier] = id
        end
    end

    local eventData = {
        id        = id,
        eventType = eventType,
        duration  = duration,
        players   = players,
    }

    if eventType == "brinks" then
        local vehicleModel = type(data.vehicleModel) == "string" and data.vehicleModel:match("^[%w_]+$") and data.vehicleModel or nil
        if not vehicleModel or #vehicleModel > 32 then return end

        local zt = type(data.zoneCoords)
        if zt ~= "table" and zt ~= "vector3" and zt ~= "vector4" then return end
        local zx = tonumber(data.zoneCoords.x)
        local zy = tonumber(data.zoneCoords.y)
        local zz = tonumber(data.zoneCoords.z)
        if not (zx and zy and zz) then return end

        if type(data.reward) ~= "number" then return end
        local reward = math.max(1, math.min(ConfigEvent.MaxReward, math.floor(data.reward)))

        eventData.vehicleModel = vehicleModel
        eventData.heading      = tonumber(data.heading) or 0.0
        eventData.zoneCoords   = vector3(zx, zy, zz)
        eventData.reward       = reward
        eventData.rewards      = { { name = "money" } }
        eventData.maxPickups   = tonumber(data.maxPickups) or ConfigEvent.BrinksMaxPickups or 5
        eventData.guardCount   = tonumber(data.guardCount) or 2

    elseif eventType == "truck" then
        local zt = type(data.zoneCoords)
        if zt ~= "table" and zt ~= "vector3" and zt ~= "vector4" then return end
        local zx = tonumber(data.zoneCoords.x)
        local zy = tonumber(data.zoneCoords.y)
        local zz = tonumber(data.zoneCoords.z)
        if not (zx and zy and zz) then return end

        local reward = math.max(1, math.min(ConfigEvent.MaxReward, math.floor(tonumber(data.reward) or 15000)))

        local vehicleModel = type(data.vehicleModel) == "string" and data.vehicleModel:match("^[%w_]+$") and data.vehicleModel or "stockade"

        eventData.zoneCoords   = vector3(zx, zy, zz)
        eventData.heading      = tonumber(data.heading) or 0.0
        eventData.vehicleModel = vehicleModel
        eventData.reward       = reward
        eventData.maxPickups   = tonumber(data.maxPickups) or 5
        eventData.guardCount   = tonumber(data.guardCount) or 2
        eventData.looted       = false

    elseif eventType == "halloween" then
        local zt = type(data.zoneCoords)
        if zt ~= "table" and zt ~= "vector3" and zt ~= "vector4" then return end
        local zx = tonumber(data.zoneCoords.x)
        local zy = tonumber(data.zoneCoords.y)
        local zz = tonumber(data.zoneCoords.z)
        if not (zx and zy and zz) then return end

        local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end
        local model = type(data.pumpkinModel) == "string" and data.pumpkinModel:match("^[%w_]+$") and data.pumpkinModel or "prop_veg_crop_03_pump"
        local zombieModel = type(data.zombieModel) == "string" and data.zombieModel:match("^[%w_]+$") and data.zombieModel or "u_m_y_zombie_01"

        eventData.zoneCoords      = vector3(zx, zy, zz)
        eventData.heading         = tonumber(data.heading) or 0.0
        eventData.reward          = clamp(math.floor(tonumber(data.reward) or 30000), 0, ConfigEvent.MaxReward)
        eventData.pumpkinCount    = clamp(math.floor(tonumber(data.pumpkinCount) or 15), 1, 60)
        eventData.radius          = clamp(tonumber(data.radius) or 60.0, 10.0, 200.0)
        eventData.pumpkinModel    = model
        eventData.zombieModel     = zombieModel
        eventData.zombieChance    = clamp(tonumber(data.zombieChance) or 0.35, 0.0, 1.0)
        eventData.zombiesPerSpawn = clamp(math.floor(tonumber(data.zombiesPerSpawn) or 2), 1, 5)
        eventData.maxZombies      = clamp(math.floor(tonumber(data.maxZombies) or 12), 0, 30)
        eventData.ambiance        = data.ambiance ~= false
        eventData.randomZombiePlayers = clamp(math.floor(tonumber(data.randomZombiePlayers) or 0), 0, 128)
        if type(data.itemReward) == "table" and type(data.itemReward.name) == "string" then
            eventData.itemReward = { name = data.itemReward.name, count = clamp(math.floor(tonumber(data.itemReward.count) or 1), 1, 100) }
        end
        eventData.zombieNets  = {}
        eventData.zombieAllow = {}
    end

    eventData.endsAt = os.time() + duration
    Event[id] = eventData
    local spawned
    if eventType == "halloween" then
        spawned = SpawnHalloweenPumpkins(eventData)
        if spawned then
            eventData.maxPickups = #eventData.pumpkins
            eventData.rewardPer  = math.floor(eventData.reward / eventData.maxPickups)
        end
    else
        SpawnEventVehicle(eventData)
        spawned = eventData.vehicleNet ~= nil
    end
    if not spawned then
        CleanupEventEntities(eventData)
        Event[id] = nil
        for identifier in pairs(players) do playerEvents[identifier] = nil end
        return
    end

    local clientPayload = {}
    for k, v in pairs(eventData) do
        if k ~= "players" and k ~= "loot" and k ~= "zombieNets" and k ~= "zombieAllow" and k ~= "itemReward" then
            clientPayload[k] = v
        end
    end

    TriggerClientEvent("ryze_event:start", -1, eventType, clientPayload)
    SendEventStartWebhook(eventType)

    -- Halloween : des joueurs tirés au hasard sur tout le serveur réveillent
    -- des zombies autour d'eux, où qu'ils soient.
    if eventType == "halloween" and (eventData.randomZombiePlayers or 0) > 0 then
        SetTimeout(5000, function()
            local ev = Event[id]
            if not ev then return end
            local list = {}
            for _, pid in ipairs(GetPlayers()) do list[#list + 1] = tonumber(pid) end
            for i = #list, 2, -1 do
                local j = math.random(1, i)
                list[i], list[j] = list[j], list[i]
            end
            for i = 1, math.min(ev.randomZombiePlayers, #list) do
                local target = list[i]
                ev.zombieAllow[target] = (ev.zombieAllow[target] or 0) + ev.zombiesPerSpawn
                TriggerClientEvent("ryze_event:step", target, "halloween", "zombies", { id = id, count = ev.zombiesPerSpawn })
            end
            print(("[halloween] Zombies réveillés autour de %d joueur(s) au hasard"):format(math.min(ev.randomZombiePlayers, #list)))
        end)
    end

    EventTimers[id] = true
    CreateThread(function()
        local remaining = duration
        while EventTimers[id] and remaining > 0 do
            TriggerClientEvent("ryze_event:timer", -1, id, remaining)
            Wait(1000)
            remaining = remaining - 1
        end
        if EventTimers[id] then
            stopEvent(id)
        end
        EventTimers[id] = nil
    end)

    return id
end

RegisterNetEvent("ryze_event:admin:create")
AddEventHandler("ryze_event:admin:create", function(data)
    local src     = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not isStaff(xPlayer) then return end
    CreateEvent(data)
end)

RegisterNetEvent("ryze_event:admin:stop")
AddEventHandler("ryze_event:admin:stop", function(eventId)
    local src     = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not isStaff(xPlayer) then return end
    local id = tonumber(eventId)
    if not id or not Event[id] then return end
    stopEvent(id)
end)

ESX.RegisterServerCallback("ryze_event:admin:list", function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not isStaff(xPlayer) then cb({}) return end
    local list = {}
    for id, ev in pairs(Event) do
        table.insert(list, { id = id, eventType = ev.eventType, vehicleModel = ev.vehicleModel })
    end
    cb(list)
end)

-- Relais réseau : un seul client (l'hôte) crée réellement chaque entité
-- partagée d'un événement (véhicule, gardes...) ; le serveur relaie son
-- identifiant réseau à tout le monde pour que les autres s'y connectent
-- au lieu de la créer chacun de leur côté.
RegisterNetEvent("ryze_event:relayNetId")
AddEventHandler("ryze_event:relayNetId", function(eventId, entityKey, netId)
    TriggerClientEvent("ryze_event:relayNetId", -1, eventId, entityKey, netId)
end)

RegisterNetEvent("ryze_event:action")
AddEventHandler("ryze_event:action", function(eventType, action, actionData)
    local src     = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local typeActions = VALID_ACTIONS[eventType]
    if not typeActions or not typeActions[action] then return end

    local id = playerEvents[xPlayer.identifier]
    if not id or not Event[id] then return end

    local EventData = Event[id]
    if EventData.eventType ~= eventType then return end

    local playerState = EventData.players[xPlayer.identifier]
    if not playerState then return end

    -- ===================== Halloween =====================
    if eventType == "halloween" then
        if action == "pickup" then
            if EventData.looted then return end
            local net = type(actionData) == "table" and tonumber(actionData.net)
            if not net or not EventData.loot or not EventData.loot[net] then return end

            local obj = EntityFromNet(net)
            if obj ~= 0 then
                -- distance au sol (x/y) : la hauteur peut ne pas encore être synchronisée
                local pc, oc = GetEntityCoords(GetPlayerPed(src)), GetEntityCoords(obj)
                if #(vector2(pc.x, pc.y) - vector2(oc.x, oc.y)) > 5.0 then return end
            end

            EventData.loot[net] = nil
            if obj ~= 0 then DeleteEntity(obj) end
            EventData.pickupCount = (EventData.pickupCount or 0) + 1
            TriggerClientEvent("ryze_event:step", -1, eventType, "bag_taken", { id = id, net = net })
            TriggerClientEvent("ryze_event:step", -1, eventType, "progress", { id = id, left = EventData.maxPickups - EventData.pickupCount })

            TriggerEvent('prlf:mission:progress', src, 'event', id) -- missions de la semaine : participation
            playerState.pumpkins = (playerState.pumpkins or 0) + 1
            playerState.name = (xPlayer.getName and xPlayer.getName()) or xPlayer.identifier
            local qty = EventData.rewardPer or 0
            if qty > 0 then
                xPlayer.addAccountMoney("money", qty)
                playerState.totalCollected = (playerState.totalCollected or 0) + qty
            end
            if EventData.itemReward and GetResourceState("ox_inventory") == "started" then
                pcall(function()
                    exports.ox_inventory:AddItem(src, EventData.itemReward.name, EventData.itemReward.count)
                end)
            end
            TriggerClientEvent("ryze_event:step", src, eventType, "reward", { id = id, qty = qty, pumpkins = playerState.pumpkins })
            print(("[halloween] %s a ramassé une citrouille (%d/%d) : %d€"):format(xPlayer.identifier, EventData.pickupCount, EventData.maxPickups, qty))

            -- Zombies : une chance de réveiller des zombies autour du joueur
            if EventData.pickupCount < EventData.maxPickups
                and (EventData.pickupZombies or 0) < EventData.maxZombies
                and math.random() < EventData.zombieChance then
                local count = math.min(EventData.zombiesPerSpawn, EventData.maxZombies - (EventData.pickupZombies or 0))
                EventData.pickupZombies = (EventData.pickupZombies or 0) + count
                EventData.zombieAllow[src] = (EventData.zombieAllow[src] or 0) + count
                TriggerClientEvent("ryze_event:step", src, eventType, "zombies", { id = id, count = count })
            end

            -- Toutes les citrouilles ramassées : on annonce le meilleur chasseur
            if EventData.pickupCount >= EventData.maxPickups then
                EventData.looted = true
                local best
                for _, st in pairs(EventData.players) do
                    if (st.pumpkins or 0) > 0 and (not best or st.pumpkins > best.pumpkins) then best = st end
                end
                TriggerClientEvent("ryze_event:step", -1, eventType, "looted", { id = id })
                stopEvent(id)
                if best then
                    TriggerClientEvent("ryze_event:completed", -1,
                        ("🎃 %s remporte la chasse aux citrouilles (%d citrouille%s) !"):format(best.name, best.pumpkins, best.pumpkins > 1 and "s" or ""),
                        "Joyeux Halloween sur Parislife RP et à bientôt pour un nouvel évènement !")
                end
            end

        elseif action == "zombies" then
            -- on n'accepte que le nombre de zombies que le serveur a autorisé
            local allow = EventData.zombieAllow[src] or 0
            if allow <= 0 then return end
            for _, n in ipairs(type(actionData) == "table" and type(actionData.nets) == "table" and actionData.nets or {}) do
                if allow <= 0 then break end
                if tonumber(n) then
                    EventData.zombieNets[#EventData.zombieNets + 1] = tonumber(n)
                    EventData.zombieSet = EventData.zombieSet or {}
                    EventData.zombieSet[tonumber(n)] = true
                    allow = allow - 1
                end
            end
            EventData.zombieAllow[src] = 0

        elseif action == "zombieSound" then
            -- un seul son par zombie toutes les X secondes, quel que soit le
            -- nombre de joueurs autour (évite les doublons)
            local cfg = ConfigEvent.ZombieSounds
            if not cfg or not cfg.enabled or not cfg.files or #cfg.files == 0 then return end
            local net = type(actionData) == "table" and tonumber(actionData.net)
            if not net or not EventData.zombieSet or not EventData.zombieSet[net] then return end

            local now = GetGameTimer()
            EventData.zombieSoundAt = EventData.zombieSoundAt or {}
            if EventData.zombieSoundAt[net] and now - EventData.zombieSoundAt[net] < (cfg.cooldown or 10000) - 500 then return end

            local ped = EntityFromNet(net)
            if ped == 0 or GetEntityHealth(ped) <= 100 then return end
            local zc = GetEntityCoords(ped)
            if #(GetEntityCoords(GetPlayerPed(src)) - zc) > (cfg.distance or 12.0) + 8.0 then return end

            EventData.zombieSoundAt[net] = now
            TriggerClientEvent("ryze_event:step", -1, eventType, "zombie_sound", {
                id = id, x = zc.x, y = zc.y, z = zc.z,
                file = cfg.files[math.random(1, #cfg.files)],
            })
        end
        return
    end

    -- Portes endommagées : le 1er joueur à le signaler fait apparaître les gardes
    if action == "updateDoors" then
        if EventData.doorsOpen then return end
        EventData.doorsOpen = true
        EventData.guardSpawner = src
        TriggerClientEvent("ryze_event:step", -1, eventType, "doors_open", { id = id, spawner = src })

    -- Les gardes créés par ce joueur (une seule fois)
    elseif action == "guards" then
        if src ~= EventData.guardSpawner or EventData.guardNets then return end
        local nets = {}
        for _, n in ipairs(type(actionData) == "table" and actionData.nets or {}) do
            if tonumber(n) then nets[#nets + 1] = tonumber(n) end
        end
        EventData.guardNets = nets
        TriggerClientEvent("ryze_event:step", -1, eventType, "guards", { id = id, nets = nets })

    -- Gardes éliminés : le serveur vérifie puis fait apparaître le butin (une seule fois)
    elseif action == "guardsDead" then
        if not EventData.doorsOpen or EventData.lootSpawned then return end
        if not GuardsAllDead(EventData) then return end
        EventData.lootSpawned = true
        local bags, gold = SpawnEventLoot(EventData)
        TriggerClientEvent("ryze_event:step", -1, eventType, "loot", { id = id, bags = bags or {}, gold = gold })

    -- Ramassage d'un sac : vérifié et supprimé par le serveur
    elseif action == "pickup" then
        if EventData.looted then return end
        local net = type(actionData) == "table" and tonumber(actionData.net)
        if not net or not EventData.loot or not EventData.loot[net] then return end

        local obj = EntityFromNet(net)
        if obj ~= 0 and #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(obj)) > 5.0 then return end

        EventData.loot[net] = nil
        if obj ~= 0 then DeleteEntity(obj) end
        TriggerClientEvent("ryze_event:step", -1, eventType, "bag_taken", { id = id, net = net })

        local maxPickups = EventData.maxPickups or 5
        EventData.pickupCount = (EventData.pickupCount or 0) + 1

        local qty = math.floor(EventData.reward / maxPickups)
        xPlayer.addAccountMoney("money", qty)
        playerState.totalCollected = (playerState.totalCollected or 0) + qty
        TriggerClientEvent("ryze_event:step", src, eventType, "reward", { qty = qty })
        TriggerEvent('prlf:mission:progress', src, 'event', id) -- missions de la semaine : participation
        print(("[%s] %s a ramassé (x%d) : %d€"):format(eventType, xPlayer.identifier, EventData.pickupCount, qty))

        if EventData.pickupCount >= maxPickups then
            EventData.looted = true
            TriggerClientEvent("ryze_event:step", -1, eventType, "looted", {})
            stopEvent(id)
            AnnounceEventCompletion(xPlayer, playerState.totalCollected)
        end
    end
end)

-- ===================== Planificateur automatique =====================
-- Déclenche un événement aléatoire à heure fixe (heure de Paris), sans staff.
local function IsAnyEventActive()
    return next(Event) ~= nil
end

-- Calcule l'heure et la minute actuelles à Paris, à partir de l'UTC + règles
-- UE de changement d'heure (dernier dimanche de mars -> dernier dimanche
-- d'octobre, 01h UTC). Indépendant du fuseau horaire réglé sur la machine.
-- Retourne aussi une "clé du jour" (YYYY-MM-DD en heure de Paris) pour ne
-- déclencher chaque horaire qu'une seule fois par jour.
local function GetParisTime()
    local utcNow = os.time()
    local utc = os.date("!*t", utcNow)

    local function lastSundayTimestamp(year, month)
        local firstOfNextMonth = os.time({ year = year, month = month + 1, day = 1, hour = 0 })
        local lastDay = firstOfNextMonth - 86400
        local wd = tonumber(os.date("!%w", lastDay))
        return lastDay - (wd * 86400)
    end

    local dstStart = lastSundayTimestamp(utc.year, 3) + 3600
    local dstEnd   = lastSundayTimestamp(utc.year, 10) + 3600
    local offset = (utcNow >= dstStart and utcNow < dstEnd) and 2 or 1

    local parisTimestamp = utcNow + (offset * 3600)
    local paris = os.date("!*t", parisTimestamp)

    local dayKey = ("%04d-%02d-%02d"):format(paris.year, paris.month, paris.day)
    return paris.hour, paris.min, dayKey, paris.month, paris.day
end

-- Un preset peut être limité à une période de l'année (ex : Halloween) avec
-- activeDates = { from = { month = 10, day = 1 }, to = { month = 11, day = 2 } }
local function IsPresetInSeason(preset)
    local d = preset.activeDates
    if type(d) ~= "table" or not d.from or not d.to then return true end
    local _, _, _, month, day = GetParisTime()
    local today = month * 100 + day
    local from  = d.from.month * 100 + d.from.day
    local to    = d.to.month * 100 + d.to.day
    if from <= to then
        return today >= from and today <= to
    end
    return today >= from or today <= to -- période à cheval sur deux années
end

local function GetSeasonPresets(eventType)
    local list = {}
    for _, p in ipairs((ConfigEvent.Auto and ConfigEvent.Auto.presets) or {}) do
        if (not eventType or p.eventType == eventType) and IsPresetInSeason(p) then
            list[#list + 1] = p
        end
    end
    return list
end

CreateThread(function()
    local auto = ConfigEvent.Auto
    if not auto or not auto.enabled then return end
    if not auto.presets or #auto.presets == 0 then
        print("[Event] Auto activé mais aucun preset configuré dans ConfigEvent.Auto.presets.")
        return
    end
    if not auto.fixedTimes or #auto.fixedTimes == 0 then
        print("[Event] Auto activé mais aucun horaire configuré dans ConfigEvent.Auto.fixedTimes.")
        return
    end

    -- Mémorise, pour chaque horaire configuré, le dernier jour où il a
    -- déjà été déclenché (évite de le relancer plusieurs fois dans la
    -- même minute/journée).
    local lastTriggeredDay = {}

    while true do
        Wait(20000) -- vérifie toutes les 20 secondes

        local hour, minute, dayKey = GetParisTime()

        for i, slot in ipairs(auto.fixedTimes) do
            if slot.hour == hour and slot.minute == minute and lastTriggeredDay[i] ~= dayKey then
                lastTriggeredDay[i] = dayKey
                print(("[Event][DEBUG] Horaire matché : slot=%d %02d:%02d dayKey=%s heure_serveur=%s")
                    :format(i, slot.hour, slot.minute, dayKey, os.date("%H:%M:%S")))

                if auto.onlyIfNoActiveEvent then
                    while IsAnyEventActive() do
                        Wait(30000)
                    end
                end

                local pool = GetSeasonPresets()
                local preset = pool[math.random(1, math.max(1, #pool))]
                local id = preset and CreateEvent(preset)
                if id then
                    print(("[Event] Événement automatique déclenché (%02d:%02d Paris) : %s (id %d)")
                        :format(slot.hour, slot.minute, preset.eventType, id))
                end
            end
        end
    end
end)

-- Commande staff pour forcer un événement automatique immédiatement (pratique
-- pour tester tes presets sans attendre l'intervalle complet).
-- /testautoevent            -> un événement au hasard (de saison)
-- /testautoevent halloween  -> force un type précis (même hors saison)
RegisterCommand("testautoevent", function(source, args)
    if source == 0 then return end -- console non autorisée, par sécurité
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    -- Réservé uniquement au groupe "admin" (colonne `group` de la table SQL
    -- `users`) — pas superadmin, pas les autres groupes du staff.
    local group = (xPlayer.getGroup and xPlayer.getGroup()) or xPlayer.group
    if group ~= "admin" then return end

    local auto = ConfigEvent.Auto
    if not auto or not auto.presets or #auto.presets == 0 then
        print("[Event] /testautoevent : aucun preset configuré.")
        return
    end

    -- Annule tout événement déjà en cours avant d'en lancer un nouveau.
    for existingId in pairs(Event) do
        stopEvent(existingId)
    end

    local wanted = args and args[1] and tostring(args[1]):lower() or nil
    local pool = {}
    if wanted then
        for _, p in ipairs(auto.presets) do
            if p.eventType == wanted then pool[#pool + 1] = p end
        end
    else
        pool = GetSeasonPresets()
        if #pool == 0 then pool = auto.presets end
    end
    if #pool == 0 then
        print(("[Event] /testautoevent : aucun preset de type '%s'."):format(tostring(wanted)))
        return
    end

    local preset = pool[math.random(1, #pool)]
    local id = CreateEvent(preset)
    if id then
        print(("[Event] /testautoevent : événement de test déclenché (%s)"):format(preset.eventType))
    else
        print("[Event] /testautoevent : échec du déclenchement (vérifie les coordonnées du preset).")
    end
end, false)


-- =====================================================================
--  ParislifeRP : fonctions pour le menu admin (wolf-admin, onglet Fondateur)
-- =====================================================================
local EVENT_LABELS = { brinks = "Fourgon Brinks", truck = "Camion blindé", halloween = "Halloween — Chasse aux citrouilles" }

-- Liste des événements disponibles (presets de ConfigEvent.Auto) et de leurs emplacements
exports("EventGetPresets", function()
    local list = {}
    for i, p in ipairs((ConfigEvent.Auto and ConfigEvent.Auto.presets) or {}) do
        local locs = {}
        for j, l in ipairs(p.locations or {}) do
            if l.coords then
                locs[#locs + 1] = { index = j, x = l.coords.x, y = l.coords.y, z = l.coords.z, heading = l.heading or 0.0 }
            end
        end
        list[#list + 1] = {
            index = i,
            eventType = p.eventType,
            label = EVENT_LABELS[p.eventType] or p.eventType,
            duration = p.duration,
            reward = p.reward,
            locations = locs,
        }
    end
    return list
end)

-- Événements en cours
exports("EventGetActive", function()
    local list = {}
    for id, ev in pairs(Event) do
        list[#list + 1] = {
            id = id,
            eventType = ev.eventType,
            label = EVENT_LABELS[ev.eventType] or ev.eventType,
            remaining = math.max(0, (ev.endsAt or os.time()) - os.time()),
            x = ev.zoneCoords and ev.zoneCoords.x, y = ev.zoneCoords and ev.zoneCoords.y, z = ev.zoneCoords and ev.zoneCoords.z,
        }
    end
    return list
end)

-- Lance un événement : mode = "random" (lieu au hasard), "location" (lieu n° locIndex)
-- ou "coords" (position donnée, ex : celle du fondateur)
exports("EventStart", function(presetIndex, mode, locIndex, coords, heading)
    local preset = ConfigEvent.Auto and ConfigEvent.Auto.presets and ConfigEvent.Auto.presets[tonumber(presetIndex) or 0]
    if not preset then return nil, "Événement introuvable." end
    if next(Event) ~= nil then return nil, "Un événement est déjà en cours : arrête-le d'abord." end

    local data = {}
    for k, v in pairs(preset) do data[k] = v end

    if mode == "location" then
        local l = preset.locations and preset.locations[tonumber(locIndex) or 0]
        if not l then return nil, "Emplacement introuvable." end
        data.locations = nil
        data.zoneCoords = l.coords
        data.heading = l.heading or 0.0
    elseif mode == "coords" then
        if type(coords) ~= "table" and type(coords) ~= "vector3" then return nil, "Position invalide." end
        data.locations = nil
        data.zoneCoords = vector3(coords.x + 0.0, coords.y + 0.0, coords.z + 0.0)
        data.heading = tonumber(heading) or 0.0
    end
    -- mode "random" : CreateEvent tire un emplacement au hasard parmi "locations"

    local id = CreateEvent(data)
    if not id then return nil, "Impossible de lancer l'événement (véhicule / citrouilles non créés ?)." end
    return id
end)

exports("EventStop", function(eventId)
    local id = tonumber(eventId)
    if not id or not Event[id] then return false end
    stopEvent(id)
    return true
end)
