local _ENV = PRLF2_Env('prlfinput') -- PRLF_Core2 : environnement isolé (PRLF_Input)
-- =====================================================================
--  ParislifeRP : fenêtre de saisie aux couleurs du serveur (contour bleu foncé)
--  Remplace le clavier de GTA et ox_lib inputDialog dans toutes les apps du Core2.
--
--  PRLF_InputDialog(titre, lignes)  -> même usage qu'ox_lib : renvoie { valeur1, valeur2, ... } ou nil
--     lignes : 'Texte' ou { type = 'input'|'number'|'textarea'|'select'|'checkbox',
--              label, description, placeholder, default, required, min, max, options = {{value,label}} }
--  PRLF_KeyboardInput(titre, defaut, longueurMax, nombre) -> renvoie le texte ou nil
-- =====================================================================
local pending = nil

RegisterNUICallback('submit', function(data, cb)
    cb('ok')
    if pending then local p = pending; pending = nil; p:resolve(data and data.values or nil) end
end)

RegisterNUICallback('cancel', function(_, cb)
    cb('ok')
    if pending then local p = pending; pending = nil; p:resolve(false) end
end)

local function Open(title, rows)
    if pending then return nil end -- une seule fenêtre à la fois
    local list = {}
    for i, r in ipairs(rows or {}) do
        if type(r) == 'string' then r = { type = 'input', label = r } end
        list[i] = {
            type = r.type or 'input', label = r.label or '', description = r.description,
            placeholder = r.placeholder, default = r.default, required = r.required and true or false,
            min = r.min, max = r.max, options = r.options, maxlength = r.maxlength,
        }
    end
    pending = promise.new()
    local p = pending
    SendNUIMessage({ action = 'open', title = title or 'Saisie', rows = list })
    SetNuiFocus(true, true)
    local res = Citizen.Await(p)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    if not res then return nil end
    -- conversions comme ox_lib
    for i, r in ipairs(list) do
        local v = res[i]
        if r.type == 'number' then v = tonumber(v)
        elseif r.type == 'checkbox' then v = v and true or false
        elseif v == '' then v = nil end
        res[i] = v
    end
    return res
end

_G.PRLF_InputDialog = function(title, rows, _options)
    return Open(title, rows)
end

_G.PRLF_KeyboardInput = function(title, default, maxLength, isNumber)
    local res = Open(title, { {
        type = isNumber and 'number' or 'input', label = '', default = default ~= '' and default or nil,
        maxlength = tonumber(maxLength), required = false,
    } })
    if not res or res[1] == nil then return nil end
    return tostring(res[1])
end

exports('InputDialog', _G.PRLF_InputDialog)
exports('KeyboardInput', _G.PRLF_KeyboardInput)

-- sécurité : si la ressource s'arrête pendant une saisie
AddEventHandler('onResourceStop', function(r)
    if r == GetCurrentResourceName() and pending then SetNuiFocus(false, false) end
end)

-- =====================================================================
--  ParislifeRP : indication « E  Prendre son service » + rond bleu foncé au sol
--  PRLF_HelpPrompt(texte)   à appeler à chaque image tant que le joueur est dans la zone
--     accepte aussi l'ancien texte GTA : "Appuyez sur [~r~E~w~] pour prendre votre service."
--  PRLF_DrawZone(x, y, zSol, taille)   rond bleu foncé posé au sol
-- =====================================================================
local promptText, promptKey, promptShown, promptLast = nil, nil, false, 0

local function CleanHelp(msg)
    msg = tostring(msg or '')
    local key = 'E'
    msg = msg:gsub('~INPUT_CONTEXT~', '[E]'):gsub('~INPUT_[%w_]+~', '[E]')
    msg = msg:gsub('~[%a]~', ''):gsub('~h~', '')
    local k = msg:match('%[%s*([^%]]+)%s*%]')
    if k then key = k:gsub('%s', '') end
    -- « Appuyez sur [E] pour ouvrir le menu. » -> « Ouvrir le menu »
    local rest = msg:match('[Aa]ppuy[ez]+%s+sur%s+%[[^%]]*%]%s+pour%s+(.+)') or msg:gsub('%[[^%]]*%]%s*', '')
    rest = rest:gsub('[%.!%s]+$', '')
    rest = rest:gsub('^%l', string.upper)
    return key, rest
end

-- bulle dessinée par le jeu au-dessus du point, même design que la location (PRLF_Core.DrawPill)
local function textWidth(text, scale)
    BeginTextCommandGetWidth('STRING')
    AddTextComponentSubstringPlayerName(text)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    return EndTextCommandGetWidth(true)
end

local function drawText(text, x, y, scale, center)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    SetTextColour(233, 233, 234, 255)
    SetTextCentre(center == true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

_G.PRLF_DrawPill = function(coords, key, label)
    local scale, h, padX, keyW, gap = 0.36, 0.034, 0.007, 0.018, 0.006
    if key == '' then key = nil end
    if key then keyW = math.max(0.018, textWidth(key, scale) + 0.008) else keyW, gap = 0, 0 end
    local w = padX + keyW + gap + textWidth(label, scale) + padX
    local left = -w / 2
    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    DrawRect(0.0, 0.0, w, h, 18, 18, 20, 190)
    if key then
        DrawRect(left + padX + keyW / 2, 0.0, keyW, h - 0.008, 15, 36, 99, 255)
        drawText(key, left + padX + keyW / 2, -0.0125, scale, true)
    end
    drawText(label, left + padX + keyW + gap, -0.0125, scale, false)
    ClearDrawOrigin()
end

-- coords = position du point : la bulle s'affiche au-dessus (comme la location)
-- sans coords : petite barre en bas de l'écran (interface)
_G.PRLF_HelpPrompt = function(msg, coords)
    local key, text = CleanHelp(msg)
    if coords then
        _G.PRLF_DrawPill(vector3(coords.x, coords.y, coords.z + 0.15), key, text)
        return
    end
    promptLast = GetGameTimer()
    if not promptShown or text ~= promptText or key ~= promptKey then
        promptText, promptKey, promptShown = text, key, true
        SendNUIMessage({ action = 'prompt', key = key, text = text })
    end
end

CreateThread(function()
    while true do
        if promptShown and GetGameTimer() - promptLast > 150 then
            promptShown = false
            SendNUIMessage({ action = 'prompt_hide' })
        end
        Wait(promptShown and 100 or 500)
    end
end)

-- rond bleu foncé au sol, identique aux points de farm / garage de PRLF_Core
_G.PRLF_DrawZone = function(x, y, z, size)
    size = size or 1.2
    DrawMarker(1, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size, size, 0.25, 15, 36, 99, 190, false, false, 2, false, nil, nil, false)
end

exports('HelpPrompt', _G.PRLF_HelpPrompt)
exports('DrawPill', _G.PRLF_DrawPill)
exports('DrawZone', _G.PRLF_DrawZone)

PRLF2_Done('prlfinput') -- PRLF_Core2 : fichier chargé jusqu'au bout
