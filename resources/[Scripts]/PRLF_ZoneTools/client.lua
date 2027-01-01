-- PRLF_ZoneTools : affiche les points de la zone en cours de création (pour le staff qui la crée)
local points = {}

RegisterNetEvent('prlf_zonetools:points', function(list)
    points = type(list) == 'table' and list or {}
end)

CreateThread(function()
    while true do
        if #points == 0 then
            Wait(1000)
        else
            Wait(0)
            for i, p in ipairs(points) do
                DrawMarker(28, p.x, p.y, p.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.4, 0.4, 0.4, 0, 200, 80, 180, false, false, 2, false, nil, nil, false)
                local n = points[i + 1]
                if n then
                    DrawLine(p.x, p.y, p.z, n.x, n.y, n.z, 0, 200, 80, 255)
                end
            end
        end
    end
end)

-- ouverture de l'outil de création de portes d'ox_doorlock (après vérification du grade côté serveur)
RegisterNetEvent('prlf_doorlock:openMenu', function()
    ExecuteCommand('doorlock')
end)
