Core.RegisterModule("utils", "client")

--- Charge un modèle GTA de façon synchrone.
--- @param model string|number  Hash ou nom du modèle
function LoadModel(model)
    if type(model) == 'string' then model = GetHashKey(model) end
    if HasModelLoaded(model) then return end
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end
end

--- Charge un dictionnaire d'animations de façon synchrone.
--- @param dict string  Nom du dictionnaire
function LoadAnimDict(dict)
    if HasAnimDictLoaded(dict) then return end
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
    end
end

--- Charge un ensemble d'animations de façon synchrone.
--- @param animSet string  Nom de l'anim set
function LoadAnimSet(animSet)
    if HasAnimSetLoaded(animSet) then return end
    RequestAnimSet(animSet)
    while not HasAnimSetLoaded(animSet) do
        Wait(0)
    end
end


--- Anti-spam / Rate limiter côté client.
--- @param key string  Identifiant unique de l'action
--- @param cooldownMs number  Temps de cooldown en ms
--- @return boolean  true si le joueur est rate limited
local _rateLimits = {}
function isRateLimited(key, cooldownMs)
    local now = GetGameTimer()
    if _rateLimits[key] and (now - _rateLimits[key]) < cooldownMs then
        return true
    end
    _rateLimits[key] = now
    return false
end
