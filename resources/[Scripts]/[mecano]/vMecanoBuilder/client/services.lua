local service = {
    {job = "parismeca", coords = vector3(-2234.101074, -385.999268, 19.663996)},
    {job = "pariscustom", coords = vector3(-349.341827, -123.644539, 39.052994)},
    {job = "cergymeca", coords = vector3(177.260620, 6637.349121, 35.678280)},
}

RegisterNetEvent("ryze:service")
AddEventHandler("ryze:service", function(bool)
    PlaySoundFrontend("SELECT", "HUD_MENU", true, 0, false, false, false)
    config.service = bool
end)

-- Point de prise de service : bulle « E » Parislife
Citizen.CreateThread(function()
    while true do
        local wait = 1000

        local playerCoords = GetEntityCoords(PlayerPedId())
        for _, v in pairs(service) do
            if ESX and ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name == v.job then
                local distance = #(playerCoords - v.coords)

                if distance <= 5.0 then
                    wait = 0
                    DrawPill(v.coords, 'E', config.service and 'Quitter son service' or 'Prendre son service')

                    if distance <= 2.0 and IsControlJustReleased(1, 51) then
                        TriggerServerEvent('ryze:service')
                    end
                end
            end
        end

        Citizen.Wait(wait)
    end
end)

exports('GetService', function()
    return config.service
end)
