local _ENV = PRLF_Core.Env("pole") -- environnement isolé du module
if not PRLF_Core.IsEnabled("pole") then return end

ESX = exports["es_extended"]:getSharedObject()

-- Le serveur vérifie lui-même le métier demandé (seuls ceux de la config sont autorisés)
RegisterNetEvent("prlf_core:pole:choose", function(index)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local job = Config.Jobs[tonumber(index) or 0]
    if not xPlayer or not job then return end

    local ped = GetPlayerPed(src)
    if #(GetEntityCoords(ped) - Config.Position) > 10.0 then return end

    xPlayer.setJob(job.id, job.grade or 0)
end)

RegisterNetEvent("prlf_core:pole:quit", function(which)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local ped = GetPlayerPed(src)
    if #(GetEntityCoords(ped) - Config.Position) > 10.0 then return end

    if which == 1 then
        xPlayer.setJob(Config.Unemployed.job, 0)
    elseif which == 2 and xPlayer.setJob2 then
        xPlayer.setJob2(Config.Unemployed.job2, 0)
    end
end)
