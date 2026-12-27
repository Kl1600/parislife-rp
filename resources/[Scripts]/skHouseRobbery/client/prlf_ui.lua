-- =====================================================================
--  ParislifeRP : design Parislife pour skHouseRobbery (le cœur du script est chiffré)
--  Chargé AVANT le code chiffré : remplace les interfaces d'ox_lib par celles de Parislife
--    lib.notify       -> notification dNotif
--    lib.skillCheck   -> mini-jeu rond Parislife (fond noir transparent, zone bleue)
--    lib.progressBar / lib.progressCircle -> barre Parislife (fond sombre, bleu foncé)
--    lib.showTextUI   -> bulle « E … » Parislife en bas de l'écran
-- =====================================================================
local NOTIF_TITLE = 'Cambriolage'

-- ---------- notifications ----------
function PRLF_HouseNotify(message, time)
    message = tostring(message or '')
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendBrandNotif(message, time or 5000, NOTIF_TITLE)
    else
        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(message)
        EndTextCommandThefeedPostTicker(false, true)
    end
end

-- ---------- textes ----------
local function textWidth(text, scale)
    BeginTextCommandGetWidth('STRING')
    AddTextComponentSubstringPlayerName(text)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    return EndTextCommandGetWidth(true)
end

local function drawText(text, x, y, scale, center, a)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    SetTextColour(233, 233, 234, a or 255)
    SetTextCentre(center == true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

-- ---------- bulle « E … » (même design que PRLF_Core) ----------
local function drawPill(x, y, key, label)
    local scale, h, padX, gap = 0.36, 0.034, 0.007, 0.006
    local keyW = key and math.max(0.018, textWidth(key, scale) + 0.008) or 0
    if not key then gap = 0 end
    local w = padX + keyW + gap + textWidth(label, scale) + padX
    local left = x - w / 2
    DrawRect(x, y, w, h, 18, 18, 20, 190)
    if key then
        DrawRect(left + padX + keyW / 2, y, keyW, h - 0.008, 15, 36, 99, 255)
        drawText(key, left + padX + keyW / 2, y - 0.0125, scale, true)
    end
    drawText(label, left + padX + keyW + gap, y - 0.0125, scale, false)
end

local textUI = nil
CreateThread(function()
    while true do
        if textUI then
            drawPill(0.5, 0.92, textUI.key, textUI.label)
            Wait(0)
        else
            Wait(200)
        end
    end
end)

local function parseTextUI(text)
    text = tostring(text or ''):gsub('~[%a]~', '')
    local key, rest = text:match('^%s*%[(%w+)%]%s*%-?%s*(.*)$')
    if key then return key:upper(), rest end
    return nil, text
end

-- ---------- barre de progression ----------
local progress = nil

local function runProgress(data)
    if progress then return false end
    data = data or {}
    local duration = tonumber(data.duration) or 5000
    local label = data.label or ''
    local ped = PlayerPedId()
    progress = { cancelled = false }

    if data.anim and data.anim.dict then
        RequestAnimDict(data.anim.dict)
        local t = GetGameTimer() + 3000
        while not HasAnimDictLoaded(data.anim.dict) and GetGameTimer() < t do Wait(0) end
        TaskPlayAnim(ped, data.anim.dict, data.anim.clip, data.anim.blendIn or 3.0, data.anim.blendOut or 1.0,
            data.anim.duration or -1, data.anim.flag or 49, 0, false, false, false)
    elseif data.anim and data.anim.scenario then
        TaskStartScenarioInPlace(ped, data.anim.scenario, 0, true)
    end

    local start = GetGameTimer()
    local disable = data.disable or {}
    while GetGameTimer() - start < duration do
        local ratio = (GetGameTimer() - start) / duration
        if disable.move then DisableControlAction(0, 30, true) DisableControlAction(0, 31, true) DisableControlAction(0, 21, true) DisableControlAction(0, 22, true) end
        if disable.car then DisableControlAction(0, 23, true) DisableControlAction(0, 75, true) end
        if disable.combat then DisableControlAction(0, 24, true) DisableControlAction(0, 25, true) DisablePlayerFiring(PlayerId(), true) end
        if disable.mouse then DisableControlAction(0, 1, true) DisableControlAction(0, 2, true) end

        -- barre Parislife : fond sombre, remplissage bleu foncé
        local w, h, x, y = 0.18, 0.012, 0.5, 0.88
        if label ~= '' then drawText(label, x, y - 0.035, 0.36, true) end
        DrawRect(x, y, w + 0.006, h + 0.008, 18, 18, 20, 190)
        DrawRect(x - w / 2 + (w * ratio) / 2, y, w * ratio, h, 30, 70, 180, 255)

        if data.canCancel and IsControlJustPressed(0, 73) then progress.cancelled = true end
        if progress.cancelled or IsEntityDead(ped) then break end
        Wait(0)
    end

    local ok = not progress.cancelled and not IsEntityDead(ped)
    if data.anim then ClearPedTasks(ped) end
    progress = nil
    return ok
end

-- ---------- remplacement des interfaces d'ox_lib ----------
CreateThread(function()
    while not lib do Wait(0) end
    rawset(lib, 'notify', function(data)
        if type(data) ~= 'table' then return PRLF_HouseNotify(data) end
        local msg = data.description or data.title or ''
        PRLF_HouseNotify(msg, data.duration)
    end)
    rawset(lib, 'skillCheck', function(difficulty, inputs) return PRLF_SkillCheck(difficulty, inputs) end)
    rawset(lib, 'skillCheckActive', function() return PRLF_SkillCheckActive() end)
    rawset(lib, 'progressBar', runProgress)
    rawset(lib, 'progressCircle', runProgress)
    rawset(lib, 'progressActive', function() return progress ~= nil end)
    rawset(lib, 'cancelProgress', function() if progress then progress.cancelled = true end end)
    rawset(lib, 'showTextUI', function(text) local k, l = parseTextUI(text); textUI = { key = k, label = l } end)
    rawset(lib, 'hideTextUI', function() textUI = nil end)
    rawset(lib, 'isTextUIOpen', function() return textUI ~= nil, textUI and textUI.label end)
end)

-- =====================================================================
--  ParislifeRP : mini-jeu « skill check » sans ox_lib
--  Même principe que lib.skillCheck : un curseur tourne autour du cercle,
--  appuie sur la touche affichée quand il passe dans la zone bleue.
--  Fond rond noir transparent.
--  Utilisation (dans un thread / événement) :
--    local ok = PRLF_SkillCheck({ 'easy', 'easy', { areaSize = 60, speedMultiplier = 1 }, 'easy' }, { 'w', 'a', 's', 'd' })
-- =====================================================================
local PRESETS = {
    easy   = { areaSize = 50, speedMultiplier = 1.0 },
    medium = { areaSize = 40, speedMultiplier = 1.5 },
    hard   = { areaSize = 25, speedMultiplier = 1.75 },
}
-- touches possibles -> commande GTA (lue même quand les déplacements sont bloqués)
-- w/a/s/d = avancer / gauche / reculer / droite : sur un clavier AZERTY ce sont Z / Q / S / D,
-- la lettre affichée est donc lue sur le clavier du joueur
local KEYS = { w = 32, z = 32, s = 33, a = 34, q = 34, d = 35, e = 38 }

-- vraie touche du joueur pour une commande (ex. « Z » en AZERTY pour avancer)
local function keyLabel(key)
    local control = KEYS[key]
    local ok, s = pcall(GetControlInstructionalButton, 0, control, true)
    if ok and type(s) == 'string' and s:sub(1, 2) == 't_' and #s > 2 then
        return s:sub(3):upper()
    end
    return key:upper()
end
-- ===== Réglages de difficulté (mode facile) =====
local DEG_PER_SEC = 140        -- vitesse du curseur (× speedMultiplier) : plus petit = plus lent
local AREA_BONUS  = 1.6        -- la zone bleue est 1,6× plus grande que dans ox_lib
local TOLERANCE   = 10         -- degrés de marge acceptés de chaque côté de la zone
local MAX_SPEED   = 1.2        -- vitesse maximum, même en « medium » / « hard »
local CX, CY, RY = 0.5, 0.64, 0.065 -- centre et rayon du cercle (part de la hauteur d'écran)

local TXD = 'prlf_skillcheck'
CreateThread(function()
    local txd = CreateRuntimeTxd(TXD)
    CreateRuntimeTextureFromImage(txd, 'disc', 'prlf/prlf_skill_disc.png')
end)

local active = false
function PRLF_SkillCheckActive() return active end

local function point(angle, rx, ry)
    local r = math.rad(angle - 90.0) -- 0° = en haut, sens des aiguilles d'une montre
    return CX + rx * math.cos(r), CY + ry * math.sin(r)
end

local function drawLetter(txt)
    SetTextFont(4)
    SetTextScale(0.0, 0.75)
    SetTextColour(255, 255, 255, 255)
    SetTextCentre(true)
    SetTextOutline()
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(txt)
    EndTextCommandDisplayText(CX, CY - 0.024)
end

local function inZone(a, s, size) return a >= s and a <= s + size end

local function stage(diff, key, inputs)
    local area = math.min(150, (diff.areaSize or 50) * AREA_BONUS)
    local speed = DEG_PER_SEC * math.min(MAX_SPEED, diff.speedMultiplier or 1.0)
    local zone = math.random(100, math.floor(360 - area - 15))
    local aspect = GetAspectRatio(false) or 1.777
    local rx = RY / aspect
    local dotH = 0.0085
    local dotW = dotH / aspect
    local angle, last = 0.0, GetGameTimer()
    local label = keyLabel(key)

    while true do
        local now = GetGameTimer()
        angle = angle + speed * (now - last) / 1000.0
        last = now
        if angle > 360.0 then return false end

        DisableAllControlActions(0)
        EnableControlAction(0, 1, true) -- la caméra reste libre
        EnableControlAction(0, 2, true)

        -- fond rond noir transparent
        DrawSprite(TXD, 'disc', CX, CY, rx * 2.9, RY * 2.9, 0.0, 255, 255, 255, 255)
        -- piste + zone à viser
        for a = 0, 356, 4 do
            local x, y = point(a, rx, RY)
            if inZone(a, zone, area) then
                DrawRect(x, y, dotW * 1.25, dotH * 1.25, 30, 90, 255, 255)
            else
                DrawRect(x, y, dotW, dotH, 255, 255, 255, 55)
            end
        end
        -- curseur
        local x, y = point(angle, rx, RY)
        DrawRect(x, y, dotW * 2.2, dotH * 2.2, 255, 255, 255, 255)
        drawLetter(label)

        -- seules les touches du mini-jeu comptent (les autres sont ignorées)
        for _, k in ipairs(inputs) do
            if KEYS[k] and IsDisabledControlJustPressed(0, KEYS[k]) then
                return k == key and inZone(angle, zone - TOLERANCE, area + TOLERANCE * 2)
            end
        end
        Wait(0)
    end
end

function PRLF_SkillCheck(difficulties, inputs)
    if active then return false end
    active = true
    local list = {}
    for _, k in ipairs(inputs or { 'e' }) do
        k = tostring(k):lower()
        if KEYS[k] then list[#list + 1] = k end
    end
    inputs = #list > 0 and list or { 'e' }
    if type(difficulties) ~= 'table' then difficulties = { difficulties } end

    local success = true
    for _, d in ipairs(difficulties) do
        local diff = type(d) == 'table' and d or PRESETS[d] or PRESETS.easy
        local key = inputs[math.random(#inputs)]
        if not stage(diff, key, inputs) then
            success = false
            PlaySoundFrontend(-1, 'CANCEL', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
            break
        end
        PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
        local pause = GetGameTimer() + 350
        while GetGameTimer() < pause do DisableAllControlActions(0); EnableControlAction(0, 1, true); EnableControlAction(0, 2, true); Wait(0) end
    end

    active = false
    return success
end
