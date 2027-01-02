local C = Config.Alertes
if not C or not C.enabled then return end
local RES = GetCurrentResourceName()
local list, index = {}, 0

local function send(kind)
    local c = GetEntityCoords(PlayerPedId())
    TriggerServerEvent(RES .. ':alerte:send', kind, GetStreetNameFromHashKey(GetStreetNameAtCoord(c.x, c.y, c.z)))
end

local function toast(text, kind, title, key, duration, silent, dispatch)
    TriggerEvent('shado_pv:notify', { cat = 'alerte', kind = kind or 'info', title = title or 'Alerte', text = text, key = key, duration = duration, silent = silent, dispatch = dispatch })
end

-- ParislifeRP : carte d'alerte façon lb-tablet (priorité, compteur, heure, touches)
local function draw(silent)
    local a = list[index]
    if not a then
        return TriggerEvent('shado_pv:notify', { key = 'alerte', remove = true })
    end
    local badges = {}
    if #list > 1 then badges[#badges + 1] = ('%d/%d'):format(index, #list) end
    if (a.count or 0) > 0 then badges[#badges + 1] = ('En route : %d'):format(a.count) end
    if a.mine then badges[#badges + 1] = 'Tu es en route' end
    local keys = {
        { key = C.keys.ignorer, label = 'Ignorer' },
        { key = C.keys.gps, label = a.mine and 'Remettre le GPS' or 'Prendre (GPS)' },
    }
    if #list > 1 then keys[#keys + 1] = { key = C.keys.precedent .. '/' .. C.keys.suivant, label = 'Autres alertes' } end
    local text = ('Signalé à %s.'):format(a.street or 'un lieu inconnu')
    if a.author then text = text .. ' Source : ' .. a.author .. '.' end
    toast(text, a.urgent and 'danger' or 'warn', a.label, 'alerte', (a.time or C.blipSeconds) * 1000, silent ~= false,
        { priority = a.urgent and 'urgente' or 'moyenne', badges = badges, keys = keys, at = a.at })
end

local remove
function remove(id)
    for i, a in ipairs(list) do
        if a.id == id then
            table.remove(list, i)
            if index > i or index > #list then index = index - 1 end
            return draw()
        end
    end
end

RegisterNetEvent(RES .. ':alerte:show', function(a)
    a.at = a.at or GetCloudTimeAsInt()
    list[#list + 1] = a
    index = #list
    draw()
    PlaySoundFrontend(-1, a.urgent and 'TIMER_STOP' or 'Text_Arrive_Tone',
        a.urgent and 'HUD_MINI_GAME_SOUNDSET' or 'Phone_SoundSet_Default', true)
    local blip = AddBlipForCoord(a.x, a.y, a.z)
    SetBlipSprite(blip, a.sprite)
    SetBlipColour(blip, a.color)
    SetBlipScale(blip, 1.1)
    SetBlipFlashes(blip, a.urgent)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(a.label)
    EndTextCommandSetBlipName(blip)
    local seconds = a.time or C.blipSeconds
    SetTimeout(seconds * 1000, function() RemoveBlip(blip) remove(a.id) end)
end)

RegisterNetEvent(RES .. ':alerte:count', function(id, count, name)
    for _, a in ipairs(list) do
        if a.id == id then
            a.count = count
            draw()
            toast(name .. ' répond : ' .. a.label, 'info')
        end
    end
end)

RegisterNetEvent(RES .. ':alerte:taken', function(id)
    for _, a in ipairs(list) do
        if a.id == id then
            a.mine = true
            SetNewWaypoint(a.x, a.y)
            draw()
            toast('GPS : ' .. a.label, 'ok')
        end
    end
end)

local function key(name, label, fn)
    RegisterCommand('alerte_' .. name, function() if list[index] then fn(list[index]) end end, false)
    RegisterKeyMapping('alerte_' .. name, label, 'keyboard', C.keys[name])
end
key('gps', 'Alerte : prendre (GPS + occupé)', function(a)
    TriggerServerEvent(RES .. ':alerte:respond', a.id)
    -- déjà prise : on remet seulement le GPS
    if a.mine then SetNewWaypoint(a.x, a.y) end
end)
key('ignorer', 'Alerte : ignorer', function(a) remove(a.id) end)
key('precedent', 'Alerte précédente', function() index = math.max(1, index - 1) draw() end)
key('suivant', 'Alerte suivante', function() index = math.min(#list, index + 1) draw() end)

local ignored = {}
for _, g in ipairs(C.ignoredWeaponGroups) do ignored[joaat('GROUP_' .. g)] = true end

local function witness(ped)
    if not C.auto.requireWitness then return true end
    local c = GetEntityCoords(ped)
    for _, other in ipairs(GetGamePool('CPed')) do
        if other ~= ped and not IsPedAPlayer(other) and IsPedHuman(other) and not IsEntityDead(other)
            and #(GetEntityCoords(other) - c) < C.auto.maxDistance and HasEntityClearLosToEntity(other, ped, 17) then
            return true
        end
    end
    return false
end

local tried = {}
local function detect(kind, ped)
    if not C.types[kind] or GetGameTimer() - (tried[kind] or -60000) < 10000 then return end
    tried[kind] = GetGameTimer()
    if witness(ped) then send(kind) end
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local weapon = GetSelectedPedWeapon(ped)
        local armed = weapon ~= joaat('WEAPON_UNARMED') and not ignored[GetWeapontypeGroup(weapon)]
        if C.auto.enabled then
            if armed and IsPedShooting(ped) then detect('coups_de_feu', ped)
            elseif armed then detect('personne_armee', ped) end
            if IsPedJacking(ped) then detect('carjacking', ped) end
            if IsPedTryingToEnterALockedVehicle(ped) then detect('vol_vehicule', ped) end
        end
        Wait(armed and 0 or 250)
    end
end)
