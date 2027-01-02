-- =====================================================================
--  PRLF_Markers : un seul style pour tous les points d'interaction
--
--  Inclus AVANT les scripts clients d'une ressource (client_script '@PRLF_Markers/marker.lua').
--  Il remplace DrawMarker dans cette ressource : les petits points (cylindres, ronds,
--  flèches) deviennent un cercle plat bleu posé au sol, qui pulse doucement.
--  Les grands marqueurs (zones, colonnes, murs) et les sphères ne sont pas touchés.
--
--  Pour désactiver partout : mettre ENABLED = false ci-dessous.
-- =====================================================================

local ENABLED = true

local STYLE = {
    type = 25,                 -- cercle fin à plat
    color = { 47, 107, 255 },  -- bleu ParisLife
    alphaMin = 150, alphaMax = 215,
    pulseMs = 900,             -- vitesse de la pulsation
    minSize = 0.8, maxSize = 3.0,
    groundOffset = 0.03,       -- juste au-dessus du sol pour ne pas scintiller
}

-- types de marqueurs considérés comme des points d'interaction
local POINT_TYPES = {
    [0] = true, [1] = true, [2] = true, [3] = true, [6] = true,
    [20] = true, [21] = true, [22] = true, [23] = true,
    [25] = true, [26] = true, [27] = true, [29] = true, [36] = true,
}
local MAX_SCALE_XY = 3.5   -- au-delà, c'est une zone : on ne touche pas
local MAX_SCALE_Z  = 5.0   -- colonne / balise haute : on ne touche pas

if not ENABLED or rawget(_G, '__PRLF_MARKERS') then return end
__PRLF_MARKERS = true

local nativeDrawMarker = DrawMarker
local GetGroundZ = GetGroundZFor_3dCoord
local GetGameTimer = GetGameTimer
local floor, sin, pi = math.floor, math.sin, math.pi
local select, type, tonumber = select, type, tonumber

-- les natives acceptent des vector3 à la place de 3 nombres : on met tout à plat
local flat, lastK = {}, 0
local function flatten(...)
    local n, k = select('#', ...), 0
    for i = 1, n do
        local v = select(i, ...)
        local t = type(v)
        if t == 'vector3' then
            flat[k + 1], flat[k + 2], flat[k + 3] = v.x, v.y, v.z
            k = k + 3
        elseif t == 'vector4' then
            flat[k + 1], flat[k + 2], flat[k + 3], flat[k + 4] = v.x, v.y, v.z, v.w
            k = k + 4
        elseif t == 'vector2' then
            flat[k + 1], flat[k + 2] = v.x, v.y
            k = k + 2
        else
            k = k + 1
            flat[k] = v
        end
    end
    for i = k + 1, lastK do flat[i] = nil end
    lastK = k
    return k
end

-- hauteur du sol sous un point, gardée en mémoire (le calcul n'est fait qu'une fois par endroit)
local groundCache, cacheSize = {}, 0
local function groundAt(x, y, z)
    local key = floor(x * 2) .. ':' .. floor(y * 2) .. ':' .. floor(z * 2)
    local g = groundCache[key]
    if g ~= nil then return g or z end
    local found, gz = GetGroundZ(x, y, z + 0.6, false)
    if not found then return z end           -- sol pas encore chargé : on réessaiera
    if z - gz > 3.5 or gz - z > 0.7 then gz = false end  -- trop loin : on garde la hauteur d'origine
    if cacheSize > 600 then groundCache, cacheSize = {}, 0 end
    groundCache[key] = gz
    cacheSize = cacheSize + 1
    return gz or z
end

local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end

function DrawMarker(...)
    local n = flatten(...)
    local mType = tonumber(flat[1])
    local x, y, z = tonumber(flat[2]), tonumber(flat[3]), tonumber(flat[4])
    local sx, sy, sz = tonumber(flat[11]) or 1.0, tonumber(flat[12]) or 1.0, tonumber(flat[13]) or 1.0

    if not mType or not POINT_TYPES[mType] or not x or not y or not z
        or sx > MAX_SCALE_XY or sy > MAX_SCALE_XY or sz > MAX_SCALE_Z then
        return nativeDrawMarker(...)
    end

    local size = clamp((sx + sy) * 0.5, STYLE.minSize, STYLE.maxSize)
    local gz = groundAt(x, y, z) + STYLE.groundOffset
    local t = (GetGameTimer() % STYLE.pulseMs) / STYLE.pulseMs
    local alpha = floor(STYLE.alphaMin + (STYLE.alphaMax - STYLE.alphaMin) * (0.5 + 0.5 * sin(t * 2 * pi)))
    local c = STYLE.color

    return nativeDrawMarker(STYLE.type, x, y, gz, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
        size, size, 1.0, c[1], c[2], c[3], alpha, false, false, 2, false, nil, nil, false)
end
