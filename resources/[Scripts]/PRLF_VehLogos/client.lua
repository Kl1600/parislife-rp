-- =====================================================================
--  PRLF_VehLogos (client) : affichage des logos + outil de pose (/vehlogo)
--  Outil TEMPORAIRE : voir fxmanifest.lua pour le supprimer.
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

-- dessine un logo sur un véhicule (d = { logo, ox, oy, oz, yaw, size })
local function drawLogo(veh, d)
    local pos = GetOffsetFromEntityInWorldCoords(veh, d.ox + 0.0, d.oy + 0.0, d.oz + 0.0)
    local heading = GetEntityHeading(veh)
    local s = d.size + 0.0
    DrawMarker(MARKER, pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, (d.pitch or 90.0) + 0.0, 0.0, heading + d.yaw,
        s, s, s, 255, 255, 255, 255, false, false, 2, false, TXD, d.logo, false)
end

-- ---------- affichage pour tout le monde ----------
local visible = {} -- { { veh, list } }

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

local placing = nil -- pendant la pose : { veh, d, both, centerX }

CreateThread(function()
    while true do
        if #visible > 0 or placing then
            for i = 1, #visible do
                local v = visible[i]
                if DoesEntityExist(v[1]) then
                    for _, d in ipairs(v[2]) do drawLogo(v[1], d) end
                end
            end
            Wait(0)
        else
            Wait(300)
        end
    end
end)

-- ---------- outil de pose ----------
local function targetVehicle()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh ~= 0 then return veh end
    local v = lib.getClosestVehicle(GetEntityCoords(ped), 5.0, false)
    return v
end

local HELP = table.concat({
    '**Pose du logo**',
    '← → : avancer / reculer',
    '↑ ↓ : monter / descendre',
    'Page préc. / suiv. : coller / décoller',
    'Molette : taille',
    'Q / E : tourner',
    'R : tourner de 90°',
    'G : basculer (si le logo est couché)',
    'Entrée : valider  ·  Retour : annuler',
}, '  \n')

local function mirrorForOtherSide(d, centerX)
    return { logo = d.logo, ox = 2 * centerX - d.ox, oy = d.oy, oz = d.oz, yaw = d.yaw - 180.0, pitch = d.pitch, size = d.size }
end

local function startPlacing(veh, logoName, side)
    local minD, maxD = GetModelDimensions(GetEntityModel(veh))
    local centerX = (minD.x + maxD.x) / 2
    local midZ = minD.z + (maxD.z - minD.z) * 0.45
    local d = { logo = logoName, ox = 0.0, oy = 0.0, oz = midZ, yaw = 0.0, pitch = 90.0, size = 0.6 }
    if side == 'gauche' or side == 'deux' then d.ox, d.yaw = minD.x - 0.02, 90.0
    elseif side == 'droite' then d.ox, d.yaw = maxD.x + 0.02, -90.0
    elseif side == 'arriere' then d.oy, d.yaw = minD.y - 0.02, 180.0
    elseif side == 'avant' then d.oy, d.yaw = maxD.y + 0.02, 0.0 end

    placing = { veh = veh, d = d, both = side == 'deux', centerX = centerX }
    lib.showTextUI(HELP, { position = 'right-center' })

    CreateThread(function()
        local result = nil
        while placing and result == nil do
            if not DoesEntityExist(veh) then result = false break end
            DisableAllControlActions(0)
            EnableControlAction(0, 1, true) -- caméra
            EnableControlAction(0, 2, true)
            EnableControlAction(0, 245, true) -- chat

            local step = 0.01
            if IsDisabledControlPressed(0, 174) then d.oy = d.oy - step end       -- ←
            if IsDisabledControlPressed(0, 175) then d.oy = d.oy + step end       -- →
            if IsDisabledControlPressed(0, 172) then d.oz = d.oz + step end       -- ↑
            if IsDisabledControlPressed(0, 173) then d.oz = d.oz - step end       -- ↓
            if IsDisabledControlPressed(0, 10) then d.ox = d.ox + step * 0.5 end  -- page préc.
            if IsDisabledControlPressed(0, 11) then d.ox = d.ox - step * 0.5 end  -- page suiv.
            if IsDisabledControlJustPressed(0, 15) then d.size = math.min(3.0, d.size + 0.05) end -- molette haut
            if IsDisabledControlJustPressed(0, 14) then d.size = math.max(0.1, d.size - 0.05) end -- molette bas
            if IsDisabledControlPressed(0, 44) then d.yaw = d.yaw + 1.0 end       -- Q
            if IsDisabledControlPressed(0, 38) then d.yaw = d.yaw - 1.0 end       -- E
            if IsDisabledControlJustPressed(0, 45) then d.yaw = d.yaw + 90.0 end  -- R
            if IsDisabledControlJustPressed(0, 47) then d.pitch = ((d.pitch or 90.0) + 90.0) % 360.0 end -- G
            if IsDisabledControlJustPressed(0, 191) then result = true end        -- Entrée
            if IsDisabledControlJustPressed(0, 177) then result = false end       -- Retour / Échap

            drawLogo(veh, d)
            if placing.both then drawLogo(veh, mirrorForOtherSide(d, centerX)) end
            Wait(0)
        end

        lib.hideTextUI()
        local both = placing and placing.both
        placing = nil
        if not result then return notify('Pose annulée.') end

        d.yaw = ((d.yaw + 180.0) % 360.0) - 180.0
        local list = { d }
        if both then list[2] = mirrorForOtherSide(d, centerX) end
        local ok, err = lib.callback.await('prlf_vehlogos:add', false, GetVehicleNumberPlateText(veh), list)
        if ok then notify('Logo posé : il est visible par tout le monde.', 'success')
        else notify(err or 'Impossible de poser le logo.', 'error') end
    end)
end

local function openRemoveMenu(veh)
    local plate = cleanPlate(GetVehicleNumberPlateText(veh))
    local list = (GlobalState.prlfVehLogos or {})[plate] or {}
    if #list == 0 then return notify('Aucun logo sur ce véhicule.') end
    local options = {
        { title = 'Tout retirer', icon = 'trash', onSelect = function()
            local ok, err = lib.callback.await('prlf_vehlogos:remove', false, plate, 'all')
            notify(ok and 'Tous les logos ont été retirés.' or (err or 'Erreur.'), ok and 'success' or 'error')
        end },
    }
    for i, l in ipairs(list) do
        local label = (logoByName[l.logo] and logoByName[l.logo].label) or l.logo
        options[#options + 1] = { title = ('Retirer le logo %d : %s'):format(i, label), icon = 'xmark', onSelect = function()
            local ok, err = lib.callback.await('prlf_vehlogos:remove', false, plate, l.id)
            notify(ok and 'Logo retiré.' or (err or 'Erreur.'), ok and 'success' or 'error')
        end }
    end
    lib.registerContext({ id = 'prlf_vehlogos_remove', title = 'Retirer des logos · ' .. plate, menu = 'prlf_vehlogos_main', options = options })
    lib.showContext('prlf_vehlogos_remove')
end

local function openSideMenu(veh, logoName)
    local sides = {
        { 'deux', 'Les deux côtés', 'arrows-left-right' },
        { 'gauche', 'Côté gauche', 'arrow-left' },
        { 'droite', 'Côté droit', 'arrow-right' },
        { 'arriere', 'Arrière', 'arrow-down' },
        { 'avant', 'Avant', 'arrow-up' },
    }
    local options = {}
    for _, s in ipairs(sides) do
        options[#options + 1] = { title = s[2], icon = s[3], onSelect = function() startPlacing(veh, logoName, s[1]) end }
    end
    lib.registerContext({ id = 'prlf_vehlogos_side', title = 'Où poser le logo ?', menu = 'prlf_vehlogos_main', options = options })
    lib.showContext('prlf_vehlogos_side')
end

RegisterCommand(Config.Command, function()
    if placing then return end
    if not lib.callback.await('prlf_vehlogos:canUse', false) then
        return notify('Commande réservée au staff.', 'error')
    end
    local veh = targetVehicle()
    if not veh or veh == 0 then
        return notify('Monte dans un véhicule ou mets-toi juste à côté.', 'error')
    end

    local plate = cleanPlate(GetVehicleNumberPlateText(veh))
    local count = #(((GlobalState.prlfVehLogos or {})[plate]) or {})
    local options = {}
    for _, l in ipairs(Config.Logos) do
        options[#options + 1] = { title = 'Poser : ' .. l.label, icon = 'image', onSelect = function() openSideMenu(veh, l.name) end }
    end
    options[#options + 1] = { title = ('Retirer des logos (%d sur ce véhicule)'):format(count), icon = 'trash', disabled = count == 0,
        onSelect = function() openRemoveMenu(veh) end }

    lib.registerContext({ id = 'prlf_vehlogos_main', title = 'Logos véhicule · ' .. plate, options = options })
    lib.showContext('prlf_vehlogos_main')
end, false)

TriggerEvent('chat:addSuggestion', '/' .. Config.Command, 'Poser ou retirer un logo sur un véhicule (staff)')

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and placing then lib.hideTextUI() end
end)
