local SendedPoliceAlert = false
KidNapping = {
    ['objects'] = {},
    ['scenes'] = {},
    ['bossPed'] = nil,
    ['kidnappedPed'] = nil,
    ['sceneFinish'] = false,
    ['checkVideo'] = false,
    ['kidnapped'] = false,
    ['query'] = false,
    ['attached'] = false,
    ['chair'] = nil,
    ['camera'] = nil,
    ['tripod'] = nil,
    ['blindfoldObject'] = nil,
    ['sceneObject'] = nil,
    ['kidnappingBlip'] = nil,
    ['queryBlip'] = nil,
    ['finishBlip'] = nil,
}

function addBlip(coords, sprite, colour, text)
    local blip = AddBlipForCoord(coords)
    SetBlipSprite(blip, sprite)
    SetBlipColour(blip, colour)
    SetBlipAsShortRange(blip, true)
    SetBlipScale(blip, 0.8)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(text)
    EndTextCommandSetBlipName(blip)
    return blip
end

function KidnappingFinish()
    TriggerServerEvent('kidnapping:server:finish')
    KidNapping['kidnapped'] = false
    KidNapping['attached'] = false
    if DoesBlipExist(KidNapping['finishBlip']) then
        RemoveBlip(KidNapping['finishBlip'])
    end
end

function CloseEyes()
    ESX.TriggerServerCallback('kidnapping:server:checkQueryRoom', function(status)
        if not status then
            KidNapping['query'] = false
            DoScreenFadeOut(5000)
            while not IsScreenFadedOut() do
                Citizen.Wait(50)
            end
            LoadModel('ch_prop_tunnel_tripod_lampa')
            LoadModel('prop_ing_camera_01')
            KidNapping['tripod'] = CreateObject(GetHashKey('ch_prop_tunnel_tripod_lampa'), Kidnapping['query']['tripodPos'], 1, 1, 0)
            KidNapping['camera'] = CreateObject(GetHashKey('prop_ing_camera_01'), Kidnapping['query']['cameraPos'], 1, 1, 0)
            FreezeEntityPosition(KidNapping['tripod'], true)
            FreezeEntityPosition(KidNapping['camera'], true)
            SetEntityRotation(KidNapping['camera'], 0, 0, Kidnapping['query']['cameraHeading'], 2, true)
            DoScreenFadeIn(5000)
            FirstAnimation()
        else
            ESX.ShowNotification(L('kidnp.query_room_busy'))
        end
    end)
end

function KidnappingStart()
    ESX.TriggerServerCallback('kidnapping:server:checkPoliceCount', function(status)
        if status then
            ESX.TriggerServerCallback('kidnapping:server:checkTime', function(time)
                if time then
                    KidNapping['query'] = true
                    ESX.ShowNotification(L('kidnp.info_1'))
                    ESX.ShowNotification(L('kidnp.info_2'))
                    local ped = PlayerPedId()
                    local pedCo, pedRotation = GetEntityCoords(ped), vector3(0.0, 0.0, 0.0)
                    local pedModel = Kidnapping['pedToKidnapped']
                    local random = math.random(1, #Kidnapping['randomSpawnCoords'])
                    local pedCoords = Kidnapping['randomSpawnCoords'][random]
                    KidNapping['kidnappingBlip'] = addBlip(pedCoords['pos'], 456, 0, L('kidnp.kidnap_blip'))
                    SetNewWaypoint(pedCoords['pos']['x'], pedCoords['pos']['y'])
                    repeat
                        local ped = PlayerPedId()
                        local pedCo = GetEntityCoords(ped)
                        local dist = #(pedCo - pedCoords['pos'])
                        Wait(1)
                    until dist <= 100.0
                    LoadModel(pedModel)
                    
                    KidNapping['kidnappedPed'] = CreatePed(2, GetHashKey(pedModel), pedCoords['pos']['x'], pedCoords['pos']['y'], pedCoords['pos']['z'], pedCoords['heading'], 1, 0)
                    DecorSetBool(KidNapping['kidnappedPed'], 'ScriptedPed', true)
                    SetPedMaxHealth(KidNapping['kidnappedPed'], 200) 
                    SetEntityHealth(KidNapping['kidnappedPed'], 200)
                    SetPedDiesWhenInjured(KidNapping['kidnappedPed'], true)
                    SetBlockingOfNonTemporaryEvents(KidNapping['kidnappedPed'], true)
                    SetEntityInvincible(KidNapping['kidnappedPed'], true)

                    local netid = NetworkGetNetworkIdFromEntity(KidNapping['kidnappedPed'])
                    Citizen.Wait(1000)
                    SetNetworkIdCanMigrate(netid, false)
                    local sendingNotification = false
                    Citizen.CreateThread(function()
                        while KidNapping['query'] do
                            local player = PlayerId()
                            local ped = PlayerPedId()
                            local pedCo = GetEntityCoords(ped)
                            local dist = #(pedCo - Kidnapping['query']['scenePos'])
                            local dist2 = #(pedCo - GetEntityCoords(KidNapping['kidnappedPed']))
                            if dist2 >= 150.0 then
                                ESX.ShowNotification(L('kidnp.mission_failed2'))
                                break
                            end
                            if IsPlayerFreeAimingAtEntity(player, KidNapping['kidnappedPed']) then
                                if not IsEntityPlayingAnim(KidNapping['kidnappedPed'], 'missminuteman_1ig_2', 'handsup_enter', 1) then
                                    LoadAnimDict('missminuteman_1ig_2')
                                    TaskPlayAnim(KidNapping['kidnappedPed'], 'missminuteman_1ig_2', 'handsup_enter', 8.0, 8.0, -1, 50, 0, 0, 0, 0)
                                    TaskTurnPedToFaceEntity(KidNapping['kidnappedPed'], ped, 1000)
                                end
                            end
                            if IsEntityPlayingAnim(KidNapping['kidnappedPed'], 'missminuteman_1ig_2', 'handsup_enter', 1) then
                                if not KidNapping['attached'] then
                                    ESX.ShowHelpNotification(L('kidnp.blindfold'))
                                    if IsControlJustPressed(0, 38) then
                                        Blindfold()
                                        if not SendedPoliceAlert then
                                            TriggerServerEvent('kidnapping:server:policeAlert', pedCo)
                                            SendedPoliceAlert = true
                                        end
                                    end
                                end
                                local x, y = GetEntityPlayerIsFreeAimingAt(player)
                                if GetEntityType(y) == 2 then
                                    if not sendingNotification then
                                        ESX.ShowNotification(L('kidnp.go_query'))
                                        -- le PNJ monte dans le véhicule : bandeau Parislife
                                        PRLF_ShowBanner(L('kidnp.hurry'), 15000)
                                        sendingNotification = true
                                    end
                                    
                                    TaskWarpPedIntoVehicle(KidNapping['kidnappedPed'], y, 1)
                                    if DoesBlipExist(KidNapping['kidnappingBlip']) then
                                        RemoveBlip(KidNapping['kidnappingBlip'])
                                    end
                                    if not DoesBlipExist(KidNapping['queryBlip']) then
                                        KidNapping['queryBlip'] = addBlip(Kidnapping['query']['scenePos'], 364, 0, '~r~[Mission] ~s~Salle de Torture')
                                        SetNewWaypoint(Kidnapping['query']['scenePos']['x'], Kidnapping['query']['scenePos']['y'])
                                    end
                                end
                            end
                            if IsPedInAnyVehicle(KidNapping['kidnappedPed'], false) and not IsPedInAnyVehicle(ped, false) then
                                local vehicle = GetVehiclePedIsIn(ped, true)
                                ESX.ShowHelpNotification(L('kidnp.leave_vehicle'))
                                if IsControlJustPressed(0, 38) then
                                    TaskLeaveVehicle(KidNapping['kidnappedPed'], vehicle, 256)
                                end
                            end
                            if IsEntityDead(KidNapping['kidnappedPed']) then
                                if DoesBlipExist(KidNapping['kidnappingBlip']) then
                                    RemoveBlip(KidNapping['kidnappingBlip'])
                                end
                                if DoesBlipExist(KidNapping['queryBlip']) then
                                    RemoveBlip(KidNapping['queryBlip'])
                                end
                                ESX.ShowNotification(L('kidnp.mission_failed'))
                                break
                            end
                            if dist <= 60.0 and not IsPedInAnyVehicle(KidNapping['kidnappedPed'], false) then
                                ESX.ShowHelpNotification(L('kidnp.start_query'))
                                if IsControlJustPressed(0, 38) then
                                    CloseEyes()
                                    if DoesBlipExist(KidNapping['queryBlip']) then
                                        RemoveBlip(KidNapping['queryBlip'])
                                    end
                                end
                            end
                            Citizen.Wait(0)
                        end
                    end)
                end
            end)
        end
    end)
end

function Blindfold()
    if not KidNapping['attached'] then
        local ped = PlayerPedId()
        local pedCo = GetEntityCoords(ped)
        local npcCo = GetEntityCoords(KidNapping['kidnappedPed'])
        local dist = #(pedCo - npcCo)
        if dist <= 2.0 then
            KidNapping['attached'] = true
            LoadAnimDict("random@shop_robbery")
            TaskPlayAnim(ped, "random@shop_robbery", "robbery_action_b", 8.0, -8, -1, 16, 0, 0, 0, 0)
            LoadModel('prop_money_bag_01')
            KidNapping['blindfoldObject'] = CreateObject(GetHashKey("prop_money_bag_01"), 0, 0, 0, true, true, true)
            AttachEntityToEntity(KidNapping['blindfoldObject'], KidNapping['kidnappedPed'], GetPedBoneIndex(KidNapping['kidnappedPed'], 12844), 0.2, 0.04, 0, 0, 270.0, 60.0, true, true, false, true, 1, true)
            Wait(2000)
            ClearPedTasks(ped)
        else
            ESX.ShowNotification(L('kidnp.cant_blindfold'))
        end
    end
end

function Knockout()
    local ped = PlayerPedId()
    local pedCo, pedRotation = GetEntityCoords(ped), vector3(0.0, 0.0, 0.0)
    local animDict = 'misschinese1leadinoutchinese_1_int'
    LoadAnimDict(animDict)

    local scene = NetworkCreateSynchronisedScene(pedCo.xy, pedCo.z - 1.0, pedRotation, 2, false, false, 1065353216, 0, 1065353216)
    NetworkAddPedToSynchronisedScene(ped, scene, animDict, 'husb_leadin_action', 4.0, -4.0, 1033, 0, 1000.0, 0)
    NetworkAddPedToSynchronisedScene(KidNapping['kidnappedPed'], scene, animDict, 'russ_leadin_action', 4.0, -4.0, 1033, 0, 1000.0, 0)

    NetworkStartSynchronisedScene(scene)
    Wait(6000)
    SetPedToRagdoll(KidNapping['kidnappedPed'], 30000, 30000, 0, false, false, false)
end

function FirstAnimation()
    TriggerServerEvent('kidnapping:server:syncQueryRoom')
    DeleteObject(KidNapping['blindfoldObject'])
    local ped = PlayerPedId()
    local pedCo, pedRotation = GetEntityCoords(ped), vector3(0.0, 0.0, 0.0)
    local scenes = {false, false, false, false}
    local animDict = "missfbi3_wrench"
    LoadAnimDict(animDict)

    for k, v in pairs(Kidnapping['objects_1']) do
        LoadModel(v)
        KidNapping['objects'][k] = CreateObject(GetHashKey(v), pedCo, 1, 1, 0)
    end

    LoadModel('prop_torture_ch_01')
    KidNapping['chair'] = CreateObject(GetHashKey('prop_torture_ch_01'), pedCo, 1, 1, 0)

    for i = 1, #Kidnapping['animations_1'] do
        KidNapping['scenes'][i] = NetworkCreateSynchronisedScene(Kidnapping['query']['scenePos']['x'], Kidnapping['query']['scenePos']['y'], Kidnapping['query']['scenePos']['z'] - 0.60, Kidnapping['query']['sceneRot'], 2, false, true, 1065353216, 0, 1065353216)
        NetworkAddPedToSynchronisedScene(ped, KidNapping['scenes'][i], animDict, Kidnapping['animations_1'][i][1], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddPedToSynchronisedScene(KidNapping['kidnappedPed'], KidNapping['scenes'][i], animDict, Kidnapping['animations_1'][i][2], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddEntityToSynchronisedScene(KidNapping['chair'], KidNapping['scenes'][i], animDict, Kidnapping['animations_1'][i][3], 1.0, -1.0, 1148846080)
        NetworkAddEntityToSynchronisedScene(KidNapping['objects'][1], KidNapping['scenes'][i], animDict, Kidnapping['animations_1'][i][4], 1.0, -1.0, 1148846080)
    end

    NetworkStartSynchronisedScene(KidNapping['scenes'][1])
    repeat
        ESX.ShowHelpNotification(L('kidnp.attack_left'))
        if IsControlJustPressed(0, 38) then
            scenes[1] = true
        end
        Wait(1)
    until scenes[1] == true
    NetworkStartSynchronisedScene(KidNapping['scenes'][2])
    Wait(5000)
    repeat
        ESX.ShowHelpNotification(L('kidnp.attack_mid'))
        if IsControlJustPressed(0, 38) then
            scenes[2] = true
        end
        Wait(1)
    until scenes[2] == true
    NetworkStartSynchronisedScene(KidNapping['scenes'][3])
    Wait(5000)
    repeat
        ESX.ShowHelpNotification(L('kidnp.attack_right'))
        if IsControlJustPressed(0, 38) then
            scenes[3] = true
        end
        Wait(1)
    until scenes[3] == true
    NetworkStartSynchronisedScene(KidNapping['scenes'][4])
    Wait(5000)
    repeat
        ESX.ShowHelpNotification(L('kidnp.switch_jerrycan'))
        if IsControlJustPressed(0, 38) then
            scenes[4] = true
        end
        Wait(1)
    until scenes[4] == true
    DeleteObject(KidNapping['objects'][1])
    SecondAnimation()
    SendedPoliceAlert = false
end

function SecondAnimation()
    local ped = PlayerPedId()
    local pedCo, pedRotation = GetEntityCoords(ped), vector3(0.0, 0.0, 0.0)
    local scenes = {false, false, false, false}
    local animDict = "missfbi3_waterboard"
    LoadAnimDict(animDict)

    for k, v in pairs(Kidnapping['objects_2']) do
        LoadModel(v)
        KidNapping['objects'][k] = CreateObject(GetHashKey(v), pedCo, 1, 1, 0)
    end

    for i = 1, #Kidnapping['animations_2'] do
        if i == 3 then
            KidNapping['scenes'][i] = NetworkCreateSynchronisedScene(Kidnapping['query']['scenePos']['x'], Kidnapping['query']['scenePos']['y'], Kidnapping['query']['scenePos']['z'] - 0.60, Kidnapping['query']['sceneRot'], 2, false, true, 1065353216, 0, 1065353216)
        else
            KidNapping['scenes'][i] = NetworkCreateSynchronisedScene(Kidnapping['query']['scenePos']['x'], Kidnapping['query']['scenePos']['y'], Kidnapping['query']['scenePos']['z'] - 0.60, Kidnapping['query']['sceneRot'], 2, true, false, 1065353216, 0, 1065353216)
        end
        NetworkAddPedToSynchronisedScene(ped, KidNapping['scenes'][i], animDict, Kidnapping['animations_2'][i][1], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddPedToSynchronisedScene(KidNapping['kidnappedPed'], KidNapping['scenes'][i], animDict, Kidnapping['animations_2'][i][2], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddEntityToSynchronisedScene(KidNapping['chair'], KidNapping['scenes'][i], animDict, Kidnapping['animations_2'][i][3], 1.0, -1.0, 1148846080)
        NetworkAddEntityToSynchronisedScene(KidNapping['objects'][1], KidNapping['scenes'][i], animDict, Kidnapping['animations_2'][i][4], 1.0, -1.0, 1148846080)
        NetworkAddEntityToSynchronisedScene(KidNapping['objects'][2], KidNapping['scenes'][i], animDict, Kidnapping['animations_2'][i][5], 1.0, -1.0, 1148846080)
    end

    NetworkStartSynchronisedScene(KidNapping['scenes'][1])
    repeat
        ESX.ShowHelpNotification(L('kidnp.drop_chair'))
        if IsControlJustPressed(0, 38) then
            scenes[1] = true
        end
        Wait(1)
    until scenes[1] == true
    NetworkStartSynchronisedScene(KidNapping['scenes'][2])
    Wait(15000)
    repeat
        ESX.ShowHelpNotification(L('kidnp.pour_gasoline'))
        if IsControlJustPressed(0, 38) then
            scenes[2] = true
        end
        Wait(1)
    until scenes[2] == true
    NetworkStartSynchronisedScene(KidNapping['scenes'][3])
    Wait(7500)
    repeat
        ESX.ShowHelpNotification(L('kidnp.up_chair'))
        if IsControlJustPressed(0, 38) then
            scenes[3] = true
        end
        Wait(1)
    until scenes[3] == true
    NetworkStartSynchronisedScene(KidNapping['scenes'][4])
    Wait(5000)
    repeat
        ESX.ShowHelpNotification(L('kidnp.switch_pliers'))
        if IsControlJustPressed(0, 38) then
            scenes[4] = true
        end
        Wait(1)
    until scenes[4] == true
    DeleteObject(KidNapping['objects'][1])
    DeleteObject(KidNapping['objects'][2])
    ThirdAnimation()
end

function ThirdAnimation()
    local ped = PlayerPedId()
    local pedCo, pedRotation = GetEntityCoords(ped), vector3(0.0, 0.0, 0.0)
    local scenes = {false, false, false, false}
    local animDict = "missfbi3_toothpull"
    LoadAnimDict(animDict)

    for k, v in pairs(Kidnapping['objects_3']) do
        LoadModel(v)
        KidNapping['objects'][k] = CreateObject(GetHashKey(v), pedCo, 1, 1, 0)
    end

    for i = 1, #Kidnapping['animations_3'] do
        if i == 3 then
            KidNapping['scenes'][i] = NetworkCreateSynchronisedScene(Kidnapping['query']['scenePos']['x'] + 0.25, Kidnapping['query']['scenePos']['y'], Kidnapping['query']['scenePos']['z'] - 0.60, Kidnapping['query']['sceneRot'], 2, false, true, 1065353216, 0, 1065353216)
        else
            KidNapping['scenes'][i] = NetworkCreateSynchronisedScene(Kidnapping['query']['scenePos']['x'] + 0.25, Kidnapping['query']['scenePos']['y'], Kidnapping['query']['scenePos']['z'] - 0.60, Kidnapping['query']['sceneRot'], 2, true, false, 1065353216, 0, 1065353216)
        end
        NetworkAddPedToSynchronisedScene(ped, KidNapping['scenes'][i], animDict, Kidnapping['animations_3'][i][1], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddPedToSynchronisedScene(KidNapping['kidnappedPed'], KidNapping['scenes'][i], animDict, Kidnapping['animations_3'][i][2], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddEntityToSynchronisedScene(KidNapping['objects'][1], KidNapping['scenes'][i], animDict, Kidnapping['animations_3'][i][3], 1.0, -1.0, 1148846080)
    end
    
    NetworkStartSynchronisedScene(KidNapping['scenes'][1])
    Wait(2000)
    NetworkStartSynchronisedScene(KidNapping['scenes'][2])
    Wait(5000)
    repeat
        ESX.ShowHelpNotification(L('kidnp.tooth_pull'))
        if IsControlJustPressed(0, 38) then
            scenes[1] = true
        end
        Wait(1)
    until scenes[1] == true
    NetworkStartSynchronisedScene(KidNapping['scenes'][3])
    Wait(7500)
    repeat
        ESX.ShowHelpNotification(L('kidnp.tooth_rip'))
        if IsControlJustPressed(0, 38) then
            scenes[2] = true
        end
        Wait(1)
    until scenes[2] == true
    NetworkStartSynchronisedScene(KidNapping['scenes'][4])
    Wait(10000)
    DeleteObject(KidNapping['objects'][1])
    ClearPedTasks(ped)
    ClearPedTasks(KidNapping['kidnappedPed'])
    local entity = KidNapping['kidnappedPed']
    local entityCo = GetEntityCoords(KidNapping['kidnappedPed'])
    SetEntityCoords(entity, entityCo.x + 0.5, entityCo.y, entityCo.z - 0.95, 1, 1, 1, 0)
    Wait(250)
    Knockout()
    KidNapping['sceneFinish'] = true
end

function LaptopAnimation()
    local ped = PlayerPedId()
    local pedCo, pedRotation = GetEntityCoords(ped), vector3(0.0, 0.0, 0.0)
    local animDict = "switch@franklin@on_laptop"
    local laptopScenes = {}
    local laptopObject = 'p_laptop_02_s'
    local laptopAnims = {
        {'001927_01_fras_v2_4_on_laptop_idle', '001927_01_fras_v2_4_on_laptop_idle_laptop'},
        {'001927_01_fras_v2_4_on_laptop_exit', '001927_01_fras_v2_4_on_laptop_exit_laptop'}
    }
    LoadModel(laptopObject)
    LoadAnimDict(animDict)

    KidNapping['sceneObject'] = CreateObject(GetHashKey(laptopObject), pedCo, 1, 1, 0)

    for i = 1, 2 do
        laptopScenes[i] = NetworkCreateSynchronisedScene(Kidnapping['query']['laptopScenePos']['x'], Kidnapping['query']['laptopScenePos']['y'], Kidnapping['query']['laptopScenePos']['z'] - 0.05, Kidnapping['query']['laptopSceneRot'], 2, true, false, 1065353216, 0, 1065353216)
        NetworkAddPedToSynchronisedScene(ped, laptopScenes[i], animDict, laptopAnims[i][1], 4.0, -4.0, 1033, 0, 1000.0, 0)
        NetworkAddEntityToSynchronisedScene(KidNapping['sceneObject'], laptopScenes[i], animDict, laptopAnims[i][2], 1.0, -1.0, 1148846080)
    end

    NetworkStartSynchronisedScene(laptopScenes[1])
    Wait(5000)
    NetworkStartSynchronisedScene(laptopScenes[2])
    Wait(5000)
    DeleteObject(KidNapping['sceneObject'])
    ClearPedTasks(ped)
    TriggerServerEvent('kidnapping:server:giveVideoRecord')
    KidNapping['finishBlip'] = addBlip(Kidnapping['start']['ped']['pos'], 500, 0, L('kidnp.boss_blip'))
    KidNapping['kidnapped'] = true
    TriggerServerEvent('kidnapping:server:syncQueryRoom')
    Citizen.CreateThread(function()
        while true do
            local ped = PlayerPedId()
            local pedCo = GetEntityCoords(ped)
            local npcCo = GetEntityCoords(KidNapping['kidnappedPed'])
            local dist = #(pedCo - npcCo)
            if dist >= 10.0 then
                DeleteObject(KidNapping['chair'])
                DeleteObject(KidNapping['tripod'])
                DeleteObject(KidNapping['camera'])
                DeletePed(KidNapping['kidnappedPed'])
                break
            end
            Citizen.Wait(1)
        end
    end)
end
