local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)




function HeliPolice()


    local jobConfig = {}
    local vehicleData = {}
    if ESX and ESX.PlayerData and ESX.PlayerData.job then
        local playerJob = ESX.PlayerData.job.name
        jobConfig = Config.Jobs[playerJob]
        if jobConfig and jobConfig.garage and jobConfig.garage.Vehicle then
            vehicleData = jobConfig.garage.Vehicle 
        end
    end
    local PoliceHELICO = RageUI.CreateMenu(jobConfig.LabelJob, "Menu")

    PoliceHELICO:SetRectangleBanner(0, 0, 0)
        RageUI.Visible(PoliceHELICO, not RageUI.Visible(PoliceHELICO))
            while PoliceHELICO do
            Citizen.Wait(0)
            RageUI.IsVisible(PoliceHELICO, function()

                for k,v in pairs(vehicleData) do
                    RageUI.Button(v.Label, v.Description, {RightLabel = v.RightLabel},true, {
                        onSelected = function()
                            local model = GetHashKey(v.Model)
                            RequestModel(model)
                            while not HasModelLoaded(model) do 
                                Citizen.Wait(10) 
                            end

                            ESX.Game.SpawnVehicle(model, vector3(v.Position.x, v.Position.y, v.Position.z), v.Position.h)
                        end
                    })
                end
            end)

            if not RageUI.Visible(PoliceHELICO) then
            PoliceHELICO = RMenu:DeleteType("PoliceHELICO", true)
        end
    end
end

local function handleMarker(pos, message, action)
    local playerCoords = GetEntityCoords(PlayerPedId(), false)
    local dist = #(playerCoords - pos)
    if dist <= 7.0 then
        PRLF_DrawZone(pos.x, pos.y, pos.z - 0.97, 1.2)
        if dist <= 1.0 then
            PRLF_HelpPrompt(message, pos)
            if IsControlJustReleased(1, 51) then
                action()
            end
        end
        return true
    end
    return false
end


Citizen.CreateThread(function()
    while true do
        local waitTime = 1500
        if ESX and ESX.PlayerData and ESX.PlayerData.job then
            local playerJob = ESX.PlayerData.job.name
            local jobConfig = Config.Jobs[playerJob]
            if jobConfig and jobConfig.helico and jobConfig.helico.Menu then
                for _, pos in ipairs(jobConfig.helico.Menu) do
                    if handleMarker(pos, "Appuyez sur [~o~E~w~] pour sortir un hélicoptère", HeliPolice) then
                        waitTime = 0
                    end
                end
            end
        end
        Citizen.Wait(waitTime)
    end
end)


local function returnHeli()
    DoScreenFadeOut(3000)
    Citizen.Wait(3000)
    DoScreenFadeIn(3000)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    if IsPedInAnyHeli(playerPed, true) then 
        ESX.Game.DeleteVehicle(vehicle)
        PoliceNotify("~g~L'hélicoptère a été rangé dans le garage.")
    end
end

Citizen.CreateThread(function()
    while true do
        local waitTime = 1500
        if ESX and ESX.PlayerData and ESX.PlayerData.job then
            local playerJob = ESX.PlayerData.job.name
            local jobConfig = Config.Jobs[playerJob]
            if jobConfig and jobConfig.helico and jobConfig.helico.Rentrer and IsPedInAnyHeli(PlayerPedId(), false) then
                for _, pos in ipairs(jobConfig.helico.Rentrer) do
                    if handleMarker(pos, "Appuyez sur [~r~E~w~] pour ranger ton hélico", returnHeli) then
                        waitTime = 0
                    end
                end
            end
        end
        Citizen.Wait(waitTime)
    end
end)

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
