ESX = exports['es_extended']:getSharedObject()


--TODO:  SET INPUT IN CONFIG
local phone = false
local laptop = false
CreateThread(function()
    while true do
        local pNear = false
        for k, v in pairs(Fleeca.Main) do
            if #(Modules.Player.GetPos() - v.anim.firstDoor[1]) < 5.0 and v.electrical.done then
                pNear = true

                if not v.done and not v.HackStarted then
                    if #(Modules.Player.GetPos() - v.anim.firstDoor[1]) <= 1.5 and not v.ipFinished and not v.HackSuccess then
                        Modules.Utils.ShowHelpNotification(Fleeca.Language["hack"])

                        if IsControlJustPressed(0, 38) then
                            AnimationHackingOpenDoor(v, k)
                        end
                    end
                    if #(Modules.Player.GetPos() - v.anim.secondDoor[1]) <= 1.5 and v.ipFinished and not v.HackSuccess then
                        Modules.Utils.ShowHelpNotification(Fleeca.Language["hack"])
                        if IsControlJustPressed(0, 38) then
                            AnimationHackingOpenDoor(v, k)
                        end
                    end
                end
            end

            if #(Modules.Player.GetPos() - v.electrical.pos) < 10.0 and not v.electrical.started then
                pNear = true

                if not v.done then
                    if #(Modules.Player.GetPos() - v.electrical.pos) <= 1.5 and not v.electrical.started then
                        if Fleeca.DrawText then
                            Modules.UI.Draw3DText(v.electrical.pos.x, v.electrical.pos.y, v.electrical.pos.z,
                                Fleeca.DrawText, 8, 0.03, 0.03)
                        end
                        if IsControlJustPressed(0, 38) then
                            -- Vérifier d'abord le cooldown de la banque côté serveur
                            local canRob, remainingMinutes = TriggerServerCallback("Fleeca:CheckBankCooldown", k)
                            if not canRob then
                                local hours = math.floor(remainingMinutes / 60)
                                local mins = remainingMinutes % 60
                                if hours > 0 then
                                    ESX.ShowNotification("~r~Cette banque a déjà été braquée ! Réessayez dans ~y~" ..
                                    hours .. "h " .. mins .. "min.")
                                else
                                    ESX.ShowNotification("~r~Cette banque a déjà été braquée ! Réessayez dans ~y~" ..
                                    mins .. " minutes.")
                                end
                            else
                                local cops = TriggerServerCallback("Fleeca:CheckForPolice")
                                if cops then
                                    local item2 = TriggerServerCallback("Fleeca:GetItem", Fleeca.Item, false)
                                    if item2 then
                                        StartElectricalHack(k)
                                    else
                                        ESX.ShowNotification("~r~Vous n'avez pas la carte banque sur vous !")
                                    end
                                else
                                    ESX.ShowNotification("~r~Il n'y a pas assez de policier en ville")
                                end
                            end
                        end
                    end
                end
            end
        end

        if not pNear then
            Wait(1000)
        else
            Wait(1)
        end
    end
end)


-- RegisterCommand("anim", function()
--     local animDict = "anim@heists@ornate_bank@hack"
--     local UsingComputer = true
--     local key = 1
--     local animPos
--     local animPos2
--     local animPos3
--     local ped = Modules.World.CreatePed("u_m_m_streetart_01", vector4(Fleeca.Main[key].anim.firstDoor[1].x,Fleeca.Main[key].anim.firstDoor[1].y, Fleeca.Main[key].anim.firstDoor[1].z, 90.0), true)
--     if not Fleeca.Main[key].ipFinished then
--         animPos = Fleeca.Main[key].anim.firstDoor[1]

--         animPos2 = Fleeca.Main[key].anim.firstDoor[2]
--         animPos3 = Fleeca.Main[key].anim.firstDoor[3]
--     else
--         animPos = Fleeca.Main[key].anim.secondDoor[1] ---Insertion de la cle
--         animPos2 = Fleeca.Main[key].anim.secondDoor[2] ---Insertion de la cle
--         animPos3 = Fleeca.Main[key].anim.secondDoor[3] ---Insertion de la cle

--     end

--     if not Fleeca.Main[key].ipFinished then
--         SetEntityHeading(ped, Fleeca.Main[key].anim.heading)
--     else
--         SetEntityHeading(ped, Fleeca.Main[key].anim.heading - 90)
--     end
--     local targetPosition, targetRotation = (vec3(GetEntityCoords(ped))), vec3(GetEntityRotation(ped))

--     -- -Init Synchronized scchene
--     local netScene = NetworkCreateSynchronisedScene(animPos, targetRotation, 2, false, false, 1065353216, 0, 1.3)
--     NetworkAddPedToSynchronisedScene(ped, netScene, animDict, "hack_enter", 8.0, -8.0, 1, 0, 1148846080, 0)
--     local bag = CreateObject(GetHashKey("hei_p_m_bag_var22_arm_s"), targetPosition, 1, 1, 0)
--     NetworkAddEntityToSynchronisedScene(bag, netScene, animDict, "hack_enter_bag", 4.0, -8.0, 1)
--     local laptop = CreateObject(GetHashKey("hei_prop_hst_laptop"), targetPosition, 1, 1, 0)
--     NetworkAddEntityToSynchronisedScene(laptop, netScene, animDict, "hack_enter_laptop", 4.0, -8.0, 1)
--     local card = CreateObject(GetHashKey("hei_prop_heist_card_hack_02"), targetPosition, 1, 1, 0)
--     NetworkAddEntityToSynchronisedScene(card, netScene, animDict, "hack_enter_card", 4.0, -8.0, 1)
--     -- part2
--     targetPosition, targetRotation = (vec3(GetEntityCoords(ped))), vec3(GetEntityRotation(ped))
--     local netScene2 = NetworkCreateSynchronisedScene(animPos2, targetRotation, 2, false, true, 1065353216, 0, 1.3)
--     NetworkAddPedToSynchronisedScene(ped, netScene2, animDict, "hack_loop", 1.5, -4.0, 1, 16, 1148846080, 0)
--     NetworkAddEntityToSynchronisedScene(bag, netScene2, animDict, "hack_loop_bag", 4.0, -8.0, 1)
--     NetworkAddEntityToSynchronisedScene(laptop, netScene2, animDict, "hack_loop_laptop", 4.0, -8.0, 1)
--     NetworkAddEntityToSynchronisedScene(card, netScene, animDict, "hack_loop_card", 4.0, -8.0, 1)
--     -- part3
--     targetPosition, targetRotation = (vec3(GetEntityCoords(ped))), vec3(GetEntityRotation(ped))

--     local netScene3 = NetworkCreateSynchronisedScene(animPos3, targetRotation, 2, false, false, 1065353216, 0, 1.3)
--     NetworkAddPedToSynchronisedScene(ped, netScene3, animDict, "hack_exit", 1.5, -4.0, 1, 16, 1148846080, 0)
--     NetworkAddEntityToSynchronisedScene(bag, netScene3, animDict, "hack_exit_bag", 4.0, -8.0, 1)
--     NetworkAddEntityToSynchronisedScene(laptop, netScene3, animDict, "hack_exit_laptop", 4.0, -8.0, 1)
--     NetworkAddEntityToSynchronisedScene(card, netScene3, animDict, "hack_exit_card", 4.0, -8.0, 1)
--     SetPedComponentVariation(ped, 5, 0, 0, 0)


--     NetworkStartSynchronisedScene(netScene)
--     Modules.UI.RealWait(6000)
--     NetworkStartSynchronisedScene(netScene2)

--     Modules.UI.RealWait(8000)
--     UsingComputer = false
--     -- StartHack(key)
--     while UsingComputer do Wait(1) end
--     Modules.UI.RealWait(1000)

--     NetworkStartSynchronisedScene(netScene3)
--     Modules.UI.RealWait(4500)


--     ClearFocus()

--     ---DeleteObject
--     DeleteObject(bag)
--     DeleteObject(laptop)
--     DeleteObject(card)
--     SetPedComponentVariation(ped, 5, 45, 0, 0)
-- end, false)
