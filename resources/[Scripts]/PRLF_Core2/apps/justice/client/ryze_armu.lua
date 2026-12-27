local _ENV = PRLF2_Env('justice') -- PRLF_Core2 : environnement isolé (PRLF_Justice)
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

function RyzeArmuJustice()
    local weaponsData = {}
    local jobConfig = {}
    if ESX and ESX.GetPlayerData() and ESX.GetPlayerData().job then
        jobConfig = Config.Armu
        if jobConfig and jobConfig and jobConfig.Weapons then
            weaponsData = jobConfig.Weapons
        end
    end
    local justiceMenuArmu = RageUI.CreateMenu("Justice", "Armurerie")
    justiceMenuArmu:SetRectangleBanner(0, 0, 0)
    RageUI.Visible(justiceMenuArmu, not RageUI.Visible(justiceMenuArmu))

    Citizen.CreateThread(function()
        while justiceMenuArmu do
            Citizen.Wait(0)
            RageUI.IsVisible(justiceMenuArmu, true, true, true, function()
                RageUI.ButtonWithStyle("~y~Déposer son équipement", nil, { RightLabel = ">>>" }, true,
                    function(Hovered, Active, Selected)
                        if Selected then
                            TriggerServerEvent("ryze:depositStuffJustice")
                        end
                    end)


                for i, v in ipairs(weaponsData) do
                    if v.separator then
                        RageUI.Separator(v.label or "")
                    else
                        if IsGradeAllowed(ESX.GetPlayerData().job.grade_name, v.grade) then
                            RageUI.ButtonWithStyle(v.label, nil, { RightLabel = ">" }, true,
                                function(Hovered, Active, Selected)
                                    if Selected then
                                        for _, item in ipairs(v.items) do
                                            TriggerServerEvent('ryze:armurerieJustice', item.Items, item.Count)
                                        end
                                    end
                                end)
                        end
                    end
                end
            end, function() end)
            if not RageUI.Visible(justiceMenuArmu) then
                justiceMenuArmu = RMenu:DeleteType("Justice", true)
            end
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1500)

        local playerData = ESX.GetPlayerData()
        if playerData.job and playerData.job.name == "justice" then
            local jobConfig = Config.Armu
            if jobConfig and jobConfig.Position then
                local playerCoords = GetEntityCoords(PlayerPedId())

                for _, pos in ipairs(jobConfig.Position) do
                    local dist = #(playerCoords - pos)

                    if dist <= 7.0 then
                        Citizen.CreateThread(function()
                            while true do
                                Citizen.Wait(0)
                                PRLF_DrawZone(pos.x, pos.y, pos.z - 0.97, 1.2)

                                local distNow = #(GetEntityCoords(PlayerPedId()) - pos)
                                if distNow <= 1.0 then
                                    PRLF_HelpPrompt("Appuyez sur ~INPUT_CONTEXT~ pour accéder à l'armurerie.", pos)
                                    if IsControlJustPressed(1, 51) then
                                        RyzeArmuJustice()
                                    end
                                elseif distNow > 7.0 then
                                    break
                                end
                            end
                        end)
                    end
                end
            end
        end
    end
end)

PRLF2_Done('justice') -- PRLF_Core2 : fichier chargé jusqu'au bout
