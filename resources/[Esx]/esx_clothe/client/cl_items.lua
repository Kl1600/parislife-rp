local displayOnscreenKeyboard = DisplayOnscreenKeyboard
function DisplayOnscreenKeyboard(p0, windowTitle, p2, defaultText, defaultConcat1, defaultConcat2, defaultConcat3, maxInputLength)
    return displayOnscreenKeyboard(p0 or false, windowTitle or "FMMC_KEY_TIP8", p2 or "", defaultText or "", defaultConcat1 or "", defaultConcat2 or "", defaultConcat3 or "", maxInputLength or 100)
end

ESX = exports["es_extended"]:getSharedObject()
Clothes = Clothes or {}


function TaskPlayAnimToPlayer(animData, duration, flag, ped, position)
    if type(animData) ~= "table" then
        animData = { animData }
    end

    ped = ped or GetPlayerPed(-1)
    flag = flag and tonumber(flag) or false

    if not animData or not animData[1] or string.len(animData[1]) < 1 then
        return
    end

    if IsEntityPlayingAnim(ped, animData[1], animData[2], 3) or IsPedActiveInScenario(ped) then
        ClearPedTasks(ped)
        return
    end

    Citizen.CreateThread(function()
        TaskForceAnimPlayer(animData, flag, { ped = ped, time = duration, pos = position })
    end)
end

local humanScenarios = { "WORLD_HUMAN_MUSICIAN", "WORLD_HUMAN_CLIPBOARD" }

local scenarioAnimations = {
    ["WORLD_HUMAN_BUM_WASH"] = { "amb@world_human_bum_wash@male@high@idle_a", "idle_a" },
    ["WORLD_HUMAN_SIT_UPS"] = { "amb@world_human_sit_ups@male@idle_a", "idle_a" },
    ["WORLD_HUMAN_PUSH_UPS"] = { "amb@world_human_push_ups@male@base", "base" },
    ["WORLD_HUMAN_BUM_FREEWAY"] = { "amb@world_human_bum_freeway@male@base", "base" },
    ["WORLD_HUMAN_CLIPBOARD"] = { "amb@world_human_clipboard@male@base", "base" },
    ["WORLD_HUMAN_VEHICLE_MECHANIC"] = { "amb@world_human_vehicle_mechanic@male@base", "base" }
}

function TaskForceAnimPlayer(animData, flag, options)
    flag = flag and tonumber(flag) or false
    options = options or {}

    local ped = options.ped or GetPlayerPed(-1)
    local duration = options.time
    local clearTasks = options.clearTasks
    local position = options.pos
    local angle = options.ang

    if IsPedInAnyVehicle(ped) and (not flag or flag < 40) then
        return
    end

    if not clearTasks then
        ClearPedTasks(ped)
    end

    if not animData[2] and scenarioAnimations[animData[1]] and GetEntityModel(ped) == -1667301416 then
        animData = scenarioAnimations[animData[1]]
    end

    if animData[2] and not HasAnimDictLoaded(animData[1]) then
        if not DoesAnimDictExist(animData[1]) then
            return
        end
        RequestAnimDict(animData[1])
        while not HasAnimDictLoaded(animData[1]) do
            Citizen.Wait(10)
        end
    end

    if not animData[2] then
        ClearAreaOfObjects(GetEntityCoords(ped), 1.0)
        TaskStartScenarioInPlace(ped, animData[1], -1, not TableHasValue(humanScenarios, animData[1]))
    else
        -- Sinon, jouer l'animation avec ou sans position avancée.
        if not position then
            TaskPlayAnim(ped, animData[1], animData[2], 8.0, -8.0, -1, flag or 44, 1, 0, 0, 0, 0)
        else
            TaskPlayAnimAdvanced(ped, animData[1], animData[2], position.x, position.y, position.z, angle.x, angle.y, angle.z, 8.0, -8.0, -1, 1, 1, 0, 0, 0)
        end
    end

    if duration and type(duration) == "number" then
        Citizen.Wait(duration)
        ClearPedTasks(ped)
    end

    if not options.dict then
        RemoveAnimDict(animData[1])
    end
end

-- Fonction utilitaire pour vérifier si une table contient une valeur.
function TableHasValue(tbl, value, key)
    if not tbl or not value or type(tbl) ~= "table" then
        return
    end

    for index, item in pairs(tbl) do
        if key and item[key] == value or item == value then
            return true, index
        end
    end
end

Clothes.ListType = {
    {meMessage = "enfile un t-shirt.", type = "tshirt", id = "tshirt_1", id2 = "tshirt_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    {meMessage = "enfile un haut.", type = "torso", id = "torso_1", id2 = "torso_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    {meMessage = "enfile des manches.", type = "arms", id = "arms", id2 = "arms_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    {meMessage = "enfile un pantalon.", type = "pants", id = "pants_1", id2 = "pants_2", anim = {'clothingtrousers', 'try_trousers_neutral_c'}},
    {meMessage = "enfile des chaussures.", type = "shoes", id = "shoes_1", id2 = "shoes_2", anim = {'clothingshoes', 'try_shoes_neutral_d'}},
    {meMessage = "enfile un masque.", type = "mask", id = "mask_1", id2 = "mask_2", anim = {'misscommon@van_put_on_masks', 'put_on_mask_ps'}},
    {meMessage = "enfile un gilet pare-balles.", type = "bproof", id = "bproof_1", id2 = "bproof_2", anim = {'clothingtie', 'try_tie_neutral_b'}},
    {meMessage = "enfile une chaîne.", type = "chain", id = "chain_1", id2 = "chain_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    {meMessage = "enfile un casque.", type = "helmet", id = "helmet_1", id2 = "helmet_2", anim = {'misscommon@van_put_on_masks', 'put_on_mask_ps'}},
    {meMessage = "enfile des lunettes.", type = "glasses", id = "glasses_1", id2 = "glasses_2", anim = {'clothingspecs', 'try_glasses_positive_a'}},
    {meMessage = "enfile une montre.", type = "watches", id = "watches_1", id2 = "watches_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    {meMessage = "enfile un bracelet.", type = "bracelets", id = "bracelets_1", id2 = "bracelets_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    {meMessage = "enfile un sac.", type = "bags", id = "bags_1", id2 = "bags_2", anim = {'clothingshirt', 'try_shirt_negative_a'}},
    {meMessage = "enfile un accessoire pour les oreilles.", type = "ears", id = "ears_1", id2 = "ears_2", anim = {'clothingshirt', 'try_shirt_negative_a'}},
}

function IsPedPeds() -- Si le joueur est un Homme
    local pPed = PlayerPedId()
    if IsPedModel(pPed, GetHashKey("mp_m_freemode_01")) then 
        return true 
    elseif IsPedModel(pPed, GetHashKey("mp_f_freemode_01")) then 
        return false 
    else
        return "ped"
    end
end

function FindDataType(type)
    for k,v in pairs(Clothes.ListType) do
        if v.type == type then
            return v
        end
    end

    return nil
end

local menuItems = {}
table.insert(menuItems, {id = 15, id2 = 15, type = "tshirt", color = 0})
table.insert(menuItems, {id = 15, id2 = 15, type = "torso", color = 0})
table.insert(menuItems, {id = 15, id2 = 15, type = "arms", color = 0})
table.insert(menuItems, {id = 61, id2 = 15, type = "pants", color = 0}) -- ParislifeRP : caleçon (homme 61 / femme 15)
table.insert(menuItems, {id = 34, id2 = 34, type = "shoes", color = 0})
table.insert(menuItems, {id = 0, id2 = 0, type = "mask", color = 0})
table.insert(menuItems, {id = 0, id2 = 0, type = "bproof", color = 0})
table.insert(menuItems, {id = 0, id2 = 0, type = "chain", color = 0})
table.insert(menuItems, {id = -1, id2 = -1, type = "helmet", color = 0})
table.insert(menuItems, {id = 0, id2 = 0, type = "glasses", color = 0})
table.insert(menuItems, {id = -1, id2 = -1, type = "watches", color = 0})
table.insert(menuItems, {id = -1, id2 = -1, type = "bracelets", color = 0})
table.insert(menuItems, {id = 0, id2 = 0, type = "bags", color = 0})
table.insert(menuItems, {id = 33, id2 = 0, type = "ears", color = 0})

-- ParislifeRP : enlever le pantalon met le caleçon du bon sexe (texture 0)
local function RemovePants(selected, dataTenu0)
    local female = IsPedModel(PlayerPedId(), GetHashKey("mp_f_freemode_01"))
    TriggerEvent("skinchanger:change", selected.id, tonumber(female and dataTenu0.id2 or dataTenu0.id))
    TriggerEvent("skinchanger:change", selected.id2, 0)
end

function GetDataTenu0(type) 
    for k,v in pairs(menuItems) do
        if v.type == type then
            return v 
        end
    end

    return nil
end

RegisterNetEvent("ryze_clothing:setClothes")
AddEventHandler("ryze_clothing:setClothes", function(id, item)  
    local playerPed = PlayerPedId()
    if IsPedInAnyVehicle(playerPed, false) then
        Clothes.Notify('Vous ne pouvez pas vous changer ~r~dans un véhicule~s~.')
        return
    end

    if item then
        local selected = FindDataType(item.metadata.type)
        if selected then
            TriggerEvent('animations:playAnimation', "clothingtie", "try_tie_positive_a", {EmoteMoving = true, EmoteDuration = 5000})

            TriggerEvent('skinchanger:getSkin', function(currentSkin)
                ExecuteCommand("me "..selected.meMessage)
                TriggerEvent("skinchanger:change", selected.id, tonumber(item.metadata.id))
                TriggerEvent("skinchanger:change", selected.id2, tonumber(item.metadata.color))
                Wait(100)
            end)
        end
    end
end)



RegisterNetEvent("ryze_clothing:enleveClothes")
AddEventHandler("ryze_clothing:enleveClothes", function(id, item, tenuesDetected)  
    local playerPed = PlayerPedId()
    if IsPedInAnyVehicle(playerPed, false) then
        Clothes.Notify('Vous ne pouvez pas vous changer ~r~dans un véhicule~s~.')
        return
    end

    if item then
        local selected = FindDataType(item.metadata.type)
        if selected then
            local dataTenu0 = GetDataTenu0(item.metadata.type)
            if tenuesDetected ~= nil then
                local reazeazeza = {}
                for k,v in pairs(tenuesDetected.metadata.data) do
                    if v.type.id == selected.id then
                        reazeazeza = v
                    end
                end

                if reazeazeza.texture then
                    TriggerEvent("skinchanger:change", selected.id, reazeazeza.texture)
                    TriggerEvent("skinchanger:change", selected.id2, reazeazeza.texture2)
                    Wait(100)
                elseif item.metadata.type == "pants" then
                    RemovePants(selected, dataTenu0)
                else
                    TriggerEvent("skinchanger:change", selected.id, tonumber(dataTenu0.id))
                    TriggerEvent("skinchanger:change", selected.id, tonumber(dataTenu0.id2))
                end
            else
                if dataTenu0 then
                    TriggerEvent('skinchanger:getSkin', function(currentSkin)
                        TriggerEvent('animations:playAnimation', "clothingtie", "try_tie_positive_a", {EmoteMoving = true, EmoteDuration = 5000})
                        if item.metadata.type == "pants" then
                            RemovePants(selected, dataTenu0)
                        else
                            TriggerEvent("skinchanger:change", selected.id, tonumber(dataTenu0.id))
                        end
                        Wait(100)
                    end)
                end
            end
        end
    end

    TriggerEvent('skinchanger:getSkin', function(skin)
        TriggerServerEvent('esx_skin:save', skin)
    end)
end)



RegisterNetEvent("ryze_clothing:setTenues")
AddEventHandler("ryze_clothing:setTenues", function(id, item)  
    local playerPed = PlayerPedId()
    if IsPedInAnyVehicle(playerPed, false) then
        Clothes.Notify('Vous ne pouvez pas vous changer ~r~dans un véhicule~s~.')
        return 
    end

    if item then
        local change = {}
        for k, v in pairs(item.metadata.data) do
            change[v.type.id] = v.texture
            change[v.type.id2] = v.texture2
        end

        TriggerEvent('skinchanger:getSkin', function(skin)
            TriggerEvent('animations:playAnimation', "clothingtie", "try_tie_positive_a", {EmoteMoving = true, EmoteDuration = 5000})
            ExecuteCommand("me enfile une tenue")
            TriggerEvent('skinchanger:loadClothes', skin, change)
            Wait(100)
        end)

        TriggerEvent('skinchanger:getSkin', function(skin)
            TriggerServerEvent('esx_skin:save', skin)
        end)
    end
end)

RegisterNetEvent('animations:playAnimation')
AddEventHandler('animations:playAnimation', function(animDict, animName, options)
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Citizen.Wait(100)
    end
    TaskPlayAnim(PlayerPedId(), animDict, animName, 8.0, 8.0, options.EmoteDuration or -1, 49, 0, options.EmoteMoving, false, false, false)
end)


local clothMapping = {
    [31] = {name = 'cloth_helmet', type = "helmet", id = "helmet_1", id2 = "helmet_2", anim = {'misscommon@van_put_on_masks', 'put_on_mask_ps'}},
    [32] = {name = 'cloth_tshirt', type = "tshirt", id = "tshirt_1", id2 = "tshirt_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    [33] = {name = 'cloth_torso', type = "torso", id = "torso_1", id2 = "torso_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    [34] = {name = 'cloth_bproof', type = "bproof", id = "bproof_1", id2 = "bproof_2", anim = {'clothingtie', 'try_tie_neutral_b'}},
    [35] = {name = 'cloth_arms', type = "arms", id = "arms", id2 = "arms_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    [36] = {name = 'cloth_pants', type = "pants", id = "pants_1", id2 = "pants_2", anim = {'clothingtrousers', 'try_trousers_neutral_c'}},
    [37] = {name = 'cloth_shoes', type = "shoes", id = "shoes_1", id2 = "shoes_2", anim = {'clothingshoes', 'try_shoes_neutral_d'}},
    [38] = {name = 'cloth_mask', type = "mask", id = "mask_1", id2 = "mask_2", anim = {'misscommon@van_put_on_masks', 'put_on_mask_ps'}},
    [39] = {name = 'cloth_glasses', type = "glasses", id = "glasses_1", id2 = "glasses_2", anim = {'clothingspecs', 'try_glasses_positive_a'}},
    [40] = {name = 'cloth_ears', type = "ears", id = "ears_1", id2 = "ears_2", anim = {'clothingshirt', 'try_shirt_negative_a'}},
    [41] = {name = 'cloth_chain', type = "chain", id = "chain_1", id2 = "chain_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    [42] = {name = 'cloth_bracelets', type = "bracelets", id = "bracelets_1", id2 = "bracelets_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    [43] = {name = 'cloth_watches', type = "watches", id = "watches_1", id2 = "watches_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    [44] = {name = 'cloth_decals', type = "decals", id = "decals_1", id2 = "decals_2", anim = {'clothingtie', 'try_tie_neutral_d'}},
    [45] = {name = 'cloth_bags', type = "bags", id = "bags_1", id2 = "bags_2", anim = {'clothingshirt', 'try_shirt_negative_a'}},
}

RegisterNetEvent("ryze_clothing:enleveClothesAll")
AddEventHandler("ryze_clothing:enleveClothesAll", function(except)
    local playerPed = PlayerPedId()
    if IsPedInAnyVehicle(playerPed, false) then
        Clothes.Notify('Vous ne pouvez pas vous changer ~r~dans un véhicule~s~.')
        return
    end

    except = except or {} 
    for k, v in pairs(clothMapping) do
        if not except[k] then
            local dataTenu0 = GetDataTenu0(v.type)
            if dataTenu0 then
                TriggerEvent('animations:playAnimation', "clothingtie", "try_tie_positive_a", {EmoteMoving = true, EmoteDuration = 5000})
                if v.type == "pants" then
                    RemovePants(v, dataTenu0)
                else
                    TriggerEvent("skinchanger:change", v.id, tonumber(dataTenu0.id))
                    TriggerEvent("skinchanger:change", v.id2, tonumber(dataTenu0.color))
                end
            end
        end
    end

    Wait(300)

    TriggerEvent('skinchanger:getSkin', function(skin)
        TriggerServerEvent('esx_skin:save', skin)
    end)
end)