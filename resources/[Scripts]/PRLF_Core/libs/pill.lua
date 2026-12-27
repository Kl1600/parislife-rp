-- =====================================================================
--  ParislifeRP : bulle « E … » dessinée par le jeu (même design que la zone AFK et le gunfight)
--  Accrochée au point du monde à chaque image : elle ne bouge pas et garde une taille fixe.
--  Utilisation (à appeler à chaque image) : PRLF_Core.DrawPill(vector3, 'E', 'Location de Véhicules')
-- =====================================================================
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

PRLF_Core = PRLF_Core or {}

function PRLF_Core.DrawPill(coords, key, label)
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
