local _ENV = PRLF2_Env('ryzedrugs') -- PRLF_Core2 : environnement isolé (ryze_drugs)
rDrugs.LimitCops           = 0
rDrugs.inDrugs             = false
rDrugs.selling             = false
rDrugs.searching           = false
rDrugs.activeBlips         = {}
rDrugs.activePeds          = {}
rDrugs.searchNotification  = false

rDrugs.NextDelayMin        = 1000
rDrugs.NextDelayMax        = 2000
rDrugs.MaxActivePeds       = 20
rDrugs.MaxActiveBlips      = 20

rDrugs._animLoaded_common  = false
rDrugs._animLoaded_handsup = false

rDrugs.ClientSpawnMinDist  = 20.0
rDrugs.ClientSpawnMaxDist  = 40.0
rDrugs.ClientSpawnTries    = 25

local ChairModels          = {
    `prop_folding_chair_01`,
    `prop_chair_01a`,
    `prop_chair_02a`,
    `prop_skid_chair_01`,
    `prop_skid_chair_02`,
}

local function IsPlayerSittingOnChair()
    local ped = PlayerPedId()
    if ped == 0 then return false end
    if IsPedInAnyVehicle(ped, false) then return false end

    if IsEntityAttachedToAnyObject(ped) then
        return true
    end

    if IsPedUsingAnyScenario(ped) then
        return true
    end

    if IsEntityPlayingAnim(
            ped,
            "amb@prop_human_seat_chair@male@generic@base",
            "base",
            3
        ) then
        return true
    end

    return false
end



local function toVec3(c)
    if not c then return nil end
    local t = type(c)
    if t == "vector3" then return c end
    if t == "vector4" then return vector3(c.x, c.y, c.z) end
    if t == "table" then
        local x = c.x or c[1]
        local y = c.y or c[2]
        local z = c.z or c[3]
        if x and y and z then return vector3(x + 0.0, y + 0.0, z + 0.0) end
    end
    return nil
end

function rDrugs:GetClientSpawnPoint(zoneName, playerPos)
    local zone = self.Zone and self.Zone[zoneName]
    if not zone or not zone.sellZone or #zone.sellZone == 0 then return nil end

    local pPos = toVec3(playerPos)
    if not pPos then return nil end

    local minD = tonumber(self.ClientSpawnMinDist) or 25.0
    local maxD = tonumber(self.ClientSpawnMaxDist) or 80.0
    if maxD < minD then maxD = minD end

    for i = 1, (self.ClientSpawnTries or 40) do
        local pt = zone.sellZone[math.random(1, #zone.sellZone)]
        local pos = toVec3(pt) or vector3(pt.x, pt.y, pt.z)

        if pos then
            local d = #(pos - pPos)
            if d >= minD and d <= maxD then
                return pos
            end
        end
    end

    local bestPos, bestDist = nil, 0.0
    for _, pt in ipairs(zone.sellZone) do
        local pos = toVec3(pt) or vector3(pt.x, pt.y, pt.z)
        if pos then
            local d = #(pos - pPos)
            if d > bestDist then
                bestDist = d
                bestPos = pos
            end
        end
    end

    return bestPos
end

local function selectQuantityMax4(playerCount, minItems, maxItems)
    playerCount = tonumber(playerCount) or 0
    if playerCount <= 0 then return 0 end

    minItems = tonumber(minItems) or 1
    maxItems = tonumber(maxItems) or minItems
    if maxItems < minItems then maxItems = minItems end

    local lower = math.max(1, math.min(minItems, playerCount))
    local upper = math.min(maxItems, playerCount)

    if lower > upper then return 0 end
    return math.random(lower, upper)
end


local function clamp(v, a, b)
    v = tonumber(v) or 0
    if v < a then return a end
    if v > b then return b end
    return v
end

local function normalizeSellFlee(sell, flee)
    sell = clamp(sell, 0, 100)
    flee = clamp(flee, 0, 100)
    local total = sell + flee
    if total > 100 then
        local scale = 100.0 / total
        sell = math.floor(sell * scale + 0.5)
        flee = math.floor(flee * scale + 0.5)
        local diff = (sell + flee) - 100
        if diff > 0 then
            if sell >= flee then sell = sell - diff else flee = flee - diff end
        end
    end
    return sell, flee
end

local function decideOutcome(sellChance, fleeChance)
    local roll = math.random(1, 100)
    if roll <= sellChance then
        return "sell", roll
    elseif roll <= (sellChance + fleeChance) then
        return "flee", roll
    else
        return "no_interest", roll
    end
end

local function MakeEntityFaceEntity(entity1, entity2)
    local p1 = GetEntityCoords(entity1, false)
    local p2 = GetEntityCoords(entity2, false)
    local dx = p2.x - p1.x
    local dy = p2.y - p1.y
    local heading = GetHeadingFromVector_2d(dx, dy)
    SetEntityHeading(entity1, heading)
end

local function SafeDeleteEntity(ent)
    if ent and DoesEntityExist(ent) then
        DeleteEntity(ent)
    end
end

function rDrugs:RandomPointFar(name, playerCoords, minDist, maxDist)
    local zone = self.Zone[name]
    if not zone or not zone.sellZone or #zone.sellZone == 0 then return false end

    minDist = tonumber(minDist) or 35.0
    maxDist = tonumber(maxDist) or 90.0

    -- essaye plusieurs tirages pour trouver un point assez loin
    for i = 1, 25 do
        local pt = zone.sellZone[math.random(1, #zone.sellZone)]
        local p = vector3(pt.x, pt.y, pt.z)
        local d = #(playerCoords - p)
        if d >= minDist and d <= maxDist then
            return pt
        end
    end

    -- fallback si aucun point ne match (au pire prend un point random)
    return zone.sellZone[math.random(1, #zone.sellZone)]
end

rDrugs.PedModels = {
    "a_m_m_skater_01", "a_m_m_bevhills_01", "a_m_m_bevhills_02",
    "a_m_m_business_01", "a_m_m_eastsa_01", "a_m_m_hillbilly_01",
    "a_m_m_hillbilly_02", "a_m_m_salton_01", "a_m_y_hipster_01",
    "a_m_y_hipster_02", "a_m_y_hipster_03", "a_m_y_runner_01",
    "a_m_y_stwhi_01", "a_f_y_hipster_01", "a_f_y_hipster_02",
    "a_f_y_hipster_03", "a_f_y_bevhills_01", "a_f_y_bevhills_02",
    "a_f_y_vinewood_01", "a_f_y_vinewood_02",
}

function rDrugs:GetRandomPedModel(data)
    local list = (data and data.pedModels and #data.pedModels > 0) and data.pedModels or rDrugs.PedModels
    if not list or #list == 0 then return "a_m_m_skater_01" end
    return list[math.random(1, #list)]
end

function rDrugs:CreateBlips(coords, name)
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 140)
    SetBlipColour(blip, 5)
    SetBlipScale(blip, 0.8)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(name)
    EndTextCommandSetBlipName(blip)

    table.insert(rDrugs.activeBlips, blip)
    if #rDrugs.activeBlips > rDrugs.MaxActiveBlips then
        local old = table.remove(rDrugs.activeBlips, 1)
        if DoesBlipExist(old) then RemoveBlip(old) end
    end
    return blip
end

function rDrugs:CreatePed(modelName, position)
    local hash = GetHashKey(modelName)
    if not IsModelInCdimage(hash) or not IsModelValid(hash) then
        print(("[rDrugs] Invalid model '%s', fallback skater."):format(modelName))
        hash = GetHashKey("a_m_m_skater_01")
    end

    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(10)
    end

    local ped = CreatePed(4, hash, position.x, position.y, position.z, 0.0, false, true)
    local plyPed = PlayerPedId()
    SetEntityHeading(ped, GetEntityHeading(plyPed))
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_SMOKING", 0, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityVisible(ped, true, false)
    SetEntityAlpha(ped, 255, false)
    SetEntityCollision(ped, true, true)
    SetModelAsNoLongerNeeded(hash)

    table.insert(rDrugs.activePeds, ped)
    if #rDrugs.activePeds > rDrugs.MaxActivePeds then
        local old = table.remove(rDrugs.activePeds, 1)
        SafeDeleteEntity(old)
    end

    Citizen.CreateThread(function()
        local timeout = 120
        while timeout > 0 do
            Wait(1000)
            if not DoesEntityExist(ped) then break end
            timeout = timeout - 1
        end
    end)

    return ped
end

function rDrugs:ScheduleNextClient(delay)
    if not rDrugs.inDrugs then return end
    if rDrugs.searching or rDrugs.selling then return end

    local d = tonumber(delay)
    if not d then
        local min = tonumber(rDrugs.NextDelayMin) or 4000
        local max = tonumber(rDrugs.NextDelayMax) or 8000
        if max < min then max = min end
        d = math.random(min, max)
    end

    Citizen.CreateThread(function()
        Wait(d)
        if rDrugs.inDrugs and not rDrugs.searching and not rDrugs.selling then
            rDrugs:sell(555)
        end
    end)
end

local function ensureCommonAnim()
    if rDrugs._animLoaded_common then return end
    RequestAnimDict("mp_common")
    while not HasAnimDictLoaded("mp_common") do Wait(10) end
    rDrugs._animLoaded_common = true
end

local function ensureHandsUpAnim()
    if rDrugs._animLoaded_handsup then return end
    RequestAnimDict("missheist_agency2ahands_up")
    while not HasAnimDictLoaded("missheist_agency2ahands_up") do Wait(10) end
    rDrugs._animLoaded_handsup = true
end

function rDrugs:Selling(data)
    ensureCommonAnim()

    local plyPed = PlayerPedId()
    MakeEntityFaceEntity(data.ped, plyPed)
    TaskLookAtEntity(data.ped, plyPed, 1000, 2048, 3)
    SetPedTalk(data.ped)
    PlayAmbientSpeech1(data.ped, 'GENERIC_HI', 'SPEECH_PARAMS_STANDARD')

    local isSitting = IsPedUsingAnyScenario(plyPed) or IsEntityAttachedToAnyObject(plyPed)

    if isSitting then
        TaskPlayAnim(plyPed, 'mp_common', 'gesture_you_soft', 8.0, 8.0, 600, 49, 1.0, false, false, false)
    else
        TaskPlayAnim(plyPed, 'mp_common', 'givetake1_a', 8.0, 8.0, 600, 0, 1.0, false, false, false)
    end

    TaskPlayAnim(data.ped, 'mp_common', 'givetake1_a', 8.0, 8.0, 600, 0, 1.0, false, false, false)

    Wait(600)

    PlaySoundFrontend(-1, "Bomb_Disarmed", "GTAO_Speed_Convoy_Soundset", true)
    TaskWanderStandard(data.ped, 10.0, 10)
    PlayAmbientSpeech1(data.ped, 'GENERIC_THANKS', 'SPEECH_PARAMS_STANDARD')

    Wait(10500)

    rDrugs.selling = false
    self:ScheduleNextClient()
end

function rDrugs:MakePedFlee(data)
    local plyPed = PlayerPedId()

    ClearPedTasksImmediately(data.ped)
    FreezeEntityPosition(data.ped, false)
    SetEntityInvincible(data.ped, false)
    SetBlockingOfNonTemporaryEvents(data.ped, false)
    PlayAmbientSpeech1(data.ped, 'SCARED', 'SPEECH_PARAMS_FORCE')

    ensureHandsUpAnim()
    TaskPlayAnim(data.ped, "missheist_agency2ahands_up", "handsup_anxious", 8.0, -8.0, 1200, 0, 0.0, false, false, false)
    TaskSmartFleePed(data.ped, plyPed, 100.0, -1, true, true)
    PlaySoundFrontend(-1, "Hack_Failed", "DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS", true)

    Wait(10500)
    data.ped = nil
    if data.blips then RemoveBlip(data.blips) end

    rDrugs.selling = false
    self:ScheduleNextClient()
end

function rDrugs:trySell(data, requestClient)
    local uiSell = data.percentage and (data.percentage.Sell or data.percentage.sell or 0) or 0
    local uiFlee = data.percentage and (data.percentage.Fuir or data.percentage.Flee or 0) or 0
    local uiCops = data.percentage and (data.percentage.Cops or 0) or 0

    local sellChance, fleeChance = normalizeSellFlee(uiSell, uiFlee)
    local copsChance = clamp(uiCops, 0, 100)

    local outcome, roll = decideOutcome(sellChance, fleeChance)

    local callPolice = (math.random(1, 100) <= copsChance)
    if callPolice then
        TriggerServerEvent("rDrugs:AlertPolice", data.sellZone, GetEntityCoords(PlayerPedId()))
    end

    if outcome == "sell" then
        ESX.TriggerServerCallback("rDrugs:SellItem", function(success, item, count)
            if success then
                self:Selling(data)
            else
                if item then
                    ESX.ShowNotification("~r~Vous n'avez pas assez de " .. item .. " à vendre.")
                else
                    ESX.ShowNotification("~r~Vous n'avez rien à vendre. (2)")
                end
                rDrugs.selling = false
                self:StopDrugs()
            end
        end, data, requestClient)
    elseif outcome == "flee" then
        self:MakePedFlee(data)
    else
        if data.ped then
            TaskWanderStandard(data.ped, 10.0, 10)
            Wait(3000)
            SafeDeleteEntity(data.ped)
            data.ped = nil
        end
        rDrugs.selling = false
        self:ScheduleNextClient()
    end
end

function rDrugs:findedPerson(data, requestClient)
    data.ped = nil
    data.blips = nil

    local plyPed = PlayerPedId()
    local playerPos = GetEntityCoords(plyPed)

    local spawnPoint = self:GetClientSpawnPoint(data.sellZone, playerPos)
    if not spawnPoint then
        spawnPoint = toVec3(data.findPerson) or vector3(data.findPerson.x, data.findPerson.y, data.findPerson.z)
    end

    if not (data and data.sellZone and spawnPoint) then return end

    local model = self:GetRandomPedModel(data)
    data.ped = self:CreatePed(model, spawnPoint)

    -- IMPORTANT: le ped doit pouvoir bouger
    ClearPedTasksImmediately(data.ped)
    FreezeEntityPosition(data.ped, false)
    SetEntityInvincible(data.ped, false)
    SetBlockingOfNonTemporaryEvents(data.ped, false)

    -- Marche vers toi (navmesh)
    TaskGoToEntity(data.ped, plyPed, -1, 2.0, 1.2, 1073741824, 0)
    SetPedKeepTask(data.ped, true)

    -- Blip sur le client
    local blip = AddBlipForEntity(data.ped)
    SetBlipSprite(blip, 140)
    SetBlipColour(blip, 5)
    SetBlipScale(blip, 0.8)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Client")
    EndTextCommandSetBlipName(blip)
    data.blips = blip

    -- Texte help
    local formattedNotificationHelp = ""
    for k, v in pairs(requestClient) do
        if v then
            local label = data.itemInfo and data.itemInfo.label or k
            formattedNotificationHelp = label .. " : " .. v
            break
        end
    end

    local interactionTimeout = GetGameTimer() + (120 * 1000)
    local hasArrived = false

    while rDrugs.selling and rDrugs.inDrugs do
        if not DoesEntityExist(data.ped) then
            rDrugs.selling = false
            break
        end

        local pPos = GetEntityCoords(plyPed)
        local pedPos = GetEntityCoords(data.ped)
        local dist = #(pPos - pedPos)

        if GetGameTimer() > interactionTimeout then
            ESX.ShowNotification("~r~Le client a mis trop de temps.")
            rDrugs.selling = false
            self:ScheduleNextClient(1500)
            break
        end

        if dist <= 2.5 and not hasArrived then
            hasArrived = true
            ClearPedTasks(data.ped)
            MakeEntityFaceEntity(data.ped, plyPed)
            TaskLookAtEntity(data.ped, plyPed, -1, 2048, 3)
        end

        if dist <= 2.5 then
            ESX.ShowHelpNotification("Appuyer sur ~INPUT_CONTEXT~ pour vendre ~b~" ..
                formattedNotificationHelp .. "~s~ au client")

            if IsControlJustPressed(0, 38) then
                rDrugs:trySell(data, requestClient)
                break
            end
        elseif hasArrived and dist > 3.0 then
            -- si tu bouges, il te suit
            TaskGoToEntity(data.ped, plyPed, -1, 2.0, 1.2, 1073741824, 0)
            hasArrived = false
        end

        Wait(0)
    end

    if data.blips then RemoveBlip(data.blips) end
    if data.ped and not rDrugs.selling then
        TaskWanderStandard(data.ped, 10.0, 10)
        SetTimeout(10 * 1000, function()
            SafeDeleteEntity(data.ped)
        end)
    end
end

local function tablelength(T)
    local count = 0
    for _ in pairs(T) do count = count + 1 end
    return count
end

function rDrugs:sell(next)
    if rDrugs.searching then
        rDrugs.searchNotification = true
        rDrugs:StopDrugs()
        return
    end

    if next == 555 then
        ESX.ShowNotification("🌿 Recherche de clients...\n[~y~/drogue pour arrêter~s~]")
    end

    ESX.TriggerServerCallback("rDrugs:CheckCops", function(cops)
        if not rDrugs.inDrugs then return end
        if cops < rDrugs.LimitCops then
            ESX.ShowNotification("~r~Il n'y a pas assez de policiers en ville.")
            rDrugs:StopDrugs()
            return
        end

        ESX.TriggerServerCallback("gemini_guetteur:getNbGuetteurs", function(guetteurCount)
            if guetteurCount < 2 then
                ESX.ShowNotification("~r~Vous devez placer au moins 2 guetteurs pour vendre ici !")
                rDrugs:StopDrugs()
                return
            end

            local plyPed = PlayerPedId()
            local playerPosition = GetEntityCoords(plyPed)

            if not rDrugs.Zone then
                ESX.ShowNotification("~r~Les zones de drogue ne sont pas chargées.")
                return
            end

            local selectedZone = { distance = 0.0, name = false, radius = 0.0 }
            for k, v in pairs(rDrugs.Zone) do
                local zonePos = vector3(v.coords.x, v.coords.y, v.coords.z)
                local distance = #(playerPosition - zonePos)
                local zoneRadius = v.radius or 100.0
                if distance < zoneRadius then
                    selectedZone.distance = distance
                    selectedZone.name = k
                    selectedZone.radius = zoneRadius
                    selectedZone.coords = zonePos
                    break
                end
            end

            if not selectedZone.name then
                ESX.ShowNotification("~r~Vous n'êtes pas dans une zone de drogue.")
                return
            end

            local distToCenter = #(playerPosition - selectedZone.coords)
            if distToCenter > 5.0 then
                ESX.ShowNotification("~r~Rapprochez-vous du point central de la zone pour vendre.")
                SetNewWaypoint(selectedZone.coords.x, selectedZone.coords.y)
                rDrugs:StopDrugs()
                return
            end

            local zone = rDrugs.Zone[selectedZone.name]
            local availableItems = {}
            if zone.itemSells then
                for _, v in pairs(zone.itemSells) do
                    local item = v.item
                    local itemCount = exports.ox_inventory:GetItemCount(item) or 0
                    if itemCount >= (v.minItems or 1) then
                        table.insert(availableItems, {
                            item = item,
                            count = itemCount,
                            label = v.label or item,
                            minItems = v.minItems or 1,
                            maxItems = v.maxItems or v.minItems or 1
                        })
                    end
                end
                if tablelength(availableItems) <= 0 then
                    ESX.ShowNotification("~r~Vous n'avez pas d'objets à vendre. (1)")
                    rDrugs:StopDrugs()
                    return
                end
            end

            local randomPoint = rDrugs:RandomPointFar(selectedZone.name, playerPosition, 35.0, 90.0)
            if not randomPoint then
                ESX.ShowNotification("~r~Aucun point de spawn PNJ trouvé pour cette zone.")
                rDrugs:ScheduleNextClient(1000)
                return
            end

            rDrugs.selling = false
            rDrugs.searching = true

            local waitTime = 5 * 1000
            Citizen.CreateThread(function()
                while rDrugs.searching and rDrugs.inDrugs do
                    Wait(100)
                    waitTime = waitTime - 100

                    local currentPos = GetEntityCoords(plyPed)
                    if #(currentPos - selectedZone.coords) > 10.0 then
                        ESX.ShowNotification("~r~Vous avez quitté le point de vente.")
                        rDrugs:StopDrugs()
                        return
                    end

                    if waitTime <= 0 then
                        rDrugs.searching = false
                        rDrugs.selling = true

                        local sellSystem = { sellZone = selectedZone.name, findPerson = randomPoint }
                        local selectedItemInfo = availableItems[math.random(1, #availableItems)]
                        local quantity = selectQuantityMax4(
                            selectedItemInfo.count,
                            selectedItemInfo.minItems,
                            selectedItemInfo.maxItems
                        )
                        if quantity <= 0 then
                            ESX.ShowNotification("~r~Quantité insuffisante pour vendre.")
                            rDrugs.selling = false
                            rDrugs:ScheduleNextClient(3000)
                            return
                        end

                        local clientRequests = {}
                        clientRequests[selectedItemInfo.item] = quantity
                        sellSystem.itemInfo = { label = selectedItemInfo.label, quantity = quantity }
                        sellSystem.percentage = {
                            Fuir = zone.Fuir or 20,
                            Sell = zone.Sell or 60,
                            Cops = zone.Cops or 30
                        }

                        rDrugs:findedPerson(sellSystem, clientRequests)
                        break
                    end
                end
            end)
        end)
    end)
end

function rDrugs:StopDrugs()
    rDrugs.selling = false
    rDrugs.searching = false
    rDrugs.inDrugs = false

    for _, blip in pairs(rDrugs.activeBlips) do
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end
    rDrugs.activeBlips = {}

    for _, ped in pairs(rDrugs.activePeds) do
        SafeDeleteEntity(ped)
    end
    rDrugs.activePeds = {}

    rDrugs.lastZone = nil
    rDrugs.lastClient = nil

    if rDrugs.searchNotification then
        ESX.ShowNotification("~r~Recherche annulée.")
    else
        ESX.ShowNotification("~r~Vente de drogue interrompue.")
    end
    rDrugs.searchNotification = false
end

RegisterCommand("drogue", function()
    if not IsPlayerSittingOnChair() then
        ESX.ShowNotification("~r~Tu dois être assis sur une chaise pour vendre.")
        return
    end

    if rDrugs.selling or rDrugs.searching then
        rDrugs:StopDrugs()
    else
        rDrugs.inDrugs = true
        ESX.TriggerServerCallback("rDrugs:CheckCops", function(cops)
            if cops >= rDrugs.LimitCops then
                rDrugs:sell(555)
            else
                ESX.ShowNotification("~r~Il n'y a pas assez de policiers en ville.")
                rDrugs:StopDrugs()
            end
        end)
    end
end)

Citizen.CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(100) end
    ESX.TriggerServerCallback('rDrugs:checkLicense', function(isAdmin, zones)
        if zones then
            rDrugs.Zone = zones
            print("[rDrugs] Client zones loaded.")
        end
    end)
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.TriggerServerCallback('rDrugs:checkLicense', function(isAdmin, zones)
        if zones then rDrugs.Zone = zones end
    end)
end)

PRLF2_Done('ryzedrugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
