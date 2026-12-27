-- =====================================================================
--  PRLF_AntiProps : /trouverprop
--  Vise un objet puis tape /trouverprop : nom du modèle (si connu), hash,
--  et le joueur qui l'a fait apparaître. L'objet est surligné quelques secondes.
-- =====================================================================
local names = {}
for _, m in ipairs(AntiProps.Blacklist) do
    if type(m) == 'string' then names[GetHashKey(m)] = m end
end

local function notify(msg)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

local function aimedEntity()
    local cam = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local dir = vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
    local dest = cam + dir * 300.0
    local ray = StartShapeTestLosProbe(cam.x, cam.y, cam.z, dest.x, dest.y, dest.z, 16 + 2 + 1, PlayerPedId(), 7)
    local result, hit, _, _, entity
    repeat
        result, hit, _, _, entity = GetShapeTestResult(ray)
        Wait(0)
    until result ~= 1
    if hit == 1 and entity and entity ~= 0 and DoesEntityExist(entity) then return entity end
end

RegisterCommand('trouverprop', function()
    local ent = aimedEntity()
    if not ent then return notify('~r~Aucun objet visé.') end
    local model = GetEntityModel(ent)
    local netId = NetworkGetEntityIsNetworked(ent) and NetworkGetNetworkIdFromEntity(ent) or nil
    local dist = #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(ent))

    -- surligne l'objet 6 secondes
    CreateThread(function()
        SetEntityDrawOutlineColor(255, 40, 40, 255)
        SetEntityDrawOutline(ent, true)
        Wait(6000)
        if DoesEntityExist(ent) then SetEntityDrawOutline(ent, false) end
    end)

    TriggerServerEvent('prlf_antiprops:find', netId, model, names[model], dist)
end, false)

RegisterNetEvent('prlf_antiprops:found', function(text)
    notify(text)
    print('[PRLF_AntiProps] ' .. text:gsub('~%a~', ''))
end)

-- =====================================================================
--  Nettoyage côté joueur : certains objets interdits sont créés en LOCAL sur
--  chaque jeu (non synchronisés), le serveur ne peut donc pas les voir ni les
--  supprimer. Chaque joueur supprime lui-même ceux qui apparaissent chez lui.
-- =====================================================================
local blockedHash = {}
for _, m in ipairs(AntiProps.Blacklist) do
    blockedHash[type(m) == 'number' and m or GetHashKey(m)] = true
end

local function cleanLocal()
    local n = 0
    for _, obj in ipairs(GetGamePool('CObject')) do
        if blockedHash[GetEntityModel(obj)] then
            SetEntityAsMissionEntity(obj, true, true)
            DeleteObject(obj)
            if DoesEntityExist(obj) then DeleteEntity(obj) end
            n = n + 1
        end
    end
    return n
end

CreateThread(function()
    while true do
        Wait(AntiProps.ClientCleanEvery or 3000)
        cleanLocal()
    end
end)

RegisterNetEvent('prlf_antiprops:clean', function()
    local n = cleanLocal()
    if n > 0 then print(('[PRLF_AntiProps] %d objet(s) interdit(s) supprimé(s) chez toi.'):format(n)) end
end)
