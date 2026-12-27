local _ENV = PRLF2_Env('police2') -- PRLF_Core2 : environnement isolé (PRLF_Police2)
local ESX = GetResourceState('es_extended'):find('start') and exports['es_extended']:getSharedObject() or nil

if not ESX then return end

function hasJob(jobs)
    local playerData = ESX.GetPlayerData()

    if type(jobs) == "table" then
        for index, jobName in pairs(jobs) do
            if playerData.job.name == jobName then return true end
        end
    else
        return playerData.job.name == jobs
    end

    return false
end

PRLF2_Done('police2') -- PRLF_Core2 : fichier chargé jusqu'au bout
