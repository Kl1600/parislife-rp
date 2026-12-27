local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
local function openInventorySaisie(job)
    TriggerServerEvent('ryze:openInventorySaisie', job)
end

Citizen.CreateThread(function()
    while true do
        local waitTime = 1500

        if ESX and ESX.PlayerData and ESX.PlayerData.job then
            local playerJob = ESX.PlayerData.job.name
            local jobConfig = Config.Jobs[playerJob]
            if jobConfig and jobConfig.saisie and jobConfig.saisie.Position then
                local playerCoords = GetEntityCoords(PlayerPedId(), false)
                
                for _, pos in ipairs(jobConfig.saisie.Position) do
                    local dist = #(playerCoords - pos)
                    
                    if dist <= 7.0 then
                        PRLF_DrawZone(pos.x, pos.y, pos.z - 0.97, 1.2)
                        waitTime = 0
                        
                        if dist <= 1.0 then
                            PRLF_HelpPrompt("Appuyez sur [~r~E~w~] pour ouvrir le coffre de saisie.", pos)
                            if IsControlJustReleased(1, 51) then
                                Citizen.Wait(1)
                                openInventorySaisie(playerJob)
                            end
                        end
                    end
                end
            end
        end
        
        Citizen.Wait(waitTime)
    end
end)

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
