local _ENV = PRLF2_Env('blackmarket') -- PRLF_Core2 : environnement isolé (ryze_blackmarket)
Citizen.CreateThread(function()
    for _, point in pairs(Ryze.Points) do
        local pedHash = GetHashKey(point.ped.model)
        RequestModel(pedHash)
        while not HasModelLoaded(pedHash) do Wait(1) end

        local npc = CreatePed(1, pedHash, point.position.x, point.position.y, point.position.z - 0.98, point.position.w,
            false, false)

        SetPedDefaultComponentVariation(npc)
        SetPedRandomProps(npc)
        SetPedRandomComponentVariation(npc, true)

        if point.ped.scenario and point.ped.scenario ~= "" then
            TaskStartScenarioInPlace(npc, point.ped.scenario, 0, true)
        elseif point.ped.animDict and point.ped.animName then
            RequestAnimDict(point.ped.animDict)
            while not HasAnimDictLoaded(point.ped.animDict) do Wait(1) end
            TaskPlayAnim(npc, point.ped.animDict, point.ped.animName, 8.0, -8.0, -1, point.ped.animFlag or 1, 0, false,
                false, false)
        end

        FreezeEntityPosition(npc, point.ped.freeze)
        SetEntityInvincible(npc, point.ped.invincible)
        SetBlockingOfNonTemporaryEvents(npc, point.ped.blockEvents)
        SetPedCanRagdoll(npc, point.ped.canRagdoll)
        SetPedFleeAttributes(npc, 0, 0)
        SetPedCombatAttributes(npc, 46, true)

        point.spawnedPed = npc
    end

    while true do
        local sleep = 750
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        for _, point in pairs(Ryze.Points) do
            local distance = #(playerCoords - vector3(point.position.x, point.position.y, point.position.z))

            if distance < Ryze.DrawDistance then
                sleep = 0
                ESX.ShowHelpNotification(point.showNotification)

                if IsControlJustPressed(0, 38) then
                    CASFunctions.DisplayUI()
                end
            end
        end

        Citizen.Wait(sleep)
    end
end)


local LabelRevendication = {
    ["rich_district"] = "Kit de crochetage",
    ["ammo_lourdes"] = "Munitions lourdes",
    ["rev_sns"] = "Pistolet SNS",
    ["rev_pistolet"] = "Pistolet",
    ["ammo_pistolet"] = "Munitions pistolet",
    ["bank_atm"] = "Boitier de piratage",
    ["rev_c4"] = "C4",
}

CASFunctions = {
    DisplayUI = function()
        local Items = {}
        for i in pairs(Ryze.Items) do
            Items[#Items + 1] = {
                label = Ryze.Items[i].label,
                price = Ryze.Items[i].price,
                imageSrc = Ryze.Items[i].imageSrc,
                key = i,
                type = Ryze.Items[i].type,
                revendicationLabel = LabelRevendication[Ryze.Items[i].revendication] or "Aucune",
                revendication = Ryze.Items[i].revendication,
                quantity = Ryze.Items[i].quantity
            }
        end
        SendNUIMessage({
            action = "market",
            items = Items
        })
        SetNuiFocus(true, true)
    end
}


RegisterNUICallback("EscapeFromJs", function()
    SetNuiFocus(false, false)
end)

RegisterNUICallback("CompleteOrder", function(data, cb)
    if not data.item or not data.price then return end
    ESX.TriggerServerCallback("cas-server:BuyProducts", function(_)
        if (_) then
            Notify(Ryze.CompleteText)
        end
        cb(_)
    end, data)
end)

PRLF2_Done('blackmarket') -- PRLF_Core2 : fichier chargé jusqu'au bout
