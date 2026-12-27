-- =====================================================================
--  ParislifeRP : quand on change de portée de voix (F11 : chuchoter, normal, crier),
--  un cercle bleu s'affiche quelques secondes autour du personnage pour montrer
--  jusqu'où porte le micro.
-- =====================================================================
local SHOW_MS  = 2500           -- durée d'affichage (ms)
local FADE_MS  = 700            -- fondu à la fin
local COLOR    = { 42, 75, 176 } -- bleu Parislife
local MAX_ALPHA = 110

local showUntil, radius = 0, 0
local drawing = false

function PRLF_ShowVoiceRange(range)
    radius = (tonumber(range) or 0) + 0.0
    if radius <= 0 then return end
    showUntil = GetGameTimer() + SHOW_MS
    if drawing then return end
    drawing = true
    CreateThread(function()
        while GetGameTimer() < showUntil do
            local left = showUntil - GetGameTimer()
            local a = left < FADE_MS and math.floor(MAX_ALPHA * left / FADE_MS) or MAX_ALPHA
            local ped = PlayerPedId()
            local c = GetEntityCoords(ped)
            local d = radius * 2.0
            -- disque au sol + anneau un peu plus marqué sur le bord
            DrawMarker(1, c.x, c.y, c.z - 0.98, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, d, d, 0.35,
                COLOR[1], COLOR[2], COLOR[3], math.floor(a * 0.45), false, false, 2, false, nil, nil, false)
            DrawMarker(25, c.x, c.y, c.z - 0.96, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, d, d, 1.0,
                COLOR[1], COLOR[2], COLOR[3], a, false, false, 2, false, nil, nil, false)
            Wait(0)
        end
        drawing = false
    end)
end
