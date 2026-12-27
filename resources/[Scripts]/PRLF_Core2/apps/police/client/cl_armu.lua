local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
local function IsGradeAllowed(playerGrade, allowedGrades)
    for _, grade in ipairs(allowedGrades) do
        if grade == "all" or grade == playerGrade then
            return true
        end
    end
    return false
end

function ArmuPolice()
    local weaponsData = {}
    local jobConfig = {}
    if ESX and ESX.PlayerData and ESX.PlayerData.job then
        local playerJob = ESX.PlayerData.job.name
        jobConfig = Config.Jobs[playerJob]
        if jobConfig and jobConfig.armurerie and jobConfig.armurerie.Weapons then
            weaponsData = jobConfig.armurerie.Weapons
        end
    end
    local ArmupMenu = RageUI.CreateMenu(jobConfig.LabelJob, "Armurerie")
    ArmupMenu:SetRectangleBanner(0, 0, 0)
    RageUI.Visible(ArmupMenu, not RageUI.Visible(ArmupMenu))

    Citizen.CreateThread(function()
        while ArmupMenu do
            Citizen.Wait(0)
            RageUI.IsVisible(ArmupMenu, function()
                RageUI.Button("~y~Déposer son équipement", nil, { RightLabel = ">>>" }, true, {
                    onSelected = function()
                        TriggerServerEvent("ryze:depositStuff")
                    end
                })

                for i, v in ipairs(weaponsData) do
                    if v.separator then
                        RageUI.Separator(v.label or "")
                    else
                        if IsGradeAllowed(ESX.PlayerData.job.grade_name, v.grade) then
                            RageUI.Button(v.label, nil, { RightLabel = ">" }, true, {
                                onSelected = function()
                                    for _, item in ipairs(v.items) do
                                        TriggerServerEvent('ryze:armurerie', item.Items, item.Count)
                                    end
                                end
                            })
                        end
                    end
                end
            end)
            if not RageUI.Visible(ArmupMenu) then
                ArmupMenu = RMenu:DeleteType("ArmuPolice", true)
            end
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        local waitTime = 1500

        if ESX and ESX.PlayerData and ESX.PlayerData.job then
            local playerJob = ESX.PlayerData.job.name
            local jobConfig = Config.Jobs[playerJob]
            if jobConfig and jobConfig.armurerie and jobConfig.armurerie.Position then
                local playerCoords = GetEntityCoords(PlayerPedId(), false)

                for _, pos in ipairs(jobConfig.armurerie.Position) do
                    local dist = #(playerCoords - pos)

                    if dist <= 7.0 then
                        PRLF_DrawZone(pos.x, pos.y, pos.z - 0.97, 1.2)
                        waitTime = 0

                        if dist <= 1.0 then
                            PRLF_HelpPrompt("Appuyez sur [~r~E~w~] pour prendre tes armes de services.", pos)
                            if IsControlJustReleased(1, 51) then
                                Citizen.Wait(1)
                                ArmuPolice()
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
