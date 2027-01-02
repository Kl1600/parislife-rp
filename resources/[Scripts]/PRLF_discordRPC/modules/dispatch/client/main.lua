-- =====================================================================
--  Appels police : notif dNotif + [E] pour prendre l'appel + point GPS
--  Une seule personne peut prendre un appel.
-- =====================================================================
local Cfg = Config.Dispatch
local pending = {}      -- appels reçus, pas encore pris (le plus récent en dernier)
local waiting = {}      -- appels pour lesquels on attend la réponse du serveur
local active = {}       -- appel pris : [id] = { blip, expires, coords }

local function myJob()
    local data = ESX.GetPlayerData()
    return data and data.job and data.job.name
end

-- « Police » ou « Gendarmerie » selon le métier
local function service(job)
    return (Cfg.Services and Cfg.Services[job]) or 'Police'
end

-- notif dNotif avec le logo police / gendarmerie
local function notif(job, title, subtitle, message)
    local logo = (Cfg.Logos and Cfg.Logos[job]) or Cfg.DefaultLogo
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendBrandNotif(message, Cfg.NotifTime or 10000, subtitle, title, logo)
    else
        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(message)
        EndTextCommandThefeedPostMessagetext('CHAR_CALL911', 'CHAR_CALL911', true, 1, title, subtitle)
        EndTextCommandThefeedPostTicker(true, true)
    end
end

local function removePending(id)
    for i = #pending, 1, -1 do
        if pending[i].id == id then table.remove(pending, i) end
    end
end

local function removeActive(id)
    local a = active[id]
    if not a then return end
    if DoesBlipExist(a.blip) then
        SetBlipRoute(a.blip, false)
        RemoveBlip(a.blip)
    end
    active[id] = nil
end

local function placeGps(call)
    for id in pairs(active) do removeActive(id) end -- un seul appel suivi à la fois

    local c = call.coords
    local color = Cfg.Blip.Colors[call.priority] or Cfg.Blip.Colors.medium
    local blip = AddBlipForCoord(c.x, c.y, c.z)
    SetBlipSprite(blip, Cfg.Blip.Sprite)
    SetBlipScale(blip, Cfg.Blip.Scale)
    SetBlipColour(blip, color)
    SetBlipFlashes(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(call.title)
    EndTextCommandSetBlipName(blip)
    if Cfg.Blip.Route then
        SetBlipRoute(blip, true)
        SetBlipRouteColour(blip, color)
    end
    SetNewWaypoint(c.x, c.y)

    active[call.id] = { job = call.job, title = call.title, blip = blip,
                        expires = GetGameTimer() + call.time * 1000, coords = vector3(c.x, c.y, c.z) }
    PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    notif(call.job, service(call.job), call.title, '~g~Appel pris, le point GPS a été placé sur ta carte.')
end

RegisterNetEvent('prlf_dispatch:call', function(call)
    call.receivedAt = GetGameTimer()
    pending[#pending + 1] = call

    if Cfg.Sound then
        PlaySoundFrontend(-1, 'Event_Message_Purple', 'GTAO_FM_Events_Soundset', true)
    end
    local body = call.description .. '\n\n~g~[E]~s~ pour prendre l\'appel'
    notif(call.job, service(call.job), call.title, body)
end)

-- le serveur a validé : c'est toi qui as l'appel
RegisterNetEvent('prlf_dispatch:accepted', function(id)
    local call = waiting[id]
    waiting[id] = nil
    if call then placeGps(call) end
end)

-- quelqu'un l'a déjà pris (ou l'appel est terminé)
RegisterNetEvent('prlf_dispatch:refused', function(id, takenBy, reason)
    local call = waiting[id]
    waiting[id] = nil
    removePending(id)
    local job = call and call.job or myJob()
    local subtitle = call and call.title or 'Appel'
    if reason then
        notif(job, service(job), subtitle, '~r~' .. tostring(reason))
    elseif takenBy then
        notif(job, service(job), subtitle, ('~r~Appel déjà pris~s~ par ~y~%s~s~.'):format(takenBy))
    else
        notif(job, service(job), subtitle, '~r~Cet appel est terminé.')
    end
end)

-- un collègue a pris l'appel : prénom nom RP + métier
RegisterNetEvent('prlf_dispatch:taken', function(id, takenBy, title)
    removePending(id)
    local job = myJob()
    notif(job, service(job), title, ('~y~%s~s~ a pris l\'appel.'):format(takenBy))
end)

-- [E] pour prendre l'appel le plus récent
CreateThread(function()
    while true do
        local sleep = 500
        local now = GetGameTimer()

        for i = #pending, 1, -1 do
            if now - pending[i].receivedAt > Cfg.AcceptSeconds * 1000 then table.remove(pending, i) end
        end

        local call = pending[#pending]
        if call then
            sleep = 0
            if IsControlJustReleased(0, Cfg.AcceptKey) and not IsPauseMenuActive() then
                table.remove(pending, #pending)
                waiting[call.id] = call
                TriggerServerEvent('prlf_dispatch:accept', call.id)
            end
        end
        Wait(sleep)
    end
end)

-- retire le point à l'arrivée ou à la fin de l'appel
CreateThread(function()
    while true do
        Wait(1000)
        local pos = GetEntityCoords(PlayerPedId())
        local now = GetGameTimer()
        for id, a in pairs(active) do
            if now > a.expires or #(pos - a.coords) < Cfg.Blip.RemoveDistance then
                if now <= a.expires then
                    notif(a.job, service(a.job), a.title, '~g~Tu es arrivé sur les lieux.')
                end
                removeActive(id)
            end
        end
    end
end)
