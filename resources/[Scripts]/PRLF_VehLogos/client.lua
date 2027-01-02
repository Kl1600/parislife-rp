-- =====================================================================
--  PRLF_VehLogos (client) : affichage des logos + outil de pose À LA SOURIS (/vehlogo)
--  Outil TEMPORAIRE : voir fxmanifest.lua pour le supprimer.
--
--  En mode édition :
--    souris sur le véhicule : le logo suit le curseur et se colle à la carrosserie
--    clic gauche : poser le logo / attraper un logo déjà posé pour le déplacer
--    molette : taille     Q / E : tourner     R : retourner (si le logo est à l'envers)
--    clic droit maintenu : regarder autour (caméra)
--    Suppr : supprimer le logo sous la souris
--    Entrée ou Échap : quitter
-- =====================================================================

local TXD = 'prlf_vehlogos'
local MARKER = 9 -- plaque plate qui accepte une texture personnalisée

-- ---------- textures des logos ----------
local logoByName = {}
CreateThread(function()
    local txd = CreateRuntimeTxd(TXD)
    for _, l in ipairs(Config.Logos) do
        CreateRuntimeTextureFromImage(txd, l.name, l.file)
        logoByName[l.name] = l
    end
end)

local function cleanPlate(p)
    return (tostring(p or ''):gsub('^%s+', ''):gsub('%s+$', ''):upper())
end

local function notify(msg, kind)
    lib.notify({ title = 'Logos véhicule', description = msg, type = kind or 'inform' })
end

-- dessine un logo sur un véhicule (d = { logo, ox, oy, oz, yaw, pitch, roll, size })
local function drawLogo(veh, d, alpha)
    local pos = GetOffsetFromEntityInWorldCoords(veh, d.ox + 0.0, d.oy + 0.0, d.oz + 0.0)
    local heading = GetEntityHeading(veh)
    local s = d.size + 0.0
    DrawMarker(MARKER, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0,
        (d.pitch or 90.0) + 0.0, (d.roll or 0.0) + 0.0, heading + (d.yaw or 0.0),
        s, s, s, 255, 255, 255, alpha or 255, false, false, 2, false, TXD, d.logo, false)
end

-- ---------- affichage pour tout le monde ----------
local visible = {}  -- { { veh, list } }
local editing = nil -- mode édition en cours : { veh, plate, held, hiddenId }

CreateThread(function()
    while true do
        local found = {}
        local all = GlobalState.prlfVehLogos
        if type(all) == 'table' and next(all) then
            local me = GetEntityCoords(PlayerPedId())
            local maxD = Config.DrawDistance
            for _, veh in ipairs(GetGamePool('CVehicle')) do
                if #(GetEntityCoords(veh) - me) <= maxD then
                    local list = all[cleanPlate(GetVehicleNumberPlateText(veh))]
                    if list and #list > 0 then found[#found + 1] = { veh, list } end
                end
            end
        end
        visible = found
        Wait(500)
    end
end)

CreateThread(function()
    while true do
        if #visible > 0 then
            local hidden = editing and editing.hiddenId
            for i = 1, #visible do
                local v = visible[i]
                if DoesEntityExist(v[1]) then
                    for _, d in ipairs(v[2]) do
                        if d.id ~= hidden then drawLogo(v[1], d) end
                    end
                end
            end
            Wait(0)
        else
            Wait(300)
        end
    end
end)

-- ---------- curseur -> point sur le véhicule ----------
local function rotToDir(rot)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local c = math.abs(math.cos(rx))
    return vector3(-math.sin(rz) * c, math.cos(rz) * c, math.sin(rx))
end

-- rayon partant de la caméra et passant sous le curseur (cx, cy entre 0 et 1)
local function cursorRay(cx, cy)
    local camPos, camRot = GetGameplayCamCoord(), GetGameplayCamRot(2)
    local fwd = rotToDir(camRot)
    local right = rotToDir(vector3(camRot.x, camRot.y, camRot.z + 1.0)) - rotToDir(vector3(camRot.x, camRot.y, camRot.z - 1.0))
    local up = rotToDir(vector3(camRot.x + 1.0, camRot.y, camRot.z)) - rotToDir(vector3(camRot.x - 1.0, camRot.y, camRot.z))
    local roll = -math.rad(camRot.y)
    local r2 = right * math.cos(roll) - up * math.sin(roll)
    local u2 = right * math.sin(roll) + up * math.cos(roll)
    local p0 = camPos + fwd
    local p1 = p0 + r2 + u2
    local ok0, x0, y0 = GetScreenCoordFromWorldCoord(p0.x, p0.y, p0.z)
    local ok1, x1, y1 = GetScreenCoordFromWorldCoord(p1.x, p1.y, p1.z)
    if not ok0 or not ok1 or math.abs(x1 - x0) < 0.001 or math.abs(y1 - y0) < 0.001 then return camPos, fwd end
    local target = p0 + r2 * ((cx - x0) / (x1 - x0)) + u2 * ((cy - y0) / (y1 - y0))
    local dir = target - camPos
    return camPos, dir / #dir
end

-- point touché sur le véhicule et normale de la carrosserie à cet endroit
local function hitOnVehicle(veh)
    local from, dir = cursorRay(GetControlNormal(0, 239), GetControlNormal(0, 240))
    local to = from + dir * 40.0
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 2, PlayerPedId(), 0)
    local _, hit, pos, normal, ent = GetShapeTestResult(ray)
    if hit == 1 and ent == veh then return pos, normal end
    return nil
end

-- point + normale du monde -> position et orientation locales au véhicule
local function surfaceToLocal(veh, pos, normal)
    local lp = GetOffsetFromEntityGivenWorldCoords(veh, pos.x, pos.y, pos.z)
    local ln = GetOffsetFromEntityGivenWorldCoords(veh, pos.x + normal.x, pos.y + normal.y, pos.z + normal.z) - lp
    local len = #ln
    if len < 0.0001 then ln = vector3(0.0, 0.0, 1.0) else ln = ln / len end
    local o = lp + ln * 0.02 -- juste au-dessus de la carrosserie
    local yaw = math.deg(math.atan(-ln.x, ln.y))
    local pitch = 90.0 - math.deg(math.asin(math.max(-1.0, math.min(1.0, ln.z))))
    return o, yaw, pitch
end

-- logo déjà posé le plus proche du curseur
local function logoUnderCursor(veh, plate, pos)
    if not pos then return nil end
    local list = (GlobalState.prlfVehLogos or {})[plate] or {}
    local best, bestD
    for _, d in ipairs(list) do
        local w = GetOffsetFromEntityInWorldCoords(veh, d.ox + 0.0, d.oy + 0.0, d.oz + 0.0)
        local dist = #(w - pos)
        if dist <= math.max(0.25, d.size * 0.6) and (not bestD or dist < bestD) then best, bestD = d, dist end
    end
    return best
end

local HELP = table.concat({
    '**Logos · à la souris**',
    'Souris : placer sur la carrosserie',
    'Clic gauche : poser / attraper un logo',
    'Molette : taille  ·  Q / E : tourner',
    'R : retourner  ·  Suppr : supprimer',
    'Clic droit maintenu : caméra',
    'Entrée / Échap : quitter',
}, '  \n')

local function startEditing(veh, logoName)
    local plate = cleanPlate(GetVehicleNumberPlateText(veh))
    editing = { veh = veh, plate = plate, held = nil, hiddenId = nil }
    if logoName then
        editing.held = { logo = logoName, ox = 0.0, oy = 0.0, oz = 0.0, yaw = 0.0, pitch = 90.0, roll = 0.0, size = 0.6 }
    end
    lib.showTextUI(HELP, { position = 'right-center' })

    CreateThread(function()
        local busy = false
        while editing do
            local e = editing
            if not DoesEntityExist(e.veh) or #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(e.veh)) > 25.0 then
                notify('Tu t\'es trop éloigné du véhicule.', 'error')
                break
            end

            local looking = IsDisabledControlPressed(0, 25) -- clic droit maintenu : caméra libre
            DisableAllControlActions(0)
            EnableControlAction(0, 245, true) -- chat
            if looking then
                EnableControlAction(0, 1, true)
                EnableControlAction(0, 2, true)
            else
                SetMouseCursorActiveThisFrame()
            end

            local pos, normal = nil, nil
            if not looking then pos, normal = hitOnVehicle(e.veh) end

            local h = e.held
            if h then
                if pos then
                    local o, yaw, pitch = surfaceToLocal(e.veh, pos, normal)
                    h.ox, h.oy, h.oz, h.yaw, h.pitch = o.x, o.y, o.z, yaw + (h.flip and 180.0 or 0.0), pitch
                    h.placed = true
                end
                if IsDisabledControlJustPressed(0, 15) then h.size = math.min(3.0, h.size + 0.05) end -- molette haut
                if IsDisabledControlJustPressed(0, 14) then h.size = math.max(0.1, h.size - 0.05) end -- molette bas
                if IsDisabledControlPressed(0, 44) then h.roll = (h.roll or 0.0) + 1.5 end             -- Q
                if IsDisabledControlPressed(0, 38) then h.roll = (h.roll or 0.0) - 1.5 end             -- E
                if IsDisabledControlJustPressed(0, 45) then                                            -- R
                    h.flip = not h.flip
                    h.yaw = (h.yaw or 0.0) + 180.0
                end
                if h.placed then drawLogo(e.veh, h, pos and 235 or 140) end

                -- clic gauche : poser
                if IsDisabledControlJustPressed(0, 24) and h.placed and not busy then
                    busy = true
                    local data = { logo = h.logo, ox = h.ox, oy = h.oy, oz = h.oz, yaw = ((h.yaw + 180.0) % 360.0) - 180.0,
                        pitch = h.pitch, roll = (((h.roll or 0.0) + 180.0) % 360.0) - 180.0, size = h.size }
                    local plateText = GetVehicleNumberPlateText(e.veh)
                    local ok, err
                    if h.id then
                        ok, err = lib.callback.await('prlf_vehlogos:update', false, plateText, h.id, data)
                    else
                        ok, err = lib.callback.await('prlf_vehlogos:add', false, plateText, { data })
                    end
                    if editing then editing.held, editing.hiddenId = nil, nil end
                    if ok then notify('Logo posé.', 'success') else notify(err or 'Impossible de poser le logo.', 'error') end
                    busy = false
                end
            else
                -- rien en main : survoler un logo posé pour l'attraper ou le supprimer
                local over = logoUnderCursor(e.veh, e.plate, pos)
                if over then
                    drawLogo(e.veh, over, 120 + math.floor(80 * math.abs(math.sin(GetGameTimer() / 250))))
                    if IsDisabledControlJustPressed(0, 24) then
                        e.held = { id = over.id, logo = over.logo, ox = over.ox, oy = over.oy, oz = over.oz, yaw = over.yaw,
                            pitch = over.pitch or 90.0, roll = over.roll or 0.0, size = over.size, placed = true }
                        e.hiddenId = over.id
                    elseif IsDisabledControlJustPressed(0, 178) and not busy then -- Suppr
                        busy = true
                        local ok, err = lib.callback.await('prlf_vehlogos:remove', false, e.plate, over.id)
                        notify(ok and 'Logo supprimé.' or (err or 'Erreur.'), ok and 'success' or 'error')
                        busy = false
                    end
                end
            end

            -- Entrée / Échap : quitter (un logo en main non posé est abandonné)
            if IsDisabledControlJustPressed(0, 191) or IsDisabledControlJustPressed(0, 200) or IsDisabledControlJustPressed(0, 322) then
                break
            end
            Wait(0)
        end
        editing = nil
        lib.hideTextUI()
    end)
end

-- ---------- menu ----------
local function targetVehicle()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh ~= 0 then return veh end
    return (lib.getClosestVehicle(GetEntityCoords(ped), 6.0, false))
end

RegisterCommand(Config.Command, function()
    if editing then return end
    if not lib.callback.await('prlf_vehlogos:canUse', false) then
        return notify('Commande réservée au staff.', 'error')
    end
    local veh = targetVehicle()
    if not veh or veh == 0 then
        return notify('Mets-toi à côté d\'un véhicule (ou monte dedans).', 'error')
    end

    local plate = cleanPlate(GetVehicleNumberPlateText(veh))
    local count = #(((GlobalState.prlfVehLogos or {})[plate]) or {})
    local options = {}
    for _, l in ipairs(Config.Logos) do
        options[#options + 1] = { title = 'Ajouter : ' .. l.label, icon = 'image', onSelect = function() startEditing(veh, l.name) end }
    end
    options[#options + 1] = { title = ('Déplacer / modifier les logos posés (%d)'):format(count), icon = 'arrows-up-down-left-right',
        disabled = count == 0, onSelect = function() startEditing(veh, nil) end }
    options[#options + 1] = { title = 'Tout retirer de ce véhicule', icon = 'trash', disabled = count == 0, onSelect = function()
        local ok, err = lib.callback.await('prlf_vehlogos:remove', false, plate, 'all')
        notify(ok and 'Tous les logos ont été retirés.' or (err or 'Erreur.'), ok and 'success' or 'error')
    end }

    lib.registerContext({ id = 'prlf_vehlogos_main', title = 'Logos véhicule · ' .. plate, options = options })
    lib.showContext('prlf_vehlogos_main')
end, false)

TriggerEvent('chat:addSuggestion', '/' .. Config.Command, 'Poser ou modifier des logos sur un véhicule à la souris (staff)')

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and editing then lib.hideTextUI() end
end)
