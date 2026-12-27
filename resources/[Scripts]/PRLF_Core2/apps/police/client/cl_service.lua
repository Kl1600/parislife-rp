local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
Citizen.CreateThread(function()
    while true do
        local waitTime = 1500

        if ESX and ESX.PlayerData and ESX.PlayerData.job then
            local playerJob = ESX.PlayerData.job.name
            local jobConfig = Config.Jobs[playerJob]
            if jobConfig and jobConfig.Service and jobConfig.Service.Position then
                local playerCoords = GetEntityCoords(PlayerPedId(), false)

                for _, pos in ipairs(jobConfig.Service.Position) do
                    local dist = #(playerCoords - pos)

                    if dist <= 7.0 then
                        local color = (Config.Service and vector4(0, 255, 0, 255) or vector4(255, 0, 0, 255))
                        PRLF_DrawZone(pos.x, pos.y, pos.z - 0.97, 1.2)
                        waitTime = 0

                        if dist <= 1.0 then
                            PRLF_HelpPrompt((Config.Service and "Appuyez sur [~r~E~w~] pour prendre votre fin de service.") or
                                    "Appuyez sur [~r~E~w~] pour prendre votre service.", pos)
                            if IsControlJustReleased(1, 51) then
                                Config.Service = not Config.Service
                            end
                        end
                    end
                end
            end
        end

        Citizen.Wait(waitTime)
    end
end)

RegisterCommand("service", function()
    Config.Service = not Config.Service
end)

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
