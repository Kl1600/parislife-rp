local _ENV = PRLF2_Env('ryzedrugs') -- PRLF_Core2 : environnement isolé (ryze_drugs)

RegisterNetEvent("rDrugs:TakeAlert")
AddEventHandler("rDrugs:TakeAlert", function(data)
    if not data or not data.coords then return end

    ESX.ShowNotification("Vous avez pris l'appel !")
    local coords = data.coords

    SetNewWaypoint(coords.x, coords.y)

    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 1)
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 1.0)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Alerte : Vente de drogue")
    EndTextCommandSetBlipName(blip)

    while blip do
        Citizen.Wait(0)
        local dist = #(GetEntityCoords(PlayerPedId()) - vector3(coords.x, coords.y, coords.z))
        if dist < 4.0 then
            RemoveBlip(blip)
            ESX.ShowNotification("Vous êtes arrivé sur les lieux de l'alerte !")
            blip = nil
        end
    end
end)



RegisterNetEvent("rDrugs:PoliceAlert")
AddEventHandler("rDrugs:PoliceAlert", function(data)
    if not data or not data.coords then return end

    exports.bulletin:SendAdvanced({
        message = 'Une vente de drogue a été repérée près de cette position !\n~s~Appuyez sur ~g~E~s~ pour prendre l\'appel.',
        title = 'POLICE/GN',
        subject = '~b~Infos',
        icon = 'CHAR_PN',
        timeout = 10000
    })

    PlaySoundFrontend(-1, 'OOB_Start', 'GTAO_FM_Events_Soundset', 0)

    local startNotification = true
    local time = 0

    while startNotification do
        Citizen.Wait(0)
        time = time + 1

        if time > 800 then
            startNotification = false
            ESX.ShowNotification("Vous avez mis trop de temps à répondre à l'appel.")
            break
        end

        if IsControlJustPressed(0, 51) then -- E
            TriggerEvent("rDrugs:TakeAlert", data) -- on gère direct côté client
            startNotification = false
        end
    end
end)

PRLF2_Done('ryzedrugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
