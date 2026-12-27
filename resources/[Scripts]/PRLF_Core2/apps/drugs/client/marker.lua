local _ENV = PRLF2_Env('drugs') -- PRLF_Core2 : environnement isolé (PRLF_Drugs)
local drugs = {}
local cooldown = false

-- Help text sans AddTextEntry spam
local function showHelp(msg)
    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

local function playInteractAnim()
    local ped = PlayerPedId()

    local dict = "random@domestic"
    local anim = "pickup_low"

    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0) -- OK: loop courte de chargement anim
    end

    TaskPlayAnim(ped, dict, anim, 2.0, 2.0, 1200, 48, 0.0, false, false, false)
end

local function setCooldown(ms)
    cooldown = true
    SetTimeout(ms or 200, function()
        cooldown = false
    end)
end

function updateDrugs(infos)
    drugs = infos or {}
end

function startMakerLoop()
    CreateThread(function()
        while true do
            local ped = PlayerPedId()
            local pCoords = GetEntityCoords(ped)

            local nearest = 99999.0
            local didDraw = false

            for drugID, drugInfos in pairs(drugs) do
                -- Sécurité si config incomplète
                if drugInfos and drugInfos.harvest and drugInfos.treatement and drugInfos.vendor then
                    local name = drugInfos.name or "Inconnu"

                    -- HARVEST (grosse distance de draw)
                    do
                        local h = drugInfos.harvest
                        local dist = #(pCoords - vector3(h.x, h.y, h.z))
                        if dist < nearest then nearest = dist end

                        if dist <= 20.0 then
                            didDraw = true
                            DrawMarker(
                                27,
                                h.x, h.y, h.z - 0.95,
                                0.0, 0.0, 0.0,
                                0.0, 0.0, 0.0,
                                1.05, 1.05, 1.05,
                                26, 7, 255, 255,
                                false, false, 2, false, nil, nil, false
                            )

                            if dist <= 1.2 then
                                showHelp(("Appuyez sur ~INPUT_CONTEXT~ pour récolter: ~b~%s~s~"):format(name))
                                if IsControlJustPressed(0, 51) and not cooldown then
                                    setCooldown(300)
                                    playInteractAnim()
                                    TriggerServerEvent("drugsbuilder_onHarvest", drugID)
                                end
                            end
                        end
                    end

                    -- TRANSFORM (petit marker)
                    do
                        local t = drugInfos.treatement
                        local dist = #(pCoords - vector3(t.x, t.y, t.z))
                        if dist < nearest then nearest = dist end

                        if dist <= 8.0 then
                            didDraw = true
                            DrawMarker(
                                22,
                                t.x, t.y, t.z,
                                0.0, 0.0, 0.0,
                                0.0, 0.0, 0.0,
                                0.45, 0.45, 0.45,
                                255, 0, 0, 200,
                                false, true, 2, false, nil, nil, false
                            )

                            if dist <= 1.2 then
                                showHelp(("Appuyez sur ~INPUT_CONTEXT~ pour traiter: ~b~%s~s~"):format(name))
                                if IsControlJustPressed(0, 51) and not cooldown then
                                    setCooldown(300)
                                    playInteractAnim()
                                    TriggerServerEvent("drugsbuilder_onTransform", drugID)
                                end
                            end
                        end
                    end

                    -- SELL (petit marker)
                    do
                        local v = drugInfos.vendor
                        local dist = #(pCoords - vector3(v.x, v.y, v.z))
                        if dist < nearest then nearest = dist end

                        if dist <= 8.0 then
                            didDraw = true
                            DrawMarker(
                                22,
                                v.x, v.y, v.z,
                                0.0, 0.0, 0.0,
                                0.0, 0.0, 0.0,
                                0.45, 0.45, 0.45,
                                255, 0, 0, 200,
                                false, true, 2, false, nil, nil, false
                            )

                            if dist <= 1.2 then
                                showHelp(("Appuyez sur ~INPUT_CONTEXT~ pour vendre: ~b~%s~s~"):format(name))
                                if IsControlJustPressed(0, 51) and not cooldown then
                                    setCooldown(300)
                                    playInteractAnim()
                                    TriggerServerEvent("drugsbuilder_onSell", drugID)
                                end
                            end
                        end
                    end
                end
            end

            -- Sleep adaptatif (gros gain CPU)
            if nearest > 200.0 then
                Wait(1500)
            elseif nearest > 80.0 then
                Wait(750)
            elseif nearest > 25.0 then
                Wait(250)
            elseif didDraw then
                Wait(0) -- proche + markers affichés => ok
            else
                Wait(100)
            end
        end
    end)
end

PRLF2_Done('drugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
