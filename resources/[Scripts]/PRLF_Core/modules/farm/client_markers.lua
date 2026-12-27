local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- =====================================================================
--  Points de farm (récolte / traitement / vente)
--  ParislifeRP :
--   - rond bleu foncé au sol, visible de loin
--   - bulle « E Récolter » au-dessus du point (même design que la location)
--   - touche E, animation selon le type de point
--   - points ajoutés en jeu avec /farmpoint (voir server_points.lua)
-- =====================================================================

local InAction      = false
local ActiveJobName = nil
local ActiveJobData = nil
local promptShown   = false

local MarkerCfg = Config.Marker or {}
local ACTION_KEY = (Config.General and Config.General.ActionKey) or 38 -- E

local VERBS = { havrest = 'Récolter', transform = 'Traiter', sell = 'Vendre' }
local BUSY  = { havrest = 'Récolte en cours…', transform = 'Traitement en cours…', sell = 'Vente en cours…' }

-- ====== Bulle « E » (dessinée par le jeu : même design que la zone AFK) ======
local function showPrompt(coords, key, label)
    if promptShown then SendNUIMessage({ action = 'hidePrompt', id = 'farm' }); promptShown = false end
    PRLF_Core.DrawPill(coords + vector3(0.0, 0.0, 0.9), key, label)
end

local function hidePrompt()
    if promptShown then
        SendNUIMessage({ action = 'hidePrompt', id = 'farm' })
        promptShown = false
    end
end

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then hidePrompt() end
end)

-- ====== Interruption par le serveur ======
RegisterNetEvent('ryze_action:stop', function(reason)
    InAction = false
    local ped = PlayerPedId()
    if ped and DoesEntityExist(ped) then
        ClearPedTasks(ped)
    end
    PRLF_Core.Notify("~r~Action interrompue :~s~ " .. reason)
end)

-- ====== Animation ======
local function loadAnim(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > timeout then return false end
        Wait(25)
    end
    return true
end

-- Animation du type de point (Config.Animations) en priorité, sinon celle du point
local function getAnimation(data)
    return (Config.Animations and Config.Animations[data.type]) or data.Animation
end

local nextPoint -- défini plus bas (rotation des points), déclaré ici pour startAction

-- Durée minimum d'une action selon son type (Config.General.MinTime)
local function actionTime(data)
    local t = data.WaitPerItem or 1000
    local min = Config.General and Config.General.MinTime and Config.General.MinTime[data.type]
    if data.type == 'havrest' and not min then min = Config.General and Config.General.HarvestMinTime end
    return math.max(t, min or 0)
end

-- Se tourne vers la table / le poste de travail :
-- Heading du point si défini (voir /farmpoint heading), sinon vers le centre du point
local function faceWorkstation(ped, data)
    if data.Heading then
        TaskAchieveHeading(ped, data.Heading + 0.0, 600)
    else
        TaskTurnPedToFaceCoord(ped, data.coords.x, data.coords.y, data.coords.z, 600)
    end
    Wait(650)
    if data.Heading then SetEntityHeading(ped, data.Heading + 0.0) end
end

-- Peut-on enchaîner une nouvelle action automatiquement ? (assez d'objets, toujours sur le point)
local function canRepeat(data)
    if not (Config.AutoRepeat and Config.AutoRepeat[data.type]) then return false end
    local item, need
    if data.type == 'transform' then
        item, need = data.removeItem, tonumber(data.countRemove) or 1
    elseif data.type == 'sell' then
        item, need = data.sellItem, tonumber(data.count) or 1
    else
        return false
    end
    local have = item and exports.ox_inventory:Search('count', item) or 0
    if have < need then
        PRLF_Core.Notify(data.type == 'transform' and "Plus rien à traiter." or "Plus rien à vendre.")
        return false
    end
    if #(GetEntityCoords(PlayerPedId()) - data.coords) > (data.SizeZone or 1.5) + 1.0 then return false end
    return true
end

local function startAction(pointId, data)
    if InAction then return end
    InAction = true

    local ped = PlayerPedId()
    local anim = getAnimation(data)
    local played = false
    local stopKey = (Config.General and Config.General.StopKey) or 73 -- X
    local auto = Config.AutoRepeat and Config.AutoRepeat[data.type]
    local stopAsked = false

    faceWorkstation(ped, data)
    if anim and anim.dict and anim.name and loadAnim(anim.dict) then
        TaskPlayAnim(ped, anim.dict, anim.name, 4.0, -4.0, -1, anim.flag or 1, 0, false, false, false)
        played = true
    end

    -- Une ou plusieurs actions d'affilée (traitement automatique tant qu'il reste des objets)
    while InAction do
        local endAt = GetGameTimer() + actionTime(data)
        while InAction and GetGameTimer() < endAt do
            if auto then
                showPrompt(data.coords, 'X', (BUSY[data.type] or 'En cours…') .. ' (arrêter)')
                if IsControlJustReleased(0, stopKey) then stopAsked = true end
            else
                showPrompt(data.coords, '', BUSY[data.type] or 'En cours…')
            end
            DisableControlAction(0, 21, true) -- pas de sprint pendant l'action
            -- l'animation reste jouée même si une autre ressource l'interrompt
            if played and not IsEntityPlayingAnim(ped, anim.dict, anim.name, 3) then
                TaskPlayAnim(ped, anim.dict, anim.name, 4.0, -4.0, -1, anim.flag or 1, 0, false, false, false)
            end
            Wait(0)
        end
        if not InAction then break end

        TriggerServerEvent('ryze:action', pointId)
        Wait(400)
        if not InAction then break end -- interrompue par le serveur (inventaire plein...)

        if stopAsked or not auto or not canRepeat(data) then break end
    end

    local done = InAction
    if played then
        StopAnimTask(ped, anim.dict, anim.name, 2.0)
        ClearPedTasks(ped)
    end
    -- action réussie sur un point « tournant » : il disparaît, le suivant apparaît
    if done then nextPoint(pointId, data) end -- ne fait rien si le point ne tourne pas
    InAction = false
end

-- ====== Rotation des points (un seul point actif par champ) ======
-- Pour les types de Config.Rotation.Types (récolte par défaut) : parmi un point de la config
-- et toutes ses copies (/farmpoint add), un seul est visible. Une fois utilisé, il disparaît
-- et un autre, proche, apparaît. Un blip + un itinéraire GPS + une flèche guident le joueur.
local RotCfg = Config.Rotation or {}
local rotGroups = {}   -- [groupe] = { ids }
local rotActive = {}   -- [groupe] = id du point actif
local rotRecent = {}   -- [groupe] = derniers points utilisés
local rotBlips  = {}   -- [groupe] = blip

local function groupOf(id, v)
    if not v or not (RotCfg.Types and RotCfg.Types[v.type]) then return nil end
    return v.dynamic and v.template or id
end

local function clearRotBlips()
    for g, b in pairs(rotBlips) do
        if DoesBlipExist(b) then RemoveBlip(b) end
        rotBlips[g] = nil
    end
end

local function updateBlip(g)
    local id = rotActive[g]
    local v = id and ActiveJobData and ActiveJobData.Position[id]
    if rotBlips[g] and DoesBlipExist(rotBlips[g]) then RemoveBlip(rotBlips[g]) end
    rotBlips[g] = nil
    if not v or RotCfg.Blip == false then return end

    local b = AddBlipForCoord(v.coords.x, v.coords.y, v.coords.z)
    SetBlipSprite(b, RotCfg.BlipSprite or 1)
    SetBlipColour(b, RotCfg.BlipColor or 3)
    SetBlipScale(b, RotCfg.BlipScale or 0.75)
    SetBlipAsShortRange(b, true)
    SetBlipRouteColour(b, RotCfg.BlipColor or 3)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Prochain point : ' .. (v.LabelBlips or 'récolte'))
    EndTextCommandSetBlipName(b)
    rotBlips[g] = b
end

local showAllPoints = false -- /farmpoint show (admin) : affiche tous les points, sans rotation

-- Le point actif doit-il être affiché / utilisable ?
local function isHidden(id, v)
    if showAllPoints then return false end
    local g = groupOf(id, v)
    if not g or not rotGroups[g] or #rotGroups[g] < 2 then return false end
    return rotActive[g] ~= id
end

local function nearestOf(ids, from, exclude)
    local list = {}
    for _, id in ipairs(ids) do
        local v = ActiveJobData.Position[id]
        if v and not (exclude and exclude[id]) then
            list[#list + 1] = { id = id, d = #(from - v.coords) }
        end
    end
    table.sort(list, function(a, b) return a.d < b.d end)
    return list
end

function RebuildRotation()
    rotGroups = {}
    clearRotBlips()
    if not ActiveJobData or not ActiveJobData.Position then return end

    for id, v in pairs(ActiveJobData.Position) do
        local g = groupOf(id, v)
        if g then
            rotGroups[g] = rotGroups[g] or {}
            table.insert(rotGroups[g], id)
        end
    end

    local from = GetEntityCoords(PlayerPedId())
    for g, ids in pairs(rotGroups) do
        if #ids >= 2 then
            if not (rotActive[g] and ActiveJobData.Position[rotActive[g]]) then
                rotActive[g] = nearestOf(ids, from)[1].id
            end
            updateBlip(g)
        else
            rotActive[g] = nil
        end
    end
end

-- Après une action réussie : le point disparaît, un autre point proche prend le relais
function nextPoint(id, v) -- affecte la variable locale déclarée plus haut
    local g = groupOf(id, v)
    local ids = g and rotGroups[g]
    if not ids or #ids < 2 then return end

    rotRecent[g] = rotRecent[g] or {}
    table.insert(rotRecent[g], 1, id)
    local keep = math.min(RotCfg.AvoidLast or 3, #ids - 1)
    while #rotRecent[g] > keep do table.remove(rotRecent[g]) end

    local exclude = {}
    for _, r in ipairs(rotRecent[g]) do exclude[r] = true end

    local list = nearestOf(ids, v.coords, exclude)
    if #list == 0 then list = nearestOf(ids, v.coords, { [id] = true }) end
    local pick = list[math.random(1, math.min(RotCfg.PickAmong or 3, #list))]
    rotActive[g] = pick.id
    updateBlip(g)
end

-- Itinéraire GPS vers le point actif quand le joueur travaille dans le coin (et est en service)
CreateThread(function()
    while true do
        local onDuty = LocalPlayer.state.prlfFarmDuty
        local from = GetEntityCoords(PlayerPedId())
        for g, b in pairs(rotBlips) do
            local v = ActiveJobData and ActiveJobData.Position[rotActive[g]]
            if DoesBlipExist(b) and v then
                local near = #(from - v.coords) < (RotCfg.RouteDistance or 300.0)
                SetBlipRoute(b, (onDuty and near and RotCfg.Route ~= false) and true or false)
                SetBlipDisplay(b, onDuty and 2 or 0)
            end
        end
        Wait(1000)
    end
end)

local function drawArrow(v)
    local c = RotCfg.ArrowColor or { r = 79, g = 134, b = 255, a = 210 }
    DrawMarker(2, v.coords.x, v.coords.y, v.coords.z + 1.1,
        0.0, 0.0, 0.0, 180.0, 0.0, 0.0,
        0.45, 0.45, 0.45, c.r, c.g, c.b, c.a,
        true, true, 2, false, nil, nil, false)
end

-- ====== Boucle des points ======
local function drawGroundMarker(v)
    local c = MarkerCfg.Color or { r = 15, g = 36, b = 99, a = 190 }
    local size = v.MarkerScale or MarkerCfg.Scale or 1.6
    DrawMarker(MarkerCfg.Type or 1,
        v.coords.x, v.coords.y, v.coords.z - (MarkerCfg.ZOffset or 0.97),
        0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
        size, size, MarkerCfg.Height or 0.25,
        c.r, c.g, c.b, c.a,
        false, false, 2, false, nil, nil, false)
end

local function markerThread()
    local drawDist = MarkerCfg.DrawDistance or 60.0
    while true do
        local sleep = 1000

        if ActiveJobData and ActiveJobData.Position then
            local plyCoords = GetEntityCoords(PlayerPedId())
            local closest, closestId, closestPoint = drawDist + 1.0, nil, nil

            local arrowDist = RotCfg.ArrowDistance or 150.0
            for id, v in pairs(ActiveJobData.Position) do
                if v and v.coords and not isHidden(id, v) then
                    local dist = #(plyCoords - v.coords)
                    if groupOf(id, v) and rotActive[groupOf(id, v)] == id and dist < arrowDist
                        and LocalPlayer.state.prlfFarmDuty then
                        drawArrow(v) -- flèche qui rebondit au-dessus du prochain point
                        sleep = 0
                    end
                    if dist < drawDist then
                        drawGroundMarker(v)
                        if dist < closest then
                            closest, closestId, closestPoint = dist, id, v
                        end
                    end
                end
            end

            if closestPoint then sleep = 0 end

            if not InAction then
                if closestPoint and closest < (closestPoint.SizeZone or 1.5) then
                    if not LocalPlayer.state.prlfFarmDuty then
                        -- ParislifeRP : prise de service obligatoire
                        showPrompt(closestPoint.coords, 'F6', 'Prendre son service')
                    else
                        showPrompt(closestPoint.coords, 'E', VERBS[closestPoint.type] or 'Interagir')
                        if IsControlJustReleased(0, ACTION_KEY) and not IsPedInAnyVehicle(PlayerPedId(), false) then
                            hidePrompt()
                            CreateThread(function() startAction(closestId, closestPoint) end)
                        end
                    end
                else
                    hidePrompt()
                end
            end
        else
            hidePrompt()
        end

        Wait(sleep)
    end
end

function loadJobMarkers(jobName)
    ActiveJobName = jobName
    ActiveJobData = Config.Jobs[jobName]
    rotActive, rotRecent = {}, {}
    RebuildRotation()
end

CreateThread(markerThread)

-- ====== Points ajoutés en jeu (/farmpoint) ======
-- Chaque point ajouté est une copie d'un point de la config (même objet, même prix...)
-- placée à un autre endroit. Indice = 1000 + id en base, identique côté serveur.
local function clonePoint(template)
    local copy = {}
    for k, v in pairs(template) do copy[k] = v end
    return copy
end

local function applyPoint(p)
    local job = Config.Jobs[p.job]
    local template = job and job.Position and job.Position[p.template]
    if not template or template.dynamic then return end
    local point = clonePoint(template)
    point.coords = vector3(p.x, p.y, p.z)
    point.dynamic = true
    point.dbId = p.id
    point.template = p.template
    if p.heading then point.Heading = p.heading end
    job.Position[1000 + p.id] = point
    if p.job == ActiveJobName then RebuildRotation() end
end

RegisterNetEvent('prlf_farm:pointAdded', function(p) applyPoint(p) end)

RegisterNetEvent('prlf_farm:pointRemoved', function(job, id)
    local j = Config.Jobs[job]
    if j and j.Position then j.Position[1000 + id] = nil end
    if job == ActiveJobName then RebuildRotation() end
end)

-- Liste complète envoyée par le serveur (au démarrage, quand la base est chargée, à la connexion)
local function syncPoints(list)
    for _, job in pairs(Config.Jobs) do
        for id, v in pairs(job.Position or {}) do
            if v.dynamic then job.Position[id] = nil end
        end
    end
    for _, p in ipairs(list or {}) do applyPoint(p) end
    RebuildRotation()
end

RegisterNetEvent('prlf_farm:pointsSync', syncPoints)

CreateThread(function()
    Wait(2000)
    syncPoints(lib.callback.await('prlf_farm:getPoints', false))
end)

RegisterNetEvent('prlf_farm:showAll', function()
    showAllPoints = not showAllPoints
    PRLF_Core.Notify(showAllPoints and "Tous les points de farm sont affichés (~b~/farmpoint show~s~ pour revenir)."
        or "Affichage normal des points (un seul point de récolte à la fois).")
end)

-- Aide de la commande dans le chat
TriggerEvent('chat:addSuggestion', '/farmpoint', 'Points de farm (admin) : list / add / remove / count', {
    { name = 'action', help = 'list, add, remove ou count' },
    { name = 'job', help = 'nom du métier (ex. tabac)' },
    { name = 'numéro', help = 'numéro du point modèle (voir /farmpoint list <job>)' },
})

RegisterNetEvent('prlf_farm:clipboard', function(text)
    if lib and lib.setClipboard then lib.setClipboard(text) end
end)
