TelevisionsLocal = {}

function SetChannel(index)
    if not index then return end
    TriggerServerEvent("ptelevision:event", CURRENT_SCREEN, "ptv_status", {
        type = "play",
        channel = index,
    })
end

function GetChannelList()
    if not Channels then return { list = {}, display = {}, current = 1 } end
    local channel_list, menu_list = {}, {}
    local current = 1
    local _, channel = GetTelevision(CURRENT_SCREEN.coords)
    
    for index, value in pairs(Channels) do 
        table.insert(channel_list, { index = index, url = value.url })
        table.insert(menu_list, "Channel #" .. index .. " (" .. value.name .. ")")
        if channel and channel.channel == index then 
            current = #channel_list
        end
    end
    
    return { list = channel_list, display = menu_list, current = current }
end

function BroadcastMenu()
    local _source = GetPlayerServerId(PlayerId())
    
    for k, v in pairs(Channels) do 
        if v.source == _source then 
            TriggerServerEvent("ptelevision:broadcast", nil)
            return
        end
    end 
    
    local input = lib.inputDialog('Live Broadcast', {'Channel Name:', 'Broadcast URL:'})
    if input and input[1] and input[2] then 
        TriggerServerEvent("ptelevision:broadcast", { name = input[1], url = input[2] })
    end
end 

function WebBrowserMenu()
    lib.hideMenu()
    local input = lib.inputDialog('Web Browser', {'URL:'})
    
    if input and input[1] then 
        TriggerServerEvent("ptelevision:event", CURRENT_SCREEN, "ptv_status", {
            type = "browser",
            url = input[1]
        })
    end
    Citizen.Wait(300) 
    OpenTVMenu() 
end

function VideoMenu()
    lib.hideMenu()
    local input = lib.inputDialog('Video Player', {'URL:'})
    
    if input and input[1] then 
        TriggerServerEvent("ptelevision:event", CURRENT_SCREEN, "ptv_status", {
            type = "play",
            url = input[1]
        })
    end
    Citizen.Wait(300) 
    OpenTVMenu()
end

function VolumeMenu()
    lib.hideMenu()
    local input = lib.inputDialog('Volume', {'Set Volume (0-100):'})
    
    local volume = tonumber(input and input[1])
    if volume then 
        SetVolume(CURRENT_SCREEN.coords, volume / 100)
    end
    Citizen.Wait(300) 
    OpenTVMenu()
end

function OpenTVMenu()
    if not CURRENT_SCREEN then return end
    lib.hideMenu()
    
    local ChannelList = GetChannelList()
    lib.registerMenu({
        id = 'ptelevision-menu',
        title = 'Television',
        position = 'top-right',
        options = {
            {label = 'Videos', description = 'Play a video or stream on the screen.'},
            {label = 'Web Browser', description = 'Access the web via your TV.'},
            {label = 'TV Channels', values = ChannelList.display, description = 'Live TV Channels in San Andreas!', defaultIndex = ChannelList.current},
            {label = 'Interact With Screen', description = 'Allows you to control on-screen elements.'},
            {label = 'Set Volume', description = 'Sets your TV\'s volume (For yourself).'},
            {label = 'Close Menu', close = true},
        }
    }, function(selected, scrollIndex)
        if selected == 1 then
            VideoMenu()
        elseif selected == 2 then
            WebBrowserMenu()
        elseif selected == 3 then 
            SetChannel(ChannelList.list[scrollIndex].index)
            OpenTVMenu()
        elseif selected == 4 then 
            SetInteractScreen(true)
        elseif selected == 5 then 
            VolumeMenu()
        end
    end)
    
    lib.showMenu('ptelevision-menu')
end

function PlayBrowser(data)
    if not IsDuiAvailable(duiObj) then return end
    setDuiURL(data.url)
end

function PlayVideo(data)
    if not IsDuiAvailable(duiObj) then return end
    if getDuiURL() ~= DEFAULT_URL then 
        waitForLoad = true
        setDuiURL(DEFAULT_URL)
        while waitForLoad do Wait(10) end
    end
    SendDuiMessage(duiObj, json.encode({ setVideo = true, data = data }))
end

function ResetDisplay()
    setDuiURL(DEFAULT_URL)
end

function GetTelevisionLocal(coords)
    for k, v in pairs(TelevisionsLocal) do 
        if #(v3(v.coords) - v3(coords)) < 0.01 then
            return k, v
        end
    end
end

function SetTelevisionLocal(coords, key, value)
    local index, data = GetTelevisionLocal(coords)
    
    if not index then 
        index = GetGameTimer()
        TelevisionsLocal[index] = { coords = coords }
    end
    
    TelevisionsLocal[index][key] = value
    return index
end

RegisterNetEvent("ptelevision:event", function(data, index, key, value)
    Televisions = data
    local screen = CURRENT_SCREEN
    
    if screen and #(v3(screen.coords) - v3(data[index].coords)) < 0.001 then 
        local event = value
        if event.type == "play" then 
            local videoData = event.channel and Channels[event.channel] or { url = event.url }
            if event.channel then videoData.channel = event.channel end
            PlayVideo(videoData)
        elseif event.type == "browser" then 
            PlayBrowser({ url = event.url })
        end
    end
    SetTelevisionLocal(Televisions[index].coords, "start_time", GetGameTimer())
end)

RegisterNetEvent("ptelevision:broadcast", function(data, index)
    Channels = data
    if getDuiURL() == DEFAULT_URL then 
        local screen = CURRENT_SCREEN
        if screen then
            local _, status = GetTelevision(screen.coords)
            if status and status.channel == index and not data[index] then 
                ResetDisplay()
                Citizen.Wait(10)
            end
        end
        SendDuiMessage(duiObj, json.encode({
            showNotification = true,
            channel = index,
            data = data[index]
        }))
    end
end)

RegisterCommand('tv', function()
    OpenTVMenu() 
end)

RegisterCommand("broadcast", function()
    BroadcastMenu()
end)
