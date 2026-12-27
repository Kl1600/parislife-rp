local _ENV = PRLF_Core.Env("lits") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("lits") then return end

-- =====================================================================
--  LITS — serveur : enregistrement des lits dans data/beds.json
-- =====================================================================
ESX = exports['es_extended']:getSharedObject()

local RESOURCE = GetCurrentResourceName()
local FILE = 'data/lits_beds.json'
local MODELS_FILE = 'data/lits_models.json'
local Beds = {}
local Models = {}

local function Load()
    Beds = json.decode(LoadResourceFile(RESOURCE, FILE) or '[]') or {}
    Models = json.decode(LoadResourceFile(RESOURCE, MODELS_FILE) or '[]') or {}
end

local function SaveModels()
    SaveResourceFile(RESOURCE, MODELS_FILE, json.encode(Models, { indent = true }), -1)
    TriggerClientEvent('prlf_beds:syncModels', -1, Models)
end

local function Save()
    SaveResourceFile(RESOURCE, FILE, json.encode(Beds, { indent = true }), -1)
    TriggerClientEvent('prlf_beds:sync', -1, Beds)
end

local function IsStaff(src)
    if src == 0 then return false end
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and BedConfig.StaffGroups[xPlayer.getGroup()] == true
end

local function Notify(src, msg)
    TriggerClientEvent('prlf_beds:notify', src, msg)
end

local function NearestBed(src, maxDist)
    local pos = GetEntityCoords(GetPlayerPed(src))
    local best, bestDist = nil, maxDist or 3.0
    for i, b in ipairs(Beds) do
        local d = #(pos - vector3(b.x, b.y, b.z))
        if d < bestDist then best, bestDist = i, d end
    end
    return best
end

Load()

lib.callback.register('prlf_beds:get', function()
    return Beds
end)

lib.callback.register('prlf_beds:getModels', function()
    return Models
end)

-- /ajoutmodele : le client envoie le modèle du lit sous ses pieds + la position relative
RegisterNetEvent('prlf_beds:addModel', function(data)
    local src = source
    if not IsStaff(src) then return Notify(src, "Vous n'avez pas la permission.") end
    if type(data) ~= 'table' or not tonumber(data.model) then return end

    local entry = {
        model = math.floor(tonumber(data.model)),
        ox = tonumber(data.ox) or 0.0, oy = tonumber(data.oy) or 0.0, oz = tonumber(data.oz) or 0.0,
        h = tonumber(data.h) or 0.0,
    }

    -- Un même modèle peut contenir plusieurs lits (ex : décor d'une chambre avec 2 tables)
    Models[#Models + 1] = entry
    SaveModels()
    Notify(src, "Lit enregistré sur ce modèle : il marche maintenant sur TOUS les exemplaires de la map.")
end)

-- /hauteurmodele et /tournermodele (le client indique quel lit est le plus proche)
RegisterNetEvent('prlf_beds:adjustModel', function(index, kind, step)
    local src = source
    if not IsStaff(src) then return Notify(src, "Vous n'avez pas la permission.") end
    local m = Models[tonumber(index) or 0]
    if not m then return end

    if kind == 'height' then
        step = (tonumber(step) or 0) >= 0 and 0.05 or -0.05
        m.oz = (m.oz or 0.0) + step
        SaveModels()
        Notify(src, ("Hauteur ajustée (%s5 cm) sur tous les lits de ce modèle."):format(step > 0 and "+" or "-"))
    elseif kind == 'rotate' then
        local angle = tonumber(step) or 180.0
        m.h = ((m.h or 0.0) + angle) % 360.0
        SaveModels()
        Notify(src, ("Corps tourné de %s° sur tous les lits de ce modèle."):format(angle))
    end
end)

RegisterCommand('retirermodele', function(src)
    if not IsStaff(src) then return Notify(src, "Vous n'avez pas la permission.") end
    if #Models == 0 then return Notify(src, "Aucun lit par modèle enregistré.") end
    table.remove(Models, #Models)
    SaveModels()
    Notify(src, "Dernier lit par modèle retiré.")
end, false)

RegisterCommand('ajoutlit', function(src)
    if not IsStaff(src) then return Notify(src, "Vous n'avez pas la permission.") end
    local ped = GetPlayerPed(src)
    local c = GetEntityCoords(ped)
    Beds[#Beds + 1] = {
        x = math.floor(c.x * 100 + 0.5) / 100,
        y = math.floor(c.y * 100 + 0.5) / 100,
        z = math.floor(c.z * 100 + 0.5) / 100,
        h = math.floor(GetEntityHeading(ped) * 10 + 0.5) / 10,
        offset = BedConfig.DefaultHeightOffset,
    }
    Save()
    Notify(src, ("Lit n°%d ajouté. Teste-le avec la cible « %s »."):format(#Beds, BedConfig.Label))
end, false)

RegisterCommand('retirerlit', function(src)
    if not IsStaff(src) then return Notify(src, "Vous n'avez pas la permission.") end
    local i = NearestBed(src)
    if not i then return Notify(src, "Aucun lit à moins de 3 m.") end
    table.remove(Beds, i)
    Save()
    Notify(src, "Lit retiré.")
end, false)

RegisterCommand('tournerlit', function(src, args)
    if not IsStaff(src) then return Notify(src, "Vous n'avez pas la permission.") end
    local i = NearestBed(src)
    if not i then return Notify(src, "Aucun lit à moins de 3 m.") end
    local angle = tonumber(args[1]) or 180.0
    Beds[i].h = (Beds[i].h + angle) % 360.0
    Save()
    Notify(src, ("Lit tourné de %s°."):format(angle))
end, false)

RegisterCommand('hauteurlit', function(src, args)
    if not IsStaff(src) then return Notify(src, "Vous n'avez pas la permission.") end
    local i = NearestBed(src)
    if not i then return Notify(src, "Aucun lit à moins de 3 m.") end
    local step = (args[1] == '-' or args[1] == 'bas') and -0.05 or 0.05
    Beds[i].offset = (Beds[i].offset or BedConfig.DefaultHeightOffset) + step
    Save()
    Notify(src, ("Hauteur du lit ajustée (%s5 cm)."):format(step > 0 and "+" or "-"))
end, false)
