ESX = exports["es_extended"]:getSharedObject()

TriggerEvent('esx_society:registerSociety', 'bahama', 'Bahama', 'society_bahama', 'society_bahama', 'society_bahama', {type = 'public'})

TriggerEvent('esx_society:registerSociety', 'paradise', 'Paradise', 'society_paradise', 'society_paradise', 'society_paradise', {type = 'public'})

RegisterNetEvent('ryze:buyNewItem')
AddEventHandler('ryze:buyNewItem', function(name)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not Jobs[xPlayer.job.name] then return end -- ParislifeRP : évite une erreur si le joueur n'a pas un job de bar
    local itemData = Jobs[xPlayer.job.name].frigo
    local price = nil
    if itemData then
        for k,v in pairs(itemData) do
            if v.item == name then
                price = v.prix
            end
        end
    end

    if price ~= nil then
        TriggerEvent("esx_addonaccount:getSharedAccount", "society_"..xPlayer.job.name, function(account) -- ParislifeRP : argent pris dans la société du joueur (Bahamas ou Paradise), avant toujours society_bahama
            if account then
                if account.money >= price then
                    account.removeMoney(price) -- ParislifeRP : retire le prix affiché en entier (avant : price / 2)
                    xPlayer.addInventoryItem(name, 1)
                    TriggerClientEvent('esx:showNotification', source, "Vous avez bien reçu votre ~o~"..ESX.GetItemLabel(name).." ~s~!")
                else
                    TriggerClientEvent('esx:showNotification', source, "~g~Vous n'avez pas assez d'argent dans la société !")
                end
            else
                TriggerClientEvent('esx:showNotification', source, "~r~La société n'a pas été detecté !")
            end
        end)

    else
        TriggerClientEvent('esx:showNotification', source, "~r~Erreur item !")
    end
end)


RegisterServerEvent("fthrow:SyncStartParticles")
AddEventHandler("fthrow:SyncStartParticles", function(fthrowid)
    TriggerClientEvent("fthrow:StartParticles", -1, fthrowid)
end)

RegisterServerEvent("fthrow:SyncStopParticles")
AddEventHandler("fthrow:SyncStopParticles", function(fthrowid)
    TriggerClientEvent("fthrow:StopParticles", -1, fthrowid)
end)

ESX.RegisterServerCallback('bahama:requestPlaylistsAndSongs', function(source, cb)

    local playlists = {}
    local songs = {}

    MySQL.Async.fetchAll('SELECT * from playlists', {},
    function(result)
        playlists = result

        MySQL.Async.fetchAll('SELECT * from playlist_songs', {},
        function(result)
            songs = result
            cb(playlists, songs)
        end
        )
    end
    )
end)

ESX.RegisterServerCallback('bahama:requestPlaylistById', function(source, cb, playlistId)

	MySQL.Async.fetchAll('SELECT * from playlist_songs WHERE playlist = @playlistId', {
		['@playlistId'] = playlistId,
	},
	function(result)
		cb(result)
	end
	)
end)

ESX.RegisterServerCallback('bahama:requestPlaylists', function(source, cb)
    MySQL.Async.fetchAll('SELECT id, label from playlists', {},
    function(result)
        cb(result)
    end
    )
end)

ESX.RegisterServerCallback('bahama:requestPlaylistSongs', function(source, cb, playlistId)
    MySQL.Async.fetchAll('SELECT * from playlist_songs WHERE playlist = @playlist', {
        ['@playlistId'] = playlistId,
    },
    function(result)
        cb(result)
    end
    )
end)

ESX.RegisterServerCallback('bahama:receiveRunningSongs', function(source, cb)
    cb(DJPositions)
end)

RegisterServerEvent('bahama:addPlaylist')
AddEventHandler('bahama:addPlaylist', function(label)
    MySQL.Async.execute(
    'INSERT INTO playlists (label) VALUES (@label)', {
        ['@label'] = label,
    })
end)

RegisterServerEvent('bahama:addSongToPlaylist')
AddEventHandler('bahama:addSongToPlaylist', function(playlistId, videoLink)
    MySQL.Async.execute(
    'INSERT INTO playlist_songs (playlist, link) VALUES (@playlist, @link)', {
        ['@playlist'] = playlistId,
        --['@label'] = label,
        ['@link'] = videoLink,
    })
end)

RegisterServerEvent('bahama:removeSongFromPlaylist')
AddEventHandler('bahama:removeSongFromPlaylist', function(songId, link)
    MySQL.Async.execute(
    'DELETE FROM playlist_songs WHERE id = @id', {
        ['@id'] = songId,
    })
end)


RegisterServerEvent('bahama:removePlaylist')
AddEventHandler('bahama:removePlaylist', function(playlistId)
    MySQL.Async.execute(
    'DELETE FROM playlists WHERE id = @id', {
        ['@id'] = playlistId,
    })
end)

-- SYNC

RegisterServerEvent('bahama:syncPlaySong')
AddEventHandler('bahama:syncPlaySong', function(currentDJ, DJPos, DJRange, link)
    TriggerClientEvent('bahama:clientPlaySong', -1, currentDJ, DJPos, DJRange, link)

    for k, v in pairs(DJPositions) do
        if v.name == currentDJ then
            DJPositions[k].currentData = {
                titleFromPlaylist = false,
                currentlyPlaying = true,
                currentLink = link,
                currentTime = 0,
            }

            break
        end
    end
end)

RegisterServerEvent('bahama:syncPlaySongFromPlaylist')
AddEventHandler('bahama:syncPlaySongFromPlaylist', function(currentDJ, DJPos, DJRange, link, playlistId)
    TriggerClientEvent('bahama:clientPlaySongFromPlaylist', -1, currentDJ, DJPos, DJRange, link, playlistId)
    for k, v in pairs(DJPositions) do
        if v.name == currentDJ then
            DJPositions[k].currentData = {
                titleFromPlaylist = true,
                currentPlaylist = playlistId,
                currentlyPlaying = true,
                currentLink = link,
                currentTime = 0,
            }

            break
        end
    end
end)

-- Sync TimeStamps
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        for k, v in pairs(DJPositions) do
            if v.currentData ~= nil and v.currentData.currentlyPlaying then
                v.currentData.currentTime = v.currentData.currentTime + 1
            end
        end
    end
end)

RegisterServerEvent('bahama:syncStartStop')
AddEventHandler('bahama:syncStartStop', function(currentDJ)
    TriggerClientEvent('bahama:clientStartStop', -1, currentDJ)

    for k, v in pairs(DJPositions) do
        if v.name == currentDJ then
            if v.currentData ~= nil and v.currentData.currentlyPlaying then
                DJPositions[k].currentData.currentlyPlaying = false
            elseif v.currentData ~= nil and not v.currentData.currentlyPlaying then
                DJPositions[k].currentData.currentlyPlaying = true
            end 
            break
        end
    end
end)

RegisterServerEvent('bahama:syncForward')
AddEventHandler('bahama:syncForward', function(currentDJ)
    TriggerClientEvent('bahama:clientForward', -1, currentDJ)
end)

RegisterServerEvent('bahama:syncRewind')
AddEventHandler('bahama:syncRewind', function(currentDJ)
    TriggerClientEvent('bahama:clientRewind', -1, currentDJ)
end)

RegisterServerEvent('bahama:syncVolumeUp')
AddEventHandler('bahama:syncVolumeUp', function(currentDJ)
    TriggerClientEvent('bahama:clientVolumeUp', -1, currentDJ)
end)

RegisterServerEvent('bahama:syncVolumeDown')
AddEventHandler('bahama:syncVolumeDown', function(currentDJ)
    TriggerClientEvent('bahama:clientVolumeDown', -1, currentDJ)
end)
RegisterNetEvent("ryze:annonceMetier")
AddEventHandler("ryze:annonceMetier", function(type, msg)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then
        return
    end

    local jobName = xPlayer.getJob().name

    if not Jobs[jobName] then
        DropPlayer(source, "🚫 Cheat détecté")
        return
    end

    if not Jobs[jobName] then
        xPlayer.showNotification("~r~Configuration d'annonce manquante pour votre métier")
        return
    end

    local jobConfig = Jobs[jobName]
    local announce = jobConfig.announces[type]

    if not announce then
        xPlayer.showNotification("~r~Type d'annonce invalide")
        return
    end

    local finalMessage = announce.message or msg
    if type == "custom" then
        if not msg or msg == "" then
            xPlayer.showNotification("~r~Vous devez fournir un message personnalisé")
            return
        end
        finalMessage = msg
    end

    TriggerClientEvent("esx:showAdvancedNotification", -1, 
        announce.title, 
        announce.subtitle, 
        finalMessage, 
        jobConfig.icon, 
        jobConfig.color
    )

end)