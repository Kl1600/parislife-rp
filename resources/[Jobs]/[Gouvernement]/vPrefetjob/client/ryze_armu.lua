ESX = exports.es_extended:getSharedObject()

local menu_open = false

local function IsGradeAllowed(playerGrade, allowedGrades)
    for _, grade in ipairs(allowedGrades) do
        if grade == "all" or grade == playerGrade then
            return true
        end
    end
    return false
end

function RyzeArmuGouv()
    local weaponsData = {}
    local jobConfig = {}
    if ESX and ESX.GetPlayerData() and ESX.GetPlayerData().job then
        jobConfig = Config.Armu
        if jobConfig and jobConfig and jobConfig.Weapons then
            weaponsData = jobConfig.Weapons
        end
    end
    local gouvMenuArmu = RageUI.CreateMenu("Gouvernement", "Armurerie")
    gouvMenuArmu:SetRectangleBanner(0, 0, 0)
    RageUI.Visible(gouvMenuArmu, not RageUI.Visible(gouvMenuArmu))
    
    Citizen.CreateThread(function()
        while gouvMenuArmu do
            Citizen.Wait(0)
            RageUI.IsVisible(gouvMenuArmu, true, true, true, function()

                RageUI.ButtonWithStyle("~y~Déposer son équipement", nil, {RightLabel = ">>>"}, true, function(Hovered, Active, Selected)
                    if Selected then
                        TriggerServerEvent("ryze:depositStuffGouv")
                    end
                end)


                for i, v in ipairs(weaponsData) do
                    if v.separator then
                        RageUI.Separator(v.label or "")
                    else
                        if IsGradeAllowed(ESX.GetPlayerData().job.grade_name, v.grade) then
                            RageUI.ButtonWithStyle(v.label, nil, {RightLabel = ">"}, true, function(Hovered, Active, Selected)
                                if Selected then
                                    for _, item in ipairs(v.items) do
                                        TriggerServerEvent('ryze:armurerieGouv', item.Items, item.Count)
                                    end
                                end
                            end)
                        end
                    end
                end
            end, function() end)
            if not RageUI.Visible(gouvMenuArmu) then
                gouvMenuArmu = RMenu:DeleteType("Gouv", true)
            end
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1500) -- Vérifie toutes les 1,5 secondes (ultra léger)

        local playerData = ESX.GetPlayerData()
        if playerData.job and playerData.job.name == "gouv" then
            local jobConfig = Config.Armu
            if jobConfig and jobConfig.Position then
                local playerCoords = GetEntityCoords(PlayerPedId())

                for _, pos in ipairs(jobConfig.Position) do
                    local dist = #(playerCoords - pos)

                    if dist <= 7.0 then
                        -- On lance une petite boucle locale pendant que le joueur est proche
                        Citizen.CreateThread(function()
                            while true do
                                Citizen.Wait(0)
                                DrawMarker(1, pos.x, pos.y, pos.z - 0.9, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.9, 0.9, 0.9, 93, 182, 229, 255, false, true, 2, false)
                                
                                local distNow = #(GetEntityCoords(PlayerPedId()) - pos)
                                if distNow <= 1.0 then
                                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder à l'armurerie.")
                                    if IsControlJustPressed(1, 51) then
                                        RyzeArmuGouv()
                                    end
                                elseif distNow > 7.0 then
                                    break -- on sort quand le joueur s’éloigne
                                end
                            end
                        end)
                    end
                end
            end
        end
    end
end)
