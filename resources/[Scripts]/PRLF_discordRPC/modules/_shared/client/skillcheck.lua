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
local KEYS = { w = 32, s = 33, a = 34, d = 35, e = 38 }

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
    CreateRuntimeTextureFromImage(txd, 'disc', 'web/shared/prlf_skill_disc.png')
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
