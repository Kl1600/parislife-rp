-- =====================================================================
--  ParislifeRP : vente de véhicule par facture (partie jeu du commercial)
--  Voir server/sv_vente_facture.lua
-- =====================================================================

local function spotFree(p)
    return ESX.Game.IsSpawnPointClear(vector3(p.x, p.y, p.z), 3.0)
end

-- 0 = petit garage de la concession, 1..n = places du parking (config.lua > Concess.pos.parking)
function PRLF_ConcessChooseSpot()
    if spotFree(SpawnVehicle) then return 0 end
    for i, p in ipairs(Concess.pos.parking or {}) do
        if spotFree(p) then return i end
    end
    return nil
end

RegisterNetEvent('prlf_concess:spawnVendu', function(saleId, model, plate, spot)
    local pos = (spot and spot > 0 and Concess.pos.parking and Concess.pos.parking[spot]) or SpawnVehicle
    local heading = pos.w or pos.h or 0.0

    ESX.Game.SpawnVehicle(model, vector3(pos.x, pos.y, pos.z), heading, function(veh)
        SetVehicleNumberPlateText(veh, plate)
        SetVehicleDoorsLocked(veh, 2) -- fermé tant que la facture n'est pas payée
        local props = ESX.Game.GetVehicleProperties(veh)
        props.plate = plate
        TriggerServerEvent('prlf_concess:spawnVenduProps', saleId, props)

        if spot and spot > 0 then
            ConcessNotify(("Le garage était occupé : le véhicule (%s) est sur le ~b~parking~s~, place %d."):format(plate, spot))
        else
            ConcessNotify(("Le véhicule (%s) est prêt dans le ~b~garage~s~ de la concession."):format(plate))
        end
    end)
end)
