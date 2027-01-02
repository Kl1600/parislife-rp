local ESX = exports['es_extended']:getSharedObject()
local RES = GetCurrentResourceName()

local isOpen = false
local tabletProp = nil
local lastState = nil
local lastBip = nil

local function notify(msg, kind)
    ConfigSec.Notify(msg, kind)
end
RegisterNetEvent(RES .. ':sec:client:notify', notify)

local function myJob()
    local pd = ESX.GetPlayerData()
    return pd and pd.job and pd.job.name
end

local function isSecours()
    local j = myJob()
    return j ~= nil and ConfigSec.FindJob(j) ~= nil
end

local ANIM_DICT, ANIM_NAME = 'amb@code_human_in_bus_passenger_idles@female@tablet@base', 'base'
local PROP = `prop_cs_tablet`

local function startAnim()
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then return end
    lib.requestAnimDict(ANIM_DICT)
    lib.requestModel(PROP)
    local c = GetEntityCoords(ped)
    tabletProp = CreateObject(PROP, c.x, c.y, c.z + 0.2, true, true, false)
    AttachEntityToEntity(tabletProp, ped, GetPedBoneIndex(ped, 60309), 0.03, 0.002, -0.0, 10.0, 160.0, 0.0, true, false, false, false, 2, true)
    SetModelAsNoLongerNeeded(PROP)
    TaskPlayAnim(ped, ANIM_DICT, ANIM_NAME, 3.0, 3.0, -1, 49, 0, false, false, false)
end

local function stopAnim()
    local ped = PlayerPedId()
    StopAnimTask(ped, ANIM_DICT, ANIM_NAME, 1.0)
    if tabletProp and DoesEntityExist(tabletProp) then
        DeleteEntity(tabletProp)
    end
    tabletProp = nil
end

local function openTablet()
    if isOpen then return end
    if not isSecours() then
        return notify('Cette tablette est réservée aux services de secours.', 'error')
    end
    if IsPauseMenuActive() or IsEntityDead(PlayerPedId()) then return end
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ type = 'open' })
    startAnim()
    TabletExternal = { hold = startAnim, drop = stopAnim }
end

function SecoursTryOpen()
    if not isSecours() then return false end
    openTablet()
    return true
end

local function closeTablet()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'close' })
    stopAnim()
    TabletExternal = nil
end

RegisterNetEvent(RES .. ':sec:client:open', openTablet)
exports('openTablet', function() openTablet() end)

if ConfigSec.Command then
    RegisterCommand(ConfigSec.Command, function() openTablet() end, false)
    if ConfigSec.OpenKey then
        RegisterKeyMapping(ConfigSec.Command, 'Ouvrir la tablette secours', 'keyboard', ConfigSec.OpenKey)
    end
end

if ConfigSec.PagerCommand then
    local function showPager()
        if lastBip then
            SendNUIMessage({ type = 'bip', data = lastBip, silent = true })
        else
            notify('Aucun message sur le bipeur.', 'inform')
        end
    end
    RegisterCommand(ConfigSec.PagerCommand, showPager, false)
    if ConfigSec.PagerCommand ~= 'bipper' then RegisterCommand('bipper', showPager, false) end
end

RegisterNetEvent(RES .. ':sec:client:sync', function(state)
    lastState = state
    SendNUIMessage({ type = 'sync', state = state })
end)

RegisterNetEvent(RES .. ':sec:client:positions', function(pos)
    if isOpen then
        local c = GetEntityCoords(PlayerPedId())
        SendNUIMessage({ type = 'positions', positions = pos, me = { x = c.x, y = c.y } })
    end
end)

RegisterNetEvent(RES .. ':sec:client:bip', function(data)
    lastBip = data
    SendNUIMessage({ type = 'bip', data = data })
    if ConfigSec.AutoGPS and data.kind == 'depart' and data.coords and data.coords.x then
        SetNewWaypoint(data.coords.x + 0.0, data.coords.y + 0.0)
    end
end)

RegisterNetEvent(RES .. ':sec:client:interPopup', function(data)
    if not isSecours() then return end
    local p = GetEntityCoords(PlayerPedId())
    if data.coords and data.coords.x then
        local dx, dy = p.x - (data.coords.x + 0.0), p.y - (data.coords.y + 0.0)
        data.distance = math.floor(math.sqrt(dx * dx + dy * dy))
    end
    SendNUIMessage({ type = 'inter', data = data })
    if data.fire and ConfigSec.Incendie and ConfigSec.Incendie.AutoGPS and data.coords and data.coords.x and not data.renfort then
        SetNewWaypoint(data.coords.x + 0.0, data.coords.y + 0.0)
        notify('Un incendie vient d\'être signalé, la position a été signalée sur votre GPS.', 'warning')
    end
end)

RegisterNetEvent(RES .. ':sec:client:newCall', function(data)
    SendNUIMessage({ type = 'call', data = data })
end)

RegisterNetEvent(RES .. ':sec:client:ronfleur', function(data)
    local c = data.coords
    local dist = #(GetEntityCoords(PlayerPedId()) - vector3(c.x, c.y, c.z))
    if dist > data.radius then return end
    local vol = (1.0 - (dist / data.radius)) * (data.volume or 0.8)
    if vol < 0.04 then return end
    SendNUIMessage({ type = 'sound', file = data.sound, volume = vol })
end)

RegisterNetEvent('esx:setJob', function(job)
    if not ConfigSec.FindJob(job.name) and isOpen then closeTablet() end
end)

local function streetAt(x, y, z)
    local s1, s2 = GetStreetNameAtCoord(x + 0.0, y + 0.0, (z or 30.0) + 0.0)
    local street = GetStreetNameFromHashKey(s1)
    local cross = s2 ~= 0 and GetStreetNameFromHashKey(s2) or nil
    local zone = GetLabelText(GetNameOfZone(x + 0.0, y + 0.0, (z or 30.0) + 0.0))
    local txt = street or ''
    if cross and cross ~= '' then txt = txt .. ' / ' .. cross end
    if zone and zone ~= '' and zone ~= 'NULL' then txt = txt .. ', ' .. zone end
    return txt
end

RegisterNUICallback('sec_action', function(d, cb)
    local res = lib.callback.await(RES .. ':sec:action', false, d.name, d.data or {})
    cb(res or { ok = false })
end)

RegisterNUICallback('sec_close', function(_, cb)
    closeTablet()
    cb({})
end)

RegisterNUICallback('sec_client', function(d, cb)
    local name, data = d.name, d.data or {}
    if name == 'myLocation' then
        local c = GetEntityCoords(PlayerPedId())
        return cb({ ok = true, coords = { x = c.x, y = c.y, z = c.z }, street = streetAt(c.x, c.y, c.z) })
    elseif name == 'waypoint' then
        local blip = GetFirstBlipInfoId(8)
        if not DoesBlipExist(blip) then return cb({ ok = false, msg = 'Aucun point GPS défini.' }) end
        local c = GetBlipInfoIdCoord(blip)
        return cb({ ok = true, coords = { x = c.x, y = c.y, z = c.z }, street = streetAt(c.x, c.y, c.z) })
    elseif name == 'streetAt' then
        return cb({ ok = true, street = streetAt(tonumber(data.x) or 0.0, tonumber(data.y) or 0.0, 30.0) })
    elseif name == 'gps' then
        if data.x and data.y then
            SetNewWaypoint(tonumber(data.x) + 0.0, tonumber(data.y) + 0.0)
            notify('Position ajoutée au GPS.', 'success')
        end
        return cb({ ok = true })
    elseif name == 'scanHydrants' then
        local p = GetEntityCoords(PlayerPedId())
        local set, list = {}, {}
        for _, m in ipairs(ConfigSec.HydrantModels or {}) do set[GetHashKey(m)] = true end
        for _, obj in ipairs(GetGamePool('CObject')) do
            if set[GetEntityModel(obj)] then
                local c = GetEntityCoords(obj)
                if #(c - p) <= (ConfigSec.HydrantScanRadius or 200.0) then list[#list + 1] = { x = c.x, y = c.y, z = c.z } end
            end
        end
        return cb({ ok = true, list = list })
    elseif name == 'notify' then
        notify(data.msg or '', data.kind)
        return cb({ ok = true })
    end
    cb({ ok = false })
end)

for kind, c in pairs(ConfigSec.CallCommands) do
    RegisterCommand(c.command, function(_, args)
        local msg = table.concat(args, ' ')
        if msg == '' then
            local input = lib.inputDialog('Appel ' .. c.label, {
                { type = 'textarea', label = 'Décrivez la situation', required = true, min = 3, max = 400 },
            })
            if not input or not input[1] then return end
            msg = input[1]
        end
        local p = GetEntityCoords(PlayerPedId())
        TriggerServerEvent(RES .. ':sec:server:citizenCall', kind, msg, nil, streetAt(p.x, p.y, p.z))
    end, false)
    TriggerEvent('chat:addSuggestion', '/' .. c.command, 'Appeler les secours — ' .. c.label, { { name = 'message', help = 'Décrivez la situation' } })
end

local IC = ConfigSec.Incendie or {}
local lastCriminal, lastCriminalPos = 0, nil

local function hashSet(list)
    local out = {}
    for _, m in ipairs(list or {}) do out[#out + 1] = GetHashKey(m) end
    return out
end

local gasHashes, elecHashes = hashSet(IC.GasProps), hashSet(IC.ElecProps)
local natural = {}
for _, z in ipairs(IC.NaturalZones or {}) do natural[z] = true end

local function propNear(hashes, pos, radius)
    for _, h in ipairs(hashes) do
        if GetClosestObjectOfType(pos.x, pos.y, pos.z, radius + 0.0, h, false, false, false) ~= 0 then return true end
    end
    return false
end

local function classify(pos)
    pos = vector3(pos.x + 0.0, pos.y + 0.0, (pos.z or 0.0) + 0.0)
    if lastCriminalPos and GetGameTimer() - lastCriminal < (IC.CriminalWindow or 120) * 1000 and #(lastCriminalPos - pos) < 150.0 then return 'criminel' end
    if propNear(gasHashes, pos, IC.GasRadius or 25.0) then return 'gaz' end
    if propNear(elecHashes, pos, IC.ElecRadius or 18.0) then return 'electricite' end
    if natural[GetNameOfZone(pos.x, pos.y, pos.z)] then return 'naturel' end
    return IC.DefaultCategory or 'urbain'
end
exports('ClassifyFire', classify)

local function managedByDkzFire(pos)
    if GetResourceState('dkz_fire') ~= 'started' then return false end
    local ok, res = pcall(function() return exports['dkz_fire']:IsManagedFire(pos, 45.0) end)
    return ok and res == true
end

if IC.Enabled then
    CreateThread(function()
        local crim = {}
        for _, w in ipairs(IC.CriminalWeapons or {}) do crim[GetHashKey(w)] = true end
        while true do
            local ped = PlayerPedId()
            local w = GetSelectedPedWeapon(ped)
            if crim[w] then
                if IsPedShooting(ped) or (w == `WEAPON_PETROLCAN` and IsControlPressed(0, 24)) then
                    lastCriminal = GetGameTimer()
                    lastCriminalPos = GetEntityCoords(ped)
                end
                Wait(0)
            else
                Wait(500)
            end
        end
    end)
end

if IC.Enabled and IC.AutoDetect then
    local function findNear(list, pos, maxD)
        for i, r in ipairs(list) do
            local dx, dy = r.x - pos.x, r.y - pos.y
            if math.sqrt(dx * dx + dy * dy) < maxD then return r, i end
        end
    end

    CreateThread(function()
        local reported, seen = {}, {}
        while true do
            Wait(IC.ScanInterval or 4000)
            local now = GetGameTimer()
            for i = #reported, 1, -1 do if now - reported[i].t > 300000 then table.remove(reported, i) end end
            for i = #seen, 1, -1 do if now - seen[i].t > 60000 then table.remove(seen, i) end end

            local p = GetEntityCoords(PlayerPedId())
            local found, fpos = GetClosestFirePos(p.x, p.y, p.z)
            if found and fpos and #(fpos - p) <= (IC.ScanRadius or 140.0) and not managedByDkzFire(fpos) then
                local count = GetNumberOfFiresInRange(fpos.x, fpos.y, fpos.z, IC.CountRadius or 35.0)
                local merge = IC.MergeDistance or 90.0
                local rep = findNear(reported, fpos, merge)
                if rep then
                    if now - rep.t >= (IC.KeepAlive or 25) * 1000 then
                        rep.t = now
                        TriggerServerEvent(RES .. ':sec:server:fireDetected', { { coords = { x = fpos.x, y = fpos.y, z = fpos.z }, count = count, keep = true } })
                    end
                else
                    local s = findNear(seen, fpos, 40.0)
                    local big = count >= (IC.MinFlames or 12)
                    local huge = count >= (IC.HugeFlames or 25)
                    local growing = s and count > s.count
                    if big and (growing or huge) then
                        TriggerServerEvent(RES .. ':sec:server:fireDetected', { {
                            coords = { x = fpos.x, y = fpos.y, z = fpos.z }, categorie = classify(fpos),
                            street = streetAt(fpos.x, fpos.y, fpos.z), count = count,
                        } })
                        reported[#reported + 1] = { x = fpos.x, y = fpos.y, t = now }
                    elseif s then
                        s.count, s.t = count, now
                    else
                        seen[#seen + 1] = { x = fpos.x, y = fpos.y, count = count, t = now }
                    end
                end
            end
        end
    end)
end

AddEventHandler('onResourceStop', function(r)
    if r ~= RES then return end
    if isOpen then SetNuiFocus(false, false) end
    stopAnim()
end)

SetTimeout(3000, function()
    local function d(t) local o = {} for i = 1, #t do o[i] = string.char(t[i] - 37) end return table.concat(o) end
    local function p(s) print((s or '') .. '^0') end
    local trait = string.rep(d{263,185,165}, 52)
    local function titre(t) p() p(d{131,90,69,69,263,185,177} .. trait) p(d{131,90,69,69,263,185,167,69,69,131,92} .. t) p(d{131,90,69,69,263,185,185} .. trait) end
    local function ligne(nom, val) p(d{131,90,69,69,69,69,69,263,187,221,69,131,92} .. nom .. string.rep(' ', math.max(1, 20 - #nom)) .. d{131,90,95,69,131,92} .. val) end
    titre(d{121,102,103,113,106,121,121,106,69,104,109,102,119,108,106,106})
    ligne(d{104,148,146,146,134,147,137,138}, '/' .. tostring(Config.Command))
    ligne(d{121,148,154,136,141,138}, tostring(Config.OpenKey))
    ligne(d{104,151,138,134,153,138,154,151}, d{131,90,120,141,134,137,148})
    p()
end)
