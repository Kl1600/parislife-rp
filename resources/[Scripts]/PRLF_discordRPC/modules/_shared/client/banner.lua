-- =====================================================================
--  ParislifeRP : bandeau à l'écran, même design que la bulle « E … » de PRLF_Core
--  (fond sombre + logo Parislife à gauche). Le texte passe à la ligne tout seul.
--  Utilisation : PRLF_ShowBanner("Mon message", 30000)
-- =====================================================================
local SCALE, LINE_H, PAD_X, PAD_Y, GAP, MAX_W, MAX_CHARS = 0.36, 0.027, 0.007, 0.0045, 0.006, 0.55, 95
local TOP = 0.075 -- juste sous le HUD du haut
local LOGO_TXD, LOGO_RATIO = 'prlf_banner', 231 / 188 -- logo Parislife (largeur / hauteur)
CreateThread(function()
    local txd = CreateRuntimeTxd(LOGO_TXD)
    CreateRuntimeTextureFromImage(txd, 'logo', 'web/shared/prlf_logo_banner.png')
end)

local function textWidth(text)
    BeginTextCommandGetWidth('STRING')
    AddTextComponentSubstringPlayerName(text)
    SetTextFont(4)
    SetTextScale(0.0, SCALE)
    return EndTextCommandGetWidth(true)
end

local function drawText(text, x, y, alpha, center)
    SetTextFont(4)
    SetTextScale(0.0, SCALE)
    SetTextColour(233, 233, 234, math.floor(255 * alpha))
    SetTextCentre(center == true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

-- découpe en lignes : « \n » force un retour à la ligne, sinon coupe aux mots
local function wrap(text)
    local lines = {}
    for para in (tostring(text) .. '\n'):gmatch('(.-)\n') do
        local cur = ''
        for word in para:gmatch('%S+') do
            local try = cur == '' and word or (cur .. ' ' .. word)
            -- GTA coupe un texte au-delà de 99 caractères : on reste en dessous
            if cur ~= '' and (#try > MAX_CHARS or textWidth(try) > MAX_W) then
                lines[#lines + 1] = cur
                cur = word
            else
                cur = try
            end
        end
        if cur ~= '' then lines[#lines + 1] = cur end
    end
    return lines
end

local activeBanner = 0

function PRLF_ShowBanner(text, duration)
    activeBanner = activeBanner + 1
    local myId = activeBanner
    CreateThread(function()
        duration = duration or 30000
        local lines = wrap(text)
        local textW = 0
        for _, l in ipairs(lines) do textW = math.max(textW, textWidth(l)) end
        local h = #lines * LINE_H + PAD_Y * 2 + 0.0025
        local logoH = math.min(h - 0.008, 0.045)                     -- hauteur du logo (part de l'écran)
        local keyW = logoH * LOGO_RATIO / (GetAspectRatio(false) or 1.777) -- largeur, sans le déformer
        local w = PAD_X + keyW + GAP + 0.002 + textW + PAD_X
        local cx, cy = 0.5, TOP + h / 2
        local left, top = cx - w / 2, TOP

        local start = GetGameTimer()
        while GetGameTimer() - start < duration and activeBanner == myId do
            local t = GetGameTimer() - start
            local alpha = math.min(1.0, t / 300, (duration - t) / 300)
            DrawRect(cx, cy, w, h, 18, 18, 20, math.floor(190 * alpha))
            DrawSprite(LOGO_TXD, 'logo', left + PAD_X + keyW / 2, cy, keyW, logoH, 0.0, 255, 255, 255, math.floor(255 * alpha))
            for i, l in ipairs(lines) do
                drawText(l, left + PAD_X + keyW + GAP + 0.002, top + PAD_Y + (i - 1) * LINE_H, alpha, false)
            end
            Wait(0)
        end
    end)
end

-- =====================================================================
--  Bulle « E … » accrochée à un point du monde (même design que PRLF_Core)
--  À appeler à chaque image : PRLF_DrawPill(vector3, 'E', 'Pirater l\'ATM')
-- =====================================================================
function PRLF_DrawPill(coords, key, label)
    local h, keyW = 0.034, math.max(0.018, textWidth(key) + 0.008)
    local w = PAD_X + keyW + GAP + textWidth(label) + PAD_X
    local left = -w / 2
    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    DrawRect(0.0, 0.0, w, h, 18, 18, 20, 190)
    DrawRect(left + PAD_X + keyW / 2, 0.0, keyW, h - 0.008, 15, 36, 99, 255)
    drawText(key, left + PAD_X + keyW / 2, -0.0125, 1.0, true)
    drawText(label, left + PAD_X + keyW + GAP, -0.0125, 1.0, false)
    ClearDrawOrigin()
end
