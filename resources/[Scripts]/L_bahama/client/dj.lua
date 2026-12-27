xSound = exports.xsound

Citizen.CreateThread(function()
    while ESX == nil do
        ESX = exports["es_extended"]:getSharedObject()
        Citizen.Wait(0)
    end

    Citizen.Wait(100)



    ESX.TriggerServerCallback('bahama:receiveRunningSongs', function(DJPositions)
    
        if DJPositions ~= nil then
            for k, v in pairs(DJPositions) do
                if v.currentData ~= nil then
                    if v.currentData.titleFromPlaylist then
                        playTitleFromPlaylist(v.name, v.pos, v.range, v.currentData.currentLink, v.currentData.currentPlaylist)
                    else
                        playSong(v.name, v.pos, v.range, v.currentData.currentLink)
                        isMusicPaused = false
                    end

                    if xSound:soundExists(v.name) then
                        xSound:setTimeStamp(v.name, v.currentData.currentTime)
                        if not v.currentData.currentlyPlaying then
                            startStopSong(v.name)
                        end
                    end

                end
            end
        end

    end)


end)



local isNearDJ = false
local isAtDJ = false
local currentDJ = DJPositions[1]
local isSongRunning = true
local isMusicPaused = false




Citizen.CreateThread(function()

    while true do

        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed, true) 

        isAtDJ = false
        isNearDJ = false

        for k, v in pairs(DJPositions) do
            if (v.requiredJob == nil or ESX ~= nil and ESX.PlayerData.job ~= nil and ESX.PlayerData.job.name == v.requiredJob) then
                local distance = Vdist(playerCoords, v.pos.x, v.pos.y, v.pos.z)

                if distance < 2.0 then
                    currentDJ = v
                    isAtDJ = true
                    isNearDJ = true
                elseif distance < 25.0 then
                    isNearDJ = false
                    flame = true
                    currentDJ = v
                end
            end
        end

        Citizen.Wait(400)
    end

end)


Citizen.CreateThread(function()
    while true do
        local Timer = 1000
        if ESX.PlayerData.job and Jobs[ESX.PlayerData.job.name] then
            for k,v in pairs(DJPositions) do 
                local distance = GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), v.pos)
                if distance <= 5.0 then     
                    Timer = 0   
                    DrawMarker(6,  v.pos.x, v.pos.y,v.pos.z-1, nil, nil, nil, -90, nil, nil, 1.0, 1.0, 1.0, 0, 255, 0, 255)
                end
                if distance <= 1.0 then
                    Timer = 0   
                    ESX.ShowHelpNotification("Appuyez sur [~g~E~w~] pour ouvrir le menu DJ")
                    if IsControlJustPressed(1,51) then
                        SetNuiFocus(true, true)
                        isDjOpen = true
                        SendNUIMessage({type = 'open'})
                        ESX.TriggerServerCallback('bahama:requestPlaylistsAndSongs', function(playlists, songs)
                            SendNUIMessage({type = 'getPlaylists', playlists = playlists, songs = songs})
                        end)
                    end
                end
            end
        end 
        Citizen.Wait(Timer)
    end
end)

RegisterNetEvent('bahama:open')
AddEventHandler('bahama:open', function()
    SetNuiFocus(true, true)
    isDjOpen = true
    SendNUIMessage({type = 'open'})
    ESX.TriggerServerCallback('bahama:requestPlaylistsAndSongs', function(playlists, songs)
        SendNUIMessage({type = 'getPlaylists', playlists = playlists, songs = songs})
    end)
end)

-- sync timestamps
Citizen.CreateThread(function()
    while true do

        if currentDJ ~= nil then
            if xSound ~= nil and xSound:soundExists(currentDJ.name) then
                
                if xSound:isPlaying(currentDJ.name) then
                    SendNUIMessage({type = 'updateSeconds', maxDuration = xSound:getMaxDuration(currentDJ.name), secs = xSound:getTimeStamp(currentDJ.name)})
                end
            end
        end

        Citizen.Wait(1000)
    end
end)

function playSong(DJName, DJPos, DJRange, songlink)
    local options =
    {
        onPlayStart = function(event) -- event argument returns getInfo(id)
        end,
        onPlayEnd = function(event) 
        end,
    }   

    xSound:PlayUrlPos(DJName, songlink, 1, DJPos, false, options)
    xSound:Distance(DJName, DJRange)
    SendNUIMessage({type = 'updateSonginfos', link = songlink})
end

function startStopSong(DJName)

    if xSound:soundExists(DJName) and isMusicPaused then
        xSound:Resume(DJName) 
        isMusicPaused = false
    elseif xSound:soundExists(DJName) and not isMusicPaused then
        xSound:Pause(DJName)
        isMusicPaused = true

    end

end

function stopSong(DJName)
    xSound:Destroy(DJName) 
end

function rewindSong(DJName)
    if currentDJ ~= nil then
		if xSound:soundExists(DJName) then
			if xSound:isPlaying(DJName) then
				local currTimestamp = xSound:getTimeStamp(DJName)
				if currTimestamp - 10 < 0 then
					xSound:setTimeStamp(0)
				else
					xSound:setTimeStamp(DJName, currTimestamp - 10)
				end
				
			end
		end
	end
end

function forwardSong(DJName)
    if currentDJ ~= nil then
		if xSound:soundExists(DJName) then
			if xSound:isPlaying(DJName) then
				local currTimestamp = xSound:getTimeStamp(DJName)
				xSound:setTimeStamp(DJName, currTimestamp + 10)
			end
		end
	end
end

function volumeUp(DJName)
    if xSound:soundExists(DJName) then
        if currentDJ.volume + 0.1 >= 1 then
            currentDJ.volume = 1.0
            xSound:setVolume(DJName, 1.0)

        else
            currentDJ.volume = currentDJ.volume + 0.1
            xSound:setVolume(DJName, currentDJ.volume + 0.1)
        end
        
    end
end

function volumeDown(DJName)
    if xSound:soundExists(DJName) then

        local currentVolume = 1.0

        for k,v in pairs(DJPositions) do
            if v.name == DJName then
                currentVolume = v.volume
            end
        end

        if currentDJ.volume - 0.1 <= 0 then
            currentDJ.volume = 0.0
            xSound:setVolume(DJName, 0.0)
            --ShowNotification('~g~Minimum volume reached')
        else
            currentDJ.volume = currentDJ.volume - 0.1
            xSound:setVolume(DJName, currentDJ.volume - 0.1)
            --ShowNotification('~g~Volume set to: ' .. (currentDJ.volume - 0.1) * 100 .. '%')
        end
        
    end
end

function playTitleFromPlaylist(DJName, DJPos, DJRange, link, playlistId)
    ESX.TriggerServerCallback('bahama:requestPlaylistById', function(playlistSongs)
		if playlistSongs ~= nil then
			for k, v in pairs(playlistSongs) do
				if v.link == link then
					startSongFromPlaylist(DJName, DJPos, DJRange, k, playlistSongs)
				end
			end
		end
	end, playlistId)
end

function startSongFromPlaylist(DJName, DJPos, DJRange, startIndex, playlist)

    --isSongRunning = true

    for i = startIndex, #playlist, 1 do


        local options =
        {
            onPlayStart = function(event) -- event argument returns getInfo(id)
                isSongRunning = true
            end,
            onPlayEnd = function(event) 
                isSongRunning = false
            end,
        }   
    
        xSound:PlayUrlPos(DJName, playlist[i].link, 1, DJPos, false, options)
        xSound:Distance(DJName, DJRange)

        while isSongRunning do
            Citizen.Wait(1000)

        end


    end

end

RegisterNUICallback('close', function(data, cb) 
    SetNuiFocus(false, false)
    isDjOpen = false
end)

RegisterNetEvent('bahama:clientStartStop')
AddEventHandler('bahama:clientStartStop', function(DJName)
    startStopSong(DJName)
end)

RegisterNUICallback('togglePlaystate', function(data, cb)
    TriggerServerEvent('bahama:syncStartStop', currentDJ.name)
end)

RegisterNetEvent('bahama:clientPlaySong')
AddEventHandler('bahama:clientPlaySong', function(DJName, DJPos, DJRange, link)
    playSong(DJName, DJPos, DJRange, link)
    isMusicPaused = false
end)

RegisterNUICallback('playNewSong', function(data, cb) 
    TriggerServerEvent('bahama:syncPlaySong', currentDJ.name, currentDJ.pos, currentDJ.range, data.link)
end)

RegisterNetEvent('bahama:clientPlaySongFromPlaylist')
AddEventHandler('bahama:clientPlaySongFromPlaylist', function(DJName, DJPos, DJRange, link, playlistId)
    playTitleFromPlaylist(DJName, DJPos, DJRange, link, playlistId)
end)

RegisterNUICallback('playSongFromPlaylist', function(data, cb)
    -- Song ID = data.id
    -- Playlist ID = data.playlistId
    -- Songlink = data.link
	--playTitleFromPlaylist(currentDJ.name, currentDJ.pos, data.link, data.playlistId)
	TriggerServerEvent('bahama:syncPlaySongFromPlaylist', currentDJ.name, currentDJ.pos, currentDJ.range, data.link, data.playlistId)
end)

RegisterNetEvent('bahama:clientRewind')
AddEventHandler('bahama:clientRewind', function(DJName)
    rewindSong(DJName)
end)

RegisterNUICallback('rewind', function(data, cb)
    -- 10 secs zurück 
	-- rewindSong(currentDJ.name)
    TriggerServerEvent('bahama:syncRewind', currentDJ.name)
end)

RegisterNetEvent('bahama:clientForward')
AddEventHandler('bahama:clientForward', function(DJName)
    forwardSong(DJName)
end)

RegisterNUICallback('forward', function(data, cb)
    -- 10 secs vorwärts 
	TriggerServerEvent('bahama:syncForward', currentDJ.name)
end)

RegisterNetEvent('bahama:clientVolumeDown')
AddEventHandler('bahama:clientVolumeDown', function(DJName)
    volumeDown(DJName)
end)

RegisterNUICallback('down', function(data, cb)
    -- leiser machen
    TriggerServerEvent('bahama:syncVolumeDown', currentDJ.name)
    if currentDJ.volume <= 0.0 then
        ShowNotification('~g~Vous êtes déjà au minimum !')
    end
end)

RegisterNetEvent('bahama:clientVolumeUp')
AddEventHandler('bahama:clientVolumeUp', function(DJName)
    volumeUp(DJName)
end)

RegisterNUICallback('flame', function(data, cb)
    Timer()
end)

RegisterNUICallback('up', function(data, cb)
    -- lauter machen
    TriggerServerEvent('bahama:syncVolumeUp', currentDJ.name)
    if currentDJ.volume >= 1.0 then
        ShowNotification('~g~Vous êtes déjà au maximum !')
    end
end)

RegisterNUICallback('addPlayList', function(data, cb)
    -- Playlist hinzufügen
    -- label = data.name
    TriggerServerEvent('bahama:addPlaylist', data.name)
end)

RegisterNUICallback('addSongToPlaylist', function(data, cb)
    print(data.id)
    TriggerServerEvent('bahama:addSongToPlaylist', data.id, tostring(data.link))
    --TriggerServerEvent('bahama:addSongToPlaylist', 1, 'data.link')

    Wait(100)
    ESX.TriggerServerCallback('bahama:requestPlaylistsAndSongs', function(playlists, songs)
        SendNUIMessage({type = 'getPlaylists', playlists = playlists, songs = songs})
    end)
end)

RegisterNUICallback('deleteSong', function(data, cb)

	TriggerServerEvent('bahama:removeSongFromPlaylist', data.id)
end)

RegisterNUICallback('deletePlaylist', function(data, cb)

	TriggerServerEvent('bahama:removePlaylist', data.id)
end)



RegisterNUICallback('noSongtitle', function(data, cb)
	ShowNotification(Translation[Locale]['title_does_not_exist'])
end)


function ShowNotification(text)
	SetNotificationTextEntry('STRING')
    AddTextComponentString(text)
	DrawNotification(false, true)
end

function showInfobar(msg)

	CurrentActionMsg  = msg
	SetTextComponentFormat('STRING')
	AddTextComponentString(CurrentActionMsg)
	DisplayHelpTextFromStringLabel(0, 0, 1, -1)

end



local bahama = {}
bahama.intensity = 2.5
bahama.timeUntilReload = 5.0
bahama.pos = {
    x = -546.89, y = 303.44, z = 83.02,
    x = -546.89, y = 303.44, z = 83.02,
}
bahama.pos = {
            posdroite = vector3(-1381.56, -628.85, 29.63),
            posgauche = vector3(-1377.36, -626.23, 29.63)
--[[             posgauche = vector3(-551.98, 228.28, 81.98) ]]

}


local holdingfthrow = false
local usingfthrow = false
local fthrowModel = "prop_paints_can06"
local animDict = "weapons@heavy@minigun"
local animName = "idle_2_aim_right_med"
local particleDict = "core"
local particleName = "exp_sht_flame"
local actionTime = 30
local fthrow_net = nil


---------------------------------------------------------------------------
-- Toggling fthrow --
---------------------------------------------------------------------------




RegisterNetEvent("fthrow:StartParticles")
AddEventHandler("fthrow:StartParticles", function(fthrowid)
    local entity = NetToObj(fthrowid)

    RequestNamedPtfxAsset(particleDict)
    while not HasNamedPtfxAssetLoaded(particleDict) do
        Citizen.Wait(100)
    end

    UseParticleFxAssetNextCall(particleDict)
    local particleEffect = StartParticleFxLoopedOnEntity(particleName, entity, 0, 0, 0.0, 0.0, 0.0, 0, bahama.intensity, false, false, false)
    SetTimeout(1000000, function()
        usingfthrow = false
    end)
    
    --local particleEffect = StartParticleFxLoopedOnEntity(particleName, entity, -0.75, 0.005, 0.0, 180.0, -75.0, 0.0, 2.5, 0.0, 0.0, 0.0)
end)

---------------------------------------------------------------------------
-- Stop Particles --
---------------------------------------------------------------------------
RegisterNetEvent("fthrow:StopParticles")
AddEventHandler("fthrow:StopParticles", function(fthrowid)
    local entity = NetToObj(fthrowid)
    RemoveParticleFxFromEntity(entity)
end)





function Timer()
    Citizen.CreateThread(function()
        usingfthrow = true
        local time = bahama.timeUntilReload
        local count = time
        TriggerServerEvent("fthrow:SyncStartParticles", fthrow_net)
        TriggerServerEvent("fthrow:SyncStartParticles", fthrow_net1)
            Citizen.Wait(4500)
            count = count - 0.5
        TriggerServerEvent("fthrow:SyncStopParticles", fthrow_net)
        TriggerServerEvent("fthrow:SyncStopParticles", fthrow_net1)
        usingfthrow = false
    end)
end

function Notification(message)
	SetNotificationTextEntry("STRING")
	AddTextComponentString(message)
	DrawNotification(0, 1)
end