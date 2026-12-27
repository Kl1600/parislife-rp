local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- =========================================================
-- Armurerie Gruppe (client) - OPTI + COMPLET
-- ✅ Cache job/grade (évite ESX.GetPlayerData() en boucle)
-- ✅ Wait adaptatif (loin=1000 / moyen=250 / proche=0)
-- ✅ Menu: utilise grade cached
-- ✅ Empêche ouverture multiple du menu
-- =========================================================

ESX = exports.es_extended:getSharedObject()

local myJobName = nil
local myGradeName = nil
local menuOpen = false

local function IsGradeAllowed(playerGrade, allowedGrades)
    if not allowedGrades then return false end
    for i = 1, #allowedGrades do
        local grade = allowedGrades[i]
        if grade == "all" or grade == playerGrade then
            return true
        end
    end
    return false
end

-- Cache initial job
CreateThread(function()
    while not ESX.GetPlayerData().job do
        Wait(200)
    end
    local job = ESX.GetPlayerData().job
    myJobName = job.name
    myGradeName = job.grade_name
end)

-- Update job cache
RegisterNetEvent('esx:setJob', function(job)
    myJobName = job.name
    myGradeName = job.grade_name
end)

function ArmuBrinks()
    if menuOpen then return end
    menuOpen = true

    local jobConfig = Config.Armu
    local weaponsData = (jobConfig and jobConfig.Weapons) or {}

    local brinksMenu = RageUI.CreateMenu("Gruppe6", "Armurerie")
    brinksMenu:SetRectangleBanner(0, 0, 0)
    RageUI.Visible(brinksMenu, true)

    CreateThread(function()
        while RageUI.Visible(brinksMenu) do
            Wait(0)

            RageUI.IsVisible(brinksMenu, function()
                RageUI.Button("~y~Déposer son équipement", nil, { RightLabel = ">>>" }, true, {
                    onSelected = function()
                        TriggerServerEvent("ryze:depositStuffBrinks")
                    end
                })

                for i = 1, #weaponsData do
                    local v = weaponsData[i]
                    if v.separator then
                        RageUI.Separator(v.label or "")
                    else
                        if IsGradeAllowed(myGradeName, v.grade) then
                            RageUI.Button(v.label, nil, { RightLabel = ">" }, true, {
                                onSelected = function()
                                    if v.items then
                                        for j = 1, #v.items do
                                            local item = v.items[j]
                                            TriggerServerEvent('ryze:armurerieBrinks', item.Items, item.Count)
                                        end
                                    end
                                end
                            })
                        end
                    end
                end
            end)

            if not RageUI.Visible(brinksMenu) then
                break
            end
        end

        -- cleanup
        menuOpen = false
        RMenu:DeleteType("Gruppe6", true)
    end)
end

-- Marker detection (opti)
CreateThread(function()
    while true do
        local waitTime = 1000

        if myJobName == "gruppe" then
            local jobConfig = Config.Armu
            local positions = jobConfig and jobConfig.Position

            if positions then
                local ped = PlayerPedId()
                local pCoords = GetEntityCoords(ped)

                for i = 1, #positions do
                    local pos = positions[i]
                    local dist = #(pCoords - pos)

                    -- Loin mais "pas trop": on rafraîchit plus souvent sans spammer
                    if dist <= 15.0 then
                        waitTime = 250
                    end

                    if dist <= 7.0 then
                        waitTime = 50 -- Minimum 50ms même très proche

                        DrawMarker(
                            1,
                            pos.x, pos.y, pos.z - 0.9,
                            0.0, 0.0, 0.0,
                            0.0, 0.0, 0.0,
                            0.9, 0.9, 0.9,
                            93, 182, 229, 255,
                            false, true, 2, false
                        )

                        if dist <= 1.0 then
                            waitTime = 0
                            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder à l'armurerie.")
                            if IsControlJustReleased(1, 51) then
                                ArmuBrinks()
                            end
                        end
                    end
                end
            end
        end

        Wait(waitTime)
    end
end)
