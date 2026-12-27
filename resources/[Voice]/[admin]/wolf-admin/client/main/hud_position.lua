-- =====================================================================
--  Barres staff : position personnalisable
--  1re barre : reports / staffs / joueurs
--  2e barre  : compteurs métiers (CM, PN, PM, GN, BSPP, CHU, ILLÉ)
--  /deplacerhud : glisser chaque barre à la souris, Entrée pour valider.
--  Les positions sont enregistrées sur le PC du joueur (KVP).
-- =====================================================================
local KVP = 'wolfadmin_hud_pos'
local KVP_JOBS = 'wolfadmin_hud_pos_jobs'

local function ReadPos(key)
    local raw = GetResourceKvpString(key)
    if not raw or raw == '' then return nil end
    local ok, pos = pcall(json.decode, raw)
    if ok and type(pos) == 'table' then return pos end
    return nil
end

local function SendSavedPos()
    local p1, p2 = ReadPos(KVP), ReadPos(KVP_JOBS)
    SendNUIMessage({ action = 'hudPos', x = p1 and p1.x, y = p1 and p1.y })
    SendNUIMessage({ action = 'jobsPos', x = p2 and p2.x, y = p2 and p2.y })
end

CreateThread(function()
    Wait(2000)
    SendSavedPos()
end)

RegisterCommand('deplacerhud', function()
    SendNUIMessage({ action = 'hudEdit' })
    SetNuiFocus(true, true)
end, false)

local function SaveIfValid(key, p)
    local x, y = tonumber(p and p.x), tonumber(p and p.y)
    if x and y then
        SetResourceKvp(key, json.encode({ x = x, y = y }))
    end
end

RegisterNUICallback('wolfHudSave', function(data, cb)
    cb('ok')
    SetNuiFocus(false, false)
    if type(data) ~= 'table' then return end
    SaveIfValid(KVP, data.report or data)   -- data.x / data.y : ancien format
    SaveIfValid(KVP_JOBS, data.jobs)
end)

RegisterNUICallback('wolfHudCancel', function(_, cb)
    cb('ok')
    SetNuiFocus(false, false)
end)
