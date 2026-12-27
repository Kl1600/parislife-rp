local cooldownAnnonce = 0

RegisterNetEvent('journal:server:publishAd')
AddEventHandler('journal:server:publishAd', function(data)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    if xPlayer.job.name ~= 'journaliste' then
        DropPlayer(_source, 'Vous n\'avez pas le droit de faire ça')
        return
    end

    local timeLeft = cooldownAnnonce - os.time()
    if timeLeft > 0 then
        TriggerClientEvent('esx:showAdvancedNotification', _source, 'Le Journal', '~r~Annonce',
            'Vous devez attendre ' .. timeLeft .. ' secondes avant de faire une annonce', 'CHAR_ANDREAS', 8)
        return
    end

    cooldownAnnonce = os.time() + 60

    if not data.title or not data.message then return end

    TriggerClientEvent('journal:client:showAd', -1, {
        title = data.title,
        message = data.message,
        url = data.url,
        type = data.type
    })
end)
