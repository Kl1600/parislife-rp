local isMenuOpen = false

function OpenGlobalAnnnounceMenu()
    if not isMenuOpen then
        isMenuOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'openMenu'
        })
    end
end

RegisterNUICallback('close', function(data, cb)
    isMenuOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('publishAd', function(data, cb)
    TriggerServerEvent('journal:server:publishAd', data)
    cb('ok')
end)

local isAdActive = false

RegisterNetEvent('journal:client:showAd')
AddEventHandler('journal:client:showAd', function(data)
    isAdActive = true
    SendNUIMessage({
        action = 'showAd',
        title = data.title,
        message = data.message,
        url = data.url,
        type = data.type
    })

    Citizen.SetTimeout(31000, function()
        isAdActive = false
    end)
end)

Citizen.CreateThread(function()
    while true do
        local wait = 1000
        if isAdActive then
            wait = 0
            if IsControlJustPressed(0, 74) then -- H
                SendNUIMessage({
                    action = 'toggleHide'
                })
            end
        end
        Citizen.Wait(wait)
    end
end)
