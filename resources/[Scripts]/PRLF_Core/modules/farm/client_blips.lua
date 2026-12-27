local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- client/blips.lua

ESX  = ESX
Ryze = Ryze or {}
Blips = {}

-- ========= Utils =========
local function clearBlips()
    for _, b in pairs(Blips) do
        if b and DoesBlipExist(b) then
            RemoveBlip(b)
        end
    end
    Blips = {}
end

local function getPD()
    if ESX and ESX.GetPlayerData then
        return ESX.GetPlayerData()
    end
    return nil
end

local function getJobName()
    local pd = getPD()
    return pd and pd.job and pd.job.name or nil
end

-- ========= Blips "globaux" depuis Config.Jobs[k].Blips =========
CreateThread(function()
    if not Config or not Config.Jobs then return end
    for _, v in pairs(Config.Jobs) do
        local blipsData = v.Blips
        if blipsData then
            local blip = AddBlipForCoord(blipsData.Position)
            SetBlipSprite(blip, blipsData.Sprite or 1)
            SetBlipScale(blip, blipsData.Scale or 0.8)
            SetBlipColour(blip, blipsData.Color or 2)
            SetBlipAsShortRange(blip, blipsData.ShortRange ~= false)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(blipsData.Name or "Point")
            EndTextCommandSetBlipName(blip)
        end
    end
end)

-- ========= API =========
function Ryze:UnloadBlips()
    clearBlips()
end

function Ryze:LoadBlips()
    clearBlips()

    local jobName = getJobName()
    if not jobName then return end

    local jobCfg = Config and Config.Jobs and Config.Jobs[jobName] or nil
    if not jobCfg or not jobCfg.Position then return end

    -- ParislifeRP : pas de blip par point de récolte / traitement / vente
    -- (Config.PointBlips = true pour les remettre)
    if not Config.PointBlips then return end

    for _, v in pairs(jobCfg.Position) do
        local name = ""
        if v.type == "havrest" then
            name = "[~g~Recolte~s~]"
        elseif v.type == "transform" then
            name = "[~o~Transformation~s~]"
        elseif v.type == "sell" then
            name = "[~r~Vente~s~]"
        end

        local blip = AddBlipForCoord(v.coords)
        SetBlipSprite(blip, v.sprite or 1)
        SetBlipScale(blip, v.scale or 0.8)
        SetBlipColour(blip, v.color or 2)
        SetBlipAsShortRange(blip, v.shortRange ~= false)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString((name ~= "" and (name .. " ") or "") .. (v.LabelBlips or ""))
        EndTextCommandSetBlipName(blip)

        table.insert(Blips, blip)
    end
end

-- ========= Bootstrap & events =========
CreateThread(function()
    -- attendre ESX injecté
    while not ESX do Wait(100) end

    -- si dispo, attendre le player load
    if ESX.IsPlayerLoaded then
        while not ESX.IsPlayerLoaded() do Wait(100) end
    end

    -- attendre d'avoir un job
    while not getJobName() do Wait(100) end

    Ryze:LoadBlips()
end)

RegisterNetEvent('esx:playerLoaded', function()
    Ryze:LoadBlips()
end)

RegisterNetEvent('esx:setJob', function(job)
    if ESX and ESX.PlayerData then
        ESX.PlayerData.job = job
    end
    Ryze:LoadBlips()
end)
