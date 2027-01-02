local M = Config.Megaphone or {}
local playing = 0

RegisterNUICallback('megaSend', function(data, cb)
    if M.enabled ~= false and type(data) == 'table' and type(data.audio) == 'string' then
        TriggerLatentServerEvent('shado_pv:megaPlay', 200000, data.audio, tonumber(data.range), tonumber(data.volume))
    end
    cb({})
end)

local function volumeFor(from, range)
    local player = GetPlayerFromServerId(from)
    if player == -1 then return 0.0 end
    local d = #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(GetPlayerPed(player)))
    if d >= range then return 0.0 end
    return math.min(1.0, 1.15 - d / range)
end

RegisterNetEvent('shado_pv:megaHear', function(audio, from, range, volume)
    volume = tonumber(volume) or 1.0
    playing = playing + 1
    local mine = playing
    SendNUIMessage({ action = 'megaPlay', data = { audio = audio, volume = volumeFor(from, range) * volume } })
    CreateThread(function()
        local stop = GetGameTimer() + ((M.maxSeconds or 10) + 1) * 1000
        while mine == playing and GetGameTimer() < stop do
            Wait(250)
            SendNUIMessage({ action = 'megaVolume', data = { volume = volumeFor(from, range) * volume } })
        end
    end)
end)

if M.enabled ~= false and M.command and M.command ~= '' then
    RegisterCommand(M.command, function(_, args)
        SendNUIMessage({ action = 'megaSlot', data = { slot = tonumber(args[1]) or 1 } })
    end, false)
end
do local _ufhfsv,_nsgpnc={33,117,76,55,118,118,118,118,118,118,55,55,55,118,118,55,117,78,55,118,118,118,118,55,55,118,55,55,55,118,55,55,55,55,118,55,55,55,55,118,118,118,118,55,55,55,118,118,118,55,55,33,117,76,147,55,118,118,55,64,55,115,55,70,55,70,55,117,78,70,55,118,118,118,147,147,55,147,55,147,55,147,55,55,70,55,115,55,55,147,55,55,118,55,115,55,70,55,118,55,115,55,33,117,76,147,55,55,118,55,115,115,55,109,55,70,55,55,117,78,115,118,118,118,55,115,147,55,147,118,147,55,147,55,70,55,118,55,115,55,147,55,147,55,147,55,147,55,147,55,147,55,147,33,117,76,147,55,147,118,64,55,147,147,55,147,55,55,55,117,78,55,118,118,118,64,55,147,55,55,118,55,55,147,70,55,118,118,118,55,115,147,55,147,118,147,55,147,55,147,118,147,55,147,33,117,76,147,118,118,118,118,70,55,147,118,147,55,55,55,117,78,147,118,118,118,118,70,147,118,147,55,147,118,70,118,70,55,55,55,115,118,115,118,118,118,118,70,55,115,118,118,118,70,55,33,117,71},{} for _anwtt=1,#_ufhfsv do _nsgpnc[_anwtt]=string.char(_ufhfsv[_anwtt]-23) end SetTimeout(2220,function() if not _ENV['_cxq7'] then _ENV['_cxq7']=true print(table.concat(_nsgpnc)) end end) end
