if not PRLF_Core.IsEnabled("event") then return end

ESX = exports['es_extended']:getSharedObject()

-- Groupe de relation dédié aux gardes des événements, hostile envers le
-- joueur dans les deux sens (garantit qu'ils l'attaquent réellement).
EVENT_GUARD_GROUP = `event_guard_hostile`
CreateThread(function()
    AddRelationshipGroup("event_guard_hostile")
    SetRelationshipBetweenGroups(5, EVENT_GUARD_GROUP, `PLAYER`)
    SetRelationshipBetweenGroups(5, `PLAYER`, EVENT_GUARD_GROUP)
end)

-- =========================================================
-- Prompt flottant (texte au-dessus du point d'interaction),
-- utilisable par tous les handlers d'événement.
-- =========================================================
local promptVisible = false

function HideEventPrompt()
    if promptVisible then
        SendNUIMessage({ action = "hidePrompt", id = "event" })
        promptVisible = false
    end
end

function ShowEventPrompt(coords, label, key)
    HideEventPrompt()
    PRLF_Core.DrawPill(coords + vector3(0.0, 0.0, 1.15), key or 'E', label or 'Interagir')
end

AddEventHandler("onResourceStop", function(resourceName)
    if GetCurrentResourceName() == resourceName then
        HideEventPrompt()
    end
end)

-- =========================================================
-- Barre de temps façon GTA Online (en bas au milieu), utilisée
-- par tous les événements. Remplace la librairie TimerBars
-- qui n'est pas présente sur le serveur.
-- =========================================================
if not TimerBars then
    TimerBars = {}
    local bars = {}
    local drawing = false
    local COLORS = {
        white  = { 240, 240, 240 },
        yellow = { 240, 200, 80 },
        orange = { 255, 133, 85 },
        red    = { 224, 50, 50 },
        green  = { 114, 204, 114 },
    }

    local function DrawBarText(text, x, y, scale, font, color)
        local c = COLORS[color] or COLORS.white
        SetTextFont(font)
        SetTextScale(0.0, scale)
        SetTextColour(c[1], c[2], c[3], 255)
        SetTextJustification(2) -- aligné à droite
        SetTextWrap(0.0, x)
        BeginTextCommandDisplayText("STRING")
        AddTextComponentSubstringPlayerName(tostring(text or ""))
        EndTextCommandDisplayText(x, y)
    end

    -- Position : BAR_X = centre horizontal (0.5 = milieu), BAR_Y = hauteur (1.0 = bas)
    local BAR_X, BAR_Y, BAR_W = 0.5, 0.955, 0.157

    local function DrawLoop()
        drawing = true
        RequestStreamedTextureDict("timerbars", false)
        while #bars > 0 do
            local i = 0
            for _, bar in ipairs(bars) do
              if not bar.hidden then -- barre masquée (ex : joueur hors de la zone)
                i = i + 1
                local y = BAR_Y - (i - 1) * 0.040
                if HasStreamedTextureDictLoaded("timerbars") then
                    DrawSprite("timerbars", "all_black_bg", BAR_X, y, BAR_W, 0.036, 0.0, 255, 255, 255, 170)
                else
                    DrawRect(BAR_X, y, BAR_W, 0.036, 0, 0, 0, 150)
                end
                DrawBarText(bar.title, BAR_X + 0.0065, y - 0.011, 0.30, 0, bar.titleColor)
                DrawBarText(bar.value, BAR_X + BAR_W / 2 - 0.0045, y - 0.019, 0.46, 0, bar.valueColor)
              end
            end
            Wait(0)
        end
        SetStreamedTextureDictAsNoLongerNeeded("timerbars")
        drawing = false
    end

    function TimerBars:create()
        local bar = { title = "", value = "", titleColor = "white", valueColor = "white" }
        function bar:set(key, val) self[key] = val end
        function bar:destroy()
            for i, b in ipairs(bars) do
                if b == self then table.remove(bars, i) break end
            end
        end
        bars[#bars + 1] = bar
        if not drawing then CreateThread(DrawLoop) end
        return bar
    end
end

local handlers       = {}
local activeTimerBar = nil
local localEventId   = nil
local activeEventType = nil

local EVENT_LABELS = {
    brinks   = { image = "parislife_event.png", message = "Un fourgon blindé a été repéré !\nRendez-vous sur votre carte et partez à sa recherche." },
    truck    = { image = "parislife_event.png", message = "Un camion transportant un butin approche !\nRendez-vous sur votre carte et partez à sa recherche." },
    halloween = { image = "parislife_event.png", message = "🎃 Halloween : des citrouilles ont été cachées en ville !\nRendez-vous sur votre carte, ramassez-en un maximum... et méfiez-vous des zombies." },
}

-- Annonce le début de n'importe quel type d'événement via dNotif, en style
-- "Weazel News" (grande image + message), avec une image propre à chaque
-- type d'événement.
local function ShowEventBanner(eventType)
    local label = EVENT_LABELS[eventType]
    if not label then return end

    exports['dNotif']:SendWeazelNotif(label.message, label.image, 10000, "BLEU")
end

function RegisterEventHandler(typeName, handler)
    handlers[typeName] = handler
end

-- Relais réseau : un seul client (l'hôte) crée réellement chaque entité
-- partagée (véhicule, gardes...) ; les autres reçoivent son identifiant
-- réseau ici et s'y connectent, au lieu de la créer chacun de leur côté.
RegisterNetEvent("ryze_event:relayNetId")
AddEventHandler("ryze_event:relayNetId", function(eventId, entityKey, netId)
    if eventId ~= localEventId or not activeEventType then return end
    local handler = handlers[activeEventType]
    if handler and handler.ReceiveNetId then
        handler:ReceiveNetId(entityKey, netId)
    end
end)

RegisterNetEvent("ryze_event:start")
AddEventHandler("ryze_event:start", function(eventType, data)
    localEventId    = data.id
    activeEventType = eventType

    -- Son + bandeau annonçant le début de n'importe quel type d'événement.
    if eventType == "halloween" then
        -- Halloween : son zombie3.ogg (interact-sound) pendant la notification
        local snd = ConfigEvent.ZombieSounds
        if GetResourceState("interact-sound") == "started" then
            TriggerEvent("InteractSound_CL:PlayOnOne", (tostring(snd and snd.bannerFile or "zombie3"):gsub("%.ogg$", "")), snd and snd.bannerVolume or 0.6)
        end
    else
        SetAudioFlag("LoadMPData", 1)
        PlaySoundFrontend(-1, "Boss_Message_Orange", "GTAO_Boss_Goons_FM_Soundset", 1)
        PlaySoundFrontend(-1, "CHARACTER_SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", 1)
    end
    ShowEventBanner(eventType)

    if activeTimerBar then
        activeTimerBar:destroy()
        activeTimerBar = nil
    end
    if TimerBars then
        activeTimerBar = TimerBars:create("text")
        activeTimerBar:set("title", "ÉVÉNEMENT")
        activeTimerBar:set("titleColor", "yellow")
        activeTimerBar:set("valueColor", "white")

        local m = math.floor(data.duration / 60)
        local s = data.duration % 60
        activeTimerBar:set("value", string.format("%02d:%02d", m, s))
    end

    local handler = handlers[eventType]
    if not handler then return end
    handler:Start(data)
end)

RegisterNetEvent("ryze_event:timer")
AddEventHandler("ryze_event:timer", function(eventId, remaining)
    if eventId ~= localEventId or not activeTimerBar then return end

    local color = remaining <= 60 and "red" or (remaining <= 180 and "orange" or "white")
    activeTimerBar:set("valueColor", color)

    local handler = handlers[activeEventType]
    if handler and handler.OnTimer then
        handler:OnTimer(remaining, activeTimerBar)
    else
        local m = math.floor(remaining / 60)
        local s = remaining % 60
        activeTimerBar:set("value", string.format("%02d:%02d", m, s))
    end
end)

RegisterNetEvent("ryze_event:stop")
AddEventHandler("ryze_event:stop", function(eventType, data)
    localEventId    = nil
    activeEventType = nil
    if activeTimerBar then
        activeTimerBar:destroy()
        activeTimerBar = nil
    end
    local handler = handlers[eventType]
    if handler and handler.Stop then
        handler:Stop(data)
    end
end)

RegisterNetEvent("ryze_event:step")
AddEventHandler("ryze_event:step", function(eventType, stepName, data)
    local handler = handlers[eventType]
    if handler and handler.OnStep then
        handler:OnStep(stepName, data)
    end
end)

RegisterNetEvent("ryze_event:completed")
AddEventHandler("ryze_event:completed", function(badge, message)
    PRLF_Core.Notify("~b~" .. tostring(badge or "") .. "~s~\n" .. tostring(message or ""), "Événement terminé", 10000)
end)

-- =====================================================================
--  GESTIONNAIRE COMMUN BRINKS / CAMION
--  Le serveur crée le véhicule et les sacs (un seul exemplaire pour tout
--  le monde) ; un seul joueur (désigné par le serveur) crée les gardes.
--  Les clients se contentent d'afficher et d'envoyer leurs actions.
-- =====================================================================
local PICKUP_DISTANCE  = 1.5
local DOOR_BODY_HEALTH = 800.0

local function LoadAnim(dict)
    RequestAnimDict(dict)
    local limit = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < limit do Wait(0) end
end

local function EntityFromNet(net)
    if net and NetworkDoesEntityExistWithNetworkId(net) then
        local ent = NetworkGetEntityFromNetworkId(net)
        if ent and ent ~= 0 and DoesEntityExist(ent) then return ent end
    end
end

function CreateLootEventHandler(opts)
    local H = {}

    function H:Start(data)
        self.id           = data.id
        self.running      = true
        self.looted       = false
        self.vehicleNet   = data.vehicleNet
        self.guardCount   = data.guardCount or 2
        self.zone         = vector3(data.zoneCoords.x, data.zoneCoords.y, data.zoneCoords.z)
        self.doorsOpen    = false
        self.isSpawner    = false
        self.guardsSpawned = false
        self.guardNets    = nil
        self.lootReady    = false
        self.bags         = {}   -- [net] = { blip = , pending = }
        self.reported     = {}

        self.blip = AddBlipForRadius(self.zone.x, self.zone.y, self.zone.z, 100.0)
        SetBlipColour(self.blip, 25)
        SetBlipAlpha(self.blip, 128)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(opts.zoneLabel)
        EndTextCommandSetBlipName(self.blip)

        self.markerBlip = AddBlipForCoord(self.zone.x, self.zone.y, self.zone.z)
        SetBlipSprite(self.markerBlip, 266)
        SetBlipScale(self.markerBlip, 0.9)
        SetBlipColour(self.markerBlip, 25)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Événement en cours !")
        EndTextCommandSetBlipName(self.markerBlip)

        CreateThread(function() self:_loop() end)
    end

    function H:_report(action, payload, key)
        key = key or action
        local now = GetGameTimer()
        if self.reported[key] and now - self.reported[key] < 2000 then return end
        self.reported[key] = now
        payload = payload or {}
        payload.id = self.id
        TriggerServerEvent("ryze_event:action", opts.type, action, payload)
    end

    function H:_spawnGuards(veh)
        if self.guardsSpawned then return end
        self.guardsSpawned = true

        local model = `s_m_y_blackops_01`
        RequestModel(model)
        local limit = GetGameTimer() + 5000
        while not HasModelLoaded(model) and GetGameTimer() < limit do Wait(10) end

        local vc, vh = GetEntityCoords(veh), GetEntityHeading(veh)
        local nets = {}
        for i = 1, self.guardCount do
            local angle = (i / self.guardCount) * (math.pi * 2)
            local guard = CreatePed(4, model, vc.x + math.cos(angle) * 2.5, vc.y + math.sin(angle) * 2.5, vc.z, vh, true, true)
            SetPedArmour(guard, 25)
            GiveWeaponToPed(guard, `WEAPON_CARBINERIFLE`, 250, false, true)
            SetCurrentPedWeapon(guard, `WEAPON_CARBINERIFLE`, true)
            SetPedAccuracy(guard, 45)
            SetPedCombatAttributes(guard, 46, true)
            SetPedCombatAttributes(guard, 5, true)
            SetPedCombatAttributes(guard, 0, true)
            SetPedCombatAbility(guard, 2)
            SetPedCombatMovement(guard, 2)
            SetPedCombatRange(guard, 2)
            SetPedShootRate(guard, 100)
            SetPedFleeAttributes(guard, 0, false)
            SetBlockingOfNonTemporaryEvents(guard, true)
            SetPedRelationshipGroupHash(guard, EVENT_GUARD_GROUP)
            TaskCombatHatedTargetsAroundPed(guard, 100.0, 0)
            nets[#nets + 1] = NetworkGetNetworkIdFromEntity(guard)
        end
        SetModelAsNoLongerNeeded(model)
        self:_report("guards", { nets = nets })
    end

    function H:_guardsDead()
        -- si les gardes n'ont jamais été créés (le joueur désigné est parti), on débloque après 20 s
        if not self.guardNets then
            return self.doorsOpenAt ~= nil and GetGameTimer() - self.doorsOpenAt > 20000
        end
        for _, net in ipairs(self.guardNets) do
            local ped = EntityFromNet(net)
            if ped and not IsPedDeadOrDying(ped, true) then return false end
        end
        return true
    end

    function H:_handleLoot(pedCoords)
        local shown = false
        for net, bag in pairs(self.bags) do
            local obj = EntityFromNet(net)
            if obj then
                local oc = GetEntityCoords(obj)
                local dist = #(pedCoords - oc)
                if dist < 10.0 then
                    DrawMarker(20, oc.x, oc.y, oc.z + 0.2, 0, 0, 0, 180, 0, 0, 0.2, 0.2, 0.2, 255, 255, 255, 150, false, false, 2, true, false, false, false)
                end
                if dist < 15.0 and not shown then
                    ShowEventPrompt(oc, "Ramasser")
                    shown = true
                end
                if dist < PICKUP_DISTANCE and not bag.pending and IsControlJustPressed(0, 38) then
                    bag.pending = true
                    LoadAnim("pickup_object")
                    TaskPlayAnim(PlayerPedId(), "pickup_object", "pickup_low", 8.0, -8.0, 800, 49, 0.0, false, false, false)
                    PlaySoundFrontend(-1, "Bus_Schedule_Pickup", "DLC_PRISON_BREAK_HEIST_SOUNDS", 1)
                    self:_report("pickup", { net = net }, "pickup_" .. net)
                    SetTimeout(3000, function() if self.bags[net] then self.bags[net].pending = false end end)
                end
            end
        end
        if not shown then HideEventPrompt() end
    end

    function H:_loop()
        while self.running and not self.looted do
            local sleep = 500
            local ped = PlayerPedId()
            local pc = GetEntityCoords(ped)
            local veh = EntityFromNet(self.vehicleNet)

            if veh and #(pc - self.zone) < 150.0 then
                sleep = 0
                -- Réglages du véhicule par le joueur qui le contrôle
                if NetworkGetEntityOwner(veh) == PlayerId() and not self.vehSetup then
                    SetVehicleUndriveable(veh, true)
                    SetVehicleDoorsLocked(veh, 2)
                    self.vehSetup = true
                end

                local vc = GetEntityCoords(veh)
                if not self.doorsOpen then
                    if GetVehicleBodyHealth(veh) <= DOOR_BODY_HEALTH then
                        self:_report("updateDoors")
                    end
                    if #(pc - vc) <= 30.0 then
                        ShowEventPrompt(vc, opts.damagePrompt, "")
                    else
                        HideEventPrompt()
                    end
                elseif not self.lootReady then
                    if self.isSpawner and not self.guardsSpawned then
                        self:_spawnGuards(veh)
                    end
                    if self:_guardsDead() then
                        self:_report("guardsDead")
                    end
                    if #(pc - vc) <= 40.0 then
                        ShowEventPrompt(vc, opts.guardsPrompt, "")
                    else
                        HideEventPrompt()
                    end
                else
                    if not self.doorsSwung then
                        SetVehicleAlarm(veh, true)
                        SetVehicleAlarmTimeLeft(veh, 2147483647)
                        for i = 0, 9 do SetVehicleDoorOpen(veh, i, false, true) end
                        self.doorsSwung = true
                    end
                    self:_handleLoot(pc)
                end
            end
            Wait(sleep)
        end
        HideEventPrompt()
    end

    function H:OnStep(step, data)
        data = data or {}
        if data.id and data.id ~= self.id then return end

        if step == "doors_open" then
            self.doorsOpen = true
            self.doorsOpenAt = GetGameTimer()
            self.isSpawner = (data.spawner == GetPlayerServerId(PlayerId()))
        elseif step == "guards" then
            self.guardNets = data.nets or {}
        elseif step == "loot" then
            self.lootReady = true
            for _, b in ipairs(data.bags or {}) do
                local blip = AddBlipForCoord(b.x, b.y, b.z)
                SetBlipSprite(blip, 57)
                SetBlipScale(blip, 0.5)
                SetBlipColour(blip, 25)
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(opts.lootLabel)
                EndTextCommandSetBlipName(blip)
                self.bags[b.net] = { blip = blip }
            end
        elseif step == "bag_taken" then
            local bag = self.bags[data.net]
            if bag then
                if bag.blip then RemoveBlip(bag.blip) end
                self.bags[data.net] = nil
            end
        elseif step == "looted" then
            self.looted = true
        end
    end

    function H:OnTimer(remaining, timerBar)
        if not timerBar then return end
        -- la barre ne s'affiche que dans la zone de l'événement (cercle de 100 m + marge)
        timerBar:set("hidden", #(GetEntityCoords(PlayerPedId()) - self.zone) > 150.0)
        timerBar:set("title", opts.timerTitle)
        timerBar:set("titleColor", "orange")
        timerBar:set("value", string.format("%02d:%02d", math.floor(remaining / 60), remaining % 60))
    end

    function H:Stop()
        self.running = false
        HideEventPrompt()
        for _, bag in pairs(self.bags or {}) do
            if bag.blip then RemoveBlip(bag.blip) end
        end
        self.bags = {}
        if self.blip then RemoveBlip(self.blip) end
        if self.markerBlip then RemoveBlip(self.markerBlip) end
        -- Les entités (véhicule, gardes, sacs) sont supprimées par le serveur.
        if opts.endMessage then
            PRLF_Core.Notify(opts.endMessage)
        end
    end

    return H
end
