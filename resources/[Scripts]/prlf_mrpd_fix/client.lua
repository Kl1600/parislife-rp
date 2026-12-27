-- ParislifeRP : le mapping nteam remplace le commissariat de GTA, mais les climatiseurs
-- posés sur l'ancien toit (objets de la carte d'origine) restent en l'air.
-- On les cache dans un rayon autour du commissariat.
local CENTER = vector3(450.0, -975.0, 35.0)
local RADIUS = 90.0

local models = {}
for _, kind in ipairs({ 'l', 'm', 's', 't' }) do
    for i = 1, 12 do
        models[#models + 1] = ('prop_aircon_%s_%02d'):format(kind, i)
        models[#models + 1] = ('prop_aircon_%s_%02db'):format(kind, i)
    end
end
models[#models + 1] = 'prop_aircon_l_03_dam'
-- anciens mâts de drapeau de GTA autour du commissariat
models[#models + 1] = 'prop_flagpole_1a'
models[#models + 1] = 'prop_flagpole_2a'
models[#models + 1] = 'prop_flagpole_2b'
models[#models + 1] = 'prop_flagpole_2c'
models[#models + 1] = 'prop_flagpole_3a'
for _, f in ipairs({ 'us', 'uk', 'france', 'ls', 'lsfd', 'lsservices', 'sa', 'sapd', 'sheriff', 'canada', 'eu', 'german', 'ireland', 'japan', 'mexico', 'russia', 'scotland', 'usboat' }) do
    models[#models + 1] = 'prop_flag_' .. f
    models[#models + 1] = 'prop_flag_' .. f .. '_s'
end

local ACTIVE_DIST = 300.0 -- au-delà, le script ne fait rien

local hashes = {}

-- ParislifeRP : on cache chaque modèle UNE SEULE FOIS. Le jeu garde la liste des objets cachés :
-- la réappliquer en boucle la remplissait et faisait crasher (ERR_GEN_ENT_CONT_3).
local applied = false

CreateThread(function()
    for _, name in ipairs(models) do
        local h = GetHashKey(name)
        if IsModelValid(h) then hashes[#hashes + 1] = h end
    end
    -- drapeau en tissu resté accroché en l'air à la place des anciens mâts (trouvé avec /objproche)
    hashes[#hashes + 1] = 0x75D541B7
    while true do
        local near = #(GetEntityCoords(PlayerPedId()) - CENTER) < ACTIVE_DIST
        if near then
            if not applied then
                for i = 1, #hashes do
                    CreateModelHide(CENTER.x, CENTER.y, CENTER.z, RADIUS, hashes[i], true)
                end
                applied = true
            end
            -- le drapeau en tissu est un objet à part : s'il apparaît, on le rend invisible
            for _, obj in ipairs(GetGamePool('CObject')) do
                if GetEntityModel(obj) == 0x75D541B7 and IsEntityVisible(obj) and #(GetEntityCoords(obj) - CENTER) < RADIUS then
                    SetEntityVisible(obj, false, false)
                    SetEntityCollision(obj, false, false)
                end
            end
            Wait(10000)
        else
            Wait(5000)
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if not applied then return end
    for i = 1, #hashes do
        RemoveModelHide(CENTER.x, CENTER.y, CENTER.z, RADIUS, hashes[i], false)
    end
end)


-- Commande d'aide : /objproche [rayon]
-- affiche dans la console F8 les objets autour de toi (modèle + position), pour trouver ce qui flotte
RegisterCommand('objproche', function(_, args)
    local r = tonumber(args[1]) or 15.0
    local me = GetEntityCoords(PlayerPedId())
    local n = 0
    for _, obj in ipairs(GetGamePool('CObject')) do
        local c = GetEntityCoords(obj)
        local d = #(c - me)
        if d <= r then
            n = n + 1
            print(('[objproche] modele %d (0x%08X) | dist %.1f m | pos %.2f, %.2f, %.2f'):format(
                GetEntityModel(obj), GetEntityModel(obj) & 0xFFFFFFFF, d, c.x, c.y, c.z))
        end
    end
    print(('[objproche] %d objet(s) dans un rayon de %.0f m'):format(n, r))
end, false)
