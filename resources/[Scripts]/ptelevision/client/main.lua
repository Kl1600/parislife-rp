DEFAULT_URL = "https://cfx-nui-ptelevision/html/index.html"
duiUrl = DEFAULT_URL
duiObj = nil
tvObj = nil
volume = 0.5
CURRENT_SCREEN = nil

local Locations = Config.Locations

function getDuiURL()
	return duiUrl
end

function SetVolume(coords, num)
    volume = num 
    SetTelevisionLocal(coords, "volume", num)
end

function GetVolume(dist, range) 
    if not volume then return 0 end
    local rem = (dist / range)
    rem = rem > volume and volume or rem
    local _vol = math.floor((volume - rem) * 100)
    return _vol
end

function setDuiURL(url)
	if duiObj then
		duiUrl = url
		SetDuiUrl(duiObj, duiUrl)
	end
end

local sfName = 'generic_texture_renderer'
local width, height = 1280, 720
local sfHandle = nil

function loadScaleform(scaleform)
    local scaleformHandle = RequestScaleformMovie(scaleform)
    while not HasScaleformMovieLoaded(scaleformHandle) do 
        Citizen.Wait(10) 
    end
    return scaleformHandle
end

function ShowScreen(data)
    if CURRENT_SCREEN then return end
    CURRENT_SCREEN = data
    sfHandle = loadScaleform(sfName)

    local txd = CreateRuntimeTxd('ptelevision_b_dict')
    duiObj = CreateDui(duiUrl, width, height)
    local dui = GetDuiHandle(duiObj)
    CreateRuntimeTextureFromDuiHandle(txd, 'ptelevision_b_txd', dui)
    
    Citizen.Wait(10)

    PushScaleformMovieFunction(sfHandle, 'SET_TEXTURE')
    PushScaleformMovieMethodParameterString('ptelevision_b_dict')
    PushScaleformMovieMethodParameterString('ptelevision_b_txd')
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieFunctionParameterInt(width)
    PushScaleformMovieFunctionParameterInt(height)
    PopScaleformMovieFunctionVoid()

    TriggerServerEvent("ptelevision:requestSync", data.coords)

    Citizen.CreateThread(function()
        local screenModel = Config.Models[data.model]
        local tvObj = data.entity
        while duiObj and HasScaleformMovieLoaded(sfHandle) do
            if tvObj then
                local pos = GetEntityCoords(tvObj)
                local offset = GetOffsetFromEntityInWorldCoords(tvObj, screenModel.Offset.x, screenModel.Offset.y, screenModel.Offset.z)
                local heading = GetEntityHeading(tvObj)

                if screenModel.Target then 
                    local id = CreateNamedRenderTargetForModel(screenModel.Target, data.model)
                    if id ~= -1 then RenderScaleformTV(id, sfHandle, tvObj) end
                else
                    DrawScaleformMovie_3dSolid(sfHandle, offset, 0.0, 0.0, -heading, 2.0, 2.0, 2.0, screenModel.Scale, screenModel.Scale * (9/16), 2)
                end
                Citizen.Wait(0)
            else
                Citizen.Wait(1000)
            end
        end
    end)

    Citizen.CreateThread(function()
        local screenModel = Config.Models[data.model]
        local coords = data.coords
        local range = screenModel.Range
        local _, lstatus = GetTelevisionLocal(coords)

        if lstatus and lstatus.volume then
            SetVolume(coords, lstatus.volume)
        else
            SetVolume(coords, screenModel.DefaultVolume)
        end

        while duiObj do 
            local dist = #(coords - GetEntityCoords(PlayerPedId()))
            SendDuiMessage(duiObj, json.encode({ setVolume = true, data = GetVolume(dist, range, volume) }))
            Citizen.Wait(100)
        end
    end)
end

function HideScreen()
    if CURRENT_SCREEN then
        CURRENT_SCREEN = nil
        if duiObj then 
            DestroyDui(duiObj)
            SetScaleformMovieAsNoLongerNeeded(sfHandle)
            duiObj, sfHandle = nil, nil 
        end
    end
end

function GetClosestScreen()
    local objPool = GetGamePool('CObject')
    local closest = nil
    local pcoords = GetEntityCoords(PlayerPedId())

    for _, entity in ipairs(objPool) do
        local model = GetEntityModel(entity)
        local data = Config.Models[model]

        if data then 
            local coords = GetEntityCoords(entity)
            local dist = #(pcoords - coords)

            if (not closest or dist < closest.dist) and dist < data.Range then 
                closest = { dist = dist, coords = coords, model = model, entity = entity }
            end
        end
    end
    return closest
end

Citizen.CreateThread(function()
    Citizen.Wait(2000)
    TriggerServerEvent("ptelevision:requestUpdate")

    while true do 
        local wait = 2500
        local data = GetClosestScreen()

        if data and not duiObj then 
            ShowScreen(data)
        elseif (not data or #(CURRENT_SCREEN.coords - data.coords) > 0.01) and duiObj then
            HideScreen()
        end

        Citizen.Wait(wait)
    end
end)

Citizen.CreateThread(function()
    while true do 
        local wait = 2500
        for i = 1, #Locations do 
            local data = Locations[i]
            local dist = #(GetEntityCoords(PlayerPedId()) - v3(data.Position)) 

            if not Locations[i].obj and dist < 20.0 then 
                LoadModel(data.Model)
                Locations[i].obj = CreateObject(data.Model, data.Position.x, data.Position.y, data.Position.z)
                SetEntityHeading(Locations[i].obj, data.Position.w)
                FreezeEntityPosition(Locations[i].obj, true)
            elseif Locations[i].obj and dist > 20.0 then
                DeleteEntity(Locations[i].obj)
                Locations[i].obj = nil
            end
        end
        Citizen.Wait(wait)
    end
end)

RegisterNetEvent("ptelevision:requestUpdate", function(data)
    Televisions = data.Televisions
    Channels = data.Channels
end)

RegisterNetEvent("ptelevision:requestSync", function(coords, data)
    local _, status = GetTelevision(coords)  -- IMPORTANT: 2e valeur = table
    if type(status) ~= "table" then return end
    if type(status.ptv_status) ~= "table" then return end

    local ptv = status.ptv_status
    local time = 0

    if status.update_time and data and data.current_time then
        time = math.floor(data.current_time - status.update_time)
        if time < 0 then time = 0 end
    end

    if ptv.type == "play" then
        local ch = Channels and Channels[ptv.channel]
        if ch and ch.url then
            PlayVideo({ url = ch.url, time = time })
        elseif ptv.url then
            PlayVideo({ url = ptv.url, time = time })
        end
    elseif ptv.type == "browser" then
        if ptv.url then
            PlayBrowser({ url = ptv.url })
        end
    end
end)




AddEventHandler('onResourceStop', function(name)
    if name == GetCurrentResourceName() then
        HideScreen()
        for _, loc in ipairs(Locations) do
            DeleteEntity(loc.obj)
        end
    end
end)
