Citizen.CreateThread(function()
    local pedConfig = Kidnapping['start']['ped']
    LoadModel(pedConfig['model'])

    KidNapping['bossPed'] = CreatePed(4, GetHashKey(pedConfig['model']), pedConfig['pos']['x'], pedConfig['pos']['y'], pedConfig['pos']['z'] - 0.95, pedConfig['heading'], false, true)
    FreezeEntityPosition(KidNapping['bossPed'], true)
    SetEntityInvincible(KidNapping['bossPed'], true)
    SetBlockingOfNonTemporaryEvents(KidNapping['bossPed'], true)
    TaskStartScenarioInPlace(KidNapping['bossPed'], 'WORLD_HUMAN_SMOKING', 0, true)
end)

Citizen.CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local pedCo = GetEntityCoords(ped)
        local sleep = 1000
        local dist = #(pedCo - Kidnapping['start']['ped']['pos'])
        if dist <= 3.0 then
            sleep = 1
            if not KidNapping['kidnapped'] then
                ESX.ShowHelpNotification(L('kidnp.get_job'))
                if IsControlJustPressed(0, 38) then
                    if isRateLimited("startKidnapping", 3000) then
                        ESX.ShowNotification(L('rate_limited'))
                    else
                        KidnappingStart()
                    end
                end
            else
                ESX.ShowHelpNotification(L('kidnp.finish_job'))
                if IsControlJustPressed(0, 38) then
                    KidnappingFinish()
                end
            end
        end
        if KidNapping['sceneFinish'] then
            local cameraDist = #(pedCo - Kidnapping['query']['cameraPos'])
            DrawMarker(1, Kidnapping['query']['cameraPos'].x, Kidnapping['query']['cameraPos'].y, Kidnapping['query']['cameraPos'].z-1.0, 0, 0, 0, 0, 0, 0, 1.5001, 1.5001, 0.5001, 168, 104, 40, 255, 0, 0, 0, 0)

            if cameraDist <= 3.0 then
                sleep = 1
                ESX.ShowHelpNotification(L('kidnp.get_videorecord'))
                if IsControlJustPressed(0, 38) then
                    KidNapping['sceneFinish'] = false
                    KidNapping['checkVideo'] = true
                    ESX.ShowNotification(L('kidnp.go_laptop'))
                end
            end
        end
        if KidNapping['checkVideo'] then
            local laptopDist = #(pedCo - Kidnapping['query']['laptopScenePos'])
            DrawMarker(1, Kidnapping['query']['laptopScenePos'].x, Kidnapping['query']['laptopScenePos'].y, Kidnapping['query']['laptopScenePos'].z-1.0, 0, 0, 0, 0, 0, 0, 1.5001, 1.5001, 0.5001, 168, 104, 40, 255, 0, 0, 0, 0)

            if laptopDist <= 3.0 then
                sleep = 1
                ESX.ShowHelpNotification(L('kidnp.check_videorecord'))
                if IsControlJustPressed(0, 38) then
                    KidNapping['checkVideo'] = false
                    LaptopAnimation()
                    ESX.ShowNotification(L('kidnp.return_start'))
                end
            end
        end

        Citizen.Wait(sleep)
    end
end)